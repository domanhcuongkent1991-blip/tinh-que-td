import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/core/app_version.dart';

/// Hằng số phiên bản hiển thị trong app phải khớp pubspec.yaml —
/// tools/build_release.py đồng bộ cả hai khi tăng bản (12/12/2026).
/// Test này chặn lệch số kiểu ghi cứng cũ trong settings_page.
void main() {
  test('kAppVersion/kAppVersionCode khớp version trong pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(
      r'^version:\s*(\d+\.\d+\.\d+(?:-\d+)?)\+(\d+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(
      m,
      isNotNull,
      reason:
          'pubspec version phải dạng X.Y.Z-XXXX+XXXX (test) '
          'hoặc X.Y.Z+XXXX (công khai, không hậu tố)',
    );
    expect(kAppVersion, m!.group(1));
    expect(kAppVersionCode, int.parse(m.group(2)!));
    // Dạng test: mã trong versionName và versionCode phải là một
    // (quy ước XXXX). Dạng công khai: versionName không có hậu tố.
    if (kAppVersion.contains('-')) {
      expect(kAppVersion.endsWith('-$kAppVersionCode'), isTrue);
    }
  });
}
