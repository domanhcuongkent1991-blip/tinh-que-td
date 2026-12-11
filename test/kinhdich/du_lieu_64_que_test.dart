import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/logic/mai_hoa.dart';
import 'package:tinhque/kinhdich/logic/que_bien.dart';

/// Kiểm chứng dữ liệu hào toàn bộ 64 quẻ theo docs/nghien-cuu/
/// kinh-dich-mai-hoa.md: binary bottom→top, thượng/hạ quái khớp,
/// quẻ biến lật đúng hào động đủ 384 tổ hợp, lời hào đúng thứ tự.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dữ liệu 64 quẻ: binary/quái/384 quẻ biến/lời hào đúng thứ tự',
      () async {
    final all64 = await QueDataLoader.loadAll();
    expect(all64.length, 64);
    expect(all64.map((q) => q.binary).toSet().length, 64);
    var toHop = 0;
    for (final q in all64) {
      // binary bottom→top = hạ quái (hào 1-3) + thượng quái (hào 4-6).
      final exp = [
        ...MaiHoa.quaiBits[q.quaiHa]!,
        ...MaiHoa.quaiBits[q.quaiThuong]!,
      ].join();
      expect(q.binary, exp, reason: 'quẻ ${q.kingWen} quái/binary');
      for (var h = 1; h <= 6; h++) {
        final bien = QueBienResolver.resolve(q, h, all64);
        final khac = [
          for (var i = 0; i < 6; i++)
            if (q.binary[i] != bien.binary[i]) i + 1,
        ];
        expect(khac, [h], reason: 'quẻ ${q.kingWen} hào động $h');
        toHop++;
      }
      final raw = await File(
              'assets/data/kinh_dich/ngtt/que_${q.kingWen.toString().padLeft(2, '0')}.json')
          .readAsString();
      final ngtt =
          NgttQue.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(ngtt.kingWen, q.kingWen);
      expect(
        ngtt.hao.map((x) => x.n).toList(),
        [1, 2, 3, 4, 5, 6, if (q.kingWen == 1) 7, if (q.kingWen == 2) 8],
        reason: 'thứ tự lời hào quẻ ${q.kingWen}',
      );
      expect(ngtt.hao.every((x) => x.dichNghia.trim().isNotEmpty), isTrue,
          reason: 'lời hào rỗng quẻ ${q.kingWen}');
    }
    expect(toHop, 384);
  });
}
