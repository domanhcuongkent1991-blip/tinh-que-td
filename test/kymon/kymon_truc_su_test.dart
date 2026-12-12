import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kymon/logic/kymon_truc_su.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';

Tru _tuSo60(int n) => Tru(can: ThienCan.values[n % 10], chi: n % 12);

void main() {
  group('KyMonTrucSu — quy tắc trực sử', () {
    test('viTri: đi g\' bước qua cung số (6 điểm đọc từ trang)', () {
      int z(int p, int g, bool am) =>
          KyMonTrucSu.viTri(cungGoc: p, buoc: g, amDan: am);
      expect(z(9, 7, true), 2); // B1: Tân Dậu
      expect(z(1, 8, true), 2); // B2: Nhâm Tý
      expect(z(1, 1, true), 9); // B3: Ất Sửu
      expect(z(2, 5, true), 6); // B4: Kỷ Tỵ
      expect(z(6, 9, true), 6); // B5: Quý Tỵ (9 bước về lại cung gốc)
      expect(z(3, 1, false), 4); // B6: Ất Mão (dương)
      expect(z(5, 6, true), 8); // V1: Canh Ngọ
      expect(z(2, 6, true), 5); // V2: Canh Ngọ (Z nguyên = 5)
      expect(z(6, 7, true), 8); // V3: Tân Mão
      expect(z(8, 0, true), 8); // K1: Giáp Tý (g' = 0 → Z = P)
      expect(z(2, 5, false), 7); // K3: Kỷ Tỵ (dương)
      expect(z(5, 9, true), 5); // V5: Quý Hợi
      expect(z(1, 8, true), 2); // B7: Nhâm Thân
    });

    test('truc + gioTrongCuc của giờ Tân Dậu (B1)', () {
      final gio = _tuSo60(57); // Tân Dậu
      expect(KyMonTrucSu.truc(gio), ThienCan.quy);
      expect(KyMonTrucSu.gioTrongCuc(gio), 7);
      expect(KyMonTrucSu.cuCua(gio), 5); // Giáp Dần
    });

    test('truc của 6 tuần Giáp', () {
      expect(KyMonTrucSu.truc(_tuSo60(0)), ThienCan.mau); // Giáp Tý
      expect(KyMonTrucSu.truc(_tuSo60(10)), ThienCan.ky); // Giáp Tuất
      expect(KyMonTrucSu.truc(_tuSo60(20)), ThienCan.canh); // Giáp Thân
      expect(KyMonTrucSu.truc(_tuSo60(30)), ThienCan.tan); // Giáp Ngọ
      expect(KyMonTrucSu.truc(_tuSo60(40)), ThienCan.nham); // Giáp Thìn
      expect(KyMonTrucSu.truc(_tuSo60(50)), ThienCan.quy); // Giáp Dần
    });

    test('gui(5) = 2, cung khác giữ nguyên', () {
      expect(KyMonTrucSu.gui(5), 2);
      for (var c = 1; c <= 9; c++) {
        if (c != 5) expect(KyMonTrucSu.gui(c), c);
      }
      // Z = 5 → gửi 2 (V2 âm cục).
      expect(
        KyMonTrucSu.gui(KyMonTrucSu.viTri(cungGoc: 2, buoc: 6, amDan: true)),
        2,
      );
    });
  });
}
