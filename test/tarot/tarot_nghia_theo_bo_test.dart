import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';

/// Nghĩa lá theo từng bộ:
/// - RWS 1910 (không có nghiaFile) → nghĩa chung, tên "Người Ngốc".
/// - Sơ Khai + Hàng Trống Thăng Long + Con đường Tơ lụa (có nghiaFile)
///   → nghĩa riêng,
///   tên "Kẻ Khờ". Bộ Thái Dương đã gỡ theo duyệt của chủ nhân.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<TarotDeck> decks;
  const boNghiaRieng = ['so_khai', 'hang_trong_thang_long', 'silk_road_tarot'];

  setUpAll(() async {
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();
    decks = await TarotDeckRepository.instance.load(force: true);
  });

  tearDownAll(() {
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();
  });

  test('có 4 bộ đóng gói: RWS mặc định + Sơ Khai + Hàng Trống Thăng Long + Con đường Tơ lụa', () {
    final ids = decks.map((d) => d.id).toList();
    expect(ids, contains(kDeckMacDinh));
    expect(ids, containsAll(boNghiaRieng));
    expect(ids, isNot(contains('thai_duong')));
    // Bộ mặc định luôn đứng đầu.
    expect(decks.first.id, kDeckMacDinh);
  });

  for (final deckId in boNghiaRieng) {
    group(deckId, () {
      late TarotDeck deck;
      setUpAll(() => deck = decks.firstWhere((d) => d.id == deckId));

      test('78 lá, kích thước 640×960, có nghiaFile', () {
        expect(deck.cards.length, 78);
        expect(deck.kichThuocRong, 640);
        expect(deck.kichThuocCao, 960);
        expect(deck.nghiaFile, 'meanings.json');
        expect(deck.isBundled, isTrue);
      });

      test('lá 0 dùng nghĩa riêng — tên "Kẻ Khờ"', () {
        final la0 = deck.cards.firstWhere((c) => c.card.id == 0);
        expect(la0.card.ten, 'Kẻ Khờ');
        expect(la0.card.thuan, isNotEmpty);
        expect(la0.card.nguoc, isNotEmpty);
        // Bộ nghĩa riêng có thêm góc nhìn tình yêu/sự nghiệp.
        expect(la0.card.tinhYeu, isNotNull);
        expect(la0.card.tinhYeu, isNotEmpty);
        expect(la0.card.suNghiep, isNotNull);
      });

      test('mọi lá đều có nghĩa thuận/ngược không rỗng', () {
        for (final c in deck.cards) {
          expect(c.card.thuan.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
          expect(c.card.nguoc.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
          expect(c.card.ten.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
        }
      });

      test('id 0..77 đủ, không trùng', () {
        final ids = [for (final c in deck.cards) c.card.id]..sort();
        expect(ids, List.generate(78, (i) => i));
      });

      test('tên lá theo nhóm đúng (Át Gậy, Quân Vương Tiền)', () {
        expect(deck.cards.firstWhere((c) => c.card.id == 22).card.ten, 'Át Gậy');
        expect(deck.cards.firstWhere((c) => c.card.id == 77).card.ten,
            'Quân Vương Tiền');
      });

      test('mọi file ảnh khai báo đều tồn tại trong asset', () async {
        for (final c in deck.cards) {
          final data = await rootBundle.load(deck.assetPath(c.file));
          expect(data.lengthInBytes, greaterThan(0), reason: c.file);
        }
        final back = await rootBundle.load(deck.assetBack);
        expect(back.lengthInBytes, greaterThan(0));
      });
    });
  }

  test('RWS 1910: KHÔNG có nghiaFile → giữ nghĩa chung, tên "Người Ngốc"', () {
    final rws = decks.firstWhere((d) => d.id == kDeckMacDinh);
    expect(rws.nghiaFile, isNull);
    final la0 = rws.cards.firstWhere((c) => c.card.id == 0);
    expect(la0.card.ten, 'Người Ngốc');
    expect(la0.card.tinhYeu, isNull);
    expect(la0.card.suNghiep, isNull);
  });

  test('hai bộ cùng id 0 nhưng nghĩa khác nhau — không lẫn', () {
    final rws = decks.firstWhere((d) => d.id == kDeckMacDinh);
    final soKhai = decks.firstWhere((d) => d.id == 'so_khai');
    final rwsLa0 = rws.cards.firstWhere((c) => c.card.id == 0).card;
    final skLa0 = soKhai.cards.firstWhere((c) => c.card.id == 0).card;
    expect(rwsLa0.ten, isNot(skLa0.ten));
    expect(rwsLa0.thuan, isNot(skLa0.thuan));
  });
}
