import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/model/tarot_spread.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

/// Trải bài có vị trí: định nghĩa đóng băng + gán vị trí khi rút/trộn.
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
  List<TarotCardInDeck> boDayDu() => [
    for (var i = 0; i < 78; i++)
      TarotCardInDeck(card: card(i), file: 'cards/$i.webp'),
  ];

  group('định nghĩa trải bài', () {
    test('có đủ 1 lá, 3 lá có vị trí và Thập tự Celtic 10 lá', () {
      final theoId = {for (final t in kCacTraiBai) t.id: t};
      expect(theoId['mot_la']!.soLa, 1);
      expect(theoId['ba_la_hanh_dong']!.soLa, 3);
      expect(theoId['ba_la_thoi_gian']!.soLa, 3);
      expect(theoId['celtic_cross']!.soLa, 10);
      // Tên hiển thị: thường dùng tên Việt, lần đầu kèm tên Anh gốc.
      expect(theoId['celtic_cross']!.ten, 'Thập tự Celtic');
      expect(theoId['celtic_cross']!.tenDayDu, 'Thập tự Celtic (Celtic Cross)');
    });

    test('id không trùng, mọi vị trí có tên và ý nghĩa', () {
      final ids = kCacTraiBai.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final t in kCacTraiBai) {
        expect(t.ten, isNotEmpty);
        expect(t.moTa, isNotEmpty);
        for (final v in t.viTri) {
          expect(v.ten, isNotEmpty, reason: t.id);
          expect(v.yNghia, isNotEmpty, reason: '${t.id}/${v.ten}');
        }
      }
    });

    test('ba lá hành động đúng thứ tự Tình huống–Trở ngại–Lời khuyên', () {
      final t = traiBaiTheoId('ba_la_hanh_dong')!;
      expect(t.viTri.map((v) => v.ten), [
        'Tình huống',
        'Trở ngại',
        'Lời khuyên',
      ]);
    });

    test('Thập tự Celtic đúng thứ tự vị trí đã đóng băng', () {
      final t = traiBaiTheoId('celtic_cross')!;
      expect(t.viTri.map((v) => v.ten), [
        'Hiện tại',
        'Điều cản',
        'Gốc rễ',
        'Quá khứ gần',
        'Mục tiêu',
        'Tương lai gần',
        'Bản thân',
        'Môi trường',
        'Hy vọng và nỗi sợ',
        'Kết quả hướng tới',
      ]);
    });

    test('traiBaiTheoId null/không rõ → null', () {
      expect(traiBaiTheoId(null), isNull);
      expect(traiBaiTheoId('khong_co'), isNull);
    });
  });

  group('rút theo trải', () {
    test('Thập tự Celtic: 10 lá không trùng, vị trí 0..9, giữ deckId gốc', () {
      final trai = traiBaiTheoId('celtic_cross')!;
      final out = rutBai(
        boDayDu(),
        deckId: 'bo_a',
        soLa: 3, // số lá nhập tay bị trải ghi đè
        random: Random(31),
        traiBai: trai,
      );
      expect(out.length, 10);
      expect(out.map((l) => l.card.id).toSet().length, 10);
      expect(out.map((l) => l.viTriIndex), [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]);
      expect(out.every((l) => l.spreadId == 'celtic_cross'), isTrue);
      expect(out.every((l) => l.deckId == 'bo_a'), isTrue);
      expect(out.first.viTri!.ten, 'Hiện tại');
      expect(out.last.viTri!.ten, 'Kết quả hướng tới');
    });

    test('một lá: đúng 1 lá ở vị trí Chủ đề', () {
      final out = rutBai(
        boDayDu(),
        deckId: 'bo_a',
        soLa: 10,
        random: Random(32),
        traiBai: traiBaiTheoId('mot_la'),
      );
      expect(out.length, 1);
      expect(out.single.viTri!.ten, 'Chủ đề');
    });

    test('rút tự do không gắn trải/vị trí', () {
      final out = rutBai(
        boDayDu(),
        deckId: 'bo_a',
        soLa: 3,
        random: Random(33),
      );
      expect(out.every((l) => l.spreadId == null && l.viTri == null), isTrue);
    });

    test('trộn lại giữ trải, vị trí thuộc về ô 0..n-1, tập lá nguyên', () {
      final goc = rutBai(
        boDayDu(),
        deckId: 'bo_a',
        soLa: 3,
        random: Random(34),
        traiBai: traiBaiTheoId('ba_la_hanh_dong'),
      );
      final tron = tronLai(goc, random: Random(35));
      expect(tron.every((l) => l.spreadId == 'ba_la_hanh_dong'), isTrue);
      expect(tron.map((l) => l.viTriIndex), [0, 1, 2]);
      expect(
        tron.map((l) => l.card.id).toSet(),
        goc.map((l) => l.card.id).toSet(),
      );
    });
  });
}
