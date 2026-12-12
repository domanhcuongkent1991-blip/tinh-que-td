/// Test engine Lịch — ghim 12 vector mục 12 của
/// `docs/nghien-cuu/du-lieu-module-lich.md` + biên 1900/2100/nhuận
/// + quy tắc chấm ngày, giỗ 30→29, đổi âm→dương.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/lich/lich.dart';

void main() {
  group('12 vector tài liệu dữ liệu (mục 12)', () {
    test('21/01/1985 = 1/1 Ất Sửu (Tết VN lệch TQ)', () {
      final n = LichEngine.ngay(DateTime(1985, 1, 21));
      expect(n.am, const NgayAm(ngay: 1, thang: 1, nam: 1985));
      expect(n.canChiNam.ten, 'Ất Sửu');
      expect(n.soNgayDenTet, 0);
    });

    test('17/02/2007 = 1/1 Đinh Hợi', () {
      final n = LichEngine.ngay(DateTime(2007, 2, 17));
      expect(n.am, const NgayAm(ngay: 1, thang: 1, nam: 2007));
      expect(n.canChiNam.ten, 'Đinh Hợi');
    });

    test('22/03/2023 = 1/2 nhuận Quý Mão', () {
      final n = LichEngine.ngay(DateTime(2023, 3, 22));
      expect(n.am, const NgayAm(ngay: 1, thang: 2, nam: 2023, nhuan: true));
      expect(n.canChiNam.ten, 'Quý Mão');
      // Tháng nhuận mang can chi tháng chính cùng số.
      final chinh = LichEngine.ngay(DateTime(2023, 2, 20)); // 1/2 chính
      expect(chinh.am, const NgayAm(ngay: 1, thang: 2, nam: 2023));
      expect(n.canChiThang, chinh.canChiThang);
    });

    test('25/07/2025 = 1/6 nhuận Ất Tỵ', () {
      final n = LichEngine.ngay(DateTime(2025, 7, 25));
      expect(n.am, const NgayAm(ngay: 1, thang: 6, nam: 2025, nhuan: true));
      expect(n.canChiNam.ten, 'Ất Tỵ');
    });

    test('17/02/2026 = 1/1 Bính Ngọ, tháng Canh Dần, Tết', () {
      final n = LichEngine.ngay(DateTime(2026, 2, 17));
      expect(n.am, const NgayAm(ngay: 1, thang: 1, nam: 2026));
      expect(n.canChiNam.ten, 'Bính Ngọ');
      expect(n.canChiThang.ten, 'Canh Dần');
      expect(n.le.map((l) => l.ten), contains('Tết Nguyên Đán'));
      expect(n.soNgayDenTet, 0);
    });

    test('29/10/2026 Bính Tý: giờ hoàng đạo Tý/Sửu/Mão/Ngọ/Thân/Dậu', () {
      final n = LichEngine.ngay(DateTime(2026, 10, 29));
      expect(n.canChiNgay.ten, 'Bính Tý');
      expect(
        n.gioHoangDao.map((g) => g.canChi.chi).toList(),
        [0, 1, 3, 6, 8, 9],
      );
    });

    test('01/12/2026 = 23/10 Kỷ Dậu: Dương Công + Nguyệt Kỵ', () {
      final n = LichEngine.ngay(DateTime(2026, 12, 1));
      expect(n.am, const NgayAm(ngay: 23, thang: 10, nam: 2026));
      expect(n.canChiNgay.ten, 'Kỷ Dậu');
      expect(
        n.ngayKy.map((k) => k.loai),
        containsAll([LoaiNgayKy.duongCong, LoaiNgayKy.nguyetKy]),
      );
      expect(n.cham.muc, MucChamNgay.xau); // kỵ nặng Dương Công
    });

    test('06/12/2026 = 28/10 Giáp Dần: hắc đạo Thiên Lao (tháng 10 âm)',
        () {
      final n = LichEngine.ngay(DateTime(2026, 12, 6));
      expect(n.am, const NgayAm(ngay: 28, thang: 10, nam: 2026));
      expect(n.canChiNgay.ten, 'Giáp Dần');
      expect(n.than.ten, 'Thiên Lao');
      expect(n.hoangDao, isFalse);
      expect(n.cham.muc, MucChamNgay.xau);
    });

    test('11/12/2026 = 3/11 Kỷ Mùi: hắc đạo Câu Trận + Tam Nương', () {
      final n = LichEngine.ngay(DateTime(2026, 12, 11));
      expect(n.am, const NgayAm(ngay: 3, thang: 11, nam: 2026));
      expect(n.canChiNgay.ten, 'Kỷ Mùi');
      expect(n.canChiThang.ten, 'Canh Tý');
      expect(n.than.ten, 'Câu Trận');
      expect(n.ngayKy.map((k) => k.loai), contains(LoaiNgayKy.tamNuong));
      // Tiết hiện hành Đại Tuyết → tháng Tý tiết; trực (Mùi−Tý)=7 Nguy.
      expect(n.tietKhi.hienHanh, TietKhi.daiTuyet);
      expect(n.chiThangTiet, 0);
      expect(n.truc, Truc.nguy);
      // Hạc thần: Kỷ Mùi = vòng 55 → Đông.
      expect(n.hacThan, Huong.dong);
      // Tuổi xung Sửu, lục hợp Ngọ, tam hợp Hợi/Mão.
      expect(n.tenTuoiXung, 'Sửu');
      expect(n.tenTuoiLucHop, 'Ngọ');
      expect(n.tenTuoiTamHop, ['Mão', 'Hợi']);
    });

    test('29/12/2026 = 21/11 Đinh Sửu: Dương Công', () {
      final n = LichEngine.ngay(DateTime(2026, 12, 29));
      expect(n.am, const NgayAm(ngay: 21, thang: 11, nam: 2026));
      expect(n.canChiNgay.ten, 'Đinh Sửu');
      expect(n.ngayKy.map((k) => k.loai),
          contains(LoaiNgayKy.duongCong));
      // Hạc thần Đinh Sửu = vòng 13 → Tây.
      expect(n.hacThan, Huong.tay);
    });

    test('06/02/2027 = 1/1 Đinh Mùi Bính Thìn: trực Mãn, giờ tốt, '
        'Hỷ Tây Nam, Tài Đông', () {
      final n = LichEngine.ngay(DateTime(2027, 2, 6));
      expect(n.am, const NgayAm(ngay: 1, thang: 1, nam: 2027));
      expect(n.canChiNam.ten, 'Đinh Mùi');
      expect(n.canChiNgay.ten, 'Bính Thìn');
      expect(n.truc, Truc.man); // tháng Dần tiết (Lập Xuân 04/02)
      expect(n.chiThangTiet, 2);
      expect(
        n.gioHoangDao.map((g) => g.canChi.chi).toList(),
        [2, 4, 5, 8, 9, 11], // Dần Thìn Tỵ Thân Dậu Hợi
      );
      expect(n.hyThan, Huong.tayNam);
      expect(n.taiThan, Huong.dong);
      // Hạc thần Bính Thìn = vòng 52 → Đông (bảng lichvansu/Ngọc Hạp).
      expect(n.hacThan, Huong.dong);
      // Tháng Dần tiết: Nguyệt Đức Bính → ngày can Bính có Nguyệt Đức.
      expect(n.coNguyetDuc, isTrue);
      expect(n.coThienDuc, isFalse); // Thiên Đức Đinh
    });

    test('10/02/2027 = 5/1 Canh Thân: trực Phá = Nguyệt Phá', () {
      final n = LichEngine.ngay(DateTime(2027, 2, 10));
      expect(n.am, const NgayAm(ngay: 5, thang: 1, nam: 2027));
      expect(n.canChiNgay.ten, 'Canh Thân');
      expect(n.truc, Truc.pha);
      expect(n.ngayKy.map((k) => k.loai),
          containsAll([LoaiNgayKy.nguyetPha, LoaiNgayKy.nguyetKy]));
      expect(n.cham.muc, MucChamNgay.xau);
    });
  });

  group('Biên phạm vi + nhuận', () {
    test('01/01/1900 và 31/12/2100 đổi âm được', () {
      final dau = LichEngine.ngay(DateTime(1900, 1, 1));
      expect(dau.am, const NgayAm(ngay: 1, thang: 12, nam: 1899));
      final cuoi = LichEngine.ngay(DateTime(2100, 12, 31));
      expect(cuoi.am, const NgayAm(ngay: 1, thang: 12, nam: 2100));
      expect(cuoi.soNgayDenTet, greaterThan(0));
    });

    test('ngoài phạm vi ném ArgumentError', () {
      expect(() => LichEngine.ngay(DateTime(1899, 12, 31)),
          throwsArgumentError);
      expect(() => LichEngine.ngay(DateTime(2101, 1, 1)),
          throwsArgumentError);
      expect(() => LichEngine.thang(1899, 1), throwsArgumentError);
      expect(() => LichEngine.thang(2026, 13), throwsArgumentError);
    });

    test('tháng nhuận: 2023 nhuận 2, 2025 nhuận 6, 2026 không nhuận', () {
      expect(LichEngine.thangNhuanCuaNam(2023), 2);
      expect(LichEngine.thangNhuanCuaNam(2025), 6);
      expect(LichEngine.thangNhuanCuaNam(2026), isNull);
    });

    test('kỵ áp cả tháng nhuận, lễ chỉ tháng chính', () {
      // 3/6 nhuận 2025: Tam Nương vẫn vướng.
      final d = LichEngine.amSangDuong(
          const NgayAm(ngay: 3, thang: 6, nam: 2025, nhuan: true))!;
      final n = LichEngine.ngay(d);
      expect(n.am.nhuan, isTrue);
      expect(n.ngayKy.map((k) => k.loai), contains(LoaiNgayKy.tamNuong));
      // Phật Đản 15/4: năm nhuận tháng 4 (2020) không lặp ở tháng nhuận.
      final phatDanNhuan = LichEngine.amSangDuong(
          const NgayAm(ngay: 15, thang: 4, nam: 2020, nhuan: true));
      expect(phatDanNhuan, isNotNull);
      final n2 = LichEngine.ngay(phatDanNhuan!);
      expect(n2.le.map((l) => l.ten),
          isNot(contains('Lễ Phật Đản')));
    });
  });

  group('Đổi âm→dương + giỗ 30→29', () {
    test('amSangDuong khứ hồi + ngày không tồn tại trả null', () {
      expect(
        LichEngine.amSangDuong(const NgayAm(ngay: 1, thang: 1, nam: 2026)),
        DateTime(2026, 2, 17),
      );
      // Tháng Chạp 2025 có 29 ngày → 30/12 không tồn tại.
      expect(LichEngine.soNgayThangAm(2025, 12), 29);
      expect(
        LichEngine.amSangDuong(
            const NgayAm(ngay: 30, thang: 12, nam: 2025)),
        isNull,
      );
      // 2026 không nhuận → tháng nhuận không tồn tại.
      expect(
        LichEngine.amSangDuong(
            const NgayAm(ngay: 1, thang: 6, nam: 2026, nhuan: true)),
        isNull,
      );
      expect(LichEngine.soNgayThangAm(2026, 6, nhuan: true), isNull);
    });

    test('giỗ 30 gặp tháng 29 → 29; tháng 30 giữ 30', () {
      expect(LichEngine.dieuChinhNgayGio(30, 29), 29);
      expect(LichEngine.dieuChinhNgayGio(30, 30), 30);
      expect(LichEngine.dieuChinhNgayGio(15, 29), 15);
      // Giỗ 30/12 năm âm 2025 (tháng 29) → 29/12 âm = 16/02/2026.
      expect(
        LichEngine.ngayGioTrongNam(ngayAm: 30, thangAm: 12, namAm: 2025),
        DateTime(2026, 2, 16),
      );
      // Giỗ 15/8/2026 = Trung Thu.
      final trungThu =
          LichEngine.ngayGioTrongNam(ngayAm: 15, thangAm: 8, namAm: 2026)!;
      expect(LichEngine.ngay(trungThu).le.map((l) => l.ten),
          contains('Tết Trung Thu'));
    });
  });

  group('Can chi tứ trụ + tiết khí + đếm ngược', () {
    test('quanh Tết/Lập Xuân 2027 hai hệ khác nhau', () {
      // 01/02/2027: âm 25/12 Bính Ngọ; tứ trụ vẫn Bính Ngọ (trước Lập
      // Xuân 04/02), tháng tứ trụ Sửu (Tiểu Hàn), tháng vạn niên Sửu.
      final truoc = LichEngine.ngay(DateTime(2027, 2, 1));
      expect(truoc.canChiNam.ten, 'Bính Ngọ');
      expect(truoc.canChiNamTuTru.ten, 'Bính Ngọ');
      // 05/02/2027: âm 29/12 Bính Ngọ nhưng tứ trụ đã Đinh Mùi,
      // tháng tứ trụ Dần.
      final sau = LichEngine.ngay(DateTime(2027, 2, 5));
      expect(sau.canChiNam.ten, 'Bính Ngọ');
      expect(sau.canChiNamTuTru.ten, 'Đinh Mùi');
      expect(sau.canChiThangTuTru.chi, 2); // Dần
      expect(sau.tuTruKhacVanNien, isTrue);
    });

    test('Lập Xuân 2027 giao 04/02; Thanh Minh 2026 ngày 05/04', () {
      final lx = LichEngine.ngay(DateTime(2027, 2, 4));
      expect(lx.tietKhi.hienHanh, TietKhi.lapXuan);
      expect(lx.tietKhi.laNgayGiaoTiet, isTrue);
      expect(lx.tietKhi.giaoHienHanh.day, 4);
      expect(lx.tietKhi.keTiep, TietKhi.vuThuy);
      final tm = LichEngine.ngay(DateTime(2026, 4, 5));
      expect(tm.tietKhi.hienHanh, TietKhi.thanhMinh);
      expect(tm.tietKhi.laNgayGiaoTiet, isTrue);
    });

    test('đếm ngược Tết: 16/02/2026 còn 1 ngày, giao thừa', () {
      final n = LichEngine.ngay(DateTime(2026, 2, 16));
      expect(n.am, const NgayAm(ngay: 29, thang: 12, nam: 2025));
      expect(n.soNgayDenTet, 1);
      expect(n.le.map((l) => l.ten), contains('Tất niên / Giao thừa'));
    });

    test('trực tháng Dần tiết 2027: 06/02 Mãn, 07 Bình, 08 Định, 09 Chấp',
        () {
      expect(LichEngine.ngay(DateTime(2027, 2, 6)).truc, Truc.man);
      expect(LichEngine.ngay(DateTime(2027, 2, 7)).truc, Truc.binh);
      expect(LichEngine.ngay(DateTime(2027, 2, 8)).truc, Truc.dinh);
      expect(LichEngine.ngay(DateTime(2027, 2, 9)).truc, Truc.chap);
    });

    test('Thiên/Nguyệt Đức hợp: 03/11/2026 Tân Tỵ, tháng Tuất tiết', () {
      final n = LichEngine.ngay(DateTime(2026, 11, 3));
      expect(n.canChiNgay.ten, 'Tân Tỵ');
      expect(n.chiThangTiet, 10); // Tuất (Hàn Lộ 08/10 – Lập Đông 07/11)
      expect(n.coThienDucHop, isTrue);
      expect(n.coNguyetDucHop, isTrue);
    });
  });

  group('Chấm ngày 3 mức + hàm tháng', () {
    test('hoàng đạo không kỵ = Tốt; hoàng đạo kỵ nhẹ = Bình', () {
      // Quét tháng 12/2026 tìm đủ 3 mức và kiểm quy tắc từng ngày.
      final thang = LichEngine.thang(2026, 12);
      expect(thang.length, 31);
      expect(thang.first.thu, DateTime.tuesday); // 01/12/2026 thứ Ba
      for (final n in thang) {
        final coKyNang = n.ngayKy.any((k) => k.nang);
        if (!n.hoangDao || coKyNang) {
          expect(n.cham.muc, MucChamNgay.xau, reason: '${n.duong}');
        } else if (n.ngayKy.isEmpty) {
          expect(n.cham.muc, MucChamNgay.tot, reason: '${n.duong}');
        } else {
          expect(n.cham.muc, MucChamNgay.binh, reason: '${n.duong}');
        }
        expect(n.cham.lyDo, isNotEmpty);
        expect(n.gioHoangDao.length, 6);
      }
      expect(thang.map((n) => n.cham.muc).toSet(),
          containsAll(MucChamNgay.values));
    });

    test('tháng 2/2026: 28 ngày, Tết 17/02 trong tháng', () {
      final thang = LichEngine.thang(2026, 2);
      expect(thang.length, 28);
      expect(thang[16].am, const NgayAm(ngay: 1, thang: 1, nam: 2026));
    });

    test('lễ dương cố định + không tự suy nghỉ bù', () {
      final quocKhanh = LichEngine.ngay(DateTime(2026, 9, 2));
      expect(quocKhanh.le.map((l) => l.ten), contains('Quốc khánh'));
      expect(quocKhanh.le.first.loai, LoaiLe.nghiLe);
      // 03/09 không tự gắn nhãn nghỉ bù.
      final sau = LichEngine.ngay(DateTime(2026, 9, 3));
      expect(sau.le.where((l) => l.loai == LoaiLe.nghiLe), isEmpty);
      final gioTo = LichEngine.ngay(
          LichEngine.amSangDuong(
              const NgayAm(ngay: 10, thang: 3, nam: 2026))!);
      expect(gioTo.le.map((l) => l.ten), contains('Giỗ Tổ Hùng Vương'));
    });

    test('Hạc thần lên trời: Quý Tỵ (vòng 29) không kỵ hướng', () {
      // Tìm ngày Quý Tỵ gần 12/2026: 01/12 vòng 45 → vòng 29 là
      // 16 ngày trước = 15/11/2026.
      final n = LichEngine.ngay(DateTime(2026, 11, 15));
      expect(n.canChiNgay.ten, 'Quý Tỵ');
      expect(n.hacThan, isNull);
    });
  });
}
