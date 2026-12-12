import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kymon/logic/kymon_bang_cuc.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

void main() {
  group('KyMonBangCuc — bảng cục 24 tiết × 3 nguyên', () {
    test('bảng cục sinh bằng quy tắc khớp bảng tra đủ 72 ô', () {
      // Spec 2026-12-05 Phụ lục A (đã đối chiếu README
      // arc119226/qimen_dunjia 2026-12-05): mỗi hàng là
      // (thượng, trung, hạ) theo TietKhi.index.
      const kyVong = [
        [1, 7, 4], [2, 8, 5], [3, 9, 6], [8, 5, 2], [9, 6, 3],
        [1, 7, 4], [3, 9, 6], [4, 1, 7], [5, 2, 8], [4, 1, 7],
        [5, 2, 8], [6, 3, 9], // Dương độn (Đông chí → Mang chủng)
        [9, 3, 6], [8, 2, 5], [7, 1, 4], [2, 5, 8], [1, 4, 7],
        [9, 3, 6], [7, 1, 4], [6, 9, 3], [5, 8, 2], [6, 9, 3],
        [5, 8, 2], [4, 7, 1], // Âm độn (Hạ chí → Đại tuyết)
      ];
      expect(KyMonBangCuc.bang, kyVong);
      expect(KyMonBangCuc.bang.length, 24);
      for (final hang in KyMonBangCuc.bang) {
        expect(hang.length, 3);
        for (final cuc in hang) {
          expect(cuc, inInclusiveRange(1, 9));
        }
      }
    });

    test('riêng 2 ô từng chép khác nhau giữa các bản sách cổ', () {
      // Tiểu thử (âm): thượng 8, trung 2, hạ 5.
      expect(KyMonBangCuc.cuc(TietKhi.tieuThu, Nguyen.thuong), 8);
      expect(KyMonBangCuc.cuc(TietKhi.tieuThu, Nguyen.trung), 2);
      expect(KyMonBangCuc.cuc(TietKhi.tieuThu, Nguyen.ha), 5);
      // Xử thử (âm): thượng 1, trung 4, hạ 7.
      expect(KyMonBangCuc.cuc(TietKhi.xuThu, Nguyen.thuong), 1);
      expect(KyMonBangCuc.cuc(TietKhi.xuThu, Nguyen.trung), 4);
      expect(KyMonBangCuc.cuc(TietKhi.xuThu, Nguyen.ha), 7);
    });

    test('âm/dương độn theo tiết (mốc Hạ chí / Đông chí)', () {
      for (final t in TietKhi.values) {
        expect(
          KyMonBangCuc.amDan(t),
          t.index >= 12,
          reason: t.name,
        );
      }
      expect(KyMonBangCuc.amDan(TietKhi.dongChi), isFalse);
      expect(KyMonBangCuc.amDan(TietKhi.haChi), isTrue);
    });

    test('định nguyên theo phù đầu (6 bàn vector)', () {
      // B1/B2 05-12-2026 thượng; B3 11-12 hạ; B4 26-11 hạ;
      // B5 23-11 trung; B6 25-12 trung.
      Tru truNgay(int y, int m, int d) =>
          KyMonCanChi.truNgay(DateTime(y, m, d));
      expect(KyMonBangCuc.nguyen(truNgay(2026, 12, 5)), Nguyen.thuong);
      expect(KyMonBangCuc.nguyen(truNgay(2026, 12, 11)), Nguyen.ha);
      expect(KyMonBangCuc.nguyen(truNgay(2026, 11, 26)), Nguyen.ha);
      expect(KyMonBangCuc.nguyen(truNgay(2026, 11, 23)), Nguyen.trung);
      expect(KyMonBangCuc.nguyen(truNgay(2026, 12, 25)), Nguyen.trung);
      // K1: ngày đã đổi sang 06-12 Giáp Dần → trung.
      expect(KyMonBangCuc.nguyen(truNgay(2026, 12, 6)), Nguyen.trung);
    });

    test('cục của 5 giá trị đã xác minh bằng vector', () {
      expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.thuong), 5);
      expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.trung), 8);
      expect(KyMonBangCuc.cuc(TietKhi.tieuTuyet, Nguyen.ha), 2);
      expect(KyMonBangCuc.cuc(TietKhi.daiTuyet, Nguyen.ha), 1);
      expect(KyMonBangCuc.cuc(TietKhi.dongChi, Nguyen.trung), 7);
    });
  });
}
