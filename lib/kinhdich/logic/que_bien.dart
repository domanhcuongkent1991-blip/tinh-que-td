import 'package:tinhque/kinhdich/data/king_wen_map.dart';
import 'package:tinhque/kinhdich/model/que.dart';

/// Flip hào động của quẻ gốc → tra King Wen quẻ biến.
class QueBienResolver {
  QueBienResolver._();

  /// [haoDong] 1..6 (bottom→top). Ngoài 1..6 → ArgumentError.
  static Que resolve(Que goc, int haoDong, List<Que> all64) {
    if (haoDong < 1 || haoDong > 6) {
      throw ArgumentError.value(haoDong, 'haoDong', 'hào động phải 1..6');
    }
    final chars = goc.binary.split('');
    chars[haoDong - 1] = chars[haoDong - 1] == '1' ? '0' : '1';
    final binaryBien = chars.join();
    final kwBien = kingWenByBinary[binaryBien];
    if (kwBien == null) {
      throw StateError('binary biến $binaryBien không có trong map');
    }
    return all64.firstWhere(
      (q) => q.kingWen == kwBien,
      orElse: () => throw StateError('King Wen $kwBien không có trong 64 quẻ'),
    );
  }
}
