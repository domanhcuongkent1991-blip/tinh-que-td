import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/que_chi_tiet_page.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';

import '../helpers/ngtt_preload.dart';

/// Ghim 2 bug sơ đồ hào đã sửa (2026-11-30):
/// - bug 1: đọc `binary` SAI CHIỀU → vẽ ra quẻ khác (Truân ra thành quẻ khác).
/// - bug 2: hào âm + hào động vẽ thành thanh liền → mất khe, đọc sai hình quẻ.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Que> all64;

  setUpAll(() async {
    all64 = await QueDataLoader.loadAll();
    // Nội dung Ngô Tất Tố phải nạp ngoài fake-async zone (xem helpers/ngtt_preload.dart).
    await preloadNgtt();
  });

  /// Chiều vẽ đúng: `binary` lưu bottom→top (index 0 = hào 1 dưới, index 5 = hào 6
  /// trên). Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
  List<String> chieuDung(Que q) =>
      [for (var n = 6; n >= 1; n--) q.binary[n - 1]];

  group('Sơ đồ hào — chiều đọc binary', () {
    testWidgets('QueChiTietPage vẽ 6 hào đúng chiều (bottom→top của binary)',
        (tester) async {
      final truan = all64.firstWhere((q) => q.kingWen == 3);
      // Truân binary = 100010 (bottom→top) → vẽ từ hào 6 xuống 1: 0,1,0,0,0,1
      expect(chieuDung(truan), ['0', '1', '0', '0', '0', '1']);

      await tester.pumpWidget(MaterialApp(home: QueChiTietPage(que: truan)));
      await tester.pumpAndSettle();

      final glyphs = tester.widgetList<HaoGlyph>(find.byType(HaoGlyph)).toList();
      expect(glyphs.length, 6);
      final actual =
          glyphs.map((g) => g.yang ? '1' : '0').toList();
      expect(actual, chieuDung(truan));
    });

    testWidgets('Quẻ toàn dương / toàn âm — 6 hào đồng nhất', (tester) async {
      for (final kingWen in [1, 2]) {
        final q = all64.firstWhere((x) => x.kingWen == kingWen);
        await tester.pumpWidget(MaterialApp(home: QueChiTietPage(que: q)));
        await tester.pumpAndSettle();

        final glyphs = tester.widgetList<HaoGlyph>(find.byType(HaoGlyph)).toList();
        final actual = glyphs.map((g) => g.yang ? '1' : '0').toList();
        expect(actual, chieuDung(q), reason: 'quẻ $kingWen ${q.ten}');
        // Càn toàn dương, Khôn toàn âm
        expect(actual.every((b) => b == '1'), kingWen == 1);
      }
    });
  });

  group('HaoGlyph — hình dạng không đổi theo màu', () {
    testWidgets('Hào âm + động vẫn 2 thanh có khe (không thành thanh liền)',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              HaoGlyph(yang: false, dong: false),
              HaoGlyph(yang: false, dong: true),
              HaoGlyph(yang: true, dong: false),
              HaoGlyph(yang: true, dong: true),
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // Mỗi glyph có số thanh: hào âm = 2, hào dương = 1 — ĐỘC LẬP với `dong`.
      int soThanh(int i) => find
          .descendant(of: find.byType(HaoGlyph).at(i), matching: find.byType(Container))
          .evaluate()
          .length;

      expect(soThanh(0), 2, reason: 'hào âm thường → 2 thanh');
      expect(soThanh(1), 2, reason: 'hào âm ĐỘNG → 2 thanh (bug 2: trước đây 3)');
      expect(soThanh(2), 1, reason: 'hào dương thường → 1 thanh');
      expect(soThanh(3), 1, reason: 'hào dương động → 1 thanh');
    });

    testWidgets('Hào âm + động GIỮ KHE ở giữa (bug 2)', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              HaoGlyph(yang: false, dong: true),
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();

      final glyph = tester.getSize(find.byType(HaoGlyph).at(0));
      final bars = find
          .descendant(of: find.byType(HaoGlyph).at(0), matching: find.byType(Container))
          .evaluate()
          .map((e) => tester.getRect(find.byWidget(e.widget)))
          .toList();

      expect(bars.length, 2);
      // 2 thanh phải TÁCH RỜI nhau (có khe), không chạm nhau.
      final gap = bars[1].left - bars[0].right;
      expect(gap, greaterThan(0), reason: 'hào âm động phải có khe ở giữa');
      expect(bars[0].right, lessThan(bars[1].left));
      expect(glyph.width, greaterThan(0));
    });
  });
}
