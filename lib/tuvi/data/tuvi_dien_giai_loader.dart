import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Nền diễn giải offline đợt 1 (nhatnguyet/ziwei-knowledge — CC BY-NC 4.0):
/// asset `assets/data/tuvi/dien_giai.json` do
/// `tools/build_tuvi_dien_giai.py` sinh.
///
/// Key tra cứu (mã Latin của dataset):
/// - `m`: nghĩa sao tại chi — `star|branch|palace` (vd `zi-wei|zi|life`)
/// - `s`: nghĩa nền từng sao (đợt 1 rỗng)
/// - `sao`: map tên tiếng Việt → key Latin (vd `Tử Vi` → `zi-wei`)
class TuViDienGiaiLoader {
  TuViDienGiaiLoader(String raw) : _data = jsonDecode(raw) as Map<String, dynamic>;

  final Map<String, dynamic> _data;

  /// Nghĩa của một chính tinh tại chi + tên cung định danh (mã Latin dataset:
  /// life/siblings/spouse/children/wealth/health/travel/friends/career/property/
  /// fortune/parents).
  String? taiCung(String saoKey, String branch, String palace) =>
      (_data['m'] as Map<String, dynamic>)[saoKey + '|' + branch + '|' + palace]
          as String?;

  /// Nghĩa nền của sao (đợt 1 thường rỗng).
  String? nenSao(String saoKey) =>
      (_data['s'] as Map<String, dynamic>)[saoKey] as String?;

  /// Tên tiếng Việt → key Latin; không rõ → null.
  String? saoKey(String tenVi) =>
      (_data['sao'] as Map<String, dynamic>)[tenVi] as String?;

  /// Tra giải tiện dụng cho UI: tên sao tiếng Việt + chi index (0=Tý…11=Hợi)
  /// + tên cung định danh tiếng Việt → text nghĩa (null nếu thiếu).
  String? giaiCho(String tenSaoVi, int chiIndex, String tenCungVi) {
    final sao = saoKey(tenSaoVi);
    if (sao == null) return null;
    const branch = [
      'zi', 'chou', 'yin', 'mao', 'chen', 'si', 'wu', 'wei', 'shen', 'you',
      'xu', 'hai'
    ];
    const palace = {
      'Mệnh': 'life', 'Huynh Đệ': 'siblings', 'Phu Thê': 'spouse',
      'Tử Tức': 'children', 'Tài Bạch': 'wealth', 'Tật Ách': 'health',
      'Thiên Di': 'travel', 'Nô Bộc': 'friends', 'Quan Lộc': 'career',
      'Điền Trạch': 'property', 'Phúc Đức': 'fortune', 'Phụ Mẫu': 'parents',
    };
    final p = palace[tenCungVi];
    if (p == null) return null;
    return taiCung(sao, branch[chiIndex], p);
  }

  static Future<TuViDienGiaiLoader> tai() async => TuViDienGiaiLoader(
      await rootBundle.loadString('assets/data/tuvi/dien_giai.json'));
}
