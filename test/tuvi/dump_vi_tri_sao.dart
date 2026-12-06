// Dump vị trí 119 sao ziwei_core trên 12 ca fixture, để đối chiếu tên.
// Chạy: flutter test test/tuvi/dump_vi_tri_sao.dart (in ra JSON ra stdout).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';

void main() {
  test('dump vi tri sao 12 ca', () {
    final cases = ((jsonDecode(
              File('test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json')
                  .readAsStringSync(),
            )
            as Map<String, dynamic>)['cases'] as List)
        .cast<Map<String, dynamic>>();

    final out = <String, dynamic>{};
    for (final c in cases) {
      final i = c['input']! as Map<String, dynamic>;
      final zc = lapZiweiCore(
        DateTime(i['y'] as int, i['m'] as int, i['d'] as int, i['h'] as int,
            i['min'] as int),
        nam: i['gender'] == 'male',
      );
      final pos = <String, List<int>>{};
      for (final p in zc.palaces) {
        for (final s in zc.getStarsAtBranch(p.branch)) {
          pos.putIfAbsent(s.key, () => []).add(p.branch);
        }
      }
      out[c['id']! as String] = pos;
    }
    File('C:/tmp/ZCodeScratch/tinhque-docfix/vi_tri_ziwei_core.json')
        .writeAsStringSync(jsonEncode(out));
  });
}
