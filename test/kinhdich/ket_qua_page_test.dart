import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';

/// Màn kết quả — ô nhập câu hỏi + hiển thị luận giải AI có cấu trúc.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Que don;
  late Que bien;

  setUpAll(() async {
    final all64 = await QueDataLoader.loadAll();
    don = all64.firstWhere((q) => q.kingWen == 33); // Độn
    bien = all64.firstWhere((q) => q.kingWen == 56); // Lữ
  });

  KetQuaGieo ketQua({String? luanGiaiAI, String? cauHoi}) => KetQuaGieo(
        queGoc: don,
        queBien: bien,
        haoDong: 5,
        thoiDiem: DateTime(2025, 1, 28, 23, 30),
        cheDo: 'maiHoa',
        luanGiaiAI: luanGiaiAI,
        cauHoi: cauHoi,
      );

  Widget wrap(KetQuaGieo kq) => ProviderScope(
        child: MaterialApp(home: KetQuaPage(ketQua: kq)),
      );

  group('Ô nhập câu hỏi', () {
    testWidgets('hiện ô nhập câu hỏi kèm nhãn', (tester) async {
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(ketQua()));
      await tester.pumpAndSettle();

      expect(
        find.text('Câu hỏi của bạn (không bắt buộc)', skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(TextField, skipOffstage: false), findsOneWidget);
    });

    testWidgets('mở lại bản ghi lịch sử → câu hỏi cũ vẫn còn trong ô',
        (tester) async {
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(ketQua(cauHoi: 'Có nên nghỉ việc không?')));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.byType(TextField, skipOffstage: false),
      );
      expect(field.controller?.text, 'Có nên nghỉ việc không?');
    });
  });

  group('Hiển thị luận giải AI', () {
    testWidgets('JSON hợp lệ → hiện từng mục có nhãn, không lộ JSON thô',
        (tester) async {
      final raw = '''{
        "tenQue": "Thuần Càn",
        "haoDong": 3,
        "giaiThuong": "Trời vững mạnh.",
        "cauHoi": "Có nên chuyển việc?",
        "loiKhuyen": "Cứ làm, chuẩn bị phương án B."
      }''';
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(ketQua(luanGiaiAI: raw)));
      await tester.pumpAndSettle();

      expect(find.text('Ý nghĩa quẻ gốc', skipOffstage: false), findsOneWidget);
      expect(find.text('Trời vững mạnh.', skipOffstage: false), findsOneWidget);
      expect(find.text('Trả lời câu hỏi', skipOffstage: false), findsOneWidget);
      expect(find.text('Lời khuyên', skipOffstage: false), findsOneWidget);
      expect(
        find.textContaining('"giaiThuong"', skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('AI trả về text thuần → hiện nguyên bản, không mất nội dung',
        (tester) async {
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(ketQua(luanGiaiAI: 'Tôi không tìm thấy dữ liệu cho câu hỏi này.')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tôi không tìm thấy dữ liệu cho câu hỏi này.',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });
  });
}
