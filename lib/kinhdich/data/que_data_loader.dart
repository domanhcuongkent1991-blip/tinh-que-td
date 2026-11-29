import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'package:tinhque/kinhdich/model/que.dart';

/// Nạp asset 64 quẻ (schema lệch sẽ fail nhanh lúc load — Review Focus 5).
class QueDataLoader {
  QueDataLoader._();

  static const _assetPath = 'assets/data/kinh_dich/que_64_vi.json';

  static Future<List<Que>> loadAll() async {
    final raw = await rootBundle.loadString(_assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    final all = [
      for (final e in list) Que.fromJson(e as Map<String, dynamic>),
    ];
    if (all.length != 64) {
      throw StateError('Asset 64 quẻ — thấy ${all.length}');
    }
    return List.unmodifiable(all);
  }
}
