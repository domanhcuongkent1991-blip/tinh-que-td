import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/logic/kymon_tiet_khi.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

void main() {
  group('KyMonTietKhi — tiết khí qua ephemeris_lite', () {
    test('hai mốc đã biết (sai số ≤ 2 phút): Tiểu Tuyết, Đông chí 2026',
        () {
      final tieuTuyet = KyMonTietKhi.hienHanh(DateTime(2026, 11, 26, 10));
      expect(tieuTuyet.tiet, TietKhi.tieuTuyet);
      expect(
        tieuTuyet.giao
            .difference(DateTime(2026, 11, 22, 14, 22, 41))
            .abs(),
        lessThan(const Duration(minutes: 2)),
      );

      final dongChi = KyMonTietKhi.hienHanh(DateTime(2026, 12, 25, 5));
      expect(dongChi.tiet, TietKhi.dongChi);
      expect(
        dongChi.giao
            .difference(DateTime(2026, 12, 22, 3, 49, 54))
            .abs(),
        lessThan(const Duration(minutes: 2)),
      );
    });

    test('hai mốc đã biết khác: Tiểu Hàn 2027, Mang Chủng 2026', () {
      // Tiểu Hàn: spec §8 ghi "21:59:56" — SAI ~50 phút. Kiểm độc lập
      // bằng kinh độ mặt trời: tại 2027-01-05 21:09:57 +07, kinh độ
      // = 285,000° (đúng Tiểu Hàn = 285°); tại 21:59:56 là 285,035°.
      // Hai đường tính của ephemeris_lite (findSolarTerm và
      // getSpecificSolarTerm) cùng cho 21:09:57. Xem hieuChinh.
      final tieuHan = KyMonTietKhi.gioGiao(TietKhi.tieuHan, 2027);
      expect(
        tieuHan.difference(DateTime(2027, 1, 5, 21, 9, 57)).abs(),
        lessThan(const Duration(minutes: 2)),
      );
      final mangChung = KyMonTietKhi.hienHanh(DateTime(2026, 6, 7, 11));
      expect(mangChung.tiet, TietKhi.mangChung);
      expect(
        mangChung.giao.difference(DateTime(2026, 6, 5, 22, 48)).abs(),
        lessThan(const Duration(minutes: 2)),
      );
    });

    test('ranh giới: 1 phút trước/sau giờ giao tiết cho hai tiết khác nhau',
        () {
      final g = KyMonTietKhi.hienHanh(DateTime(2026, 11, 26)).giao;
      expect(
        KyMonTietKhi.hienHanh(g.subtract(const Duration(minutes: 1))).tiet,
        TietKhi.lapDong,
      );
      expect(
        KyMonTietKhi.hienHanh(g.add(const Duration(minutes: 1))).tiet,
        TietKhi.tieuTuyet,
      );
      // Ngay sau giờ giao (1 giây sau giây giao đã làm tròn xuống),
      // tiết mới đã có hiệu lực.
      expect(
        KyMonTietKhi.hienHanh(g.add(const Duration(seconds: 1))).tiet,
        TietKhi.tieuTuyet,
      );
    });

    test('trụ tháng theo tiết (B1, B5 = Kỷ Hợi; B6 = Canh Tý)', () {
      final truNam = Tru(can: ThienCan.binh, chi: 6); // Bính Ngọ
      expect(
        KyMonCanChi.truThang(truNam, TietKhi.tieuTuyet),
        const Tru(can: ThienCan.ky, chi: 11),
      );
      expect(
        KyMonCanChi.truThang(truNam, TietKhi.dongChi),
        const Tru(can: ThienCan.canh, chi: 0),
      );
      expect(
        KyMonCanChi.truThang(truNam, TietKhi.daiTuyet),
        const Tru(can: ThienCan.canh, chi: 0),
      );
    });

    test('trụ năm theo Lập xuân: 25/12/2026 vẫn là Bính Ngọ', () {
      final lapXuan2026 = KyMonTietKhi.gioGiao(TietKhi.lapXuan, 2026);
      expect(
        KyMonCanChi.truNam(
          DateTime(2026, 12, 25),
          lapXuanCuaNam: lapXuan2026,
        ),
        const Tru(can: ThienCan.binh, chi: 6),
      );
      // Trước Lập Xuân 2026 vẫn là năm Ất Tỵ.
      expect(
        KyMonCanChi.truNam(
          DateTime(2026, 1, 15),
          lapXuanCuaNam: lapXuan2026,
        ),
        const Tru(can: ThienCan.at, chi: 5),
      );
    });

    test('trụ ngày + giờ theo công thức JDN (B1, B4, B6)', () {
      expect(
        KyMonCanChi.truNgay(DateTime(2026, 12, 5)),
        const Tru(can: ThienCan.quy, chi: 1), // Quý Sửu
      );
      expect(
        KyMonCanChi.truNgay(DateTime(2008, 8, 8)),
        const Tru(can: ThienCan.canh, chi: 4), // Canh Thìn
      );
      expect(
        KyMonCanChi.truNgay(DateTime(2026, 12, 25)),
        const Tru(can: ThienCan.quy, chi: 9), // Quý Dậu
      );
      final ngayQuy = KyMonCanChi.truNgay(DateTime(2026, 12, 5));
      expect(
        KyMonCanChi.truGio(ngayQuy, 18),
        const Tru(can: ThienCan.tan, chi: 9), // Tân Dậu
      );
      final ngayGiap = KyMonCanChi.truNgay(DateTime(2026, 11, 26));
      expect(
        KyMonCanChi.truGio(ngayGiap, 10),
        const Tru(can: ThienCan.ky, chi: 5), // Kỷ Tỵ
      );
      final ngayQuyDau = KyMonCanChi.truNgay(DateTime(2026, 12, 25));
      expect(
        KyMonCanChi.truGio(ngayQuyDau, 5),
        const Tru(can: ThienCan.at, chi: 3), // Ất Mão
      );
    });

    test('giờ 23:xx dùng trụ ngày của ngày mai (K1)', () {
      final ngayMai = KyMonCanChi.truNgay(DateTime(2026, 12, 6));
      expect(ngayMai, const Tru(can: ThienCan.giap, chi: 2)); // Giáp Dần
      expect(
        KyMonCanChi.truGio(ngayMai, 23),
        const Tru(can: ThienCan.giap, chi: 0), // Giáp Tý
      );
    });

    test('không vong của thập cú (B1: năm, tháng, ngày, giờ)', () {
      Tru tuSo60(int n) =>
          Tru(can: ThienCan.values[n % 10], chi: n % 12);
      expect(KyMonCanChi.khongVong(tuSo60(42)), [2, 3]); // Bính Ngọ
      expect(KyMonCanChi.khongVong(tuSo60(35)), [4, 5]); // Kỷ Hợi
      expect(KyMonCanChi.khongVong(tuSo60(49)), [2, 3]); // Quý Sửu
      expect(KyMonCanChi.khongVong(tuSo60(57)), [0, 1]); // Tân Dậu
    });
  });
}
