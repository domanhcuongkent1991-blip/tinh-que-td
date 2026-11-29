import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';
import 'package:tinhque/kinhdich/logic/so_ngau_nhien.dart';

void main() {
  test('17/8 giờ Tỵ: thượng 1 Càn, hạ 8 Khôn, hào (17+8+6)%6=1 → Bĩ 12 → Vô Wang 25', () {
    final kq = SoNgauNhien.calc(
        so1: 17,
        so2: 8,
        now: const MaiHoaInput(yearChiIndex: 6, month: 8, day: 3, hourChiIndex: 6));
    expect(kq.quaiThuong, 1); // 17%8
    expect(kq.quaiHa, 8); // 8%8=0 → 8
    expect(kq.haoDong, 1); // 31%6
    // '000111' = hạ Khôn + thượng Càn = Thiên Địa Bĩ (kw 12)
    expect(kq.kingWenGoc, 12);
    // flip hào 1 → '100111' = Càn trên + Chấn dưới = Thiên Lôi Vô Wang (kw 25)
    expect(kq.kingWenBien, 25);
  });

  test('Đổi so2 8→9 → hào động đổi 1→2 (2 số chi phối hào động)', () {
    const now = MaiHoaInput(yearChiIndex: 6, month: 8, day: 3, hourChiIndex: 6);
    final a = SoNgauNhien.calc(so1: 17, so2: 8, now: now);
    final b = SoNgauNhien.calc(so1: 17, so2: 9, now: now);
    expect(a.haoDong, 1);
    expect(b.haoDong, 2);
  });

  test('Số lớn + số 0 bị chặn', () {
    const now = MaiHoaInput(yearChiIndex: 6, month: 8, day: 3, hourChiIndex: 6);
    expect(SoNgauNhien.calc(so1: 1000000007, so2: 8, now: now).quaiThuong, 7);
    expect(() => SoNgauNhien.calc(so1: 0, so2: 8, now: now), throwsArgumentError);
    expect(() => SoNgauNhien.calc(so1: 17, so2: 0, now: now), throwsArgumentError);
  });
}
