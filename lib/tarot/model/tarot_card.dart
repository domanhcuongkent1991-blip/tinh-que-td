/// Model Tarot — 78 lá, bộ bài.
///
/// Ownership: `lib/tarot/` là nguồn duy nhất cho mọi thứ liên quan tarot.
/// Nghĩa lá nằm ở `assets/data/tarot/laconthe_78_vi.json` (tự viết).
/// Bộ hình nằm ở `assets/tarot/decks/<deckId>/` — mỗi bộ có manifest riêng,
/// nghĩa lá KHÔNG nằm trong manifest (xem docs/superpowers/specs/2026-12-02-tarot-deck-spec.md).
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Một lá bài — dữ liệu nghĩa (không phụ thuộc bộ hình).
class TarotCard {
  const TarotCard({
    required this.id,
    required this.ten,
    required this.nhom,
    required this.so,
    required this.tuKhoa,
    required this.thuan,
    required this.nguoc,
    required this.yDien,
  });

  /// 0..77 — khóa ổn định, giống hệt với `id` trong manifest của bộ bài.
  final int id;
  final String ten;

  /// 'Trọng' | 'Gậy' | 'Chén' | 'Kiếm' | 'Đồng Tiền'
  final String nhom;

  /// Thứ tự trong nhóm: 0..21 cho Trọng, 1..14 cho nhóm phụ.
  final int so;

  final List<String> tuKhoa;

  /// Nghĩa khi lá thuận (dựng).
  final String thuan;

  /// Nghĩa khi lá ngược (ngược).
  final String nguoc;

  /// Gợi ý ngắn gọn một dòng.
  final String yDien;

  /// Nghĩa theo chiều lá.
  String nghia(bool nguocLa) => nguocLa ? nguoc : thuan;

  factory TarotCard.fromJson(Map<String, dynamic> j) => TarotCard(
        id: j['id'] as int,
        ten: j['ten'] as String,
        nhom: j['nhom'] as String,
        so: j['so'] as int,
        tuKhoa: [for (final k in (j['tuKhoa'] as List? ?? const [])) k as String],
        thuan: j['thuan'] as String,
        nguoc: j['nguoc'] as String,
        yDien: j['yDien'] as String? ?? '',
      );
}

/// Một lá bài trong bộ: nghĩa (từ [TarotCard]) + đường dẫn ảnh (theo bộ).
class TarotCardInDeck {
  const TarotCardInDeck({required this.card, required this.file});

  final TarotCard card;

  /// Đường dẫn asset tương đối trong thư mục bộ, ví dụ `cards/00_the_fool.webp`.
  final String file;
}

/// Metadata của một bộ bài.
class TarotDeck {
  const TarotDeck({
    required this.id,
    required this.ten,
    required this.tacGia,
    required this.nguon,
    required this.license,
    required this.tieuLe,
    required this.anhLung,
    required this.kichThuocRong,
    required this.kichThuocCao,
    required this.cards,
    required this.isBundled,
    this.thuMucGoc,
  });

  /// Định danh bộ, ví dụ `rws_1910`. Là khoá lưu lựa chọn của người dùng.
  final String id;
  final String ten;
  final String tacGia;
  final String nguon;
  final String license;

  /// Ghi chú bắt buộc hiển thị kèm bộ (giấy phép, nguồn).
  final String tieuLe;

  /// Đường dẫn ảnh mặt lưng, ví dụ `back.webp`.
  final String anhLung;

  /// Kích thước ảnh của bộ (rộng × cao, px).
  final int kichThuocRong;
  final int kichThuocCao;

  /// 78 lá theo thứ tự id 0..77.
  final List<TarotCardInDeck> cards;

  /// true = bộ đóng gói sẵn trong APK; false = bộ người dùng thêm vào.
  final bool isBundled;

  /// Thư mục gốc của bộ trên hệ thống file — chỉ có với bộ người dùng thêm.
  /// null với bộ đóng gói sẵn (dùng asset path).
  final String? thuMucGoc;

  /// Đường dẫn asset đầy đủ của 1 lá (chỉ dùng cho bộ đóng gói sẵn).
  String assetPath(String file) => 'assets/tarot/decks/$id/$file';

  /// Đường dẫn asset của ảnh mặt lưng (chỉ dùng cho bộ đóng gói sẵn).
  String get assetBack => assetPath(anhLung);

  /// Đường dẫn tuyệt đối trên hệ thống file của 1 lá (bộ người dùng thêm).
  String filePath(String file) => '$thuMucGoc/$file';

  /// Đường dẫn tuyệt đối của ảnh mặt lưng (bộ người dùng thêm).
  String get fileBack => filePath(anhLung);
}

/// Bộ bài mặc định đóng gói sẵn trong APK.
const String kDeckMacDinh = 'rws_1910';

/// Nạp nghĩa 78 lá (tự viết) — nạp 1 lần, cache lại.
class TarotCardRepository {
  TarotCardRepository._();

  static final TarotCardRepository instance = TarotCardRepository._();

  List<TarotCard>? _cache;

  Future<List<TarotCard>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/data/tarot/laconthe_78_vi.json');
    final list = (jsonDecode(raw) as List)
        .cast<Map<String, dynamic>>()
        .map(TarotCard.fromJson)
        .toList(growable: false)
      ..sort((a, b) => a.id.compareTo(b.id));
    _cache = list;
    return list;
  }

  /// Bản đồ id → lá (đã nạp).
  Future<Map<int, TarotCard>> loadIndexed() async {
    final list = await load();
    return {for (final c in list) c.id: c};
  }
}
