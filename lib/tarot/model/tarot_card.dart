/// Model Tarot — 78 lá, bộ bài.
///
/// Ownership: `lib/tarot/` là nguồn duy nhất cho mọi thứ liên quan tarot.
///
/// Nghĩa lá có 2 tầng:
/// - Nghĩa chung `assets/data/tarot/laconthe_78_vi.json` (fallback cho mọi bộ).
/// - Nghĩa riêng của bộ: file do manifest trỏ tới qua `nghiaFile`.
///   Bộ không khai báo `nghiaFile` (như RWS 1910) dùng nghĩa chung.
/// Bộ hình nằm ở `assets/tarot/decks/<deckId>/` — xem
/// docs/superpowers/specs/2026-12-02-tarot-nghia-theo-bo.md.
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
    this.tinhYeu,
    this.suNghiep,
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

  /// Góc nhìn tình yêu — chỉ có ở bộ có nghĩa riêng đầy đủ (Sơ Khai, Hàng Trống Thăng Long, Con đường Tơ lụa).
  final String? tinhYeu;

  /// Góc nhìn sự nghiệp — chỉ có ở bộ có nghĩa riêng đầy đủ (Sơ Khai, Hàng Trống Thăng Long, Con đường Tơ lụa).
  final String? suNghiep;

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
    tinhYeu: j['tinhYeu'] as String?,
    suNghiep: j['suNghiep'] as String?,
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
    this.nghiaFile,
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

  /// Tên file nghĩa riêng của bộ (nằm cạnh manifest), ví dụ `meanings.json`.
  /// null = bộ dùng nghĩa chung `assets/data/tarot/laconthe_78_vi.json`.
  final String? nghiaFile;

  /// Tác giả hiện trên thẻ bộ bài. MT-07: nhãn "Ảnh do AI tạo" không
  /// hiện trên thẻ (trước đây lặp ở cả dòng tác giả lẫn nhãn giấy phép);
  /// ghi công nguồn gốc vẫn giữ trong manifest và màn Credits.
  String get tacGiaHienThi => _anNhanAiTao(tacGia);

  /// Giấy phép hiện trên thẻ bộ bài; cùng quy tắc MT-07 như trên.
  String get licenseHienThi => _anNhanAiTao(license);

  static String _anNhanAiTao(String giaTri) =>
      giaTri.trim().toLowerCase() == 'ảnh do ai tạo' ? '' : giaTri;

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

/// Các bộ đóng gói bổ sung (ngoài bộ mặc định) — mỗi id phải có
/// `assets/tarot/decks/<id>/manifest.json` và được khai báo trong pubspec.
const List<String> kDeckDongGoiBosung = [
  'so_khai',
  'hang_trong_thang_long',
  'silk_road_tarot',
];

/// Nạp nghĩa 78 lá (tự viết) — nạp 1 lần, cache lại.
class TarotCardRepository {
  TarotCardRepository._();

  static final TarotCardRepository instance = TarotCardRepository._();

  List<TarotCard>? _cache;

  Future<List<TarotCard>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(
      'assets/data/tarot/laconthe_78_vi.json',
    );
    final list =
        (jsonDecode(raw) as List)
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
