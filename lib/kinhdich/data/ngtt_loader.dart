import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'package:tinhque/kinhdich/model/ngtt_que.dart';

/// Nạp nội dung Ngô Tất Tố của 1 quẻ từ asset JSON.
///
/// Sinh bởi `tools/build_ngtt_data.py` → `assets/data/kinh_dich/ngtt/`.
/// Lỗi load trả `null` (không làm app crash) — giống `LapXuanLoader.load()`.
class NgttLoader {
  NgttLoader._();

  static const String _dir = 'assets/data/kinh_dich/ngtt';

  static final Map<int, NgttQue> _cache = {};

  static Future<NgttQue?> load(int kingWen) async {
    if (_cache.containsKey(kingWen)) return _cache[kingWen];
    try {
      final path = '$_dir/que_${kingWen.toString().padLeft(2, '0')}.json';
      final raw = await rootBundle.loadString(path);
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final que = NgttQue.fromJson(j);
      _cache[kingWen] = que;
      return que;
    } catch (_) {
      return null;
    }
  }
}
