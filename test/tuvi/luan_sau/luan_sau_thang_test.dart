import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_thang.dart';
import 'package:tinhque/tuvi/model/ten_tieng_viet.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Thuật toán tháng luận sâu mức A (thiết kế bản chốt 15/12/2026
/// mục 3): phân bố 12 lá mẫu vàng năm 2026 + phản ví dụ hòa
/// điểm/trần 4/không kích hoạt/năm nhuận/tháng đã qua.
/// Hồ sơ bằng chứng: docs/nghien-cuu/ai-luan-sau-muc-a-bang-chung-2026-12-15.md
class LaMau {
  const LaMau(this.ma, this.nhom, this.input);
  final String ma;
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
  int namXem = 2026,
}) => TuViInput(
  nam: nam,
  thang: thang,
  ngay: ngay,
  gio: gio,
  phut: 30,
  gioiTinh: gt,
  laAmLich: amLich,
  thangNhuan: nhuan,
  namXem: namXem,
);

/// Cùng bộ lá mẫu vàng 2013 (docs/nghien-cuu/bo-la-mau-vang-2013.md).
final boMauVang = <LaMau>[
  LaMau('CH1', 'catHung', _inp(1975, 3, 12, 8, GioiTinh.nam)),
  LaMau('CH2', 'catHung', _inp(1975, 3, 12, 2, GioiTinh.nam)),
  LaMau('CH3', 'catHung', _inp(1975, 5, 12, 2, GioiTinh.nam)),
  LaMau('CH4', 'catHung', _inp(1978, 11, 12, 2, GioiTinh.nu)),
  LaMau('CH5', 'catHung', _inp(1975, 9, 12, 20, GioiTinh.nam)),
  LaMau('CH6', 'catHung', _inp(1981, 3, 12, 8, GioiTinh.nam)),
  LaMau('K1', 'khac', _inp(1975, 7, 12, 2, GioiTinh.nam)),
  LaMau('K2', 'khac', _inp(1983, 6, 15, 9, GioiTinh.nam)),
  LaMau('K3', 'khac', _inp(1990, 5, 12, 23, GioiTinh.nam)),
  LaMau(
    'K4',
    'khac',
    _inp(1995, 8, 15, 8, GioiTinh.nu, amLich: true, nhuan: true),
  ),
  LaMau('K5', 'khac', _inp(1990, 5, 12, 8, GioiTinh.nam)),
  LaMau('K6', 'khac', _inp(1989, 11, 3, 4, GioiTinh.nu)),
];

/// Mốc cố định giữa năm 2026 để tháng đã qua xác định.
final moc2026 = DateTime(2026, 12, 15);

void main() {
  group('phân bố 12 lá mẫu vàng năm 2026', () {
    final tongNhan = {for (final n in NhanThang.values) n: 0};
    final tongQuy = {for (var q = 1; q <= 4; q++) q: 0};
    var tongNoiBat = 0;

    for (final la in boMauVang) {
      test('${la.ma}: 12 thẻ, trần 4, nhãn + lý do, xác định', () {
        final chart = TuViEngine.lap(la.input);
        final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
        final kq2 = TuViLuanSauThang.tinh(chart, homNay: moc2026);

        // 2026 không nhuận: đúng 12 thẻ.
        expect(kq.thangNhuan, isNull);
        expect(kq.theThang.length, 12);
        expect(kq.thangChinh.map((t) => t.thang), [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
        ]);

        // Trần cứng + tháng nổi bật phải có kích hoạt độc lập.
        expect(kq.thangNoiBat.length, lessThanOrEqualTo(4));
        for (final t in kq.thangNoiBat) {
          expect(
            t.soKichHoat,
            greaterThan(0),
            reason: '${la.ma} tháng ${t.thang}',
          );
        }
        // Hạng là hoán vị 1–12, khóa giảm dần theo hạng.
        final theoHang = [...kq.thangChinh]
          ..sort((a, b) => a.hang.compareTo(b.hang));
        expect(theoHang.map((t) => t.hang), [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
        ]);
        for (var i = 1; i < theoHang.length; i++) {
          final truoc = theoHang[i - 1].khoaXepHang;
          final sau = theoHang[i].khoaXepHang;
          var lonHonHoacBang = true;
          for (var j = 0; j < truoc.length; j++) {
            if (truoc[j] != sau[j]) {
              lonHonHoacBang = truoc[j] > sau[j];
              break;
            }
          }
          expect(lonHonHoacBang, isTrue);
        }

        // Nhãn khớp phía; câu lý do không rỗng; Tang/Hổ/Khốc/Hư
        // không nêu tên trong câu lý do.
        for (final t in kq.thangChinh) {
          expect(t.cauLyDo, isNotEmpty);
          for (final tenCam in [
            'Tang Môn',
            'Bạch Hổ',
            'Thiên Khốc',
            'Thiên Hư',
          ]) {
            expect(
              t.cauLyDo.contains(tenCam),
              isFalse,
              reason: '${la.ma} tháng ${t.thang} lộ tên $tenCam',
            );
          }
          switch (t.nhan) {
            case NhanThang.thuan:
              expect(t.canCuThuan, isNotEmpty);
              expect(t.canCuVuong, isEmpty);
            case NhanThang.thuanNhungVuong:
              expect(t.caHaiPhia, isTrue);
            case NhanThang.canThanTrong:
              expect(t.canCuVuong, isNotEmpty);
            case NhanThang.yen:
              expect(t.canCuThuan, isEmpty);
              expect(t.canCuVuong, isEmpty);
          }
          // Lưu Thái Tuế không bao giờ là kích hoạt độc lập.
          expect(t.kichHoat.any((k) => k.ten.startsWith('Thái Tuế')), isFalse);
        }

        // Phân bố cộng khớp.
        expect(kq.phanBoNhan.values.fold<int>(0, (a, b) => a + b), 12);
        expect(
          kq.noiBatTheoQuy.values.fold<int>(0, (a, b) => a + b),
          kq.thangNoiBat.length,
        );

        // Xác định: chạy hai lần cùng kết quả.
        expect(
          kq2.thangChinh.map(
            (t) => '${t.thang}:${t.nhan.name}:${t.hang}:${t.noiBat}',
          ),
          kq.thangChinh.map(
            (t) => '${t.thang}:${t.nhan.name}:${t.hang}:${t.noiBat}',
          ),
        );

        for (final n in NhanThang.values) {
          tongNhan[n] = tongNhan[n]! + kq.phanBoNhan[n]!;
        }
        for (var q = 1; q <= 4; q++) {
          tongQuy[q] = tongQuy[q]! + kq.noiBatTheoQuy[q]!;
        }
        tongNoiBat += kq.thangNoiBat.length;

        // In bảng phân bố cho hồ sơ bằng chứng.
        final nb = kq.thangNoiBat.map((t) => t.thang).join(',');
        // ignore: avoid_print
        print(
          '${la.ma}|${la.nhom}|T=${kq.phanBoNhan[NhanThang.thuan]}'
          '|V=${kq.phanBoNhan[NhanThang.thuanNhungVuong]}'
          '|Y=${kq.phanBoNhan[NhanThang.yen]}'
          '|! =${kq.phanBoNhan[NhanThang.canThanTrong]}'
          '|noiBat=${kq.thangNoiBat.length} [$nb]'
          '|quy=${[1, 2, 3, 4].map((q) => kq.noiBatTheoQuy[q]).join('/')}'
          '|itDiemNhan=${kq.namItDiemNhan}'
          '|nhanThang=${kq.thangChinh.map((t) => t.nhan.kyTu).join()}',
        );
      });
    }

    test('tổng phân bố 144 tháng khớp hồ sơ bằng chứng', () {
      // ignore: avoid_print
      print(
        'TONG|T=${tongNhan[NhanThang.thuan]}'
        '|V=${tongNhan[NhanThang.thuanNhungVuong]}'
        '|Y=${tongNhan[NhanThang.yen]}'
        '|! =${tongNhan[NhanThang.canThanTrong]}|noiBat=$tongNoiBat'
        '|quy=${[1, 2, 3, 4].map((q) => tongQuy[q]).join('/')}',
      );
      expect(tongNhan.values.fold<int>(0, (a, b) => a + b), 144);
      // Số chốt từ lần chạy thật 15/12/2026; đổi thuật toán/engine
      // làm lệch số thì phải cập nhật hồ sơ bằng chứng kèm lý do.
      expect(tongNhan[NhanThang.thuan], tongThuanChot);
      expect(tongNhan[NhanThang.thuanNhungVuong], tongVuongChot);
      expect(tongNhan[NhanThang.yen], tongYenChot);
      expect(tongNhan[NhanThang.canThanTrong], tongThanTrongChot);
      expect(tongNoiBat, tongNoiBatChot);
      expect([1, 2, 3, 4].map((q) => tongQuy[q]).toList(), quyChot);
    });
  });

  group('phản ví dụ tổng hợp', () {
    test('hòa điểm: 1 tứ hóa + 1 sao lưu thắng 2 sao lưu; hòa cuối tháng sớm thắng', () {
      // Tháng 2: Lộc tại + Kình tại (2 kích hoạt, 1 tứ hóa).
      // Tháng 3: Kình + Đà tại (2 kích hoạt, 0 tứ hóa) → hạng sau.
      // Tháng 5 và 6 cùng 1 kích hoạt sao lưu, không trùng lớp →
      // tháng 5 hạng trên tháng 6.
      final chart = _laTongHop(
        saoLuuTheoThang: {
          2: ['Kình Dương'],
          3: ['Kình Dương', 'Đà La'],
          5: ['Thiên Mã'],
          6: ['Thiên Mã'],
        },
        hoaTheoThang: {2: TuHoa.loc},
        thangTrungTieuHan: 2,
      );
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      int hang(int thang) =>
          kq.thangChinh.firstWhere((t) => t.thang == thang).hang;
      expect(hang(2), lessThan(hang(3)));
      expect(hang(5), lessThan(hang(6)));
      // Tháng 2 cả hai phía nhưng Kỵ không tại cung → Thuận nhưng vướng.
      expect(kq.thangChinh[1].nhan, NhanThang.thuanNhungVuong);
    });

    test('trần 4: tháng hạng 5 có kích hoạt vẫn là tháng thường', () {
      final chart = _laTongHop(
        saoLuuTheoThang: {
          for (var t = 1; t <= 8; t++) t: ['Kình Dương', 'Đà La'],
        },
        thangTrungTieuHan: 1,
      );
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      expect(kq.thangNoiBat.length, 4);
      final hang5 = kq.thangChinh.firstWhere((t) => t.hang == 5);
      expect(hang5.soKichHoat, greaterThan(0));
      expect(hang5.noiBat, isFalse);
    });

    test('không kích hoạt + trùng lớp: năm ít điểm nhấn, trần 2', () {
      // Kích hoạt có nhưng không tháng nào vừa kích hoạt vừa
      // trùng lớp (tiểu hạn/đại hạn/lưu niên ở tháng 10/11/12
      // không kích hoạt) → trần 2 + cờ ít điểm nhấn.
      final chart = _laTongHop(
        saoLuuTheoThang: {
          1: ['Kình Dương', 'Đà La', 'Thiên Mã'],
          2: ['Kình Dương', 'Đà La'],
          3: ['Kình Dương'],
          4: ['Đà La'],
        },
        thangTrungTieuHan: 10,
        thangTrungDaiHan: 11,
        thangTrungLuuNien: 12,
      );
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      expect(kq.namItDiemNhan, isTrue);
      expect(kq.thangNoiBat.length, 2);
    });

    test('không kích hoạt nào: 0 tháng nổi bật, nhãn Yên hết', () {
      final chart = _laTongHop(thangTrungTieuHan: 1);
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      expect(kq.thangNoiBat, isEmpty);
      expect(kq.namItDiemNhan, isTrue);
      expect(kq.phanBoNhan[NhanThang.yen], 12);
    });

    test('Kỵ tại cung tháng + phía thuận → Cần thận trọng; Kỵ xung + thuận → Thuận nhưng vướng', () {
      final chart = _laTongHop(
        hoaTheoThang: {4: TuHoa.ky, 9: TuHoa.loc},
        saoLuuTheoThang: {
          4: ['Lộc Tồn'],
        },
        thangTrungTieuHan: 4,
      );
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      // Tháng 4: Kỵ tại + Lộc Tồn lưu tại.
      expect(kq.thangChinh[3].nhan, NhanThang.canThanTrong);
      // Tháng 10 xung tháng 4: Kỵ xung chiếu; tháng 3 xung tháng 9
      // có Lộc xung. Tháng 10 không phía thuận → Cần thận trọng.
      expect(kq.thangChinh[9].nhan, NhanThang.canThanTrong);
      final chart2 = _laTongHop(
        hoaTheoThang: {4: TuHoa.ky, 10: TuHoa.loc},
        thangTrungTieuHan: 1,
      );
      final kq2 = TuViLuanSauThang.tinh(chart2, homNay: moc2026);
      // Tháng 10: Lộc tại + Kỵ xung → Thuận nhưng vướng.
      expect(kq2.thangChinh[9].nhan, NhanThang.thuanNhungVuong);
    });

    test(
      'chính tinh miếu/hãm chỉ sinh phía khi trùng lớp; Đắc không sinh phía',
      () {
        final chart = _laTongHop(
          chinhTinhTheoThang: {
            1: ('Vũ Khúc', DoSong.mieu),
            2: ('Vũ Khúc', DoSong.ham),
            3: ('Vũ Khúc', DoSong.dac),
          },
          thangTrungTieuHan: 1,
          thangTrungDaiHan: 3,
        );
        final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
        expect(
          kq.thangChinh[0].nhan,
          NhanThang.thuan,
        ); // Miếu + trùng tiểu hạn.
        expect(
          kq.thangChinh[1].nhan,
          NhanThang.yen,
        ); // Hãm nhưng không trùng lớp.
        expect(kq.thangChinh[2].nhan, NhanThang.yen); // Đắc + trùng đại hạn.
      },
    );

    test(
      'năm nhuận 2025: 13 thẻ, thẻ nhuận chung cung tháng 6, ngoài phân bố',
      () {
        expect(TuViLuanSauThang.thangNhuanCuaNam(2025), 6);
        expect(TuViLuanSauThang.thangNhuanCuaNam(2026), isNull);
        final chart = TuViEngine.lap(
          _inp(1990, 5, 12, 8, GioiTinh.nam, namXem: 2025),
        );
        final kq = TuViLuanSauThang.tinh(chart, homNay: DateTime(2025, 1, 10));
        expect(kq.thangNhuan, 6);
        expect(kq.theThang.length, 13);
        expect(kq.thangChinh.length, 12);
        final viTriNhuan = kq.theThang.indexWhere((t) => t.laThangNhuan);
        expect(kq.theThang[viTriNhuan - 1].thang, 6);
        expect(kq.theThang[viTriNhuan].thang, 6);
        expect(kq.theThang[viTriNhuan].chi, kq.theThang[viTriNhuan - 1].chi);
        expect(kq.theThang[viTriNhuan].nhan, kq.theThang[viTriNhuan - 1].nhan);
        expect(kq.phanBoNhan.values.fold<int>(0, (a, b) => a + b), 12);
      },
    );

    test(
      'tháng đã qua thì nhìn lại; năm quá khứ qua hết, năm tương lai chưa qua',
      () {
        final chart = TuViEngine.lap(_inp(1990, 5, 12, 8, GioiTinh.nam));
        // 15/12/2026 dương = tháng 11 âm 2026 (kiểm qua vnlunar).
        final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
        final daQua = kq.thangChinh.where((t) => t.daQua).map((t) => t.thang);
        expect(daQua, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
        final quaKhu = TuViLuanSauThang.tinh(
          TuViEngine.lap(_inp(1990, 5, 12, 8, GioiTinh.nam, namXem: 2020)),
          homNay: moc2026,
        );
        expect(quaKhu.thangChinh.every((t) => t.daQua), isTrue);
        final tuongLai = TuViLuanSauThang.tinh(
          TuViEngine.lap(_inp(1990, 5, 12, 8, GioiTinh.nam, namXem: 2030)),
          homNay: moc2026,
        );
        expect(tuongLai.thangChinh.any((t) => t.daQua), isFalse);
      },
    );

    test('năm chuyển đại hạn: nhịp đổi từ tháng sinh nhật âm', () {
      // K2 sinh 15/6/1983 dương; đại hạn bắt đầu đúng tuổi năm
      // xem 2026 theo hồ sơ mẫu vàng.
      final chart = TuViEngine.lap(_inp(1983, 6, 15, 9, GioiTinh.nam));
      final kq = TuViLuanSauThang.tinh(chart, homNay: moc2026);
      final truocSinhNhat = kq.thangChinh
          .where((t) => t.thang < chart.thangAm)
          .toList();
      final tuSinhNhat = kq.thangChinh
          .where((t) => t.thang >= chart.thangAm)
          .toList();
      expect(
        truocSinhNhat.every((t) => t.tuoiTaiThang == chart.tuoi - 1),
        isTrue,
      );
      expect(tuSinhNhat.every((t) => t.tuoiTaiThang == chart.tuoi), isTrue);
      // Hai nhịp đại hạn khác cung trong năm chuyển.
      expect(
        truocSinhNhat.first.tenCungDaiHan,
        isNot(tuSinhNhat.first.tenCungDaiHan),
      );
    });

    test('tháng ngược chiều năm cần câu giải thích lớp nhỏ', () {
      expect(
        TuViLuanSauThang.canCauGiaiThichLopNho(
          NhanThang.thuan,
          ketLuanNamVuong: true,
        ),
        isTrue,
      );
      expect(
        TuViLuanSauThang.canCauGiaiThichLopNho(
          NhanThang.canThanTrong,
          ketLuanNamVuong: false,
        ),
        isTrue,
      );
      expect(
        TuViLuanSauThang.canCauGiaiThichLopNho(
          NhanThang.yen,
          ketLuanNamVuong: true,
        ),
        isFalse,
      );
    });
  });
}

// Số chốt phân bố — điền từ lần chạy thật đầu tiên.
const tongThuanChot = 28;
const tongVuongChot = 37;
const tongYenChot = 41;
const tongThanTrongChot = 38;
const tongNoiBatChot = 48;
const quyChot = [11, 13, 9, 15];

/// Lá tổng hợp tối thiểu: tháng m đóng cung chi m-1 (cung chức
/// năng cũng m-1), xung chiếu tháng m là tháng m±6. Tiểu hạn/đại
/// hạn/lưu niên đặt theo tháng chỉ định; mặc định lưu niên tháng
/// 12 (chi Hợi) — năm xem 2026 chi Ngọ nên phải ghi đè qua
/// [thangTrungLuuNien] bằng cách chọn năm xem tương ứng… xem
/// ghi chú trong thân hàm.
TuViChart _laTongHop({
  Map<int, List<String>> saoLuuTheoThang = const {},
  Map<int, TuHoa> hoaTheoThang = const {},
  Map<int, (String, DoSong)> chinhTinhTheoThang = const {},
  int thangTrungTieuHan = 1,
  int? thangTrungDaiHan,
  int? thangTrungLuuNien,
}) {
  // Năm xem chọn để chi năm = chi cung tháng lưu niên chỉ định:
  // chi năm xem = (namXem - 4) % 12; tháng m ở chi m-1.
  final thangLuuNien = thangTrungLuuNien ?? 12;
  final namXem = 2026 + ((thangLuuNien - 1) - (2026 - 4) % 12) % 12;
  final chiNamXem = (namXem - 4) % 12;

  final saoMangHoa = <TuHoa, String>{
    TuHoa.loc: 'SaoLoc',
    TuHoa.quyen: 'SaoQuyen',
    TuHoa.khoa: 'SaoKhoa',
    TuHoa.ky: 'SaoKy',
  };
  final cung = List<TuViCung>.generate(12, (chi) {
    final thang = chi + 1;
    final sao = <TuViSao>[
      if (chinhTinhTheoThang[thang] != null)
        TuViSao(
          ten: chinhTinhTheoThang[thang]!.$1,
          loai: LoaiSao.chinhTinh,
          doSong: chinhTinhTheoThang[thang]!.$2,
        ),
      for (final e in hoaTheoThang.entries)
        if (e.key == thang)
          TuViSao(ten: saoMangHoa[e.value]!, loai: LoaiSao.phuTinh),
    ];
    return TuViCung(
      chi: chi,
      chiCung: chi,
      can: 0,
      sao: sao,
      saoLuu: saoLuuTheoThang[thang] ?? const [],
      thangTieuVan: thang,
      // Cung tiểu hạn là cung có chiTieuHan == chi năm xem.
      chiTieuHan: thang == thangTrungTieuHan ? chiNamXem : (chiNamXem + 1) % 12,
    );
  });
  return TuViChart(
    input: _inp(1990, 5, 12, 8, GioiTinh.nam, namXem: namXem),
    ngayAm: 18,
    thangAm: 4,
    namAm: 1990,
    thangNhuanAm: false,
    duongNam: true,
    cuc: 2,
    tenCuc: 'Thủy Nhị Cục',
    napAmBanMenh: 'Lộ Bàng Thổ',
    chuMenh: 'Tham Lang',
    chuThan: 'Thiên Lương',
    cungMenh: 0,
    cungThan: 0,
    namXem: namXem,
    tuoi: 37,
    truNam: (can: 6, chi: 6),
    truThang: (can: 0, chi: 0),
    truNgay: (can: 0, chi: 0),
    truGio: (can: 0, chi: 4),
    cung: cung,
    daiVan: [
      // Đại hạn phủ tuổi 37 tại cung tháng chỉ định (hoặc tháng 1
      // khi không chỉ định — tháng 1 khi đó trùng đại hạn).
      DaiVan(chi: (thangTrungDaiHan ?? 1) - 1, tuoiBatDau: 32, tuoiKetThuc: 41),
    ],
    daiVanHienTai: null,
    tuHoaLuu: {
      for (final e in hoaTheoThang.entries) saoMangHoa[e.value]!: e.value,
    },
  );
}
