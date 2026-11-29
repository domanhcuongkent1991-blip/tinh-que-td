import 'package:tinhque/kinhdich/logic/mai_hoa.dart';

/// Chế độ gieo 2 số tùy hứng (plan Task 5) — hào động phụ thuộc CẢ 2 số:
/// **hào động = (số1 + số2 + giờ chi) mod 6** (dư 0 → 6) — phản biện 1a đã chốt.
class SoNgauNhien {
  SoNgauNhien._();

  static int _mod(int n, int m) {
    final r = n % m;
    return r == 0 ? m : r;
  }

  /// Gieo từ 2 số nhập (≥ 1). Quái thượng = s1 mod 8, quái hạ = s2 mod 8
  /// (dư 0 → 8); hào động = (s1+s2+giờ chi) mod 6 (dư 0 → 6).
  static GieoKetQua calc({
    required int so1,
    required int so2,
    required MaiHoaInput now,
  }) {
    if (so1 < 1) throw ArgumentError.value(so1, 'so1', 'số phải ≥ 1');
    if (so2 < 1) throw ArgumentError.value(so2, 'so2', 'số phải ≥ 1');
    return MaiHoa.fromQuai(
      quaiThuong: _mod(so1, 8),
      quaiHa: _mod(so2, 8),
      haoDong: _mod(so1 + so2 + now.hourChiIndex, 6),
    );
  }
}
