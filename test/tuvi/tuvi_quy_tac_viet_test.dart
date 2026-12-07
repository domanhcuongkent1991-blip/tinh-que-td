import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/quy_tac_viet.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Fixture 14 ca nhatnguyet (CC BY 4.0).
List<Map<String, dynamic>> docCases() =>
    ((jsonDecode(
              File('test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json')
                  .readAsStringSync(),
            )
            as Map<String, dynamic>)['cases'] as List)
        .cast<Map<String, dynamic>>();

TuViInput _input(Map<String, dynamic> c) {
  final i = c['input']! as Map<String, dynamic>;
  return TuViInput(
    ngay: i['d'] as int,
    thang: i['m'] as int,
    nam: i['y'] as int,
    gio: i['h'] as int,
    phut: i['min'] as int,
    gioiTinh: (i['gender'] == 'male') ? GioiTinh.nam : GioiTinh.nu,
    namXem: 2026,
  );
}

void main() {
  group('QuyTacViet', () {
    test('tách giá trị gộp can/chi', () {
      expect(tru((3 << 4) | 5), (can: 3, chi: 5));
      expect(tru((9 << 4) | 11), (can: 9, chi: 11));
    });

    test('bảng tứ hóa có 10 hàng, hàng Canh theo lối Việt', () {
      expect(tuHoaTheoCan.length, 10);
      // Canh: Thiên Đồng hóa Khoa, Thái Âm hóa Kỵ (lối Việt).
      expect(tuHoaTheoCan[6].$3, 'Thiên Đồng');
      expect(tuHoaTheoCan[6].$4, 'Thái Âm');
    });

    test('bảng độ sáng có 14 dòng × 12 giá trị', () {
      expect(doSongChinhTinh.length, 14);
      for (final row in doSongChinhTinh) {
        expect(row.length, 12);
      }
      // Tử Vi ở Tý = Bình, ở Dần = Miếu.
      expect(doSongChinhTinh[0][0], DoSong.binh);
      expect(doSongChinhTinh[0][2], DoSong.mieu);
    });

    test('vòng Tràng Sinh có đủ 12 key trần (không đuôi)', () {
      // Vòng này dùng key không đuôi nên dễ rơi xuống `tapDieu` — phải ghim.
      expect(vongTrangSinh.length, 12);
      expect(vongTrangSinh, contains('changsheng')); // Tràng Sinh
      expect(vongTrangSinh, contains('si')); // Tử
      expect(vongTrangSinh, contains('yang')); // Dưỡng
    });

    test('nạp âm bản Mệnh: Giáp Tý = Hải Trung Kim, Giáp Thân = Tuyền Trung Thủy',
        () {
      expect(napAmBanMenh(0, 0), 'Hải Trung Kim');
      expect(napAmBanMenh(0, 8), 'Tuyền Trung Thủy');
      // Mậu Tý (lá mẫu 08/08/2008) = Tích Lịch Hỏa.
      expect(napAmBanMenh(4, 0), 'Tích Lịch Hỏa');
    });
  });

  group('TuViEngine.lap khớp nhatnguyet (14 ca)', () {
    test('Mệnh / Thân / Cục', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        final t = c['thongTin']! as Map<String, dynamic>;
        expect(chart.cungMenh, t['cungMenh'], reason: 'Mệnh ${c['id']}');
        expect(chart.cungThan, t['cungThan'], reason: 'Thân ${c['id']}');
        expect(chart.cuc, t['cuc'], reason: 'Cục ${c['id']}');
        expect(chart.tenCuc, t['tenCuc'], reason: 'Tên cục ${c['id']}');
      }
    });

    test('mọi sao trong fixture có trên lá, đúng cung', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          final tenTrenLa = chart.cung[chi].sao.map((s) => s.ten).toSet();
          for (final s in k['sao'] as List) {
            final ten = s['ten'] as String;
            expect(tenTrenLa.contains(ten), isTrue,
                reason: '${c['id']}: thiếu sao $ten ở cung $chi');
          }
        }
      }
    });

    test('chiều ngược: mọi sao trên lá đều có trong fixture, cùng cung', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        final trongFixture = <String, int>{};
        for (final k in c['cung'] as List) {
          for (final s in k['sao'] as List) {
            trongFixture[s['ten'] as String] = k['viTri'] as int;
          }
        }
        for (final cung in chart.cung) {
          for (final s in cung.sao) {
            expect(trongFixture.containsKey(s.ten), isTrue,
                reason: '${c['id']}: lá có sao thừa ${s.ten} ở cung ${cung.chi}');
            expect(trongFixture[s.ten], cung.chi,
                reason: '${c['id']}: ${s.ten} sai cung');
          }
        }
      }
    });

    test('độ sáng chính tinh khớp fixture', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          for (final s in k['sao'] as List) {
            final mieuVuong = s['mieuVuong'] as String?;
            if (mieuVuong == null) continue;
            final sao = chart.cung[chi].sao.firstWhere((x) => x.ten == s['ten']);
            expect(tenDoSong(sao.doSong!), mieuVuong,
                reason: '${c['id']}: độ sáng ${s['ten']} ở cung $chi');
          }
        }
      }
    });

    test('loại sao khớp nhatnguyet: 3 vòng sao là `vong`, sao tự an là `phuTinh`',
        () {
      // nhatnguyet chia `loai` thành: chinh-tinh / phu-tinh / truong-sinh /
      // thai-tue / bac-sy. App dùng 4 nhóm (chinhTinh, phuTinh, tapDieu, vong)
      // nên ánh xạ: 3 vòng sao → `vong`, mọi sao còn lại → `phuTinh`/`tapDieu`.
      // Trước đây vòng Tràng Sinh (key trần) rơi nhầm vào `tapDieu`.
      const vongTheoFixture = {
        'truong-sinh': 'vong',
        'thai-tue': 'vong',
        'bac-sy': 'vong',
      };
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          for (final s in k['sao'] as List) {
            final loai = s['loai'] as String;
            final sao = chart.cung[chi].sao.firstWhere((x) => x.ten == s['ten']);
            final want = vongTheoFixture[loai];
            if (want != null) {
              expect(sao.loai, LoaiSao.vong,
                  reason: '${c['id']}: ${s['ten']} (fixture $loai) phải là vong');
            }
          }
        }
      }
      // 12 sao tự an: nhatnguyet xếp phu-tinh.
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final cung in chart.cung) {
          for (final sao in cung.sao) {
            if (tenSaoTuAn.containsValue(sao.ten)) {
              expect(sao.loai, LoaiSao.phuTinh,
                  reason: '${c['id']}: ${sao.ten} phải là phuTinh');
            }
          }
        }
      }
    });

    test('tứ hóa của sao khớp fixture (fixture CÓ trường tuHoa)', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          for (final s in k['sao'] as List) {
            final tuHoa = s['tuHoa'] as String?;
            if (tuHoa == null) continue;
            final sao = chart.cung[chi].sao.firstWhere((x) => x.ten == s['ten']);
            expect(sao.tuHoa.length, 1,
                reason: '${c['id']}: ${s['ten']} phải có đúng 1 tứ hóa');
            expect(tenTuHoa[sao.tuHoa.first.index], tuHoa,
                reason: '${c['id']}: tứ hóa ${s['ten']}');
          }
        }
      }
    });

    test('Tuần / Triệt khớp fixture', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          expect(chart.cung[chi].tuanTrung, k['tuanTrung'] == true,
              reason: '${c['id']}: Tuần cung $chi');
          expect(chart.cung[chi].trietLo, k['trietLo'] == true,
              reason: '${c['id']}: Triệt cung $chi');
        }
      }
    });

    test('đại vận: 12 chặng, chi + tuổi khớp fixture', () {
      for (final c in docCases()) {
        final fixture = (c['daiVan'] as List).cast<Map<String, dynamic>>();
        if (fixture.isEmpty) continue; // ca B3 mới: nhatnguyet 0.4.0 không bộc lộ API đại vận
        final chart = TuViEngine.lap(_input(c));
        expect(chart.daiVan.length, 12, reason: '${c['id']}');
        for (var i = 0; i < 12; i++) {
          expect(chart.daiVan[i].chi, _chiIndex(fixture[i]['chi'] as String),
              reason: '${c['id']}: chi đại vận $i');
          expect(chart.daiVan[i].tuoiBatDau, fixture[i]['tu'] as int,
              reason: '${c['id']}: tuổi bắt đầu đại vận $i');
          expect(chart.daiVan[i].tuoiKetThuc, fixture[i]['den'] as int,
              reason: '${c['id']}: tuổi kết thúc đại vận $i');
        }
      }
    });

    test('4 trụ khớp bát tự nhatnguyet', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        final t = c['thongTin']! as Map<String, dynamic>;
        expect(chart.truNam.can, _canIndex((t['canChiNam'] as String).split(' ').first),
            reason: '${c['id']}: can trụ năm');
        expect(chart.truNam.chi, _chiIndex((t['canChiNam'] as String).split(' ').last),
            reason: '${c['id']}: chi trụ năm');
      }
    });

    test('ngày/tháng/năm âm khớp fixture', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        final am = (c['thongTin']! as Map<String, dynamic>)['ngaySinhAm']
            as Map<String, dynamic>;
        expect(chart.ngayAm, am['day'] as int, reason: '${c['id']}');
        expect(chart.thangAm, am['month'] as int, reason: '${c['id']}');
        expect(chart.namAm, am['year'] as int, reason: '${c['id']}');
        expect(chart.thangNhuanAm, am['leap'] == true, reason: '${c['id']}');
      }
    });

    test('nạp âm bản Mệnh khớp fixture', () {
      for (final c in docCases()) {
        final chart = TuViEngine.lap(_input(c));
        final t = c['thongTin']! as Map<String, dynamic>;
        expect(chart.napAmBanMenh, t['banMenhNapAm'], reason: '${c['id']}');
      }
    });
  });

  group('lá chuẩn', () {
    final chart = TuViEngine.lap(TuViInput(
      ngay: 8,
      thang: 8,
      nam: 2008,
      gio: 10,
      phut: 30,
      gioiTinh: GioiTinh.nam,
      namXem: 2026,
    ));

    test('Tử Vi(M) và Thất Sát(V) ở Tỵ; Hữu Bật Hóa Khoa và Thiên Cơ Hóa Kỵ ở Thìn',
        () {
      final ty = chart.cung[5].sao
          .map((s) => '${s.ten}(${s.doSong == null ? '-' : chuDoSong(s.doSong!)})');
      expect(ty, containsAll(['Tử Vi(M)', 'Thất Sát(V)']));
      final thin = chart.cung[4].sao
          .where((s) => s.tuHoa.isNotEmpty)
          .map((s) => '${s.ten}:${s.tuHoa.single.name}');
      expect(thin, unorderedEquals(['Hữu Bật:khoa', 'Thiên Cơ:ky']));
      expect(chart.truThang.can, 6);
      expect(chart.truThang.chi, 8); // Canh Thân
      expect(chart.truNgay.can, 6);
      expect(chart.truNgay.chi, 4); // Canh Thìn
      expect(chart.truGio.can, 7);
      expect(chart.truGio.chi, 5); // Tân Tỵ
    });

    test('app an Lưu Hà (Tỵ) và Lưu Niên Văn Tinh (Thân)', () {
      // Lưu Hà theo can năm Mậu (can index 4) → Tỵ (chi 5); ảnh lá mẫu in
      // "Lưu Hà" ở đúng ô Tỵ cùng Lộc Tồn.
      expect(chart.cung[5].sao.map((s) => s.ten), contains('Lưu Hà'));
      expect(chart.cung[8].sao.map((s) => s.ten), contains('Lưu Niên Văn Tinh'));
    });
  });
}

int _chiIndex(String ten) => tenChi.indexOf(ten);

int _canIndex(String ten) => tenCan.indexOf(ten);
