import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Vector bổ sung đọc tay từ 3 lá số do **tuvivietnam.vn** sinh ra
/// (https://tuvivietnam.vn/lasotuvi/ansaotuvi/), ngày 2026-12-06.
///
/// 3 lá này phủ đúng 3 khoảng trống của fixture nhatnguyet:
/// - lá **nữ** 08/08/2008 10:30 → Hỏa Tinh / Linh Tinh nữ (fixture nhatnguyet có
///   ca nữ nhưng app vẫn phải khớp đúng lối site);
/// - lá **23:30** 05/12/2026 → giờ Tý muộn, MỆNH LỰC định đoạn quy ước
///   "Tý mở ngày mới" (site đổi ngày lúc 23:00);
/// - lá **tuổi Canh** 15/08/1990 10:30 → Thiên Khôi/Thiên Việt + tứ hóa.
///
/// Site vẽ lá số server-side thành ảnh JPEG ⇒ vector ở đây là ảnh đọc tay;
/// mọi giá trị đã đối chiếu 2 lần (montage 12 ô + crop 4x từng ô).
List<Map<String, dynamic>> trangCases() =>
    ((jsonDecode(
              File('test/fixtures/tuvi/tuvi_trang_3la.json')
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
    namXem: c['namXem'] as int,
  );
}

/// Tên cung chức năng theo thứ tự đếm nghịch từ cung Mệnh.
const List<String> _tenCung = [
  'Mệnh', 'Huynh Đệ', 'Phu Thê', 'Tử Tức', 'Tài Bạch',
  'Tật Ách', 'Thiên Di', 'Nô Bộc', 'Quan Lộc',
  'Điền Trạch', 'Phúc Đức', 'Phụ Mẫu',
];

/// "Canh Thân" → (can, chi).
({int can, int chi}) _canChi(String s) {
  final p = s.split(' ');
  return (can: tenCan.indexOf(p[0]), chi: tenChi.indexOf(p[1]));
}

void main() {
  group('Lá số tuvivietnam.vn — quy ước Tý mở ngày mới', () {
    test('app lập được lá với cài đặt mặc định (Tý mở ngày mới)', () {
      // Lá 23:30 là lá phân biệt: nếu app đổi ngày thì trụ ngày = Giáp Dần
      // (ngày 06/12), còn nếu giữ ngày thì = Quý Sửu (ngày 05/12).
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: 5,
          thang: 12,
          nam: 2026,
          gio: 23,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      expect(chart.ngayAm, 28);
      expect(chart.truNgay, _canChi('Giáp Dần'));
      expect(chart.truGio, _canChi('Giáp Tý'));
    });

    test('tắt "Tý mở ngày mới" → giữ ngày hiện tại (lối nhatnguyet)', () {
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: 5,
          thang: 12,
          nam: 2026,
          gio: 23,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
        tyMoNgayMoi: false,
      );
      expect(chart.ngayAm, 27);
      expect(chart.truNgay, _canChi('Quý Sửu'));
      expect(chart.truGio, _canChi('Nhâm Tý'));
    });

    test('nextDay(05/12 23:30) cho ra đúng lá currentDay(06/12 23:30)', () {
      // Bằng chứng nền cho việc đổi quy ước: hai cách lập phải cho cùng lá.
      final a = TuViEngine.lap(
        TuViInput(
          ngay: 5,
          thang: 12,
          nam: 2026,
          gio: 23,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      final b = TuViEngine.lap(
        TuViInput(
          ngay: 6,
          thang: 12,
          nam: 2026,
          gio: 23,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
        tyMoNgayMoi: false,
      );
      expect(a.ngayAm, b.ngayAm);
      expect(a.truNgay, b.truNgay);
      expect(a.truGio, b.truGio);
      expect(a.cungMenh, b.cungMenh);
      for (var chi = 0; chi < 12; chi++) {
        expect(
          a.cung[chi].sao.map((s) => s.ten).toSet(),
          b.cung[chi].sao.map((s) => s.ten).toSet(),
          reason: 'sao tại chi $chi',
        );
      }
    });
  });

  group('App khớp 3 lá số của tuvivietnam.vn', () {
    test('thông tin chung: Mệnh, Thân, Cục, nạp âm, chủ, tuổi, 4 trụ', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final t = c['thongTin']! as Map<String, dynamic>;
        final id = c['id'];
        expect(chart.cungMenh, t['cungMenh'], reason: '$id: Mệnh');
        expect(chart.cungThan, t['cungThan'], reason: '$id: Thân');
        expect(chart.cuc, t['cuc'], reason: '$id: Cục');
        expect(chart.tenCuc, t['tenCuc'], reason: '$id: tên cục');
        expect(chart.napAmBanMenh, t['banMenhNapAm'], reason: '$id: nạp âm');
        expect(chart.chuMenh, t['chuMenh'], reason: '$id: Chủ Mệnh');
        expect(chart.chuThan, t['chuThan'], reason: '$id: Chủ Thân');
        expect(chart.tuoi, t['tuoi'], reason: '$id: tuổi');

        final am = t['ngaySinhAm'] as Map<String, dynamic>;
        expect(chart.ngayAm, am['day'] as int, reason: '$id: ngày âm');
        expect(chart.thangAm, am['month'] as int, reason: '$id: tháng âm');
        expect(chart.namAm, am['year'] as int, reason: '$id: năm âm');

        expect(chart.truNam, _canChi(t['canChiNam'] as String),
            reason: '$id: trụ năm');
        expect(chart.truThang, _canChi(t['canChiThang'] as String),
            reason: '$id: trụ tháng');
        expect(chart.truNgay, _canChi(t['canChiNgay'] as String),
            reason: '$id: trụ ngày');
        expect(chart.truGio, _canChi(t['canChiGio'] as String),
            reason: '$id: trụ giờ');
      }
    });

    test('tên cung chức năng + thiên can khớp từng cung', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          final cung = chart.cung[chi];
          expect(_tenCung[cung.chiCung], k['tenCung'],
              reason: '$id: tên cung chức năng ở chi $chi');
          final cc = (k['canChi'] as String).split(' ');
          expect(tenCan[cung.can], cc[0],
              reason: '$id: thiên can ở chi $chi');
          expect(tenChi[chi], cc[1], reason: '$id: thiên chi ở chi $chi');
        }
      }
    });

    test('mọi sao trong vector đều có trên lá, đúng cung', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          final tenTrenLa = chart.cung[chi].sao.map((s) => s.ten).toSet();
          for (final s in k['sao'] as List) {
            final ten = s['ten'] as String;
            if (_laTuHanh(ten)) continue; // "Hóa Lộc"… ghi cạnh sao, không phải sao
            expect(tenTrenLa.contains(ten), isTrue,
                reason: '$id: thiếu sao "$ten" ở cung $chi');
          }
        }
      }
    });

    test('chiều ngược: mọi sao trên lá đều có trong vector, cùng cung', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        final trongVector = <String, int>{};
        for (final k in c['cung'] as List) {
          for (final s in k['sao'] as List) {
            trongVector[s['ten'] as String] = k['viTri'] as int;
          }
        }
        for (final cung in chart.cung) {
          for (final s in cung.sao) {
            expect(trongVector.containsKey(s.ten), isTrue,
                reason: '$id: lá có sao thừa "${s.ten}" ở cung ${cung.chi}');
            expect(trongVector[s.ten], cung.chi,
                reason: '$id: "${s.ten}" sai cung');
          }
        }
      }
    });

    test('độ sáng chính tinh khớp vector', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          for (final s in k['sao'] as List) {
            final mieuVuong = s['mieuVuong'] as String?;
            if (mieuVuong == null) continue;
            final sao = chart.cung[chi].sao.firstWhere((x) => x.ten == s['ten']);
            expect(tenDoSong(sao.doSong!), mieuVuong,
                reason: '$id: độ sáng "${s['ten']}" ở cung $chi');
          }
        }
      }
    });

    test('tứ hóa của sao khớp vector', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          for (final s in k['sao'] as List) {
            final tuHoa = s['tuHoa'] as String?;
            if (tuHoa == null) continue;
            final sao = chart.cung[chi].sao.firstWhere((x) => x.ten == s['ten']);
            expect(sao.tuHoa.length, 1,
                reason: '$id: "${s['ten']}" phải có đúng 1 tứ hóa');
            expect(tenTuHoa[sao.tuHoa.first.index], tuHoa,
                reason: '$id: tứ hóa "${s['ten']}"');
          }
        }
      }
    });

    test('Tuần / Triệt khớp vector', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        for (final k in c['cung'] as List) {
          final chi = k['viTri'] as int;
          expect(chart.cung[chi].tuanTrung, k['tuanTrung'] == true,
              reason: '$id: Tuần ở cung $chi');
          expect(chart.cung[chi].trietLo, k['trietLo'] == true,
              reason: '$id: Triệt ở cung $chi');
        }
      }
    });

    test('đại vận: 12 chặng, chi + tuổi khớp vector', () {
      for (final c in trangCases()) {
        final chart = TuViEngine.lap(_input(c));
        final id = c['id'];
        final vector = (c['daiVan'] as List).cast<Map<String, dynamic>>();
        expect(chart.daiVan.length, 12, reason: '$id');
        for (var i = 0; i < 12; i++) {
          expect(chart.daiVan[i].chi, tenChi.indexOf(vector[i]['chi'] as String),
              reason: '$id: chi đại vận $i');
          expect(chart.daiVan[i].tuoiBatDau, vector[i]['tu'] as int,
              reason: '$id: tuổi bắt đầu đại vận $i');
          expect(chart.daiVan[i].tuoiKetThuc, vector[i]['den'] as int,
              reason: '$id: tuổi kết thúc đại vận $i');
        }
      }
    });
  });

  group('Ba lá site phủ đúng 3 khoảng trống cần kiểm', () {
    test('lá nữ: Hỏa Tinh ở Dậu, Linh Tinh ở Mão (lối nữ)', () {
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: 8,
          thang: 8,
          nam: 2008,
          gio: 10,
          phut: 30,
          gioiTinh: GioiTinh.nu,
          namXem: 2026,
        ),
      );
      expect(_viTri(chart, 'Hỏa Tinh'), 9); // Dậu
      expect(_viTri(chart, 'Linh Tinh'), 3); // Mão
    });

    test('lá tuổi Canh: Thiên Khôi ở Ngọ, Thiên Việt ở Dần (bảng nhatnguyet)', () {
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: 15,
          thang: 8,
          nam: 1990,
          gio: 10,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      // Bảng nhatnguyet (chuẩn của app): Canh → Khôi Ngọ / Việt Dần.
      // Ảnh tuvivietnam cùng lá ghi Khôi Dần / Việt Ngọ — khác phái,
      // đã ghi chú trong fixture `_ghiChu`.
      expect(_viTri(chart, 'Thiên Khôi'), 6); // Ngọ
      expect(_viTri(chart, 'Thiên Việt'), 2); // Dần
    });

    test('lá 23:30: Mệnh ở Hợi, Thân ở Hợi, cục Mộc tam cục', () {
      final chart = TuViEngine.lap(
        TuViInput(
          ngay: 5,
          thang: 12,
          nam: 2026,
          gio: 23,
          phut: 30,
          gioiTinh: GioiTinh.nam,
          namXem: 2026,
        ),
      );
      expect(chart.cungMenh, 11); // Hợi
      expect(chart.cungThan, 11); // Hợi
      expect(chart.cuc, 3); // Mộc tam cục
    });
  });
}

/// "Hóa Lộc" / "Hóa Quyền" / "Hóa Khoa" / "Hóa Kỵ" — site ghi cạnh tên sao,
/// không phải một ngôi sao riêng.
bool _laTuHanh(String ten) => tenTuHoa.contains(ten);

int _viTri(TuViChart chart, String tenSao) {
  for (final c in chart.cung) {
    if (c.sao.any((s) => s.ten == tenSao)) return c.chi;
  }
  return -1;
}
