// Test nhắc việc & giỗ (đợt 2+3 module Lịch): logic mốc báo (giỗ
// 30→29 tháng thiếu thật, nhuận không lặp, rằm/mùng một tắt mặc
// định, tiết khí, 29/2, nhắc trước, mã mốc không trùng), JSON
// round-trip + nhập kiểm tra, ảnh chụp widget ±37 ngày, kênh native
// giả lập, UI trang báo ở 320dp + cỡ chữ 1,3×.
//
// Dữ kiện âm lịch ghim theo engine (đã dò 12/12/2026):
// - Tháng 8 âm 2026/2027/2028 thiếu (29 ngày): giỗ 30/8 → 29/8,
//   dương 09/10/2026, 29/09/2027, 17/10/2028; 2029 đủ 30 → 07/10/2029.
// - 2025 nhuận tháng 6: 15/6 chính = 09/07/2025, 15/6 nhuận =
//   08/08/2025, 1/6 nhuận = 25/07/2025, 30/6 chính = 24/07/2025.
// - 12/12/2026 = Thứ Bảy, 4/11 âm, Canh Thân, Thanh Long, Tốt;
//   rằm 15/11 âm = 23/12/2026; Đông Chí giao 22/12/2026.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/app.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/lich/data/lich_bao_store.dart';
import 'package:tinhque/lich/logic/lich_bao_channel.dart';
import 'package:tinhque/lich/logic/lich_bao_logic.dart';
import 'package:tinhque/lich/model/lich_bao_model.dart';
import 'package:tinhque/lich/pages/lich_bao_page.dart';

import '../helpers/history_test_helper.dart';

SuKienLich _gio30() => SuKienLich(
  id: 'gio-ong',
  ten: 'Giỗ ông',
  loai: LoaiSuKienLich.gioAm,
  ngay: 30,
  thang: 8,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mốc báo giỗ âm', () {
    test('giỗ 30 tháng thiếu báo 29, nhắc trước 1 ngày lúc 07:00', () {
      final moc = tinhMocBao(
        suKien: [_gio30()],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 1, 1),
      );
      expect(moc, isNotEmpty);
      final dau = moc.first;
      // Tháng 8/2026 thiếu: giỗ làm 29/8 = 09/10/2026, báo hôm trước.
      expect(dau.ngayMo, DateTime(2026, 10, 9));
      expect(dau.thoiGian, DateTime(2026, 10, 8, 7));
      expect(dau.tieuDe, 'Giỗ ông');
      expect(dau.noiDung, contains('Ngày mai'));
      expect(dau.noiDung, contains('30/8 âm lịch'));
    });

    test('năm tháng đủ 30 thì giỗ đúng ngày 30', () {
      final moc = tinhMocBao(
        suKien: [_gio30()],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 10, 10),
      );
      expect(
        [for (final m in moc) m.ngayMo],
        [
          DateTime(2027, 9, 29), // 29/8/2027 (thiếu)
          DateTime(2028, 10, 17), // 29/8/2028 (thiếu)
          DateTime(2029, 10, 7), // 30/8/2029 (đủ)
        ],
      );
    });

    test('giỗ tháng nhuận không lặp: chỉ tháng chính', () {
      final moc = tinhMocBao(
        suKien: [
          SuKienLich(
            id: 'gio-15-6',
            ten: 'Giỗ 15/6',
            loai: LoaiSuKienLich.gioAm,
            ngay: 15,
            thang: 6,
          ),
        ],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2025, 1, 1),
      );
      final ngayMo2025 = [
        for (final m in moc)
          if (m.ngayMo.year == 2025) m.ngayMo,
      ];
      // Chỉ 15/6 chính 09/07/2025; không có 15/6 nhuận 08/08/2025.
      expect(ngayMo2025, [DateTime(2025, 7, 9)]);
    });

    test('sự kiện tắt không sinh mốc', () {
      final moc = tinhMocBao(
        suKien: [_gio30().copyWith(bat: false)],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 1, 1),
      );
      expect(moc, isEmpty);
    });
  });

  group('mốc báo các loại sự kiện', () {
    test('hằng tháng âm ngày 30: kẹp 29 tháng thiếu, bỏ tháng nhuận', () {
      final sk = SuKienLich(
        id: 'cung-30',
        ten: 'Cúng ngày 30',
        loai: LoaiSuKienLich.hangThangAm,
        ngay: 30,
        nhacTruocNgay: 0,
      );
      final ngay = cacNgaySuKien(
        sk,
        tuNgay: DateTime(2025, 6, 1),
        denNgay: DateTime(2025, 12, 31),
      );
      // 30/6 chính 2025 = 24/07/2025 có mặt; 29/6 nhuận = 22/08/2025
      // (kẹp của tháng nhuận) không được xuất hiện.
      expect(ngay, contains(DateTime(2025, 7, 24)));
      expect(ngay, isNot(contains(DateTime(2025, 8, 22))));
    });

    test('hằng năm dương 29/2 → 28/2 năm thường', () {
      final moc = tinhMocBao(
        suKien: [
          SuKienLich(
            id: 'sinh-nhat',
            ten: 'Sinh nhật',
            loai: LoaiSuKienLich.hangNamDuong,
            ngay: 29,
            thang: 2,
            nhacTruocNgay: 0,
          ),
        ],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2027, 1, 1),
      );
      expect(
        [for (final m in moc) m.ngayMo],
        [DateTime(2027, 2, 28), DateTime(2028, 2, 29), DateTime(2029, 2, 28)],
      );
    });

    test('hằng tháng dương ngày 31 kẹp cuối tháng', () {
      final moc = tinhMocBao(
        suKien: [
          SuKienLich(
            id: 'tra-nha',
            ten: 'Trả tiền nhà',
            loai: LoaiSuKienLich.hangThangDuong,
            ngay: 31,
            nhacTruocNgay: 0,
          ),
        ],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 1, 1),
      );
      final ngayMo = [for (final m in moc) m.ngayMo];
      expect(ngayMo, contains(DateTime(2026, 1, 31)));
      expect(ngayMo, contains(DateTime(2026, 2, 28)));
      expect(ngayMo, contains(DateTime(2026, 4, 30)));
    });

    test('một lần + nhắc trước 3 ngày; đã qua thì không mốc', () {
      final sk = SuKienLich(
        id: 'hop-ho',
        ten: 'Họp họ',
        loai: LoaiSuKienLich.motLan,
        ngay: 20,
        thang: 12,
        nam: 2026,
        nhacTruocNgay: 3,
      );
      final moc = tinhMocBao(
        suKien: [sk],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      expect(moc, hasLength(1));
      expect(moc.single.thoiGian, DateTime(2026, 12, 17, 7));
      expect(moc.single.ngayMo, DateTime(2026, 12, 20));
      expect(moc.single.noiDung, contains('Còn 3 ngày'));

      final mocQua = tinhMocBao(
        suKien: [sk],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 12, 21),
      );
      expect(mocQua, isEmpty);
    });

    test('chỉ mốc tương lai trong 3 năm, xếp tăng dần', () {
      final moc = tinhMocBao(
        suKien: [_gio30()],
        cauHinh: const CauHinhBao(
          baoRam: true,
          baoMungMot: true,
          baoTietKhi: true,
        ),
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      expect(moc, isNotEmpty);
      for (final m in moc) {
        expect(m.thoiGian.isAfter(DateTime(2026, 12, 12, 16, 40)), isTrue);
        expect(m.thoiGian.isAfter(DateTime(2029, 12, 12, 23, 59, 59)), isFalse);
      }
      for (var i = 1; i < moc.length; i++) {
        expect(moc[i].thoiGian.isBefore(moc[i - 1].thoiGian), isFalse);
      }
    });

    test('mã mốc ổn định và không trùng', () {
      List<MocBao> tinh() => tinhMocBao(
        suKien: [
          _gio30(),
          SuKienLich(
            id: 'cung-10',
            ten: 'Cúng Thần Tài',
            loai: LoaiSuKienLich.hangThangAm,
            ngay: 10,
          ),
          SuKienLich(
            id: 'tra-nha',
            ten: 'Trả tiền nhà',
            loai: LoaiSuKienLich.hangThangDuong,
            ngay: 1,
          ),
        ],
        cauHinh: const CauHinhBao(
          baoRam: true,
          baoMungMot: true,
          baoTietKhi: true,
        ),
        bayGio: DateTime(2026, 1, 1),
      );
      final a = tinh();
      final b = tinh();
      expect([for (final m in a) m.id], [for (final m in b) m.id]);
      expect({for (final m in a) m.id}, hasLength(a.length));
      expect(a.every((m) => m.id > 0), isTrue);
    });
  });

  group('nhắc tự động rằm / mùng một / tiết khí', () {
    test('mặc định tắt hết: không mốc tự động', () {
      const cauHinh = CauHinhBao();
      expect(cauHinh.baoRam, isFalse);
      expect(cauHinh.baoMungMot, isFalse);
      expect(cauHinh.baoTietKhi, isFalse);
      final moc = tinhMocBao(
        suKien: const [],
        cauHinh: cauHinh,
        bayGio: DateTime(2026, 12, 12),
      );
      expect(moc, isEmpty);
    });

    test('bật rằm + mùng một: báo 07:00 đúng ngày, tháng thường', () {
      final moc = tinhMocBao(
        suKien: const [],
        cauHinh: const CauHinhBao(baoRam: true, baoMungMot: true),
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      final ramDau = moc.firstWhere((m) => m.tieuDe.contains('Rằm'));
      // Rằm 15/11 âm = 23/12/2026.
      expect(ramDau.ngayMo, DateTime(2026, 12, 23));
      expect(ramDau.thoiGian, DateTime(2026, 12, 23, 7));
      final mungDau = moc.firstWhere((m) => m.tieuDe.contains('Mùng một'));
      // Mùng 1/12 âm = 08/01/2027.
      expect(mungDau.ngayMo, DateTime(2027, 1, 8));
      expect(mungDau.thoiGian, DateTime(2027, 1, 8, 7));
    });

    test('rằm/mùng một không lặp ở tháng nhuận 6/2025', () {
      final moc = tinhMocBao(
        suKien: const [],
        cauHinh: const CauHinhBao(baoRam: true, baoMungMot: true),
        bayGio: DateTime(2025, 6, 1),
      );
      final ngayMo = [for (final m in moc) m.ngayMo];
      expect(ngayMo, contains(DateTime(2025, 7, 9))); // rằm 15/6 chính
      expect(ngayMo, isNot(contains(DateTime(2025, 8, 8)))); // rằm nhuận
      expect(ngayMo, isNot(contains(DateTime(2025, 7, 25)))); // 1/6 nhuận
    });

    test('bật tiết khí: báo sáng 07:00 ngày giao tiết, 24 tiết/năm', () {
      final moc = tinhMocBao(
        suKien: const [],
        cauHinh: const CauHinhBao(baoTietKhi: true),
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      final dongChi = moc.first;
      expect(dongChi.tieuDe, contains('Đông Chí'));
      expect(dongChi.ngayMo, DateTime(2026, 12, 22));
      expect(dongChi.thoiGian, DateTime(2026, 12, 22, 7));
      final trong2027 = moc.where((m) => m.ngayMo.year == 2027);
      expect(trong2027, hasLength(24));
    });
  });

  group('đếm ngược sự kiện kế tiếp', () {
    test('giỗ 15/8: còn 5 ngày từ 20/09/2026', () {
      final keTiep = suKienKeTiep(
        SuKienLich(
          id: 'gio-15-8',
          ten: 'Giỗ 15/8',
          loai: LoaiSuKienLich.gioAm,
          ngay: 15,
          thang: 8,
        ),
        bayGio: DateTime(2026, 9, 20, 10),
      );
      expect(keTiep?.ngay, DateTime(2026, 9, 25));
      expect(keTiep?.soNgayConLai, 5);
    });

    test('hôm nay = 0; một lần đã qua = null', () {
      final homNay = suKienKeTiep(
        SuKienLich(
          id: 'hang-thang',
          ten: 'Hằng tháng',
          loai: LoaiSuKienLich.hangThangDuong,
          ngay: 12,
        ),
        bayGio: DateTime(2026, 12, 12, 23),
      );
      expect(homNay?.soNgayConLai, 0);

      final daQua = suKienKeTiep(
        SuKienLich(
          id: 'mot-lan',
          ten: 'Một lần',
          loai: LoaiSuKienLich.motLan,
          ngay: 1,
          thang: 1,
          nam: 2026,
        ),
        bayGio: DateTime(2026, 12, 12),
      );
      expect(daQua, isNull);
    });
  });

  group('tệp sao lưu (JSON) round-trip + kiểm tra nhập', () {
    DuLieuBao mau() => DuLieuBao(
      suKien: [
        _gio30(),
        SuKienLich(
          id: 'sn',
          ten: 'Sinh nhật mẹ',
          loai: LoaiSuKienLich.hangNamDuong,
          ngay: 29,
          thang: 2,
          gioBao: 8,
          phutBao: 30,
          nhacTruocNgay: 2,
        ),
        SuKienLich(
          id: 'cung',
          ten: 'Cúng Thần Tài',
          loai: LoaiSuKienLich.hangThangAm,
          ngay: 10,
          bat: false,
        ),
        SuKienLich(
          id: 'nha',
          ten: 'Trả tiền nhà',
          loai: LoaiSuKienLich.hangThangDuong,
          ngay: 31,
        ),
        SuKienLich(
          id: 'hop',
          ten: 'Họp họ',
          loai: LoaiSuKienLich.motLan,
          ngay: 20,
          thang: 12,
          nam: 2026,
          nhacTruocNgay: 3,
        ),
      ],
      cauHinh: const CauHinhBao(baoRam: true, baoTietKhi: true),
    );

    test('DuLieuBao toJson → fromJson giữ nguyên', () {
      final goc = mau();
      final lai = DuLieuBao.fromJson(
        jsonDecode(jsonEncode(goc.toJson())) as Map<String, dynamic>,
      );
      expect(lai.suKien, goc.suKien);
      expect(lai.cauHinh, goc.cauHinh);
      // Giỗ mặc định nhắc trước 1 ngày, giờ báo 07:00.
      expect(goc.suKien.first.nhacTruocNgay, 1);
      expect(goc.suKien.first.gioBao, 7);
    });

    test('store xuất → nhập giữ nguyên', () {
      final store = LichBaoStore();
      final goc = mau();
      final lai = store.nhapJson(store.xuatJson(goc));
      expect(lai.suKien, goc.suKien);
      expect(lai.cauHinh, goc.cauHinh);
    });

    test('nhập tệp sao lưu sai bị chặn kèm lý do', () {
      final store = LichBaoStore();
      expect(() => store.nhapJson('không phải json'), throwsFormatException);
      expect(() => store.nhapJson('[]'), throwsFormatException);
      expect(
        () => store.nhapJson('{"suKien": [{"id": "x"}]}'),
        throwsFormatException,
      );
      // Trùng mã sự kiện.
      final trung = jsonEncode({
        'suKien': [_gio30().toJson(), _gio30().toJson()],
      });
      expect(() => store.nhapJson(trung), throwsFormatException);
      // Loại lạ.
      expect(
        () => SuKienLich.fromJson({
          'id': 'x',
          'ten': 'X',
          'loai': 'la',
          'ngay': 1,
        }),
        throwsFormatException,
      );
      // Giỗ ngày 31 âm không tồn tại.
      expect(
        () => SuKienLich.fromJson({
          'id': 'x',
          'ten': 'X',
          'loai': 'gioAm',
          'ngay': 31,
          'thang': 8,
        }),
        throwsFormatException,
      );
      // Một lần 29/2 năm thường không tồn tại.
      expect(
        () => SuKienLich.fromJson({
          'id': 'x',
          'ten': 'X',
          'loai': 'motLan',
          'ngay': 29,
          'thang': 2,
          'nam': 2027,
        }),
        throwsFormatException,
      );
    });

    test('store ghi → đọc qua SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LichBaoStore();
      final goc = mau();
      await store.ghi(goc);
      final lai = await store.doc();
      expect(lai.suKien, goc.suKien);
      expect(lai.cauHinh, goc.cauHinh);
    });

    test('dữ liệu lưu hỏng → mặc định rỗng, không sập', () async {
      SharedPreferences.setMockInitialValues({
        LichBaoStore.khoaSuKien: 'hỏng',
        LichBaoStore.khoaCauHinh: '{',
      });
      final duLieu = await LichBaoStore().doc();
      expect(duLieu.suKien, isEmpty);
      expect(duLieu.cauHinh, const CauHinhBao());
    });
  });

  group('ảnh chụp widget ±37 ngày', () {
    test('đủ trường, sự kiện nối bằng " · ", sự kiện tắt bị loại', () {
      final bayGio = DateTime(2026, 12, 12, 16, 40);
      final anh = anhChupWidget(
        suKien: [
          SuKienLich(
            id: 'hop',
            ten: 'Họp họ',
            loai: LoaiSuKienLich.motLan,
            ngay: 20,
            thang: 12,
            nam: 2026,
          ),
          SuKienLich(
            id: 'sn-me',
            ten: 'Sinh nhật mẹ',
            loai: LoaiSuKienLich.hangNamDuong,
            ngay: 20,
            thang: 12,
          ),
          SuKienLich(
            id: 'tat',
            ten: 'Đang tắt',
            loai: LoaiSuKienLich.hangNamDuong,
            ngay: 20,
            thang: 12,
            bat: false,
          ),
        ],
        bayGio: bayGio,
      );
      expect(DateTime.parse(anh['capNhat'] as String), bayGio);
      final ds = anh['ngay'] as List;
      // ±37 ngày: nút ‹ › kẹp ±30, thêm 7 ngày mỗi chiều cho dải
      // tuần ở biên; 75 ngày, hôm nay ở giữa (chỉ số 37).
      expect(ds, hasLength(75));
      expect((ds.first as Map)['ngay'], '2026-11-05');
      expect((ds.last as Map)['ngay'], '2027-01-18');
      final dau = ds[37] as Map;
      expect(dau['ngay'], '2026-12-12');
      expect(
        dau['thu'],
        'thứ Bảy',
      ); // sentence case; widget hoa đầu dòng khi vẽ
      // Trường tờ lịch bloc: số ngày rất lớn + dòng đầu tháng/năm.
      expect(dau['soNgay'], 12);
      expect(dau['thangNam'], 'Tháng 12 · 2026');
      expect(dau['duong'], '12/12/2026');
      expect(dau['duongNgan'], '12/12');
      expect(dau['am'], '4/11');
      expect(dau['thuNgan'], 'T7');
      expect(dau['amNgay'], 4);
      expect(dau['amChu'], '4 tháng Một');
      expect(dau['canChiThang'], isNotEmpty);
      expect(dau['tietKhi'], isNotEmpty);
      // Sự kiện gần nhất sau 12/12 là 20/12 (8 ngày), sự kiện tắt loại.
      expect(dau['suKienGan'], 'Họp họ — còn 8 ngày');
      expect(dau['amDayDu'], 'Âm lịch 4 tháng 11');
      expect(dau['canChi'], 'Canh Thân');
      expect(dau['hoangDao'], isTrue);
      expect(dau['than'], 'Thanh Long');
      expect(dau['cham'], 'Tốt');
      // Giờ hoàng đạo dạng ngắn đủ 6 giờ, không đuôi "giờ"; dạng chỉ tên
      // chi cho dải giờ đáy 4×2.
      expect(dau['gioTot'], contains('Thìn 7–9'));
      expect(dau['gioTot'], isNot(contains('giờ')));
      expect((dau['gioTot'] as String).split(' · '), hasLength(6));
      expect(dau['gioTotNgan'], 'Tý · Sửu · Thìn · Tỵ · Mùi · Tuất');
      expect(dau['suKien'], '');
      final ngay20 =
          ds.firstWhere((d) => (d as Map)['ngay'] == '2026-12-20') as Map;
      expect(ngay20['suKien'], 'Họp họ · Sinh nhật mẹ');
      // Mọi ngày trong khoảng đều đủ trường hiển thị của widget mới.
      for (final muc in ds.cast<Map>()) {
        for (final khoa in [
          'ngay',
          'thu',
          'soNgay',
          'thangNam',
          'duong',
          'duongNgan',
          'am',
          'amNgay',
          'amChu',
          'amDayDu',
          'canChi',
          'canChiThang',
          'tietKhi',
          'thuNgan',
          'suKienGan',
          'hoangDao',
          'than',
          'gioTotNgan',
          'suKien',
        ]) {
          expect(
            muc.containsKey(khoa),
            isTrue,
            reason: '${muc['ngay']} thiếu $khoa',
          );
        }
        expect((muc['gioTotNgan'] as String).split(' · '), hasLength(6));
      }

      final giaiLai = jsonDecode(
        anhChupWidgetJson(suKien: const [], bayGio: bayGio),
      ) as Map;
      expect(giaiLai['ngay'] as List, hasLength(75));
    });

    test('tra theo khóa ngay đúng mục 12/12 Thứ Bảy, không lệch 13/12', () {
      // Hồi quy máy thật 12/12/2026: widget hiện Chủ nhật 13 âm 5/11
      // Tân Dậu trong khi hôm nay Thứ Bảy 12. Phía native tra mục
      // theo chuỗi khóa 'ngay'; mục 2026-12-12 phải là Thứ Bảy, âm
      // 4/11, Canh Thân — lệch nằm ở trạng thái ngày, không ở ảnh chụp.
      final anh = anhChupWidget(
        suKien: const [],
        bayGio: DateTime(2026, 12, 12, 18, 51),
      );
      final ds = (anh['ngay'] as List).cast<Map>();
      final muc12 = ds.firstWhere((m) => m['ngay'] == '2026-12-12');
      expect(muc12['thu'], 'thứ Bảy');
      expect(muc12['soNgay'], 12);
      expect(muc12['am'], '4/11');
      expect(muc12['canChi'], 'Canh Thân');
      final muc13 = ds.firstWhere((m) => m['ngay'] == '2026-12-13');
      expect(muc13['thu'], 'Chủ nhật');
      expect(muc13['am'], '5/11');
      expect(muc13['canChi'], 'Tân Dậu');
    });

    test('sự kiện trong 30 ngày trước hôm nay cũng vào ảnh chụp', () {
      final anh = anhChupWidget(
        suKien: [
          SuKienLich(
            id: 'qua-khu',
            ten: 'Việc tuần trước',
            loai: LoaiSuKienLich.motLan,
            ngay: 5,
            thang: 12,
            nam: 2026,
          ),
        ],
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      final ds = anh['ngay'] as List;
      final ngay5 =
          ds.firstWhere((d) => (d as Map)['ngay'] == '2026-12-05') as Map;
      expect(ngay5['suKien'], 'Việc tuần trước');
    });

    test('qua năm mới: khoảng ±37 ngày vắt qua 31/12 → 1/1 đúng thứ', () {
      final anh = anhChupWidget(
        suKien: const [],
        bayGio: DateTime(2026, 12, 31, 23, 59),
      );
      final ds = anh['ngay'] as List;
      expect(ds, hasLength(75));
      expect((ds[37] as Map)['ngay'], '2026-12-31');
      expect((ds[38] as Map)['ngay'], '2027-01-01');
      expect((ds[38] as Map)['soNgay'], 1);
      expect((ds[38] as Map)['thangNam'], 'Tháng 1 · 2027');
      expect((ds.last as Map)['ngay'], '2027-02-06');
    });

    test('dải tuần đủ 7 ngày quanh ngày biên ±30; tháng nhuận có nhãn', () {
      final anh = anhChupWidget(
        suKien: const [],
        bayGio: DateTime(2026, 12, 15, 9),
      );
      final khoa = {
        for (final m in (anh['ngay'] as List).cast<Map>()) m['ngay'] as String,
      };
      // Ngày xem biên +30 = 14/01/2027 (thứ Năm): tuần T2 11/01–CN
      // 17/01 phải đủ trong ảnh chụp; biên -30 = 15/11/2026 (CN):
      // tuần T2 09/11–CN 15/11 cũng đủ.
      for (var i = 11; i <= 17; i++) {
        expect(khoa, contains('2027-01-$i'), reason: 'thiếu 2027-01-$i');
      }
      for (var i = 9; i <= 15; i++) {
        expect(
          khoa,
          contains('2026-11-${i.toString().padLeft(2, '0')}'),
          reason: 'thiếu 2026-11-$i',
        );
      }
      // Tháng nhuận: 2025 có tháng Sáu nhuận; nhãn luôn hiện ở amChu.
      final anhNhuan = anhChupWidget(
        suKien: const [],
        bayGio: DateTime(2025, 7, 25, 9),
      );
      final mucNhuan = (anhNhuan['ngay'] as List).cast<Map>().where(
        (m) => (m['amChu'] as String).contains('nhuận'),
      );
      expect(mucNhuan, isNotEmpty);
      expect(
        mucNhuan.every((m) => (m['am'] as String).contains('nhuận')),
        isTrue,
      );
    });
  });

  group('soát bug đợt 2+3', () {
    test('trần 400 mốc gần nhất: 10 hằng tháng + 3 tự động không vượt', () {
      final moc = tinhMocBao(
        suKien: [
          for (var i = 1; i <= 10; i++)
            SuKienLich(
              id: 'hang-thang-$i',
              ten: 'Hằng tháng $i',
              loai: LoaiSuKienLich.hangThangDuong,
              ngay: i,
              nhacTruocNgay: 0,
            ),
        ],
        cauHinh: const CauHinhBao(
          baoRam: true,
          baoMungMot: true,
          baoTietKhi: true,
        ),
        bayGio: DateTime(2026, 1, 1),
      );
      // Thô là 504 mốc/3 năm, vượt trần ~500 alarm Android.
      expect(moc, hasLength(tranMocBao));
      expect({for (final m in moc) m.id}, hasLength(moc.length));
      for (var i = 1; i < moc.length; i++) {
        expect(moc[i].thoiGian.isBefore(moc[i - 1].thoiGian), isFalse);
      }
      // Phần bị cắt là phần xa nhất; nhắc gần giữ đủ.
      expect(moc.first.thoiGian, DateTime(2026, 1, 1, 7));
      expect(moc.last.thoiGian.isBefore(DateTime(2029, 1, 1)), isTrue);
    });

    test('báo bù: giỗ ngày mai tạo sau 07:00 nhắc trước 1 ngày', () {
      final sk = SuKienLich(
        id: 'gio-ngay-mai',
        ten: 'Giỗ ngày mai',
        loai: LoaiSuKienLich.motLan,
        ngay: 13,
        thang: 12,
        nam: 2026,
        nhacTruocNgay: 1,
      );
      final bayGio = DateTime(2026, 12, 12, 16, 40);
      // Đồng bộ thường: giờ nhắc 07:00 hôm nay đã qua → không mốc
      // (và không báo lặp mỗi lần mở app).
      expect(
        tinhMocBao(suKien: [sk], cauHinh: const CauHinhBao(), bayGio: bayGio),
        isEmpty,
      );
      // Vừa tạo lúc 16:40: báo bù 16:41.
      final moc = tinhMocBao(
        suKien: [sk],
        cauHinh: const CauHinhBao(),
        bayGio: bayGio,
        baoBuChoSuKienId: {sk.id},
      );
      expect(moc, hasLength(1));
      expect(moc.single.baoBu, isTrue);
      expect(moc.single.thoiGian, DateTime(2026, 12, 12, 16, 41));
      expect(moc.single.ngayMo, DateTime(2026, 12, 13));
      expect(moc.single.noiDung, contains('Ngày mai'));
    });

    test('báo bù: sự kiện đã qua thì không bù; lặp chỉ bù một kỳ', () {
      final bayGio = DateTime(2026, 12, 12, 16, 40);
      final daQua = SuKienLich(
        id: 'da-qua',
        ten: 'Đã qua',
        loai: LoaiSuKienLich.motLan,
        ngay: 11,
        thang: 12,
        nam: 2026,
        nhacTruocNgay: 1,
      );
      expect(
        tinhMocBao(
          suKien: [daQua],
          cauHinh: const CauHinhBao(),
          bayGio: bayGio,
          baoBuChoSuKienId: {daQua.id},
        ),
        isEmpty,
      );

      final lap = SuKienLich(
        id: 'lap-30',
        ten: 'Hằng tháng nhắc trước 30',
        loai: LoaiSuKienLich.hangThangDuong,
        ngay: 20,
        nhacTruocNgay: 30,
      );
      final moc = tinhMocBao(
        suKien: [lap],
        cauHinh: const CauHinhBao(),
        bayGio: bayGio,
        baoBuChoSuKienId: {lap.id},
      );
      expect(moc.where((m) => m.baoBu), hasLength(1));
      expect(moc.first.baoBu, isTrue);
      expect(moc.first.ngayMo, DateTime(2026, 12, 20));
    });

    test('báo bù tự động: bật rằm đúng ngày rằm sau 07:00', () {
      // Rằm 15/11 âm = 23/12/2026.
      final bayGio = DateTime(2026, 12, 23, 16);
      final khongBu = tinhMocBao(
        suKien: const [],
        cauHinh: const CauHinhBao(baoRam: true),
        bayGio: bayGio,
      );
      expect(khongBu.first.ngayMo, isNot(DateTime(2026, 12, 23)));
      final coBu = tinhMocBao(
        suKien: const [],
        cauHinh: const CauHinhBao(baoRam: true),
        bayGio: bayGio,
        baoBuTuDong: true,
      );
      expect(coBu.first.baoBu, isTrue);
      expect(coBu.first.thoiGian, DateTime(2026, 12, 23, 16, 1));
      expect(coBu.first.ngayMo, DateTime(2026, 12, 23));
    });

    test('nhập tệp sao lưu có trần dung lượng/số sự kiện/độ dài tên, mã', () {
      final store = LichBaoStore();
      expect(
        () => store.nhapJson('{"suKien":[],"x":"${'a' * 600000}"}'),
        throwsFormatException,
      );
      Map<String, dynamic> skJson(int i) => SuKienLich(
        id: 'sk-$i',
        ten: 'Sự kiện $i',
        loai: LoaiSuKienLich.hangThangDuong,
        ngay: 1,
      ).toJson();
      expect(
        () => store.nhapJson(
          jsonEncode({
            'suKien': [for (var i = 0; i <= gioiHanSoSuKien; i++) skJson(i)],
          }),
        ),
        throwsFormatException,
      );
      final duTran = store.nhapJson(
        jsonEncode({
          'suKien': [for (var i = 0; i < gioiHanSoSuKien; i++) skJson(i)],
        }),
      );
      expect(duTran.suKien, hasLength(gioiHanSoSuKien));

      Map<String, dynamic> motSk({String? id, String? ten}) => {
        'id': id ?? 'x',
        'ten': ten ?? 'X',
        'loai': 'hangThangDuong',
        'ngay': 1,
      };
      expect(
        () => SuKienLich.fromJson(motSk(ten: 'a' * (gioiHanDoDaiTen + 1))),
        throwsFormatException,
      );
      expect(
        () => SuKienLich.fromJson(motSk(id: 'a' * (gioiHanDoDaiId + 1))),
        throwsFormatException,
      );
      expect(
        SuKienLich.fromJson(
          motSk(id: 'a' * gioiHanDoDaiId, ten: 'b' * gioiHanDoDaiTen),
        ).ten,
        hasLength(gioiHanDoDaiTen),
      );
    });

    test(
      'dữ liệu lưu hỏng một mục giữ mục tốt; cấu hình hỏng giữ sự kiện',
      () async {
        final tot1 = _gio30().toJson();
        final tot2 = SuKienLich(
          id: 'sn',
          ten: 'Sinh nhật',
          loai: LoaiSuKienLich.hangNamDuong,
          ngay: 1,
          thang: 1,
        ).toJson();
        SharedPreferences.setMockInitialValues({
          LichBaoStore.khoaSuKien: jsonEncode([
            tot1,
            {'id': 'hong', 'ten': 'Hỏng', 'loai': 'gioAm', 'ngay': 99},
            'rác',
            tot2,
            tot1, // trùng mã: bỏ bản sau
          ]),
          LichBaoStore.khoaCauHinh: '{"baoRam":"không phải bool"}',
        });
        final duLieu = await LichBaoStore().doc();
        expect([for (final sk in duLieu.suKien) sk.id], ['gio-ong', 'sn']);
        expect(duLieu.cauHinh, const CauHinhBao());

        // Ngược lại: sự kiện hỏng toàn bộ, cấu hình tốt vẫn giữ.
        SharedPreferences.setMockInitialValues({
          LichBaoStore.khoaSuKien: 'hỏng',
          LichBaoStore.khoaCauHinh: jsonEncode(
            const CauHinhBao(baoRam: true).toJson(),
          ),
        });
        final duLieu2 = await LichBaoStore().doc();
        expect(duLieu2.suKien, isEmpty);
        expect(duLieu2.cauHinh.baoRam, isTrue);
      },
    );

    test('một lần chặn năm ngoài 1900–2100; hằng tháng thang=99 bị chặn', () {
      SuKienLich motLan(int nam) => SuKienLich(
        id: 'x',
        ten: 'X',
        loai: LoaiSuKienLich.motLan,
        ngay: 1,
        thang: 1,
        nam: nam,
      );
      expect(() => motLan(1899).kiemTraHopLe(), throwsFormatException);
      expect(() => motLan(2101).kiemTraHopLe(), throwsFormatException);
      motLan(1900).kiemTraHopLe();
      motLan(2100).kiemTraHopLe();

      expect(
        () => SuKienLich.fromJson({
          'id': 'x',
          'ten': 'X',
          'loai': 'hangThangDuong',
          'ngay': 1,
          'thang': 99,
        }),
        throwsFormatException,
      );
      expect(
        () => SuKienLich.fromJson({
          'id': 'x',
          'ten': 'X',
          'loai': 'hangThangAm',
          'ngay': 1,
          'thang': 0,
        }),
        throwsFormatException,
      );
    });

    test('docNgayMo: đúng yyyy-MM-dd, ngày tồn tại, năm 1900–2100', () {
      expect(docNgayMo('2026-12-12'), DateTime(2026, 12, 12));
      expect(docNgayMo('2028-02-29'), DateTime(2028, 2, 29));
      expect(docNgayMo('2026-02-29'), isNull); // 2026 không nhuận
      expect(docNgayMo('2026-13-01'), isNull);
      expect(docNgayMo('2026-1-1'), isNull);
      expect(docNgayMo('12/12/2026'), isNull);
      expect(docNgayMo('1899-12-31'), isNull);
      expect(docNgayMo('2101-01-01'), isNull);
      expect(docNgayMo(null), isNull);
      expect(docNgayMo(''), isNull);
    });
  });

  group('kênh native', () {
    const kenh = MethodChannel(LichBaoChannel.tenKenh);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(kenh, null));

    test('datLichBao gửi đúng hợp đồng, layNgayMoApp đọc ngày', () async {
      final cuocGoi = <MethodCall>[];
      messenger.setMockMethodCallHandler(kenh, (call) async {
        cuocGoi.add(call);
        return switch (call.method) {
          'layNgayMoApp' => '2026-12-12',
          _ => true,
        };
      });
      const channel = LichBaoChannel();
      final moc = tinhMocBao(
        suKien: [_gio30()],
        cauHinh: const CauHinhBao(),
        bayGio: DateTime(2026, 1, 1),
      );
      expect(await channel.datLichBao(moc), isTrue);
      final thamSo = cuocGoi.single.arguments as Map;
      final dsMoc = thamSo['moc'] as List;
      expect(dsMoc, hasLength(moc.length));
      final dau = dsMoc.first as Map;
      expect(dau['id'], moc.first.id);
      expect(dau['tieuDe'], 'Giỗ ông');
      expect(dau['noiDung'], moc.first.noiDung);
      expect(
        dau['thoiGianMs'],
        DateTime(2026, 10, 8, 7).millisecondsSinceEpoch,
      );
      expect(dau['ngayMo'], '2026-10-09');

      expect(await channel.xinQuyenThongBao(), isTrue);
      expect(await channel.moCaiDatPin(), isTrue);
      expect(await channel.moCaiDatThongBao(), isTrue);
      expect(await channel.ghiAnhChupWidget('{}'), isTrue);
      expect(await channel.layNgayMoApp(), '2026-12-12');
    });

    test('thiếu plugin / lỗi native → false/null êm', () async {
      const channel = LichBaoChannel();
      // Chưa gắn handler giả: MissingPluginException.
      expect(await channel.datLichBao(const []), isFalse);
      expect(await channel.xinQuyenThongBao(), isFalse);
      expect(await channel.layNgayMoApp(), isNull);

      messenger.setMockMethodCallHandler(kenh, (call) async {
        throw PlatformException(code: 'loi');
      });
      expect(await channel.datLichBao(const []), isFalse);
      expect(await channel.moCaiDatPin(), isFalse);
      expect(await channel.layNgayMoApp(), isNull);
    });

    test('dongBo đặt mốc + ghi ảnh chụp ±37 ngày', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LichBaoStore();
      await store.ghi(
        DuLieuBao(suKien: [_gio30()], cauHinh: const CauHinhBao(baoRam: true)),
      );
      final cuocGoi = <MethodCall>[];
      messenger.setMockMethodCallHandler(kenh, (call) async {
        cuocGoi.add(call);
        return true;
      });
      final ok = await dongBoLichBaoVaWidget(
        store: store,
        bayGio: DateTime(2026, 12, 12, 16, 40),
      );
      expect(ok, isTrue);
      expect(
        [for (final c in cuocGoi) c.method],
        ['datLichBao', 'ghiAnhChupWidget'],
      );
      final jsonAnh = (cuocGoi[1].arguments as Map)['json'] as String;
      final anh = jsonDecode(jsonAnh) as Map;
      expect(anh['ngay'] as List, hasLength(75));
    });

    test('đồng bộ thường ngay sau không xóa mốc báo bù vừa đặt', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LichBaoStore();
      final sk = SuKienLich(
        id: 'bu-merge-test',
        ten: 'Giỗ ngày mai',
        loai: LoaiSuKienLich.motLan,
        ngay: 13,
        thang: 12,
        nam: 2026,
        nhacTruocNgay: 1,
      );
      await store.ghi(DuLieuBao(suKien: [sk]));
      final dsMocGui = <List>[];
      messenger.setMockMethodCallHandler(kenh, (call) async {
        if (call.method == 'datLichBao') {
          dsMocGui.add((call.arguments as Map)['moc'] as List);
        }
        return true;
      });
      final bayGio = DateTime(2026, 12, 12, 16, 40);
      expect(
        await dongBoLichBaoVaWidget(
          store: store,
          bayGio: bayGio,
          baoBuChoSuKienId: {sk.id},
        ),
        isTrue,
      );
      expect(dsMocGui.single, hasLength(1));
      final mocBu = dsMocGui.single.single as Map;
      expect(
        mocBu['thoiGianMs'],
        DateTime(2026, 12, 12, 16, 41).millisecondsSinceEpoch,
      );
      // Resume đồng bộ thường 30 giây sau: mốc bù còn hạn phải được
      // gộp lại, không bị đặt lại toàn bộ làm mất.
      expect(
        await dongBoLichBaoVaWidget(
          store: store,
          bayGio: bayGio.add(const Duration(seconds: 30)),
        ),
        isTrue,
      );
      expect(dsMocGui.last, hasLength(1));
      expect((dsMocGui.last.single as Map)['id'], mocBu['id']);
      expect((dsMocGui.last.single as Map)['thoiGianMs'], mocBu['thoiGianMs']);
    });
  });

  group('UI trang báo', () {
    setUpAll(() async {
      // Phông thật để đo bố cục (như lich_thang_test).
      final serif = FontLoader('Noto Serif')
        ..addFont(rootBundle.load('assets/fonts/NotoSerif-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/NotoSerif-SemiBold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/NotoSerif-Bold.ttf'));
      await serif.load();
      final sans = FontLoader('Noto Sans')
        ..addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/NotoSans-SemiBold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
      await sans.load();
    });

    Future<LichBaoStore> bomMan(
      WidgetTester tester, {
      DuLieuBao duLieu = const DuLieuBao(),
      Map<String, bool> ketQuaKenh = const {},
    }) async {
      SharedPreferences.setMockInitialValues({});
      final store = LichBaoStore();
      await store.ghi(duLieu);
      // Kênh native giả: mặc định mọi việc thành công, test cảnh báo
      // truyền ketQuaKenh để ép một phương thức trả false.
      const kenh = MethodChannel(LichBaoChannel.tenKenh);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(kenh, (call) async {
        if (call.method == 'layNgayMoApp') return null;
        return ketQuaKenh[call.method] ?? true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(kenh, null));
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: LichBaoPage(
            store: store,
            bayGio: DateTime(2026, 12, 12, 16, 40),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return store;
    }

    testWidgets('320dp + 1,3×: danh sách, đếm ngược, công tắc tắt sẵn, '
        'hướng dẫn chống trễ — không tràn', (tester) async {
      await bomMan(
        tester,
        duLieu: DuLieuBao(
          suKien: [
            SuKienLich(
              id: 'hop',
              ten: 'Họp họ cuối năm',
              loai: LoaiSuKienLich.motLan,
              ngay: 20,
              thang: 12,
              nam: 2026,
              nhacTruocNgay: 3,
            ),
          ],
        ),
      );
      expect(find.text('Nhắc việc & giỗ'), findsOneWidget);
      expect(find.text('Họp họ cuối năm'), findsOneWidget);
      expect(find.textContaining('Còn 8 ngày'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Nhắc ngày rằm'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      // Rằm/mùng một/tiết khí tắt sẵn.
      final congTac = tester
          .widgetList<SwitchListTile>(find.byType(SwitchListTile))
          .toList();
      expect(congTac, hasLength(3));
      expect(congTac.every((c) => !c.value), isTrue);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Để thông báo không bị trễ'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('tự khởi động'), findsWidgets);
      expect(find.text('Xin quyền thông báo'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Xuất tệp sao lưu'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Nhập tệp sao lưu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('giờ nhắc tự động theo cấu hình thật, thẻ sự kiện nhãn Sửa, '
        'không lộ (JSON) (soát 2010)', (tester) async {
      final handle = tester.ensureSemantics();
      await bomMan(
        tester,
        duLieu: DuLieuBao(
          suKien: [
            SuKienLich(
              id: 'hop',
              ten: 'Họp họ cuối năm',
              loai: LoaiSuKienLich.motLan,
              ngay: 20,
              thang: 12,
              nam: 2026,
              nhacTruocNgay: 3,
            ),
          ],
          cauHinh: const CauHinhBao(gioBao: 6, phutBao: 30),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('Sửa sự kiện Họp họ cuối năm')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Nhắc ngày rằm'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Lúc 06:30 ngày 15 âm lịch'), findsOneWidget);
      expect(find.textContaining('Lúc 07:00'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Xuất tệp sao lưu'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('(JSON)'), findsNothing);
      handle.dispose();
    });

    testWidgets('thêm sự kiện từ mẫu: form điền sẵn, lưu vào store', (
      tester,
    ) async {
      final store = await bomMan(tester);
      expect(find.textContaining('Chưa có sự kiện nào'), findsOneWidget);

      await tester.tap(find.text('Giỗ ông'));
      await tester.pumpAndSettle();
      // Tiêu đề dialog + nút "Thêm sự kiện" ở trang dưới.
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Giỗ ông'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(find.text('Giỗ ông'), findsWidgets);
      final duLieu = await store.doc();
      expect(duLieu.suKien, hasLength(1));
      expect(duLieu.suKien.single.ten, 'Giỗ ông');
      expect(duLieu.suKien.single.loai, LoaiSuKienLich.gioAm);
      expect(duLieu.suKien.single.nhacTruocNgay, 1);
      expect(tester.takeException(), isNull);
      // Xả snackbar để không còn timer treo.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('bật công tắc rằm ghi cấu hình', (tester) async {
      final store = await bomMan(tester);
      await tester.scrollUntilVisible(
        find.text('Nhắc ngày rằm'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhắc ngày rằm'));
      await tester.pumpAndSettle();
      final duLieu = await store.doc();
      expect(duLieu.cauHinh.baoRam, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('quyền thông báo bị từ chối thì cảnh báo rõ', (tester) async {
      await bomMan(tester, ketQuaKenh: {'xinQuyenThongBao': false});
      await tester.scrollUntilVisible(
        find.text('Nhắc ngày rằm'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhắc ngày rằm'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Chưa được cấp quyền thông báo'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('đặt nhắc việc thất bại thì cảnh báo rõ', (tester) async {
      await bomMan(tester, ketQuaKenh: {'datLichBao': false});
      await tester.scrollUntilVisible(
        find.text('Nhắc ngày rằm'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhắc ngày rằm'));
      await tester.pumpAndSettle();
      expect(find.textContaining('chưa đặt được nhắc việc'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('form sửa giữ nhacTruocNgay ngoài tập chuẩn (4 ngày)', (
      tester,
    ) async {
      final store = await bomMan(
        tester,
        duLieu: DuLieuBao(
          suKien: [
            SuKienLich(
              id: 'hop-4',
              ten: 'Họp họ',
              loai: LoaiSuKienLich.motLan,
              ngay: 20,
              thang: 12,
              nam: 2026,
              nhacTruocNgay: 4,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Họp họ'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Trước 4 ngày'), findsOneWidget);
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      final duLieu = await store.doc();
      expect(duLieu.suKien.single.nhacTruocNgay, 4);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('warm start mở đúng ngày (mục 2)', () {
    testWidgets('resume đọc lại layNgayMoApp; extra cũ/sai không nhảy', (
      tester,
    ) async {
      final db = await moLichSuInMemory();
      addTearDown(db.close);
      const kenh = MethodChannel(LichBaoChannel.tenKenh);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      String? ngayMoCho;
      messenger.setMockMethodCallHandler(kenh, (call) async {
        if (call.method == 'layNgayMoApp') {
          // Native tiêu thụ một lần: đọc xong là mất.
          final ngay = ngayMoCho;
          ngayMoCho = null;
          return ngay;
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(kenh, null));

      await tester.pumpWidget(
        ProviderScope(overrides: [lichSuOverride(db)], child: const App()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết ngày'), findsNothing);

      // App đang chạy, bấm thông báo/widget: intent mới vào
      // onNewIntent, Dart chỉ biết khi resume đọc lại kênh.
      ngayMoCho = '2026-12-20';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết ngày'), findsOneWidget);
      expect(find.textContaining('20 tháng 12 năm 2026'), findsOneWidget);

      // Resume thường, extra đã tiêu thụ: không đẩy thêm màn chi tiết.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết ngày'), findsOneWidget);

      // Extra sai định dạng/ngày không tồn tại: bỏ qua, không nhảy.
      ngayMoCho = '2026-02-29';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết ngày'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
