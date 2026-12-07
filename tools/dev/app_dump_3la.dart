// Đổ lá số app dựng cho 3 lá Task 5 (từ tuvivietnam.vn) ra JSON để so
// đối chiếu với ảnh lá số của trang.
//
// Chạy: flutter test tools/dev/app_dump_3la.dart
// Ghi ra: tools/dev/app_dump_3la.json
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('dump app 3 la Task 5', () {
    final cases = <String, (int, int, int, int, int, GioiTinh)>{
      // la1: nữ 08/08/2008 10:30
      'la1': (8, 8, 2008, 10, 30, GioiTinh.nu),
      // la2: nam 05/12/2026 23:30
      'la2': (5, 12, 2026, 23, 30, GioiTinh.nam),
      // la3: nam 15/08/1990 10:30
      'la3': (15, 8, 1990, 10, 30, GioiTinh.nam),
    };

    final out = <String, dynamic>{};
    cases.forEach((id, v) {
      final (d, m, y, h, min, gt) = v;
      final chart = TuViEngine.lap(TuViInput(
        ngay: d,
        thang: m,
        nam: y,
        gio: h,
        phut: min,
        gioiTinh: gt,
        namXem: 2026,
      ));
      final cungs = <Map<String, dynamic>>[];
      for (var chi = 0; chi < 12; chi++) {
        final cung = chart.cung[chi];
        cungs.add({
          'chi': chi,
          'chiCung': cung.chiCung,
          'can': cung.can,
          'ten': cung.sao.map((s) => s.ten).toList(),
          'doSong': cung.sao.map((s) => s.doSong?.name).toList(),
          'tuHoa': cung.sao.map((s) => s.tuHoa.map((t) => t.name).toList()).toList(),
          'tuanTrung': cung.tuanTrung,
          'trietLo': cung.trietLo,
          'laThan': cung.laThan,
          'tuoiBatDauDaiVan': cung.tuoiBatDauDaiVan,
        });
      }
      out[id] = {
        'cung': cungs,
        'cungMenh': chart.cungMenh,
        'cungThan': chart.cungThan,
        'chuMenh': chart.chuMenh,
        'chuThan': chart.chuThan,
        'cuc': chart.cuc,
        'tenCuc': chart.tenCuc,
        'napAm': chart.napAmBanMenh,
        'duongNam': chart.duongNam,
        'ngayAm': chart.ngayAm,
        'thangAm': chart.thangAm,
        'namAm': chart.namAm,
        'tru': {
          'nam': {'can': chart.truNam.can, 'chi': chart.truNam.chi},
          'thang': {'can': chart.truThang.can, 'chi': chart.truThang.chi},
          'ngay': {'can': chart.truNgay.can, 'chi': chart.truNgay.chi},
          'gio': {'can': chart.truGio.can, 'chi': chart.truGio.chi},
        },
        'daiVan': chart.daiVan
            .map((x) => {
                  'chi': x.chi,
                  'tuoiBatDau': x.tuoiBatDau,
                  'tuoiKetThuc': x.tuoiKetThuc,
                })
            .toList(),
      };
    });
    File('tools/dev/app_dump_3la.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));
  });
}
