import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

/// Test logic rút/trộn bài — hàm thuần, không cần widget hay asset.
void main() {
  TarotCard card(int id) => TarotCard(
        id: id,
        ten: 'Lá $id',
        nhom: 'Trọng',
        so: id,
        tuKhoa: const [],
        thuan: 'thuận $id',
        nguoc: 'ngược $id',
        yDien: 'ý $id',
      );

  TarotCardInDeck la(int id) => TarotCardInDeck(card: card(id), file: 'cards/$id.webp');

  List<TarotCardInDeck> boDayDu() => [for (var i = 0; i < 78; i++) la(i)];

  group('rutBai', () {
    test('rút đúng số lá yêu cầu', () {
      final out = rutBai(boDayDu(), deckId: 'bo_a', soLa: 3, random: Random(1));
      expect(out.length, 3);
    });

    test('không trùng lá trong một lần rút', () {
      final out = rutBai(boDayDu(), deckId: 'bo_a', soLa: 10, random: Random(2));
      final ids = out.map((l) => l.card.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('nhập 999 bị kẹp về tối đa 10', () {
      final out = rutBai(boDayDu(), deckId: 'bo_a', soLa: 999, random: Random(3));
      expect(out.length, kSoLaToiDa);
    });

    test('nhập 0 hoặc âm bị kẹp về 1', () {
      expect(rutBai(boDayDu(), deckId: 'bo_a', soLa: 0, random: Random(4)).length, 1);
      expect(rutBai(boDayDu(), deckId: 'bo_a', soLa: -5, random: Random(5)).length, 1);
    });

    test('bộ ít hơn 10 lá thì không rút quá số lá có', () {
      final bo3 = [la(0), la(1), la(2)];
      final out = rutBai(bo3, deckId: 'bo_a', soLa: 10, random: Random(6));
      expect(out.length, 3);
    });

    test('bộ rỗng trả về danh sách rỗng', () {
      expect(rutBai(const [], deckId: 'bo_a', soLa: 3), isEmpty);
    });

    test('mỗi lá có chiều ngược/thuận hợp lệ và file đúng', () {
      final out = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(7));
      for (final l in out) {
        expect(l.file, 'cards/${l.card.id}.webp');
        expect(l.nguocLa, isA<bool>());
      }
    });

    test('chế độ hiện tại: TẤT CẢ lá đều xuôi (kRutLaNguoc = false)', () {
      expect(kRutLaNguoc, isFalse);
      // Thử nhiều seed để chắc không phải may mắn.
      for (var seed = 0; seed < 20; seed++) {
        final out = rutBai(boDayDu(), deckId: 'bo_a', soLa: 10, random: Random(seed));
        expect(out.every((l) => !l.nguocLa), isTrue, reason: 'seed $seed');
      }
    });

    test('cùng seed → cùng kết quả (kiểm soát ngẫu nhiên)', () {
      final a = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(42));
      final b = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(42));
      expect([for (final l in a) l.card.id], [for (final l in b) l.card.id]);
      expect([for (final l in a) l.nguocLa], [for (final l in b) l.nguocLa]);
    });
  });

  group('deckId bộ gốc', () {
    test('lá đã rút giữ deckId của bộ lúc rút, trộn lại vẫn giữ', () {
      final goc = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(21));
      expect(goc.every((l) => l.deckId == 'bo_a'), isTrue);
      final tron = tronLai(goc, random: Random(22));
      expect(tron.every((l) => l.deckId == 'bo_a'), isTrue);
    });
  });

  group('tronLai', () {
    test('giữ nguyên tập lá, chỉ đổi thứ tự/chiều', () {
      final goc = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(8));
      final tron = tronLai(goc, random: Random(9));
      expect(tron.length, goc.length);
      final idGoc = [for (final l in goc) l.card.id]..sort();
      final idTron = [for (final l in tron) l.card.id]..sort();
      expect(idTron, idGoc);
    });

    test('danh sách rỗng → rỗng', () {
      expect(tronLai(const [], random: Random(10)), isEmpty);
    });

    test('trộn lại cũng không sinh lá ngược', () {
      final goc = rutBai(boDayDu(), deckId: 'bo_a', soLa: 5, random: Random(11));
      final tron = tronLai(goc, random: Random(12));
      expect(tron.every((l) => !l.nguocLa), isTrue);
    });
  });
}
