import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/theme/app_theme.dart';

/// Tương phản WCAG giữa hai màu.
double _tuongPhan(Color a, Color b) {
  double lum(Color c) {
    double kenh(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * kenh(c.r) + 0.7152 * kenh(c.g) + 0.0722 * kenh(c.b);
  }

  final la = lum(a);
  final lb = lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('AppTheme Hướng 1 giấy dó tinh xảo — token chốt cứng, ép sáng', () {
    final l = AppTheme.light();
    expect(l.brightness, Brightness.light);
    expect(l.colorScheme.surface, const Color(0xFFF3E6C8)); // nền giấy
    expect(l.colorScheme.surfaceContainer, const Color(0xFFFFF9EC)); // thẻ
    expect(l.colorScheme.onSurface, const Color(0xFF38271A)); // nâu mực
    expect(l.colorScheme.primary, const Color(0xFFA93226)); // đỏ son
    expect(l.textTheme.titleLarge?.fontFamily, 'Noto Serif');
    expect(l.textTheme.bodyMedium?.fontFamily, 'Noto Sans');
    expect(l.textTheme.bodyMedium?.fontSize, 16);
    expect(l.textTheme.bodySmall?.fontSize, 13);

    // Ép sáng đợt này: dark() vẫn giấy dó sáng (phong cách B đợt sau).
    final d = AppTheme.dark();
    expect(d.brightness, Brightness.light);
    expect(d.colorScheme.surface, const Color(0xFFF3E6C8));
  });

  test('Tương phản token chữ đạt AA, vàng nghệ cấm làm chữ nhỏ', () {
    const g = GiayDoColors.chuan;
    // Ghim số đo 12/12/2026 (làm tròn 2 chữ số) để sửa token không
    // lặng lẽ phá AA.
    expect(_tuongPhan(g.nauMuc, g.nenGiay), closeTo(11.51, 0.02));
    expect(_tuongPhan(g.nauMuc, g.the), closeTo(13.58, 0.02));
    expect(_tuongPhan(g.doSon, g.nenGiay), closeTo(5.35, 0.02));
    expect(_tuongPhan(g.doSon, g.the), closeTo(6.31, 0.02));
    expect(_tuongPhan(g.chuPhu, g.nenGiay), closeTo(5.93, 0.02));
    expect(_tuongPhan(g.chuPhu, g.the), closeTo(7.00, 0.02));
    expect(_tuongPhan(g.xanhTot, g.nenGiay), closeTo(5.16, 0.02));
    expect(_tuongPhan(g.xanhTot, g.the), closeTo(6.09, 0.02));
    expect(_tuongPhan(Colors.white, g.doSon), closeTo(6.62, 0.02));
    expect(_tuongPhan(Colors.white, g.xanhTot), closeTo(6.39, 0.02));

    // Mọi màu được dùng làm chữ nhỏ phải ≥4,5:1 trên nền và thẻ.
    for (final mauChu in [
      g.nauMuc,
      g.chuPhu,
      g.chuPhuDam,
      g.doSon,
      g.xanhTot,
      g.vangDam,
    ]) {
      expect(_tuongPhan(mauChu, g.nenGiay), greaterThanOrEqualTo(4.5));
      expect(_tuongPhan(mauChu, g.the), greaterThanOrEqualTo(4.5));
    }
    // Vàng nghệ dưới ngưỡng chữ — chỉ trang trí/đường kẻ.
    expect(_tuongPhan(g.vangNghe, g.nenGiay), closeTo(2.45, 0.02));
    expect(_tuongPhan(g.vangNghe, g.the), lessThan(4.5));
  });
}
