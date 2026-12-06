// Đổ lá số app dựng cho 12 ca fixture ra JSON để script ngoài repo so độc lập
// (tên cung chức năng, thiên can từng cung, độ sáng, tứ hóa, Tuần/Triệt).
//
// Cách dùng (rà soát 2026-12-06):
//   1. flutter test tools/dev/app_dump_12ca.dart
//   2. sinh tools/dev/app_dump_12ca.json (đã .gitignore)
//   3. script Python so file đó với test/fixtures/tuvi/tuvi_nhatnguyet_12ca.json
//
// So SÁO THEO TÊN SAO, không theo index — app xếp sao theo key của
// `ziwei_core`, fixture xếp theo nhóm của nhatnguyet, nên thứ tự khác nhau.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('dump app 12 ca', () {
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
      final cungs = <Map<String, dynamic>>[];
      for (final k in c['cung'] as List) {
        final chi = k['viTri'] as int;
        final cung = chart.cung[chi];
        cungs.add({
          'viTri': chi,
          'chiCung': cung.chiCung,
          'can': cung.can,
          'ten': cung.sao.map((s) => s.ten).toList(),
          'doSong': cung.sao.map((s) => s.doSong?.name).toList(),
          'tuHoa': cung.sao.map((s) => s.tuHoa.map((t) => t.name).toList()).toList(),
          'tuanTrung': cung.tuanTrung,
          'trietLo': cung.trietLo,
        });
      }
      out[c['id']! as String] = {
        'cung': cungs,
        'cungMenh': chart.cungMenh,
        'cungThan': chart.cungThan,
        'cuc': chart.cuc,
        'napAm': chart.napAmBanMenh,
        'tru': {
          'nam': {'can': chart.truNam.can, 'chi': chart.truNam.chi},
          'thang': {'can': chart.truThang.can, 'chi': chart.truThang.chi},
          'ngay': {'can': chart.truNgay.can, 'chi': chart.truNgay.chi},
          'gio': {'can': chart.truGio.can, 'chi': chart.truGio.chi},
        },
      };
    }
    File('tools/dev/app_dump_12ca.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));
  });
}
