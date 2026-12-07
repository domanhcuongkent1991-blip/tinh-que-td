// In JSON TuViChart của 3 lá tuvivietnam để đối chiếu fixture/ảnh.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';

void main() {
  test('in JSON 3 lá', () {
    final inputs = {
      'la1_2008_08_08_1030_nu': TuViInput(
        ngay: 8, thang: 8, nam: 2008, gio: 10, phut: 30,
        gioiTinh: GioiTinh.nu, namXem: 2026,
      ),
      'la2_2026_12_05_2330_nam': TuViInput(
        ngay: 5, thang: 12, nam: 2026, gio: 23, phut: 30,
        gioiTinh: GioiTinh.nam, namXem: 2026,
      ),
      'la3_1990_08_15_1030_nam': TuViInput(
        ngay: 15, thang: 8, nam: 1990, gio: 10, phut: 30,
        gioiTinh: GioiTinh.nam, namXem: 2026,
      ),
    };
    final out = <String, dynamic>{};
    inputs.forEach((k, v) => out[k] = TuViEngine.lap(v).toJson());
    // ignore: avoid_print
    print('===JSON_BEGIN===');
    // ignore: avoid_print
    print(const JsonEncoder.withIndent('  ').convert(out));
    // ignore: avoid_print
    print('===JSON_END===');
  });
}
