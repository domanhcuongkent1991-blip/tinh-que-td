import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Nạp map mốc Lập Xuân (tiết khí kinh độ 315) theo năm dương.
///
/// Sinh từ `data_sources/nhatnguyet_moc_tiet_khi.csv` bởi
/// `tools/build_lap_xuan_data.py` — KHÔNG sửa tay.
class LapXuanLoader {
  LapXuanLoader._();

  static const _assetPath = 'assets/data/kinh_dich/lap_xuan_map.json';

  static Map<int, DateTime>? _cached;

  /// Map {năm → thời điểm Lập Xuân}. Null nếu asset lỗi → caller fallback.
  static Future<Map<int, DateTime>?> load() async {
    if (_cached != null) return _cached;
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _cached = {
        for (final e in map.entries)
          int.parse(e.key): DateTime.parse(e.value as String),
      };
    } catch (_) {
      _cached = null;
    }
    return _cached;
  }
}
