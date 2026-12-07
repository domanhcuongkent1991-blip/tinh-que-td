import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';

/// Fixture 12 ca sinh bằng nhatnguyet 0.4.0 (lối Việt mặc định).
/// Nguồn: C:\Users\Admin\Documents\ZCode\tinhque-khao-sat-tuvi-kymon\fixtures\/
/// Test vectors CC BY 4.0 — Data: Nhat Nguyet (nhatnguyet.org).
///
/// GHI CHÚ: plan ghi `as List<Map<String, dynamic>>` — không cast được vì
/// `jsonDecode` trả `List<dynamic>`; phải dùng `.cast<Map<String, dynamic>>()`.
List<Map<String, dynamic>> docCases() =>
    ((jsonDecode(
              File('test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json')
                  .readAsStringSync(),
            )
            as Map<String, dynamic>)['cases'] as List)
        .cast<Map<String, dynamic>>();

void main() {
  test('lapZiweiCore khớp nhatnguyet: Mệnh, Thân, Cục, Tuần, Triệt (14 ca)', () {
    for (final c in docCases()) {
      final i = c['input']! as Map<String, dynamic>;
      final t = c['thongTin']! as Map<String, dynamic>;
      final zc = lapZiweiCore(
        DateTime(i['y'] as int, i['m'] as int, i['d'] as int, i['h'] as int,
            i['min'] as int),
        nam: i['gender'] == 'male',
      );
      expect(zc.anchors.palacePositions[0], t['cungMenh'],
          reason: 'Mệnh ${c['id']}');
      expect(zc.bodyPalace, t['cungThan'], reason: 'Thân ${c['id']}');
      expect([2, 3, 4, 5, 6][zc.anchors.bureau.index], t['cuc'],
          reason: 'Cục ${c['id']}');

      Set<int> chiCo(String k1, String k2) => {
            for (final p in zc.palaces)
              if (zc
                  .getStarsAtBranch(p.branch)
                  .any((s) => s.key == k1 || s.key == k2))
                p.branch,
          };
      Set<int> fixture(String khoa) => {
            for (final k in c['cung'] as List)
              if (k[khoa] == true) k['viTri'] as int,
          };
      expect(chiCo('xunkong', 'fuxun'), fixture('tuanTrung'),
          reason: 'Tuần ${c['id']}');
      expect(chiCo('jiekong', 'fujie'), fixture('trietLo'),
          reason: 'Triệt ${c['id']}');
    }
  });
}
