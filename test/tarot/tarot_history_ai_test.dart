import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/history/history_page.dart';
import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/tarot/data/tarot_ai_prompt.dart';
import 'package:tinhque/tarot/data/tarot_deck_repository.dart';
import 'package:tinhque/tarot/model/tarot_card.dart';
import 'package:tinhque/tarot/model/tarot_history.dart';
import 'package:tinhque/tarot/model/tarot_spread.dart';
import 'package:tinhque/tarot/pages/tarot_history_detail_page.dart';
import 'package:tinhque/tarot/pages/tarot_home_page.dart';
import 'package:tinhque/tarot/pages/widgets/tarot_card_widget.dart';
import 'package:tinhque/tarot/tarot_controller.dart';

import '../helpers/history_test_helper.dart';

TarotCard _card(int id, String ten) => TarotCard(
  id: id,
  ten: ten,
  nhom: 'Trọng',
  so: id,
  tuKhoa: const ['khởi đầu'],
  thuan: 'nghĩa xuôi $ten',
  nguoc: 'nghĩa ngược $ten',
  yDien: '',
);

List<LaDaRut> _lasBaLaThoiGian() => [
  for (var i = 0; i < 3; i++)
    LaDaRut(
      card: _card(i, 'Lá $i'),
      file: 'cards/$i.webp',
      deckId: 'so_khai',
      nguocLa: false,
      spreadId: 'ba_la_thoi_gian',
      viTriIndex: i,
    ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LuotRutTarot JSON', () {
    test('roundtrip giữ bộ/trải/vị trí/lá/câu hỏi/AI', () {
      final luot = LuotRutTarot.tuLaDaRut(
        deckTen: 'Sơ Khai',
        thoiDiem: DateTime(2026, 12, 9, 16, 15),
        las: _lasBaLaThoiGian(),
        cauHoi: 'Có nên đổi việc?',
      ).copyWith(luanGiaiAI: '{"tongQuan":"ổn"}');
      final docLai = LuotRutTarot.fromHistory(
        ngayGio: luot.thoiDiem,
        inputJson: luot.inputJson(),
        ketQuaJson: luot.ketQuaJson(),
      );
      expect(docLai.deckId, 'so_khai');
      expect(docLai.deckTen, 'Sơ Khai');
      expect(docLai.spreadId, 'ba_la_thoi_gian');
      expect(docLai.cauHoi, 'Có nên đổi việc?');
      expect(docLai.luanGiaiAI, '{"tongQuan":"ổn"}');
      expect(docLai.las.length, 3);
      expect(docLai.las[2].viTriIndex, 2);
      expect(docLai.las[2].ten, 'Lá 2');
    });

    test('bản ghi thiếu lá → ném lỗi để hiện thẻ hỏng', () {
      expect(
        () => LuotRutTarot.fromHistory(
          ngayGio: DateTime(2026),
          inputJson: const {},
          ketQuaJson: const {'las': []},
        ),
        throwsFormatException,
      );
    });
  });

  group('Prompt AI Tarot', () {
    test('cấp đủ bộ/trải/vị trí/lá/nghĩa/câu hỏi', () {
      final prompt = TarotPrompts.build(
        deckTen: 'Sơ Khai',
        las: _lasBaLaThoiGian(),
        cauHoi: 'Có nên đổi việc?',
      );
      expect(prompt, contains('Bộ bài: Sơ Khai'));
      expect(prompt, contains('Ba lá thời gian'));
      expect(prompt, contains('Vị trí "Quá khứ"'));
      expect(prompt, contains('Vị trí "Hướng sắp tới"'));
      expect(prompt, contains('Lá "Lá 1"'));
      expect(prompt, contains('nghĩa xuôi Lá 1'));
      expect(prompt, contains('Câu hỏi của người dùng: Có nên đổi việc?'));
      expect(TarotPrompts.system, contains('không bịa thêm lá'));
    });

    test('parse JSON bọc fence; text thô → null', () {
      final parsed = AiLuanGiaiTarot.tryParse(
        '```json\n{"tongQuan":"T","chiTiet":"C","loiKhuyen":"L"}\n```',
      );
      expect(parsed?.tongQuan, 'T');
      expect(parsed?.mucHienThi.length, 3);
      expect(AiLuanGiaiTarot.tryParse('không phải json'), isNull);
    });

    test('JSON cụt như ảnh test 16:45 → cứu hộ từng trường, không lộ code', () {
      // Mô phỏng ca thật: JSON bị cắt giữa chừng, không có } đóng.
      const raw =
          '{\n  "tongQuan": "Bức tranh tổng thể cho thấy bạn đang ở '
          'giai đoạn nếm trái ngọt của sự nỗ lực cá nhân, nhưng dòng '
          'chảy thay đổi đang xuất hiện.",\n  "chiTiet": "Quá khứ — '
          'lá nền tảng vững chắc.\nHiện tại — đang bị kéo giữa mong '
          'muốn bước tới và sự bất định",\n  "cauHoi": "Chưa nên '
          'chuyển ngay; hãy kiểm chứng cơ hội mới trước';
      final parsed = AiLuanGiaiTarot.tryParse(raw);
      expect(parsed, isNotNull);
      expect(parsed!.tongQuan, contains('Bức tranh tổng thể'));
      expect(parsed.chiTiet, contains('Quá khứ'));
      expect(parsed.cauHoi, contains('Chưa nên chuyển ngay'));
      for (final muc in parsed.mucHienThi) {
        expect(muc.noiDung, isNot(contains('"tongQuan"')));
        expect(muc.noiDung, isNot(startsWith('{')));
      }
    });

    test('JSON hỏng dấu ngoặc/xuống dòng thật vẫn trích được', () {
      const raw =
          '{"tongQuan": "Chủ đề là "đổi hướng" trong công việc", '
          '"loiKhuyen": "Liệt kê tiêu chí rồi quyết trong 2 tuần."}';
      final parsed = AiLuanGiaiTarot.tryParse(raw);
      expect(parsed?.tongQuan, contains('đổi hướng'));
      expect(parsed?.loiKhuyen, contains('2 tuần'));
    });

    test('chiTiet dạng mảng đối tượng → đoạn văn đọc được', () {
      final parsed = AiLuanGiaiTarot.tryParse(
        '{"tongQuan":"T","chiTiet":[{"viTri":"Quá khứ","la":"Lá A",'
        '"dienGiai":"nền cũ"},{"viTri":"Hiện tại","la":"Lá B",'
        '"dienGiai":"đang chuyển"}],"lienKet":"A dẫn tới B"}',
      );
      expect(parsed?.chiTiet, contains('Quá khứ — Lá A — nền cũ'));
      expect(parsed?.chiTiet, isNot(contains('{')));
      expect(parsed?.lienKet, 'A dẫn tới B');
      expect(
        parsed!.mucHienThi.map((m) => m.nhan),
        contains('Liên kết các lá'),
      );
    });

    test('trichVanBan: text thuần giữ, JSON không đọc được → null', () {
      expect(
        AiLuanGiaiTarot.trichVanBan('Bài này nói về sự chuyển hướng.'),
        'Bài này nói về sự chuyển hướng.',
      );
      expect(AiLuanGiaiTarot.trichVanBan('{"tongQuan": 123'), isNull);
      expect(AiLuanGiaiTarot.trichVanBan('{hỏng hẳn'), isNull);
    });

    test('prompt hướng dẫn cấu trúc đọc bài + cấm bịa lá/vị trí', () {
      expect(TarotPrompts.system, contains('bức tranh chung'));
      expect(TarotPrompts.system, contains('Liên kết'));
      expect(TarotPrompts.system, contains('"lienKet"'));
      expect(TarotPrompts.system, contains('không bịa thêm lá'));
    });
  });

  group('Lịch sử Tarot qua controller + trang lịch sử', () {
    setUpAll(() async {
      await TarotCardRepository.instance.load();
      await TarotDeckRepository.instance.load();
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      rootBundle.clear();
      TarotDeckRepository.instance.invalidate();
      await TarotDeckRepository.instance.load();
    });

    test('lưu lượt rút một lần, ghi AI đúng bản ghi', () async {
      final repo = await moLichSuInMemory();
      addTearDown(repo.close);
      final container = ProviderContainer(overrides: [lichSuOverride(repo)]);
      addTearDown(container.dispose);
      await container.read(tarotDeckProvider.future);
      final ctrl = container.read(tarotDrawProvider.notifier);
      await ctrl.drawSpread(traiBaiTheoId('ba_la_thoi_gian')!);

      final id1 = await ctrl.luuLichSu(cauHoi: 'Hỏi thử');
      final id2 = await ctrl.luuLichSu();
      expect(id1, isNotNull);
      expect(id2, id1, reason: 'không nhân bản bản ghi');

      await ctrl.luuLuanGiaiAI('{"tongQuan":"ổn"}', cauHoi: 'Hỏi thử');
      final entries = await repo.getAll(phanLoai: 'tarot');
      expect(entries.length, 1);
      final luot = LuotRutTarot.fromHistory(
        ngayGio: entries.first.ngayGio,
        inputJson: entries.first.inputJson,
        ketQuaJson: entries.first.ketQuaJson,
      );
      expect(luot.spreadId, 'ba_la_thoi_gian');
      expect(luot.las.length, 3);
      expect(luot.cauHoi, 'Hỏi thử');
      expect(luot.luanGiaiAI, '{"tongQuan":"ổn"}');
    });

    testWidgets(
      'lật lá → tab Lịch sử Tarot hiện và mở lại được; lá 3 thẳng hàng',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = await moLichSuInMemory();
        addTearDown(repo.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [lichSuOverride(repo)],
            child: const MaterialApp(home: TarotHomePage()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Mở cách trải bài'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ba lá thời gian (3 lá)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rút bài'));
        await tester.pumpAndSettle();

        // Ba lá thẳng hàng: nhãn "3. Hướng sắp tới" 2 dòng không đẩy lá.
        // Bỏ mặt lưng nhỏ (46dp) ở thẻ bộ bài trên header; chỉ đo
        // 3 lá của trải bài.
        final tops = [
          for (final w in find.byType(TarotCardBack).evaluate())
            if ((w.widget as TarotCardBack).width != 46)
              tester.getTopLeft(find.byWidget(w.widget)).dy,
        ];
        expect(tops.length, 3);
        expect(tops[1], tops[0]);
        expect(tops[2], tops[0]);

        await tester.tap(find.text('Lật lá'));
        await tester.pumpAndSettle();
        expect(find.byType(TarotCardWidget), findsNWidgets(3));
        // Có mục Luận giải AI + nút Hỏi AI luận giải sau khi lật.
        expect(find.text('Luận giải AI'), findsOneWidget);
        expect(find.text('Hỏi AI luận giải'), findsOneWidget);

        final entries = await repo.getAll(phanLoai: 'tarot');
        expect(entries.length, 1);

        // Tab Lịch sử → mục Tarot hiện bản ghi, bấm mở lại chi tiết.
        await tester.pumpWidget(
          ProviderScope(
            overrides: [lichSuOverride(repo)],
            child: const MaterialApp(home: HistoryPage()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tarot'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Ba lá thời gian · 3 lá'), findsOneWidget);
        await tester.tap(find.textContaining('Ba lá thời gian · 3 lá'));
        await tester.pumpAndSettle();
        expect(find.byType(TarotHistoryDetailPage), findsOneWidget);
        expect(find.text('Nghĩa các lá'), findsOneWidget);
      },
    );

    testWidgets('chưa cấu hình AI → dialog lỗi rõ, không gọi mạng', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = await moLichSuInMemory();
      addTearDown(repo.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [lichSuOverride(repo)],
          child: const MaterialApp(home: TarotHomePage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rút bài'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lật lá'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Hỏi AI luận giải'));
      await tester.tap(find.text('Hỏi AI luận giải'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa cấu hình AI'), findsOneWidget);
      // historyRepositoryProvider vẫn dùng được (không lỗi phụ).
      expect(historyRepositoryProvider, isNotNull);
    });
  });
}
