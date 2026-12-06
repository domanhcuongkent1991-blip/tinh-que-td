// Dump vị trí 119 sao ziwei_core trên 12 ca fixture, để đối chiếu tên sao.
//
// Script CHẨN ĐOÁN, không phải test — không nằm trong test/ vì nó ghi file ra
// ngoài và sẽ lỗi trên máy khác.
//
// Chạy (từ thư mục gốc repo):
//   flutter test tools/dev/dump_vi_tri_sao.dart
// Ghi kết quả ra: tools/dev/vi_tri_ziwei_core.json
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
    File('tools/dev/vi_tri_ziwei_core.json')
        .writeAsStringSync(jsonEncode(out));
  });
}
