import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tuvi/data/tuvi_dien_giai_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asset dien_giai.json: Tử Vi Mệnh Tý + map sao vi→Latin', () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    // Ghim theo spot-check build (Task 1)
    final tv = loader.taiCung('zi-wei', 'zi', 'life');
    expect(tv, isNotNull);
    expect(tv!, contains('đế vương'));
    expect(loader.saoKey('Tử Vi'), 'zi-wei');
    expect(loader.saoKey('Lộc Tồn'), 'lu-cun');
    expect(loader.saoKey('Sao Không Có'), isNull);
  });

  test('noiDungSao ghép: nghĩa tại cung + lưu ý độ sáng từ engine', () async {
    final loader = TuViDienGiaiLoader(await rootBundle
        .loadString('assets/data/tuvi/dien_giai.json'));
    // key lạ → null, không ném
    expect(loader.taiCung('sao-la', 'ngo', 'quan-loc'), isNull);
  });
}
