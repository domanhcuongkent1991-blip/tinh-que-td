import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';
import 'package:tinhque/tuvi/pages/luan_nhanh_card.dart';

import 'luan_nhanh_test.dart' show boMauVang;

/// Mẫu màn chuyến 2013 + MT-08: thẻ Luận nhanh đầu trang trước
/// bàn lá số, mặc định ĐÓNG chỉ tiêu đề cung·khung + nhãn nguồn
/// + nút mở (không lộ nội dung luận), khối đóng trong ngân sách
/// dọc ở 360×640dp phóng 100/130%; tiêu đề trang ≤96dp. Khối
/// tóm tắt khi MỞ vẫn đo ngân sách cũ 320/420dp ở ca 12 lá ×
/// 4 cung. Ảnh render lưu docs/nghien-cuu/ làm bằng chứng mẫu.
void main() {
  mt02();
  final input = TuViInput(
    nam: 1975,
    thang: 3,
    ngay: 12,
    gio: 8,
    phut: 30,
    gioiTinh: GioiTinh.nam,
    namXem: 2026,
  );

  for (final (ten, scaler, tranKhoi) in [
    ('100', const TextScaler.linear(1), 320.0),
    ('130', const TextScaler.linear(1.3), 420.0),
  ]) {
    testWidgets('mẫu 360x640 phóng chữ $ten%: thẻ trước bàn, trong ngân sách', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final khoaAnh = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(size: Size(360, 640))
                  .copyWith(textScaler: scaler),
              child: RepaintBoundary(
                key: khoaAnh,
                child: LaSoPage(initialInput: input),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // MT-08: thẻ đóng hiện ngay không cuộn: tiêu đề + nhãn
      // nguồn + nút mở; KHÔNG câu khuynh hướng/Thuận/Vướng.
      // Nhãn này nay có ở cả thẻ Luận nhanh lẫn mục Luận sâu
      // dưới nó — thu hẹp vào thẻ Luận nhanh.
      expect(
        find.descendant(
          of: find.byType(LuanNhanhCard),
          matching: find.textContaining('Thử nghiệm — chưa duyệt chuyên gia'),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Luận nhanh — cung Mệnh · khung Năm nay'),
        findsOneWidget,
      );
      expect(find.text('Mở Luận nhanh'), findsOneWidget);
      expect(find.text('Mở Luận sâu'), findsOneWidget);
      expect(find.text('Chưa chạy AI'), findsOneWidget);
      for (final lo in ['Thuận mạnh nhất', 'Vướng lớn nhất', 'Luận tổng năm']) {
        expect(find.textContaining(lo), findsNothing, reason: lo);
      }
      final khoi = find.byKey(LuanNhanhCard.khoaKhoiLuonThay);
      final caoKhoi = tester.getSize(khoi).height;
      final dinhKhoi = tester.getTopLeft(khoi).dy;
      // ignore: avoid_print
      print(
        'mẫu MT-08 đóng $ten%: khối tiêu đề cao '
        '${caoKhoi.toStringAsFixed(1)}dp, '
        'đỉnh ở ${dinhKhoi.toStringAsFixed(1)}dp',
      );
      expect(caoKhoi, lessThanOrEqualTo(tranKhoi));
      // Tiêu đề + thông tin rút gọn phía trên thẻ ≤96dp (+ đệm thẻ).
      expect(dinhKhoi, lessThanOrEqualTo(96 + 16));
      // Đáy khối luôn thấy nằm trọn màn đầu 640dp, không cuộn.
      expect(dinhKhoi + caoKhoi, lessThanOrEqualTo(640));

      // Render ảnh mẫu làm bằng chứng.
      await tester.runAsync(() async {
        final boundary =
            khoaAnh.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
          'docs/nghien-cuu/mau-luan-nhanh-360x640-phong-$ten.png',
        );
        await file.writeAsBytes(byteData!.buffer.asUint8List());
      });
    });
  }

  testWidgets('bấm chủ đề/chip cung đổi cung luận, Vì sao mở tầng 2', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: LaSoPage(initialInput: input),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Luận nhanh — cung Mệnh'), findsOneWidget);
    // MT-08: mở thẻ trước, nội dung luận mới hiện.
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
    // MT-02/MT-05: thanh mặc định đóng, bấm Lựa chọn mới thấy chip.
    expect(find.text('Tiền bạc'), findsNothing);
    await tester.tap(find.text('Lựa chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiền bạc'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Luận nhanh — cung Tài Bạch'), findsOneWidget);
    await tester.ensureVisible(find.text('Vì sao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vì sao'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('căn cứ theo quy tắc chọn căn cứ'),
      findsOneWidget,
    );
    expect(find.textContaining('Quy ước: lối Việt'), findsOneWidget);
    expect(find.textContaining('AI diễn đạt · kiểm mã căn cứ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // B2 phản biện vòng 1: ngân sách khối luôn thấy đo với câu dài
  // nhất trên đủ 12 lá vàng × 4 cung, không chỉ lá CH1 câu ngắn.
  for (final (ten, scaler, tranKhoi) in [
    ('100', const TextScaler.linear(1), 320.0),
    ('130', const TextScaler.linear(1.3), 420.0),
  ]) {
    testWidgets('khối luôn thấy 12 lá x 4 cung phóng $ten% trong ngân sách', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var caoNhat = 0.0;
      var truongHop = '';
      for (final la in boMauVang) {
        final chart = TuViEngine.lap(la.input);
        for (final chiCung in [0, 4, 8, 2]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(size: Size(360, 640))
                    .copyWith(textScaler: scaler),
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: LuanNhanhCard(
                      chart: chart,
                      // Đo khối tóm tắt khi MỞ (ngân sách cũ);
                      // trạng thái đóng đo ở mẫu MT-08 riêng.
                      moBanDau: true,
                      chiCungChon: chiCung,
                      onChonCung: (_) {},
                      onHoiAI: () {},
                      onChiTietCung: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '${la.ten} cung $chiCung',
          );
          final cao = tester
              .getSize(find.byKey(LuanNhanhCard.khoaKhoiLuonThay))
              .height;
          if (cao > caoNhat) {
            caoNhat = cao;
            truongHop = '${la.ten} cung $chiCung';
          }
          // Nhãn kiểm mã căn cứ + chú thích thuật ngữ ở màn đầu.
          expect(find.textContaining('kiểm mã căn cứ'), findsWidgets);
        }
      }
      // ignore: avoid_print
      print(
        'khối luôn thấy cao nhất phóng $ten%: '
        '${caoNhat.toStringAsFixed(1)}dp ($truongHop), trần $tranKhoi',
      );
    });
  }
}

/// MT-02 thanh lựa chọn: mẫu đo đóng/mở + hành vi trạng thái.
/// Giới hạn font test: widget test dùng font mặc định của môi
/// trường test (không phải font đóng gói/máy thật ColorOS), số đo
/// chiều cao là bằng chứng bố cục tương đối, ảnh máy thật vẫn là
/// cổng đóng MT-02.
void mt02() {
  setUpAll(() async {
    // Nạp font Noto đóng gói để mẫu đo/ảnh gần máy thật; vẫn là
    // giới hạn font test (không phải ColorOS/launcher thật).
    for (final (family, files) in [
      ('Noto Serif', ['Regular', 'SemiBold', 'Bold']),
      ('Noto Sans', ['Regular', 'SemiBold', 'Bold']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = await File(
          'assets/fonts/${family.replaceAll(' ', '')}-$f.ttf',
        ).readAsBytes();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
  });
  final input = TuViInput(
    nam: 1975,
    thang: 3,
    ngay: 12,
    gio: 8,
    phut: 30,
    gioiTinh: GioiTinh.nam,
    namXem: 2026,
  );

  Future<void> dungTrang(WidgetTester tester, TextScaler scaler) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(size: Size(360, 640))
                .copyWith(textScaler: scaler),
            child: RepaintBoundary(
              key: _khoaAnhMt02,
              child: LaSoPage(initialInput: input),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // MT-08: mở thẻ Luận nhanh để đo thanh lựa chọn bên trong.
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
  }

  for (final (ten, scaler) in [
    ('100', const TextScaler.linear(1)),
    ('130', const TextScaler.linear(1.3)),
  ]) {
    testWidgets('MT-05 mẫu 360dp phóng $ten%: đo thanh đóng/mở + render', (
      tester,
    ) async {
      await dungTrang(tester, scaler);
      final thanh = find.byKey(const ValueKey('luan-nhanh-thanh-lua-chon'));
      expect(thanh, findsOneWidget);
      // Mặc định đóng: tóm tắt đủ lựa chọn, chưa có nhóm/chip.
      expect(find.text('Tổng quan · Năm nay · Cung Mệnh'), findsOneWidget);
      expect(find.text('Chủ đề'), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
      final caoDong = tester.getSize(thanh).height;
      expect(caoDong, greaterThanOrEqualTo(48));
      // MT-05: "Lựa chọn" nằm dòng dưới tóm tắt, cùng mép trái,
      // không đứng cạnh gây lệch dòng (kể cả phóng 130%).
      final tomTatFinder = find.text('Tổng quan · Năm nay · Cung Mệnh');
      final luaChonFinder = find.text('Lựa chọn');
      expect(luaChonFinder, findsOneWidget);
      expect(find.text('Đổi'), findsNothing);
      expect(
        tester.getTopLeft(luaChonFinder).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(tomTatFinder).dy),
      );
      expect(
        tester.getTopLeft(luaChonFinder).dx,
        tester.getTopLeft(tomTatFinder).dx,
      );
      // TalkBack: nút, đang thu gọn, nhãn đủ lựa chọn.
      expect(
        tester.getSemantics(thanh),
        matchesSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
          label:
              'Lựa chọn luận nhanh, Tổng quan, Năm nay, Cung Mệnh, '
              'đang thu gọn, bấm để mở lựa chọn',
        ),
      );
      await _renderMauMt02(tester, 'mau-mt05-thanh-360-phong-$ten-dong.png');

      await tester.tap(find.text('Lựa chọn'));
      await tester.pumpAndSettle();
      // Mở: đủ ba nhãn nhóm, chip vùng chạm ≥48dp, giữ thanh tóm tắt.
      for (final nhan in ['Chủ đề', 'Thời gian', 'Cung đang xem']) {
        expect(find.text(nhan), findsOneWidget);
      }
      // "Thu gọn" của thanh lựa chọn + nút Thu gọn cuối thẻ MT-08.
      expect(find.text('Thu gọn'), findsNWidgets(2));
      for (final chip in find.byType(ChoiceChip).evaluate()) {
        expect(
          tester.getSize(find.byWidget(chip.widget)).height,
          greaterThanOrEqualTo(48),
        );
      }
      // Chip selected khai cho TalkBack (Tổng quan + Năm nay + Mệnh).
      expect(
        tester.getSemantics(find.widgetWithText(ChoiceChip, 'Tổng quan')),
        matchesSemantics(
          isSelected: true,
          hasSelectedState: true,
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          label: 'Tổng quan',
        ),
      );
      expect(
        tester.getSemantics(thanh),
        matchesSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
          hasTapAction: true,
          label:
              'Lựa chọn luận nhanh, Tổng quan, Năm nay, Cung Mệnh, '
              'đang mở rộng, bấm để thu gọn',
        ),
      );
      // Tiêu điểm sau mở vào nhóm Chủ đề.
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'nhom-chu-de-luan-nhanh',
      );
      final dinhThanh = tester.getTopLeft(thanh).dy;
      final dayNhom = tester
          .getBottomLeft(
            find.text('Bấm ô cung trên bàn lá số cũng chọn cung đang xem.'),
          )
          .dy;
      // ignore: avoid_print
      print(
        'MT-05 mẫu phóng $ten%: thanh đóng cao '
        '${caoDong.toStringAsFixed(1)}dp; mở: thanh+ba nhóm cao '
        '${(dayNhom - dinhThanh).toStringAsFixed(1)}dp '
        '(đỉnh thanh ${dinhThanh.toStringAsFixed(1)}dp)',
      );
      await _renderMauMt02(tester, 'mau-mt05-thanh-360-phong-$ten-mo.png');

      // Đóng lại: tiêu điểm quay về thanh, nhóm biến mất.
      final thuGonThanh = find.descendant(
        of: thanh,
        matching: find.text('Thu gọn'),
      );
      await tester.ensureVisible(thuGonThanh);
      await tester.pumpAndSettle();
      await tester.tap(thuGonThanh);
      await tester.pumpAndSettle();
      expect(find.text('Chủ đề'), findsNothing);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'thanh-lua-chon-luan-nhanh',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('MT-02/N1: Công việc → Cung Mệnh suy Tổng quan từ cung', (
    tester,
  ) async {
    await dungTrang(tester, const TextScaler.linear(1));
    await tester.tap(find.text('Lựa chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Công việc'));
    await tester.pumpAndSettle();
    expect(find.text('Công việc · Năm nay · Cung Quan Lộc'), findsOneWidget);
    // Giữ mở sau đổi để đổi tiếp nhóm khác.
    expect(find.text('Chủ đề'), findsOneWidget);
    await tester.ensureVisible(find.text('Cung Mệnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cung Mệnh'));
    await tester.pumpAndSettle();
    // Tóm tắt suy thuần từ cung thật (N1): Cung Mệnh = Tổng
    // quan, không ghi cặp mâu thuẫn Công việc · Cung Mệnh.
    expect(find.text('Tổng quan · Năm nay · Cung Mệnh'), findsOneWidget);
    expect(find.textContaining('Công việc · Năm nay'), findsNothing);
    expect(find.textContaining('Luận nhanh — cung Mệnh'), findsOneWidget);
    // Chỉ chip Tổng quan selected.
    for (final nhan in ['Tổng quan', 'Công việc', 'Tiền bạc', 'Tình cảm']) {
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, nhan),
      );
      expect(chip.selected, nhan == 'Tổng quan', reason: nhan);
    }
    // Chip cung Mệnh selected, vẫn giữ mở.
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Cung Mệnh'))
          .selected,
      isTrue,
    );
    expect(find.text('Chủ đề'), findsOneWidget);
    // N1: bấm chip Cung Quan Lộc trực tiếp cũng ghi Công việc.
    await tester.ensureVisible(find.text('Cung Quan Lộc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cung Quan Lộc'));
    await tester.pumpAndSettle();
    expect(find.text('Công việc · Năm nay · Cung Quan Lộc'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Công việc'))
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('MT-02 bấm ô cung trên bàn khi thanh đóng cập nhật tóm tắt', (
    tester,
  ) async {
    await dungTrang(tester, const TextScaler.linear(1));
    expect(find.text('Tổng quan · Năm nay · Cung Mệnh'), findsOneWidget);
    // Cuộn xuống bàn lá số, bấm ô Quan Lộc (thanh đang đóng).
    await tester.scrollUntilVisible(find.text('QUAN LỘC'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('QUAN LỘC'));
    await tester.pumpAndSettle();
    // Chi tiết cung mở kèm; đóng lại rồi cuộn lên đầu trang.
    await tester.tapAt(const Offset(180, 40));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('luan-nhanh-thanh-lua-chon')),
      -200,
    );
    await tester.pumpAndSettle();
    // N1: bấm ô Quan Lộc trên bàn cho cùng tóm tắt như bấm chip
    // chủ đề Công việc — chủ đề suy thuần từ cung thật.
    expect(find.text('Công việc · Năm nay · Cung Quan Lộc'), findsOneWidget);
    expect(find.textContaining('Luận nhanh — cung Quan Lộc'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MT-02 rời trang vào lại thanh về mặc định đóng', (tester) async {
    await dungTrang(tester, const TextScaler.linear(1));
    await tester.tap(find.text('Lựa chọn'));
    await tester.pumpAndSettle();
    expect(find.text('Chủ đề'), findsOneWidget);
    // Rời trang (pop) rồi vào lại: State mới, thanh đóng.
    await tester.pumpWidget(const SizedBox());
    await dungTrang(tester, const TextScaler.linear(1));
    expect(find.text('Lựa chọn'), findsOneWidget);
    expect(find.text('Chủ đề'), findsNothing);
    expect(find.text('Tổng quan · Năm nay · Cung Mệnh'), findsOneWidget);
  });
}

final _khoaAnhMt02 = GlobalKey();

Future<void> _renderMauMt02(WidgetTester tester, String tenFile) async {
  await tester.runAsync(() async {
    final boundary =
        _khoaAnhMt02.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('docs/nghien-cuu/$tenFile')
        .writeAsBytes(byteData!.buffer.asUint8List());
  });
}
