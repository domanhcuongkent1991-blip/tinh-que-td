/// State tarot: bộ bài đang dùng + lá đã rút.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/tarot_deck_preference.dart';
import 'data/tarot_deck_repository.dart';
import 'model/tarot_card.dart';

/// Nguồn ngẫu nhiên dùng chung cho việc rút bài.
final _random = Random();

/// Số lá tối đa cho một lần rút — chặn nhập số lớn làm render cả bộ 78 lá.
const int kSoLaToiDa = 10;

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
  Random? random,
}) {
  if (pool.isEmpty) return const [];
  final rnd = random ?? _random;
  final shuffled = List<TarotCardInDeck>.from(pool)..shuffle(rnd);
  final toiDa = kSoLaToiDa < shuffled.length ? kSoLaToiDa : shuffled.length;
  final take = soLa.clamp(1, toiDa);
  return [
    for (final c in shuffled.take(take))
      LaDaRut(
        card: c.card,
        file: c.file,
        nguocLa: kRutLaNguoc && rnd.nextBool(),
      ),
  ];
}

/// Trộn lại tập lá hiện có (giữ nguyên lá, đổi thứ tự + chiều) — hàm thuần.
List<LaDaRut> tronLai(List<LaDaRut> hienTai, {Random? random}) {
  final rnd = random ?? _random;
  final next = [...hienTai]..shuffle(rnd);
  return [
    for (final l in next)
      LaDaRut(
        card: l.card,
        file: l.file,
        nguocLa: kRutLaNguoc && rnd.nextBool(),
      ),
  ];
}

/// Danh sách bộ bài (bộ mặc định + bộ người dùng thêm).
final tarotDecksProvider = FutureProvider<List<TarotDeck>>((ref) async {
  return TarotDeckRepository.instance.load();
});

/// Bộ bài đang chọn. Đổi bộ chỉ đổi hình, không đổi nghĩa lá.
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
  const LaDaRut({required this.card, required this.file, required this.nguocLa});

  final TarotCard card;
  final String file;
  final bool nguocLa;
}

/// State rút bài.
class TarotDrawController extends Notifier<List<LaDaRut>> {
  @override
  List<LaDaRut> build() => const [];

  /// Rút n lá ngẫu nhiên từ bộ đang chọn, không trùng lặp.
  Future<void> draw(int soLa) async {
    final deck = await ref.read(tarotDeckProvider.future);
    if (deck == null || deck.cards.isEmpty) return;
    state = rutBai(deck.cards, soLa: soLa);
  }

  /// Trộn lại (giữ nguyên tập lá, chỉ đổi chiều + thứ tự).
  void shuffle() => state = tronLai(state);

  void clear() => state = const [];
}

final tarotDrawProvider =
    NotifierProvider<TarotDrawController, List<LaDaRut>>(
  TarotDrawController.new,
);
