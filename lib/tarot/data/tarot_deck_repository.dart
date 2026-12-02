/// Nạp danh sách bộ bài tarot.
///
/// - Bộ đóng gói sẵn trong APK: đọc manifest từ `assets/tarot/decks/<id>/manifest.json`.
/// - Bộ người dùng thêm: đọc manifest từ thư mục app storage
///   (`<app docs>/tarot/decks/<id>/manifest.json`).
///
/// Nghĩa 78 lá luôn lấy từ [TarotCardRepository] — không phụ thuộc bộ hình.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../model/tarot_card.dart';

class TarotDeckRepository {
  TarotDeckRepository._();

  static final TarotDeckRepository instance = TarotDeckRepository._();

  List<TarotDeck>? _cache;

  /// Danh sách bộ bài, bộ mặc định luôn ở đầu.
  Future<List<TarotDeck>> load({bool force = false}) async {
    if (!force && _cache != null) return _cache!;
    final cards = await TarotCardRepository.instance.loadIndexed();

    final decks = <TarotDeck>[];

    // 1) Bộ đóng gói sẵn.
    final bundled = await _readBundled(kDeckMacDinh, cards);
    if (bundled != null) decks.add(bundled);

    // 2) Các bộ người dùng thêm trong app storage.
    try {
      decks.addAll(await _readUserDecks(cards));
    } catch (_) {
      // Storage không đọc được (VD: desktop chạy unit test) — bỏ qua, không
      // làm hỏng việc nạp bộ mặc định.
    }

    _cache = decks;
    return decks;
  }

  Future<TarotDeck?> _readBundled(String deckId, Map<int, TarotCard> cards) async {
    final path = 'assets/tarot/decks/$deckId/manifest.json';
    try {
      final raw = await rootBundle.loadString(path);
      return _parse(raw, deckId, cards, isBundled: true);
    } catch (_) {
      return null;
    }
  }

  Future<List<TarotDeck>> _readUserDecks(Map<int, TarotCard> cards) async {
    final root = await _userDeckRoot();
    if (root == null || !await root.exists()) return const [];

    final out = <TarotDeck>[];
    for (final entry in root.listSync()) {
      if (entry is! Directory) continue;
      final manifest = File('${entry.path}/manifest.json');
      if (!await manifest.exists()) continue;
      try {
        final raw = await manifest.readAsString();
        final deck = _parse(raw, entry.path.split(Platform.pathSeparator).last, cards,
            isBundled: false, thuMucGoc: entry.path);
        if (deck != null) out.add(deck);
      } catch (_) {
        // Bộ hỏng — bỏ qua, không chặn các bộ còn lại.
      }
    }
    out.sort((a, b) => a.ten.compareTo(b.ten));
    return out;
  }

  /// Thư mục chứa bộ bài do người dùng thêm.
  Future<Directory?> _userDeckRoot() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/tarot/decks');
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    } catch (_) {
      return null;
    }
  }

  TarotDeck? _parse(
    String raw,
    String deckId,
    Map<int, TarotCard> cards, {
    required bool isBundled,
    String? thuMucGoc,
  }) {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return null;

    final size = (j['kichThuoc'] as Map?) ?? const {};
    final entries = (j['la'] as List?) ?? const [];

    final built = <TarotCardInDeck>[];
    for (final e in entries) {
      if (e is! Map) continue;
      final id = e['id'] as int?;
      final file = e['file'] as String?;
      if (id == null || file == null) continue;
      final card = cards[id];
      if (card == null) continue;
      // Bộ do người dùng thêm: bỏ qua lá mà file ảnh không tồn tại, thay vì
      // hiển thị ô ảnh lỗi. Bộ đóng gói sẵn thì file luôn có trong APK.
      if (!isBundled && thuMucGoc != null) {
        if (!File('$thuMucGoc/$file').existsSync()) continue;
      }
      built.add(TarotCardInDeck(card: card, file: file));
    }
    if (built.isEmpty) return null;

    return TarotDeck(
      id: j['id'] as String? ?? deckId,
      ten: j['ten'] as String? ?? deckId,
      tacGia: j['tacGia'] as String? ?? '',
      nguon: j['nguon'] as String? ?? '',
      license: j['license'] as String? ?? '',
      tieuLe: j['tieuLe'] as String? ?? '',
      anhLung: j['anhLung'] as String? ?? 'back.webp',
      kichThuocRong: size['rong'] as int? ?? 0,
      kichThuocCao: size['cao'] as int? ?? 0,
      cards: built,
      isBundled: isBundled,
      thuMucGoc: thuMucGoc,
    );
  }

  /// Xoá cache để nạp lại (dùng sau khi người dùng thêm bộ mới).
  void invalidate() => _cache = null;
}
