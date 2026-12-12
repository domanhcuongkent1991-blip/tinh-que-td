/// Nạp danh sách bộ bài tarot.
///
/// - Bộ đóng gói sẵn trong APK: đọc manifest từ `assets/tarot/decks/<id>/manifest.json`.
/// - Bộ người dùng thêm: đọc manifest từ thư mục external files của app
///   (`Android/data/<package>/files/tarot/decks/<id>/manifest.json`,
///   người dùng chép vào được bằng trình quản lý file); không có external
///   thì rơi về app documents.
///
/// Nghĩa lá:
/// - Mặc định lấy từ [TarotCardRepository] (nghĩa chung).
/// - Bộ khai báo `nghiaFile` trong manifest → đọc file nghĩa riêng của bộ,
///   ghép theo `id`; lá nào thiếu trong file riêng thì rơi về nghĩa chung.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../model/tarot_card.dart';

/// Lọc [them] bỏ bộ trùng id với [daCo] hoặc trùng id trong chính [them]
/// — giữ bản đầu tiên (mục nhỏ 16). Hàm thuần để test được.
List<TarotDeck> locBoTrungId(List<TarotDeck> daCo, List<TarotDeck> them) {
  final ids = {for (final d in daCo) d.id};
  final out = <TarotDeck>[];
  for (final d in them) {
    if (ids.add(d.id)) out.add(d);
  }
  return out;
}

class TarotDeckRepository {
  TarotDeckRepository._();

  static final TarotDeckRepository instance = TarotDeckRepository._();

  List<TarotDeck>? _cache;

  /// Bộ đóng gói sẵn không bao giờ đổi trong một phiên app — cache riêng
  /// để nạp lại chỉ phải đọc bộ người dùng thêm.
  List<TarotDeck>? _bundledCache;

  /// Danh sách bộ bài, bộ mặc định luôn ở đầu.
  Future<List<TarotDeck>> load({bool force = false}) async {
    if (!force && _cache != null) return _cache!;
    final cards = await TarotCardRepository.instance.loadIndexed();

    // 1+2) Bộ đóng gói sẵn + bổ sung (Sơ Khai, Hàng Trống Thăng Long, Con đường Tơ lụa) — đọc 1 lần.
    var bundled = _bundledCache;
    if (bundled == null) {
      bundled = <TarotDeck>[];
      final macDinh = await _readBundled(kDeckMacDinh, cards);
      if (macDinh != null) bundled.add(macDinh);
      for (final deckId in kDeckDongGoiBosung) {
        final extra = await _readBundled(deckId, cards);
        if (extra != null) bundled.add(extra);
      }
      _bundledCache = bundled;
    }
    final decks = <TarotDeck>[...bundled];

    // 3) Các bộ người dùng thêm trong app storage. Bộ tự thêm trùng id
    // với bộ đóng gói (hoặc trùng nhau) bị loại: cùng id phải cho cùng
    // một bộ ở mọi màn (mục nhỏ 16).
    try {
      decks.addAll(locBoTrungId(decks, await _readUserDecks(cards)));
    } catch (_) {
      // Storage không đọc được (VD: desktop chạy unit test) — bỏ qua, không
      // làm hỏng việc nạp bộ mặc định.
    }

    _cache = decks;
    return decks;
  }

  Future<TarotDeck?> _readBundled(
    String deckId,
    Map<int, TarotCard> cards,
  ) async {
    final path = 'assets/tarot/decks/$deckId/manifest.json';
    try {
      final raw = await rootBundle.loadString(path);
      return await _parse(
        raw,
        deckId,
        cards,
        isBundled: true,
        nghiaAssetPrefix: 'assets/tarot/decks/$deckId/',
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<TarotDeck>> _readUserDecks(Map<int, TarotCard> cards) async {
    final root = await _userDeckRoot();
    if (root == null || !root.existsSync()) return const [];

    final out = <TarotDeck>[];
    for (final entry in root.listSync()) {
      if (entry is! Directory) continue;
      final manifest = File('${entry.path}/manifest.json');
      if (!manifest.existsSync()) continue;
      try {
        final raw = manifest.readAsStringSync();
        final deck = await _parse(
          raw,
          entry.path.split(Platform.pathSeparator).last,
          cards,
          isBundled: false,
          thuMucGoc: entry.path,
        );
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
    Directory? base;
    try {
      base = await getExternalStorageDirectory();
    } catch (_) {
      base = null; // nền tảng không có external storage
    }
    try {
      base ??= await getApplicationDocumentsDirectory();
      final dir = Directory('${base.path}/tarot/decks');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      return dir;
    } catch (_) {
      return null;
    }
  }

  /// Đường dẫn thật của thư mục bộ bài tự thêm — để hướng dẫn hiển thị
  /// đúng chỗ code đọc (null nếu không xác định được).
  Future<String?> userDeckRootPath() async => (await _userDeckRoot())?.path;

  /// Đọc file nghĩa riêng của bộ; trả map id → dữ liệu nghĩa.
  ///
  /// [nghiaAssetPrefix] khác null = bộ đóng gói (đọc qua rootBundle),
  /// null = bộ user thêm (đọc từ [thuMucGoc]).
  Future<Map<int, Map<String, dynamic>>> _readMeanings(
    String nghiaFile, {
    String? nghiaAssetPrefix,
    String? thuMucGoc,
  }) async {
    try {
      String raw;
      if (nghiaAssetPrefix != null) {
        raw = await rootBundle.loadString('$nghiaAssetPrefix$nghiaFile');
      } else if (thuMucGoc != null) {
        final f = File('$thuMucGoc/$nghiaFile');
        if (!f.existsSync()) return const {};
        raw = f.readAsStringSync();
      } else {
        return const {};
      }
      final j = jsonDecode(raw);
      if (j is! Map<String, dynamic>) return const {};
      final la = (j['la'] as List?) ?? const [];
      final out = <int, Map<String, dynamic>>{};
      for (final e in la) {
        if (e is! Map) continue;
        final id = e['id'] as int?;
        if (id == null) continue;
        out[id] = Map<String, dynamic>.from(e);
      }
      return out;
    } catch (_) {
      // File nghĩa lỗi → rơi về nghĩa chung cho cả bộ.
      return const {};
    }
  }

  Future<TarotDeck?> _parse(
    String raw,
    String deckId,
    Map<int, TarotCard> cards, {
    required bool isBundled,
    String? thuMucGoc,
    String? nghiaAssetPrefix,
  }) async {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return null;

    final size = (j['kichThuoc'] as Map?) ?? const {};
    final entries = (j['la'] as List?) ?? const [];
    final nghiaFile = j['nghiaFile'] as String?;

    // Nghĩa riêng của bộ (nếu có) — lá thiếu sẽ fallback nghĩa chung.
    final nghiaRieng = nghiaFile == null
        ? const <int, Map<String, dynamic>>{}
        : await _readMeanings(
            nghiaFile,
            nghiaAssetPrefix: nghiaAssetPrefix,
            thuMucGoc: thuMucGoc,
          );

    final built = <TarotCardInDeck>[];
    for (final e in entries) {
      if (e is! Map) continue;
      final id = e['id'] as int?;
      final file = e['file'] as String?;
      if (id == null || file == null) continue;
      final cardChung = cards[id];
      if (cardChung == null) continue;
      // Bộ do người dùng thêm: bỏ qua lá mà file ảnh không tồn tại, thay vì
      // hiển thị ô ảnh lỗi. Bộ đóng gói sẵn thì file luôn có trong APK.
      if (!isBundled && thuMucGoc != null) {
        if (!File('$thuMucGoc/$file').existsSync()) continue;
      }
      final nghia = nghiaRieng[id];
      final card = nghia == null
          ? cardChung
          : TarotCard(
              id: cardChung.id,
              ten: (nghia['ten'] as String?) ?? cardChung.ten,
              nhom: (nghia['nhom'] as String?) ?? cardChung.nhom,
              so: (nghia['so'] as int?) ?? cardChung.so,
              tuKhoa: nghia['tuKhoa'] is List
                  ? [for (final k in nghia['tuKhoa'] as List) k as String]
                  : cardChung.tuKhoa,
              thuan: (nghia['thuan'] as String?) ?? cardChung.thuan,
              nguoc: (nghia['nguoc'] as String?) ?? cardChung.nguoc,
              yDien: (nghia['yDien'] as String?) ?? cardChung.yDien,
              tinhYeu: nghia['tinhYeu'] as String?,
              suNghiep: nghia['suNghiep'] as String?,
            );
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
      nghiaFile: nghiaFile,
    );
  }

  /// Xoá cache để nạp lại (dùng sau khi người dùng thêm bộ mới).
  void invalidate() => _cache = null;
}
