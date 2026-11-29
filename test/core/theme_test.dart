import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/theme/app_theme.dart';

void main() {
  test('AppTheme palette Đêm huyền bí', () {
    final t = AppTheme.dark();
    expect(t.colorScheme.surface, const Color(0xFF0F0F23));
    expect(t.colorScheme.primary, const Color(0xFFCA8A04));
    final l = AppTheme.light();
    expect(l.colorScheme.surface, const Color(0xFFFAF5FF));
    expect(l.colorScheme.primary, const Color(0xFF7C3AED));
  });
}
