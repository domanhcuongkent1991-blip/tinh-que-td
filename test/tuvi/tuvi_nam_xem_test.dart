import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

/// Năm xem — tuổi, đại vận hiện tại, tứ hóa lưu năm.
///
/// Lưu ý (2026-12-06): kỳ vọng "đại vận Thìn 12–21" ở đây là của lá chuẩn
/// **NAM** (fixture `anh-mau-nam`: chặng 2 = Thìn 12–21 ✓). Lá chuẩn **NỮ**
/// (`anh-mau-nu`, cùng cung Mệnh Mão) có chặng 2 = **Dần 12–21** ⇒ đại vận đi
/// ngược chiều theo giới tính. Kỳ vọng này KHÔNG áp dụng cho nữ.
void main() {
  TuViChart lap(int namXem, {GioiTinh gt = GioiTinh.nam}) => TuViEngine.lap(
        TuViInput(
          ngay: 8,
          thang: 8,
          nam: 2008,
          gio: 10,
          phut: 30,
          gioiTinh: gt,
          namXem: namXem,
        ),
      );

  test('lá chuẩn nam, năm xem 2026: tuổi 19, đại vận Thìn 12–21', () {
    final chart = lap(2026);
    expect(chart.namAm, 2008);
    expect(chart.tuoi, 19); // 2026 − 2008 + 1
    expect(chart.daiVan.length, 12);
    expect(chart.daiVanHienTai, isNotNull);
    expect(chart.daiVanHienTai!.chi, 4); // Thìn
    expect(chart.daiVanHienTai!.tuoiBatDau, 12);
    expect(chart.daiVanHienTai!.tuoiKetThuc, 21);
  });

  test('lá chuẩn nữ, năm xem 2026: đại vận Dần 12–21 (ngược chiều)', () {
    final chart = lap(2026, gt: GioiTinh.nu);
    expect(chart.tuoi, 19);
    expect(chart.daiVanHienTai, isNotNull);
    expect(chart.daiVanHienTai!.chi, 2); // Dần
    expect(chart.daiVanHienTai!.tuoiBatDau, 12);
    expect(chart.daiVanHienTai!.tuoiKetThuc, 21);
  });

  test('năm xem = năm sinh (tuổi 1): tứ hóa lưu rỗng, không có đại vận hiện tại',
      () {
    final chart = lap(2008);
    expect(chart.tuoi, 1);
    expect(chart.tuHoaLuu, isEmpty);
    expect(chart.daiVanHienTai, isNull);
    // 12 chặng vẫn đầy đủ, không rỗng.
    expect(chart.daiVan.length, 12);
  });

  test('tứ hóa lưu năm 2026 (can Bính): Thiên Đồng Lộc, Thiên Cơ Quyền, Văn Xương Khoa, Liêm Trinh Kỵ',
      () {
    final chart = lap(2026);
    expect(chart.tuHoaLuu, {
      'Thiên Đồng': TuHoa.loc,
      'Thiên Cơ': TuHoa.quyen,
      'Văn Xương': TuHoa.khoa,
      'Liêm Trinh': TuHoa.ky,
    });
  });
}
