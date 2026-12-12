// Font verify (Task 1 Step 9): render text tiếng Việt có dấu + glyph tổ hợp
// bằng CẢ Noto Serif (tiêu đề) và Noto Sans (nội dung) — golden PNG để soi bằng mắt.
// Glyph phải ở: ạ ệ ộ ỹ + dấu gạch dài. Nếu font thiếu glyph sẽ thấy ô vuông tofu.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // flutter test KHÔNG tự nạp custom asset fonts — nạp thủ công.
  setUpAll(() async {
    Future<void> loadFont(String family, String path) async {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load(path));
      await loader.load();
    }

    await loadFont('Noto Serif', 'assets/fonts/NotoSerif-Regular.ttf');
    await loadFont('Noto Sans', 'assets/fonts/NotoSans-Regular.ttf');
  });

  testWidgets('Glyph tiếng Việt Noto Serif + Noto Sans', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(720, 220));
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: Colors.black,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Thiện Sơn Độn — hào động năm — ạ ệ ộ ỹ',
                style: const TextStyle(
                    fontFamily: 'Noto Serif', fontSize: 30, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                'Tử Vi Đẩu Số — ậ ế ọ ữ — quẻ số 63, 24%',
                style: const TextStyle(
                    fontFamily: 'Noto Sans', fontSize: 18, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('font_glyph_vi.png'));
  });
}
