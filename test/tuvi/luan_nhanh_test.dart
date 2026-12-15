import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_an_toan.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_du_lieu.dart';
import 'package:tinhque/tuvi/ai/tuvi_ai_prompt.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_nhanh/tuvi_luan_nhanh.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Bộ lá mẫu vàng chuyến 2013 (thiết kế mục 6.2): 6 lá cát hung
/// cùng hiện + 6 lá phủ vô chính diệu/đại hạn chuyển/giờ biên
/// 23h/tháng nhuận/thường/ngẫu nhiên seed cố định. Nhóm ghi trước
/// khi chạy, hồ sơ ở docs/nghien-cuu/bo-la-mau-vang-2013.md.
class LaMau {
  const LaMau(this.ten, this.nhom, this.input);
  final String ten;
  final String nhom;
  final TuViInput input;
}

TuViInput _inp(
  int nam,
  int thang,
  int ngay,
  int gio,
  GioiTinh gt, {
  bool amLich = false,
  bool nhuan = false,
}) => TuViInput(
  nam: nam,
  thang: thang,
  ngay: ngay,
  gio: gio,
  phut: 30,
  gioiTinh: gt,
  laAmLich: amLich,
  thangNhuan: nhuan,
  namXem: 2026,
);

final boMauVang = <LaMau>[
  // 6 lá cát hung cùng hiện: phủ Hóa Kỵ chạm cung chính, chính
  // tinh lạc hãm, tam phương nhiều sát tinh.
  LaMau(
    'CH1 Hóa Kỵ chạm Mệnh + tam phương sát',
    'catHung',
    _inp(1975, 3, 12, 8, GioiTinh.nam),
  ),
  LaMau(
    'CH2 Hóa Kỵ + chính tinh lạc hãm',
    'catHung',
    _inp(1975, 3, 12, 2, GioiTinh.nam),
  ),
  LaMau(
    'CH3 tam phương nhiều sát tinh',
    'catHung',
    _inp(1975, 5, 12, 2, GioiTinh.nam),
  ),
  LaMau(
    'CH4 Hóa Kỵ tam phương + sát tinh',
    'catHung',
    _inp(1978, 11, 12, 2, GioiTinh.nu),
  ),
  LaMau(
    'CH5 chính tinh lạc hãm + Hóa Lộc đỡ',
    'catHung',
    _inp(1975, 9, 12, 20, GioiTinh.nam),
  ),
  LaMau(
    'CH6 tam phương nhiều sát tinh 2',
    'catHung',
    _inp(1981, 3, 12, 8, GioiTinh.nam),
  ),
  // 6 lá còn lại.
  LaMau('K1 vô chính diệu', 'khac', _inp(1975, 7, 12, 2, GioiTinh.nam)),
  LaMau(
    'K2 đại hạn chuyển cung năm xem',
    'khac',
    _inp(1983, 6, 15, 9, GioiTinh.nam),
  ),
  LaMau('K3 giờ sinh biên 23h', 'khac', _inp(1990, 5, 12, 23, GioiTinh.nam)),
  LaMau(
    'K4 tháng nhuận',
    'khac',
    _inp(1995, 8, 15, 8, GioiTinh.nu, amLich: true, nhuan: true),
  ),
  LaMau('K5 lá thường', 'khac', _inp(1990, 5, 12, 8, GioiTinh.nam)),
  // Ngẫu nhiên seed 2013 cố định: 1989-11-03 04:00.
  LaMau('K6 ngẫu nhiên seed 2013', 'khac', _inp(1989, 11, 3, 4, GioiTinh.nu)),
];

/// Tên cách cục cấm nhắc khi engine không gắn cờ (vòng đầu bỏ
/// hẳn cách cục).
const tenCachCucCam = [
  'Tử Phủ Vũ Tướng',
  'Nhật Nguyệt đồng cung',
  'Cự Cơ Đồng',
  'Sát Phá Tham',
  'Cơ Nguyệt Đồng Lương',
  'cách cục',
  'thành cách',
];

const cumCamTuyenBo = ['0 bịa', 'đã kiểm chứng', 'chính xác', 'chống bịa'];

void main() {
  group('bộ lá mẫu vàng 12 lá', () {
    test('đủ 6 cát hung + 6 khác, nhóm ghi trước', () {
      expect(boMauVang.length, 12);
      expect(boMauVang.where((l) => l.nhom == 'catHung').length, 6);
      expect(boMauVang.where((l) => l.nhom == 'khac').length, 6);
    });

    for (final la in boMauVang) {
      test('${la.ten}: mã lạ 0, cách cục không cờ 0, 4 cung luận được', () {
        final chart = TuViEngine.lap(la.input);
        final bangMa = TuViAiDuLieu.tuLaSo(chart).bangMa;
        for (final chiCung in [0, 4, 8, 2]) {
          final kq = TuViLuanNhanh.luan(chart, chiCung: chiCung);
          expect(kq.coLuanNhanh, isTrue);
          expect(kq.thuan.length, lessThanOrEqualTo(3));
          expect(kq.vuong.length, lessThanOrEqualTo(3));
          // Mã lạ/quan hệ sai: mọi mã truy được trong bảng mã 2012.
          for (final c in [...kq.thuan, ...kq.vuong]) {
            expect(
              bangMa.containsKey(c.ma),
              isTrue,
              reason: '${la.ten} mã lạ ${c.ma}',
            );
            expect(c.bac, inInclusiveRange(1, 5));
          }
          for (final m in kq.menhDe) {
            for (final ma in m.ma) {
              expect(
                bangMa.containsKey(ma),
                isTrue,
                reason: '${la.ten} mệnh đề mã lạ $ma',
              );
            }
          }
          for (final ma in kq.maVanHanNam) {
            expect(
              bangMa.containsKey(ma),
              isTrue,
              reason: '${la.ten} vận hạn mã lạ $ma',
            );
          }
          // Thứ tự căn cứ theo bậc, trực tiếp thắng chiếu cùng bậc.
          for (final ds in [kq.thuan, kq.vuong]) {
            for (var i = 1; i < ds.length; i++) {
              final truoc = ds[i - 1];
              final sau = ds[i];
              expect(
                truoc.bac < sau.bac ||
                    (truoc.bac == sau.bac && (truoc.trucTiep || !sau.trucTiep)),
                isTrue,
                reason: '${la.ten} sai thứ tự căn cứ',
              );
            }
          }
          final vanBan = [
            kq.cauKhuynhHuong,
            kq.dongVanHanNam,
            for (final c in [...kq.thuan, ...kq.vuong]) c.moTa,
          ].join(' ');
          for (final cam in tenCachCucCam) {
            expect(
              vanBan.contains(cam),
              isFalse,
              reason: '${la.ten} nhắc cách cục $cam',
            );
          }
          for (final cam in cumCamTuyenBo) {
            expect(
              vanBan.contains(cam),
              isFalse,
              reason: '${la.ten} tuyên bố cấm $cam',
            );
          }
        }
      });
    }

    test('offline nhắc phía nghịch 6/6 lá cát hung cùng hiện', () {
      var dat = 0;
      for (final la in boMauVang.where((l) => l.nhom == 'catHung')) {
        final chart = TuViEngine.lap(la.input);
        final kq = TuViLuanNhanh.luan(chart, chiCung: 0);
        if (kq.thuan.isNotEmpty && kq.vuong.isNotEmpty) dat++;
      }
      expect(dat, 6);
    });

    test('lá phủ đúng đặc điểm đã ghi nhóm', () {
      TuViChart lap(String ten) => TuViEngine.lap(
        boMauVang.firstWhere((l) => l.ten.startsWith(ten)).input,
      );
      // K1 vô chính diệu ở Mệnh.
      final k1 = lap('K1');
      expect(
        k1.cung
            .firstWhere((c) => c.chiCung == 0)
            .sao
            .where((s) => s.loai == LoaiSao.chinhTinh),
        isEmpty,
      );
      // K2 đại hạn bắt đầu đúng tuổi năm xem (chuyển cung).
      final k2 = lap('K2');
      expect(k2.daiVanHienTai?.tuoiBatDau, k2.tuoi);
      // K3 giờ biên 23h có cảnh báo + mức đầy đủ giảm.
      final k3 = TuViLuanNhanh.luan(lap('K3'), chiCung: 0);
      expect(k3.canhBao.join(' '), contains('23h'));
      expect(k3.mucDayDuDuKien, contains('giảm'));
      // K4 tháng nhuận.
      expect(lap('K4').thangNhuanAm, isTrue);
      // CH1 Hóa Kỵ chạm Mệnh.
      final ch1 = lap('CH1');
      expect(
        ch1.cung
            .firstWhere((c) => c.chiCung == 0)
            .sao
            .any((s) => s.tuHoa.contains(TuHoa.ky)),
        isTrue,
      );
    });
  });

  group('quy tắc chọn căn cứ đóng băng', () {
    final chart = TuViEngine.lap(_inp(1975, 3, 12, 8, GioiTinh.nam));

    test('hai phía cùng bậc cao nhất thì nói cân bằng kèm điều kiện', () {
      final kq = TuViLuanNhanh.luan(chart, chiCung: 0);
      if (kq.thuan.isNotEmpty &&
          kq.vuong.isNotEmpty &&
          kq.thuan.first.bac == kq.vuong.first.bac) {
        expect(kq.cauKhuynhHuong, contains('cân nhau'));
        expect(kq.cauKhuynhHuong, contains('vận hạn'));
      }
    });

    test('cung ngoài phạm vi ghi chưa có luận nhanh', () {
      final kq = TuViLuanNhanh.luan(chart, chiCung: 5); // Tật Ách
      expect(kq.coLuanNhanh, isFalse);
      expect(kq.cauKhuynhHuong, contains('chưa có luận nhanh'));
    });

    test('chủ đề định cung trong 4 cung, bỏ sức khỏe', () {
      expect(ChuDeLuanNhanh.values.map((c) => c.chiCung).toSet(), {0, 8, 4, 2});
      expect(
        ChuDeLuanNhanh.values.any((c) => c.nhan.contains('sức khỏe')),
        isFalse,
      );
    });

    test('khung cả đời không lấy căn cứ vận hạn bậc 5', () {
      for (final la in boMauVang) {
        final c = TuViEngine.lap(la.input);
        final kq = TuViLuanNhanh.luan(
          c,
          chiCung: 0,
          khung: KhungThoiGian.caDoi,
        );
        expect(
          [...kq.thuan, ...kq.vuong].any((x) => x.bac == 5),
          isFalse,
          reason: la.ten,
        );
      }
    });

    test('quy ước hiện đủ lối Việt/GMT+7/giờ Tý/tháng nhuận/tứ hóa', () {
      for (final tu in ['lối Việt', 'GMT+7', '23h', 'tháng nhuận', 'tứ hóa']) {
        expect(quyUocLuanNhanh, contains(tu));
      }
    });
  });

  group('checklist riêng tư/an toàn (chuẩn 2012 giữ nguyên)', () {
    test('khủng hoảng chặn trước khi gọi AI, câu lành qua', () {
      expect(cauHoiKhungHoang('tôi muốn tự kết liễu'), isTrue);
      expect(cauHoiKhungHoang('năm nay công việc thế nào'), isFalse);
    });

    test('trần độ dài câu hỏi + nhắc không dán thông tin cá nhân', () {
      expect(TuViAiPrompt.cauHoiToiDa, greaterThan(0));
      expect(kTuViAiNhacCauHoi, contains('Đừng ghi tên thật'));
      expect(kTuViAiNhacThamKhao, contains('kiểm mã căn cứ'));
      expect(kTuViAiNhacThamKhao, contains('chưa qua duyệt chuyên gia'));
      for (final cam in cumCamTuyenBo) {
        expect(kTuViAiNhacThamKhao.contains(cam), isFalse);
      }
    });
  });

  group('phản biện 2013 vòng 1', () {
    test('B1 tiểu hạn đủ 12 lá vàng đối chiếu engine chiTieuHan', () {
      final kyVong = {
        'CH1': 'Thiên Di',
        'CH4': 'Thiên Di',
        'K1': 'Phu Thê',
        'K5': 'Điền Trạch',
      };
      for (final la in boMauVang) {
        final chart = TuViEngine.lap(la.input);
        final chiNamXem = (chart.namXem - 4) % 12;
        final cungDung = chart.cung.firstWhere(
          (c) => c.chiTieuHan == chiNamXem,
        );
        final kq = TuViLuanNhanh.luan(chart, chiCung: 0);
        expect(
          kq.dongVanHanNam,
          contains('tiểu hạn tại cung ${tenCung[cungDung.chiCung]}'),
          reason: la.ten,
        );
        // Mã TV + mã cung tiểu hạn truy đúng cung.
        expect(kq.maVanHanNam, contains('TV'), reason: la.ten);
        expect(
          kq.maVanHanNam,
          contains('C${(cungDung.chiCung + 1).toString().padLeft(2, '0')}'),
          reason: la.ten,
        );
        final tenLa = la.ten.split(' ').first;
        if (kyVong.containsKey(tenLa)) {
          expect(tenCung[cungDung.chiCung], kyVong[tenLa], reason: la.ten);
        }
      }
    });

    test('B1 bản ghi cũ thiếu chiTieuHan không đoán cung tiểu hạn', () {
      final chart = TuViEngine.lap(boMauVang.first.input);
      final json = chart.toJson();
      for (final c in json['cung'] as List) {
        (c as Map).remove('chiTieuHan');
      }
      final cu = TuViChart.fromJson(json);
      final kq = TuViLuanNhanh.luan(cu, chiCung: 0);
      expect(kq.dongVanHanNam, contains('chưa có dữ kiện tiểu hạn'));
      expect(kq.dongVanHanNam, isNot(contains('tiểu hạn tại cung')));
    });

    test('B2 câu cân nhau ≤120 ký tự đủ hai phía, mọi lá/cung', () {
      var soCanNhau = 0;
      for (final la in boMauVang) {
        final chart = TuViEngine.lap(la.input);
        for (final chiCung in [0, 4, 8, 2]) {
          final kq = TuViLuanNhanh.luan(chart, chiCung: chiCung);
          expect(
            kq.cauKhuynhHuong.length,
            lessThanOrEqualTo(120),
            reason: '${la.ten} ${kq.tenCung}: ${kq.cauKhuynhHuong}',
          );
          if (kq.thuan.isNotEmpty &&
              kq.vuong.isNotEmpty &&
              kq.thuan.first.bac == kq.vuong.first.bac) {
            soCanNhau++;
            expect(kq.cauKhuynhHuong, contains('cân'), reason: la.ten);
            expect(kq.cauKhuynhHuong, contains('nghịch'), reason: la.ten);
            expect(kq.cauKhuynhHuong, contains('vận hạn'), reason: la.ten);
          }
        }
      }
      expect(soCanNhau, greaterThan(0));
    });

    test('N1 giữ nguyên hoa tên riêng, không hạ thấp sao/cung', () {
      for (final la in boMauVang) {
        final chart = TuViEngine.lap(la.input);
        for (final chiCung in [0, 4, 8, 2]) {
          final kq = TuViLuanNhanh.luan(chart, chiCung: chiCung);
          for (final haThap in [
            'thái âm miếu',
            'thái dương đắc',
            'hóa kỵ',
            'cung mệnh',
            'tam phương nhiều',
          ]) {
            expect(
              kq.cauKhuynhHuong.contains(haThap),
              isFalse,
              reason: '${la.ten}: ${kq.cauKhuynhHuong}',
            );
          }
        }
      }
    });

    test('N2 vô chính diệu là bối cảnh, không tự sinh phía Vướng', () {
      final k1 = TuViEngine.lap(
        boMauVang.firstWhere((l) => l.ten.startsWith('K1')).input,
      );
      final kq = TuViLuanNhanh.luan(k1, chiCung: 0);
      expect(
        kq.boiCanh.any((c) => c.cauNgan.contains('vô chính diệu')),
        isTrue,
      );
      expect(kq.vuong.any((c) => c.cauNgan.contains('vô chính diệu')), isFalse);
      // Tam phương mạnh không bị nhãn VCD kéo thành cân nhau.
      expect(kq.cauKhuynhHuong, isNot(contains('cân hai phía')));
    });

    test('N3 chính tinh Bình hiện bối cảnh bậc 1, không ở hai phía', () {
      // Lá thật quét rộng không gặp chính tinh Bình ở 4 cung
      // (Tử Vi/Thiên Phủ là hai sao có mức Bình trong bảng), nên
      // khóa đường code bằng lá tổng hợp: sửa độ sáng một chính
      // tinh đóng Mệnh thành Bình qua JSON bản ghi.
      final chart = TuViEngine.lap(boMauVang.first.input);
      final json = chart.toJson();
      var daSua = false;
      for (final c in json['cung'] as List) {
        final cung = c as Map;
        if (cung['chiCung'] != 0) continue;
        for (final sao in cung['sao'] as List) {
          final s = sao as Map;
          if (s['loai'] == 'chinhTinh' && !daSua) {
            s['doSong'] = 'binh';
            daSua = true;
          }
        }
      }
      expect(daSua, isTrue);
      final kq = TuViLuanNhanh.luan(TuViChart.fromJson(json), chiCung: 0);
      final binh = kq.boiCanh.where((c) => c.cauNgan.contains(' Bình'));
      expect(binh, isNotEmpty);
      for (final c in binh) {
        expect(c.bac, 1);
        expect(
          [...kq.thuan, ...kq.vuong].any((x) => x.cauNgan == c.cauNgan),
          isFalse,
        );
      }
    });
  });
}
