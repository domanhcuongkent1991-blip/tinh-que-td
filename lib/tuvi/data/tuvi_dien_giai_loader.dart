import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Nền diễn giải offline đợt 1 (nhatnguyet/ziwei-knowledge — CC BY-NC 4.0):
/// asset `assets/data/tuvi/dien_giai.json` do
/// `tools/build_tuvi_dien_giai.py` sinh.
///
/// Key tra cứu (mã Latin của dataset):
/// - `m`: nghĩa sao tại chi — `star|branch|palace` (vd `zi-wei|zi|life`)
/// - `s`: nghĩa nền từng sao (rỗng — dataset không có text diễn giải
///   tiếng Việt cho sao phụ/tạp diệu, kiểm chứng 09/12/2026)
/// - `an`: cách an sao (placement) của 11 sao phụ, cùng nguồn CC BY-NC
/// - `phu`: diễn giải tự biên soạn của Tinh Quẻ cho đủ 93 mục app an
///   được (14 phụ tinh chính, 29 tạp diệu, 12 sao tự an, 36 sao vòng
///   Tràng Sinh/Bác Sỹ/Thái Tuế, Tuần, Triệt), tách khỏi dữ liệu
///   CC BY-NC; nguồn ghi ở `nguonPhu`
/// - `sao`: map tên tiếng Việt → key Latin (vd `Tử Vi` → `zi-wei`)
class TuViDienGiaiLoader {
  TuViDienGiaiLoader(String raw)
      : _data = _asMap(jsonDecode(raw));

  final Map<String, dynamic> _data;

  static Map<String, dynamic> _asMap(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : const {};

  Map<String, dynamic> _muc(String key) => _asMap(_data[key]);

  /// Nghĩa của một chính tinh tại chi + tên cung định danh (mã Latin dataset:
  /// life/siblings/spouse/children/wealth/health/travel/friends/career/property/
  /// fortune/parents).
  String? taiCung(String saoKey, String branch, String palace) =>
      _muc('m')['$saoKey|$branch|$palace'] as String?;

  /// Nghĩa nền của sao (đợt 1 thường rỗng).
  String? nenSao(String saoKey) =>
      _muc('s')[saoKey] as String?;

  /// Diễn giải tự biên soạn theo tên tiếng Việt cho sao phụ, tạp diệu,
  /// sao vòng, Tuần/Triệt (đủ 93 mục app an được; tên lạ → null).
  String? dienGiaiPhu(String tenVi) {
    final sao = saoKey(tenVi);
    if (sao == null) return null;
    return _muc('phu')[sao] as String?;
  }

  /// Nguồn diễn giải sao phụ tự biên soạn (ghi trong asset).
  String? get nguonPhu => _data['nguonPhu'] as String?;

  /// Cách an sao theo tên tiếng Việt (chỉ 11 sao phụ có trong dataset).
  String? cachAnSao(String tenVi) {
    final sao = saoKey(tenVi);
    if (sao == null) return null;
    return _muc('an')[sao] as String?;
  }

  /// Tên tiếng Việt → key Latin; không rõ → null.
  String? saoKey(String tenVi) =>
      _muc('sao')[tenVi] as String?;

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
    // Chính tinh: nghĩa tại cung (CC BY-NC). Sao phụ/tạp diệu/sao vòng/
    // Tuần/Triệt: diễn giải tự biên soạn theo sao — chi tiết cung hiện
    // qua cùng đường này, không cần sửa UI lá số.
    return taiCung(sao, branch[chiIndex], p) ?? dienGiaiPhu(tenSaoVi);
  }

  static Future<TuViDienGiaiLoader>? _cache;

  /// Nạp nền diễn giải — cache một lần cho cả phiên app.
  ///
  /// Lỗi nạp thì xóa cache để lần gọi sau thử lại, và lỗi được ném ra
  /// cho nơi gọi hiển thị thông báo (không nuốt im lặng).
  /// [docAsset] chỉ để test đếm số lần đọc asset.
  static Future<TuViDienGiaiLoader> tai({
    Future<String> Function()? docAsset,
  }) {
    return _cache ??= () async {
      try {
        final raw = await (docAsset ??
            () => rootBundle.loadString('assets/data/tuvi/dien_giai.json'))();
        return TuViDienGiaiLoader(raw);
      } catch (_) {
        _cache = null;
        rethrow;
      }
    }();
  }

  /// Xóa cache — chỉ dùng trong test.
  static void xoaCacheChoTest() => _cache = null;
}
