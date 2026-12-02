import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';

/// Nghĩa lá theo từng bộ:
/// - RWS 1910 (không có nghiaFile) → nghĩa chung, tên "Người Ngốc".
/// - Thái Dương (có nghiaFile) → nghĩa riêng, tên "Kẻ Khờ".
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<TarotDeck> decks;

  setUpAll(() async {
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();
    decks = await TarotDeckRepository.instance.load(force: true);
  });

  tearDownAll(() {
    rootBundle.clear();
    TarotDeckRepository.instance.invalidate();
  });

  test('có 2 bộ đóng gói: RWS mặc định + Thái Dương', () {
    final ids = decks.map((d) => d.id).toList();
    expect(ids, contains(kDeckMacDinh));
    expect(ids, contains('thai_duong'));
    // Bộ mặc định luôn đứng đầu.
    expect(decks.first.id, kDeckMacDinh);
  });

  test('Thái Dương: 78 lá, kích thước 640×960, có nghiaFile', () {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    expect(thaiDuong.cards.length, 78);
    expect(thaiDuong.kichThuocRong, 640);
    expect(thaiDuong.kichThuocCao, 960);
    expect(thaiDuong.nghiaFile, 'meanings.json');
    expect(thaiDuong.isBundled, isTrue);
  });

  test('Thái Dương: lá 0 dùng nghĩa riêng — tên "Kẻ Khờ"', () {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    final la0 = thaiDuong.cards.firstWhere((c) => c.card.id == 0);
    expect(la0.card.ten, 'Kẻ Khờ');
    expect(la0.card.thuan, isNotEmpty);
    expect(la0.card.nguoc, isNotEmpty);
    // Bộ Thái Dương có thêm góc nhìn tình yêu/sự nghiệp.
    expect(la0.card.tinhYeu, isNotNull);
    expect(la0.card.tinhYeu, isNotEmpty);
    expect(la0.card.suNghiep, isNotNull);
  });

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
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    final rwsLa0 = rws.cards.firstWhere((c) => c.card.id == 0).card;
    final tdLa0 = thaiDuong.cards.firstWhere((c) => c.card.id == 0).card;
    expect(rwsLa0.ten, isNot(tdLa0.ten));
    expect(rwsLa0.thuan, isNot(tdLa0.thuan));
  });

  test('Thái Dương: mọi lá đều có nghĩa thuận/ngược không rỗng', () {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    for (final c in thaiDuong.cards) {
      expect(c.card.thuan.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
      expect(c.card.nguoc.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
      expect(c.card.ten.trim(), isNotEmpty, reason: 'lá ${c.card.id}');
    }
  });

  test('Thái Dương: id 0..77 đủ, không trùng', () {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    final ids = [for (final c in thaiDuong.cards) c.card.id]..sort();
    expect(ids, List.generate(78, (i) => i));
  });

  test('Thái Dương: tên lá theo nhóm đúng (Át Gậy, Quân Vương Tiền)', () {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    expect(thaiDuong.cards.firstWhere((c) => c.card.id == 22).card.ten, 'Át Gậy');
    expect(thaiDuong.cards.firstWhere((c) => c.card.id == 77).card.ten,
        'Quân Vương Tiền');
  });

  test('Thái Dương: mọi file ảnh khai báo đều tồn tại trong asset', () async {
    final thaiDuong = decks.firstWhere((d) => d.id == 'thai_duong');
    for (final c in thaiDuong.cards) {
      final data = await rootBundle.load(thaiDuong.assetPath(c.file));
      expect(data.lengthInBytes, greaterThan(0), reason: c.file);
    }
    final back = await rootBundle.load(thaiDuong.assetBack);
    expect(back.lengthInBytes, greaterThan(0));
  });
}
