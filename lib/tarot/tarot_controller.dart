/// State tarot: bộ bài đang dùng + lá đã rút.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/tarot_deck_preference.dart';
import 'data/tarot_deck_repository.dart';
import 'model/tarot_card.dart';

/// Nguồn ngẫu nhiên dùng chung cho việc rút bài.
final _random = Random();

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

    final pool = List<TarotCardInDeck>.from(deck.cards);
    pool.shuffle(_random);
    final take = pool.take(soLa.clamp(1, pool.length));

    state = [
      for (final c in take)
        LaDaRut(
          card: c.card,
          file: c.file,
          nguocLa: _random.nextBool(),
        ),
    ];
  }

  /// Trộn lại (giữ nguyên tập lá, chỉ đổi chiều + thứ tự).
  void shuffle() {
    final next = [...state]..shuffle(_random);
    state = [
      for (final l in next)
        LaDaRut(card: l.card, file: l.file, nguocLa: _random.nextBool()),
    ];
  }

  void clear() => state = const [];
}

final tarotDrawProvider =
    NotifierProvider<TarotDrawController, List<LaDaRut>>(
  TarotDrawController.new,
);
