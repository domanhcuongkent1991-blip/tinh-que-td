// So sánh lá do TuViEngine.lap dựng với fixture nhatnguyet: sao nào lệch
// vị trí, sao nào thiếu, sao nào thừa.
//
// Chạy (từ thư mục gốc repo):
//   flutter test tools/dev/diff_la_sao.dart
// Ghi kết quả ra: tools/dev/diff_la_sao.json
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('diff la sao 12 ca', () {
    final cases = ((jsonDecode(
              File('test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json')
                  .readAsStringSync(),
            )
            as Map<String, dynamic>)['cases'] as List)
        .cast<Map<String, dynamic>>();

    final out = <String, dynamic>{};
    for (final c in cases) {
      final i = c['input']! as Map<String, dynamic>;
      final chart = TuViEngine.lap(TuViInput(
        ngay: i['d'] as int,
        thang: i['m'] as int,
        nam: i['y'] as int,
        gio: i['h'] as int,
        phut: i['min'] as int,
        gioiTinh: (i['gender'] == 'male') ? GioiTinh.nam : GioiTinh.nu,
        namXem: 2026,
      ));

      // fixture: ten -> chi
      final fix = <String, int>{};
      for (final k in c['cung'] as List) {
        for (final s in k['sao'] as List) {
          fix[s['ten'] as String] = k['viTri'] as int;
        }
      }
      // chart: ten -> chi
      final lap = <String, int>{};
      for (final cung in chart.cung) {
        for (final s in cung.sao) {
          lap[s.ten] = cung.chi;
        }
      }

      final lech = <String, List<int>>{};
      for (final e in fix.entries) {
        if (!lap.containsKey(e.key)) {
          lech[e.key] = [-1, e.value]; // -1 = thiếu
        } else if (lap[e.key] != e.value) {
          lech[e.key] = [lap[e.key]!, e.value];
        }
      }
      final thua = lap.keys.where((k) => !fix.containsKey(k)).toList();

      out[c['id']! as String] = {
        'lech': lech,
        'thua': thua,
      };
    }
    File('tools/dev/diff_la_sao.json').writeAsStringSync(jsonEncode(out));
  });
}
