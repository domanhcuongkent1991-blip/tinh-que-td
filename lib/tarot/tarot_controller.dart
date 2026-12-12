/// State tarot: bộ bài đang dùng + lá đã rút.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/history/history_provider.dart';
import 'data/tarot_deck_preference.dart';
import 'data/tarot_deck_repository.dart';
import 'model/tarot_card.dart';
import 'model/tarot_history.dart';
import 'model/tarot_spread.dart';

/// Nguồn ngẫu nhiên dùng chung cho việc rút bài.
final _random = Random();

/// Số lá tối đa cho một lần rút — chặn nhập số lớn làm render cả bộ 78 lá.
const int kSoLaToiDa = 10;

/// Phân tích số lá người dùng nhập tay (mục nhỏ 14): trống/chữ/≤0 trả
/// null để UI báo lỗi thay vì lặng lẽ kẹp thành 3 hoặc 1. Số > trần vẫn
/// trả nguyên giá trị để UI báo rõ số thực rút.
int? phanTichSoLaNhap(String text) {
  final so = int.tryParse(text.trim());
  if (so == null || so < 1) return null;
  return so;
}

/// Có rút lá ngược hay không.
///
/// Chủ nhân chốt 2026-12-02: **tất cả lá đều xuôi**. Giữ cờ để sau này có thể
/// bật lại lá ngược (nghĩa `nguoc` vẫn có sẵn cho cả 78 lá).
const bool kRutLaNguoc = false;

/// Rút [soLa] lá không trùng từ [pool] — hàm thuần để test được.
///
/// Số lá được kẹp vào `1..min(kSoLaToiDa, pool.length)`.
List<LaDaRut> rutBai(
  List<TarotCardInDeck> pool, {
  required int soLa,
  required String deckId,
  Random? random,
  TraiBai? traiBai,
}) {
  if (pool.isEmpty) return const [];
  final rnd = random ?? _random;
  final shuffled = List<TarotCardInDeck>.from(pool)..shuffle(rnd);
  final toiDa = kSoLaToiDa < shuffled.length ? kSoLaToiDa : shuffled.length;
  final take = (traiBai?.soLa ?? soLa).clamp(1, toiDa);
  final daRut = shuffled.take(take).toList();
  return [
    for (var i = 0; i < daRut.length; i++)
      LaDaRut(
        card: daRut[i].card,
        file: daRut[i].file,
        deckId: deckId,
        nguocLa: kRutLaNguoc && rnd.nextBool(),
        spreadId: traiBai?.id,
        viTriIndex: traiBai == null ? null : i,
      ),
  ];
}

/// Trộn lại tập lá hiện có (giữ nguyên lá, đổi thứ tự + chiều) — hàm thuần.
List<LaDaRut> tronLai(List<LaDaRut> hienTai, {Random? random}) {
  final rnd = random ?? _random;
  final next = [...hienTai]..shuffle(rnd);
  // Vị trí thuộc về ô trong trải, không thuộc lá: trộn lại thì lá nào
  // rơi vào ô nào mang vị trí của ô đó.
  return [
    for (var i = 0; i < next.length; i++)
      LaDaRut(
        card: next[i].card,
        file: next[i].file,
        deckId: next[i].deckId,
        nguocLa: kRutLaNguoc && rnd.nextBool(),
        spreadId: next[i].spreadId,
        viTriIndex: next[i].spreadId == null ? null : i,
      ),
  ];
}

/// Danh sách bộ bài (bộ mặc định + bộ người dùng thêm).
final tarotDecksProvider = FutureProvider<List<TarotDeck>>((ref) async {
  return TarotDeckRepository.instance.load();
});

/// Bộ bài đang chọn. Đổi bộ không đổi ảnh/nghĩa của lá đã rút (xem [LaDaRut.deckId]).
class TarotDeckController extends AsyncNotifier<TarotDeck?> {
  @override
  Future<TarotDeck?> build() async {
    final decks = await TarotDeckRepository.instance.load();
    if (decks.isEmpty) return null;

    final saved = await TarotDeckPreference.load();
    if (saved != null) {
      for (final d in decks) {
        if (d.id == saved) return d;
      }
    }
    // Không có lựa chọn hợp lệ → bộ mặc định (đã ở đầu danh sách).
    return decks.first;
  }

  /// Chọn bộ khác và lưu lại.
  Future<void> select(String deckId) async {
    final decks = await TarotDeckRepository.instance.load();
    TarotDeck? target;
    for (final d in decks) {
      if (d.id == deckId) {
        target = d;
        break;
      }
    }
    if (target == null) return;
    await TarotDeckPreference.save(deckId);
    state = AsyncData<TarotDeck?>(target);
  }
}

final tarotDeckProvider =
    AsyncNotifierProvider<TarotDeckController, TarotDeck?>(
      TarotDeckController.new,
    );

/// Một lá đã rút (kèm chiều ngược hay không).
class LaDaRut {
  const LaDaRut({
    required this.card,
    required this.file,
    required this.deckId,
    required this.nguocLa,
    this.spreadId,
    this.viTriIndex,
  });

  final TarotCard card;
  final String file;

  /// Bộ bài gốc lúc rút — ảnh/nghĩa luôn vẽ theo bộ này, kể cả khi
  /// người dùng đổi bộ đang chọn sau khi rút.
  final String deckId;
  final bool nguocLa;

  /// Trải bài của lần rút này; null = rút tự do không vị trí.
  final String? spreadId;

  /// Chỉ số vị trí trong trải (0-based); null khi rút tự do.
  final int? viTriIndex;

  /// Vị trí trải bài của lá này, nếu có.
  ViTriTraiBai? get viTri {
    final trai = traiBaiTheoId(spreadId);
    final i = viTriIndex;
    if (trai == null || i == null || i < 0 || i >= trai.viTri.length) {
      return null;
    }
    return trai.viTri[i];
  }
}

/// State rút bài.
class TarotDrawController extends Notifier<List<LaDaRut>> {
  /// Id bản ghi lịch sử của lượt rút hiện tại (null = chưa lưu).
  int? _lastHistoryId;
  int? get lastHistoryId => _lastHistoryId;

  /// Lượt lưu đang chạy — lật lá rồi bấm AI ngay (hoặc bấm đúp)
  /// dùng chung một Future, không insert hai bản ghi (S11).
  Future<int?>? _luuDangChay;

  /// Lượt rút của [_luuDangChay] — trộn/rút lượt mới giữa chừng
  /// thì lưu lượt mới xếp hàng sau, không trả id lượt cũ.
  int? _luuLuot;

  /// Thế hệ lượt rút: rút/trộn/xóa tăng lên; lưu của lượt cũ xong
  /// muộn không được gán id sang lượt mới.
  int _luot = 0;

  @override
  List<LaDaRut> build() => const [];

  /// Rút n lá ngẫu nhiên từ bộ đang chọn, không trùng lặp.
  Future<void> draw(int soLa) async {
    final deck = await ref.read(tarotDeckProvider.future);
    if (deck == null || deck.cards.isEmpty) return;
    _luot++;
    _lastHistoryId = null;
    state = rutBai(deck.cards, soLa: soLa, deckId: deck.id);
  }

  /// Rút theo một trải bài có vị trí từ bộ đang chọn, không trùng lặp.
  Future<void> drawSpread(TraiBai traiBai) async {
    final deck = await ref.read(tarotDeckProvider.future);
    if (deck == null || deck.cards.isEmpty) return;
    _luot++;
    _lastHistoryId = null;
    state = rutBai(
      deck.cards,
      soLa: traiBai.soLa,
      deckId: deck.id,
      traiBai: traiBai,
    );
  }

  /// Trộn lại (giữ nguyên tập lá, chỉ đổi chiều + thứ tự).
  void shuffle() {
    // Trộn lại đổi thứ tự lá → lượt rút mới, chưa lưu lịch sử.
    // Trang gọi luuLichSu ngay sau nếu lá đang lật (S10).
    _luot++;
    _lastHistoryId = null;
    state = tronLai(state);
  }

  void clear() {
    _luot++;
    _lastHistoryId = null;
    state = const [];
  }

  /// Lưu lượt rút hiện tại vào lịch sử (gọi khi lật lá).
  ///
  /// Lưu một lần cho mỗi lượt rút — gọi lại trả id cũ, không nhân bản.
  /// Ném lỗi nếu ghi DB hỏng để UI hiện rõ, không nuốt im lặng.
  Future<int?> luuLichSu({String? cauHoi}) {
    if (state.isEmpty) return Future.value(null);
    if (_lastHistoryId != null) return Future.value(_lastHistoryId);
    final dangChay = _luuDangChay;
    if (dangChay != null) {
      if (_luuLuot == _luot) return dangChay;
      return dangChay.then(
        (_) => luuLichSu(cauHoi: cauHoi),
        onError: (_) => luuLichSu(cauHoi: cauHoi),
      );
    }
    _luuLuot = _luot;
    final fut = _luuLichSuThuc(cauHoi: cauHoi);
    _luuDangChay = fut;
    return fut.whenComplete(() {
      if (identical(_luuDangChay, fut)) {
        _luuDangChay = null;
        _luuLuot = null;
      }
    });
  }

  Future<int?> _luuLichSuThuc({String? cauHoi}) async {
    final luotRut = _luot;
    final las = state;
    final decks = await ref.read(tarotDecksProvider.future);
    var deckTen = las.first.deckId;
    for (final d in decks) {
      if (d.id == las.first.deckId) deckTen = d.ten;
    }
    final luot = LuotRutTarot.tuLaDaRut(
      deckTen: deckTen,
      thoiDiem: DateTime.now(),
      las: las,
      cauHoi: cauHoi,
    );
    final repo = await ref.read(historyRepositoryProvider.future);
    final id = await repo.add(
      phanLoai: 'tarot',
      ngayGio: luot.thoiDiem,
      inputJson: luot.inputJson(),
      ketQuaJson: luot.ketQuaJson(),
    );
    // Chỉ gán id cho lượt hiện tại nếu chưa rút/trộn lượt mới.
    if (luotRut == _luot) _lastHistoryId = id;
    ref.invalidate(historyListFamily('tarot'));
    ref.invalidate(historyTrangFamily('tarot'));
    return id;
  }

  /// Ghi diễn giải AI vào đúng bản ghi của lượt rút hiện tại.
  ///
  /// Ném [StateError] nếu chưa có bản ghi hoặc bản ghi đã bị xóa —
  /// không đoán bản ghi khác và không nuốt lỗi.
  Future<void> luuLuanGiaiAI(String noiDung, {String? cauHoi}) =>
      luuLuanGiaiAITheoId(_lastHistoryId, noiDung, cauHoi: cauHoi);

  /// Ghi AI vào ĐÚNG bản ghi [id] đã chụp trước khi gọi model —
  /// dữ liệu đổi/rời màn giữa chừng vẫn lưu đúng chỗ gốc (S13),
  /// bản ghi bị xóa giữa chừng thì ném lỗi rõ (S14).
  Future<void> luuLuanGiaiAITheoId(
    int? id,
    String noiDung, {
    String? cauHoi,
  }) async {
    if (id == null) {
      throw StateError(
        'Lượt rút này chưa có bản ghi lịch sử để lưu luận giải AI.',
      );
    }
    final repo = await ref.read(historyRepositoryProvider.future);
    final e = await repo.getById(id);
    if (e == null) {
      throw StateError('Bản ghi lịch sử không còn tồn tại.');
    }
    final json = Map<String, dynamic>.from(e.ketQuaJson)
      ..['luanGiaiAI'] = noiDung
      ..['cauHoi'] = (cauHoi == null || cauHoi.trim().isEmpty)
          ? e.ketQuaJson['cauHoi']
          : cauHoi.trim();
    final soDong = await repo.updateKetQuaJson(id, json);
    if (soDong == 0) {
      throw StateError(
        'Bản ghi lịch sử đã bị xóa, không lưu được luận giải AI.',
      );
    }
    ref.invalidate(historyListFamily('tarot'));
    ref.invalidate(historyTrangFamily('tarot'));
  }
}

final tarotDrawProvider = NotifierProvider<TarotDrawController, List<LaDaRut>>(
  TarotDrawController.new,
);
