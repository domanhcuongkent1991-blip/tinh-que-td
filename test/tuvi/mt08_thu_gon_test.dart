import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/luan_nhanh/tuvi_luan_nhanh.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';
import 'package:tinhque/tuvi/pages/luan_nhanh_card.dart';
import 'package:tinhque/tuvi/pages/luan_sau_noi.dart';
import 'package:tinhque/tuvi/pages/luan_sau_section.dart';

import 'luan_sau/luan_sau_noi_widget_test.dart'
    show cauHinhByok, laCH1, traLoiKhungKhoa;

/// MT-08 thu gọn Luận nhanh/Luận sâu (thiết kế mục 1 + quyết gom
/// mục 5 + làm rõ chủ nhân 16/12/2026 thay phạm vi tóm tắt đóng):
/// mặc định chỉ lá số + hai nút đóng; trạng thái đóng KHÔNG hiện
/// bất kỳ nội dung luận tự sinh nào (nhanh/sâu/offline/AI), chỉ
/// tiêu đề + nhãn nguồn/badge trạng thái AI + nút mở (kèm nút hủy
/// khi đang chạy). Bấm mở từng phần mới hiện, mở độc lập, không
/// nhớ mở/đóng chuyến đầu, phần ẩn không dựng khi đóng.
///
/// Mẫu màn 360×640 phóng 100/130/200% đóng + mở từng thẻ render
/// vào docs/nghien-cuu/mau-mt08-*.png, số đo in ra + ghi ở
/// docs/nghien-cuu/mau-mt08-thu-gon-2026-12-16.md.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final (family, files) in [
      ('Noto Serif', ['Regular', 'SemiBold', 'Bold']),
      ('Noto Sans', ['Regular', 'SemiBold', 'Bold']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(
          rootBundle.load('assets/fonts/${family.replaceAll(' ', '')}-$f.ttf'),
        );
      }
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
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

  Future<GlobalKey> bomTrang(
    WidgetTester tester, {
    double phong = 1,
    Size man = const Size(360, 640),
  }) async {
    SharedPreferences.setMockInitialValues({'luan_sau_hien_thang': true});
    tester.view.physicalSize = man;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final khoaAnh = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(size: man)
                .copyWith(textScaler: TextScaler.linear(phong)),
            child: RepaintBoundary(
              key: khoaAnh,
              child: LaSoPage(initialInput: input),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'không tràn bố cục');
    return khoaAnh;
  }

  Future<void> renderMau(
    WidgetTester tester,
    GlobalKey khoaAnh,
    String tenFile,
  ) async {
    await tester.runAsync(() async {
      final boundary =
          khoaAnh.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/nghien-cuu/$tenFile')
          .writeAsBytes(byteData!.buffer.asUint8List());
    });
  }

  void khongLoNoiDungLuan(TuViChart chart) {
    final nhanh = TuViLuanNhanh.luan(
      chart,
      chiCung: 0,
      khung: KhungThoiGian.namNay,
    );
    final sau = baiLuanSauOfflineTuLaSo(chart);
    for (final lo in [
      nhanh.cauKhuynhHuong,
      'Thuận mạnh nhất',
      'Vướng lớn nhất',
      sau.cauKhuynhHuong,
      sau.thuanNhat,
      sau.canChuY,
      'Luận tổng năm',
      'Luận từng tháng',
      'Lý do nhãn:',
      'Nhờ AI viết đoạn nối',
      'Hỏi AI về lá số này',
      'Vì sao',
      'Lựa chọn',
    ]) {
      expect(find.textContaining(lo), findsNothing, reason: 'lộ: $lo');
    }
  }

  testWidgets('lập lá mới: chỉ lá số + hai thẻ đóng, không lộ luận', (
    tester,
  ) async {
    final chart = TuViEngine.lap(input);
    await bomTrang(tester);
    // Tiêu đề + nhãn nguồn + badge + nút mở của cả hai thẻ.
    expect(find.text('Luận nhanh — cung Mệnh · khung Năm nay'), findsOneWidget);
    expect(find.text('Luận sâu — năm 2026'), findsOneWidget);
    expect(
      find.text('Thử nghiệm — chưa duyệt chuyên gia · khung app dựng'),
      findsOneWidget,
    );
    expect(
      find.text('Thử nghiệm — chưa duyệt chuyên gia · kiểm mã căn cứ'),
      findsOneWidget,
    );
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    expect(find.text('Mở Luận nhanh'), findsOneWidget);
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    // Không một dòng nội dung luận tự sinh nào.
    khongLoNoiDungLuan(chart);
    // Bàn lá số vẫn dựng (tra cứu/chụp ảnh), thẻ luận nằm ngoài
    // RepaintBoundary chụp ảnh (phạm vi chụp giữ nguyên bàn lá số).
    final bienAnh = find.ancestor(
      of: find.text('QUAN LỘC'),
      matching: find.byType(RepaintBoundary),
    );
    expect(bienAnh, findsWidgets);
    expect(
      find.descendant(of: bienAnh.first, matching: find.byType(LuanNhanhCard)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: bienAnh.first,
        matching: find.byType(LuanSauNoiSection),
      ),
      findsNothing,
    );
    // Vùng chạm nút mở ≥48dp.
    for (final nhan in ['Mở Luận nhanh', 'Mở Luận sâu']) {
      final nut = find.ancestor(
        of: find.text(nhan),
        matching: find.byType(OutlinedButton),
      );
      expect(tester.getSize(nut).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('mở độc lập từng thẻ, thu gọn về đóng không lộ lại', (
    tester,
  ) async {
    await bomTrang(tester, man: const Size(360, 1200));
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thuận mạnh nhất'), findsOneWidget);
    // Luận sâu vẫn đóng.
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);

    await tester.ensureVisible(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    expect(find.text('Luận tổng năm'), findsOneWidget);
    // Luận nhanh vẫn mở độc lập.
    expect(find.textContaining('Thuận mạnh nhất'), findsOneWidget);

    // Thu gọn Luận nhanh bằng nút trên đầu thẻ.
    await tester.ensureVisible(find.text('Thu gọn Luận nhanh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thu gọn Luận nhanh'));
    await tester.pumpAndSettle();
    expect(find.text('Mở Luận nhanh'), findsOneWidget);
    expect(find.textContaining('Thuận mạnh nhất'), findsNothing);
    expect(find.text('Luận tổng năm'), findsOneWidget);
    // Tiêu điểm về nút mở sau thu gọn.
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'nut-mo-dong-luan-nhanh',
    );

    // Thu gọn Luận sâu bằng nút Thu gọn cuối thẻ.
    final thuGonCuoi = find.text('Thu gọn').last;
    await tester.scrollUntilVisible(thuGonCuoi, 300);
    await tester.pumpAndSettle();
    await tester.tap(thuGonCuoi);
    await tester.pumpAndSettle();
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'nut-mo-dong-luan-sau',
    );
  });

  testWidgets('rời trang vào lại hai thẻ về đóng (không nhớ chuyến đầu)', (
    tester,
  ) async {
    await bomTrang(tester, man: const Size(360, 1200));
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mở Luận sâu'));
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    expect(find.text('Luận tổng năm'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await bomTrang(tester, man: const Size(360, 1200));
    expect(find.text('Mở Luận nhanh'), findsOneWidget);
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);
  });

  testWidgets('đổi cung/khung khi đóng: tiêu đề cập nhật, không lộ luận', (
    tester,
  ) async {
    final chart = laCH1();
    var chiCung = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(
                children: [
                  LuanNhanhCard(
                    chart: chart,
                    chiCungChon: chiCung,
                    onChonCung: (c) => setState(() => chiCung = c),
                    onHoiAI: () {},
                    onChiTietCung: () {},
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => chiCung = 8),
                    child: const Text('đổi sang Quan Lộc'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => chiCung = 1),
                    child: const Text('đổi sang Huynh Đệ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Luận nhanh — cung Mệnh · khung Năm nay'), findsOneWidget);

    // Đổi cung khi đóng (như chạm ô cung trên bàn): tiêu đề đổi
    // ngay, câu khuynh hướng cung mới/cũ đều không hiện.
    await tester.tap(find.text('đổi sang Quan Lộc'));
    await tester.pumpAndSettle();
    expect(
      find.text('Luận nhanh — cung Quan Lộc · khung Năm nay'),
      findsOneWidget,
    );
    for (final c in [0, 8]) {
      final cau = TuViLuanNhanh.luan(
        chart,
        chiCung: c,
        khung: KhungThoiGian.namNay,
      ).cauKhuynhHuong;
      expect(find.textContaining(cau), findsNothing, reason: 'cung $c');
    }
    expect(find.textContaining('Thuận mạnh nhất'), findsNothing);

    // Cung ngoài thí điểm: đóng không hiện dòng chưa có luận
    // nhanh, mở mới hiện.
    await tester.tap(find.text('đổi sang Huynh Đệ'));
    await tester.pumpAndSettle();
    expect(
      find.text('Luận nhanh — cung Huynh Đệ · khung Năm nay'),
      findsOneWidget,
    );
    expect(find.textContaining('chưa có luận nhanh'), findsNothing);
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('chưa có luận nhanh'), findsWidgets);

    // Đổi khung trong lúc mở rồi thu gọn: tiêu đề khung cập nhật,
    // nội dung không lộ ở trạng thái đóng.
    await tester.tap(find.text('Lựa chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đại hạn'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Thu gọn Luận nhanh'));
    await tester.tap(find.text('Thu gọn Luận nhanh'));
    await tester.pumpAndSettle();
    expect(
      find.text('Luận nhanh — cung Huynh Đệ · khung Đại hạn'),
      findsOneWidget,
    );
    expect(find.textContaining('chưa có luận nhanh'), findsNothing);
  });

  testWidgets('badge sáu trạng thái nguyên văn + nhãn nguồn + hủy khi đóng', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final bai = baiLuanSauOfflineTuLaSo(laCH1());
    final ca = <(TrangThaiLuanSau, BadgeAiLuanSau?, String)>[
      (TrangThaiLuanSau.offline, null, 'Chưa chạy AI'),
      (TrangThaiLuanSau.dangTai, null, 'Đang chạy AI…'),
      (TrangThaiLuanSau.ai, null, 'Bản AI'),
      (TrangThaiLuanSau.ai, BadgeAiLuanSau.banAiMotPhan, 'Bản AI một phần'),
      (TrangThaiLuanSau.loi, null, 'AI lỗi — đang hiện bản offline'),
      (TrangThaiLuanSau.daHuy, null, 'Đã hủy — đang hiện bản offline'),
    ];
    for (final (trangThai, badge, nhanBadge) in ca) {
      var huy = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: LuanSauSection(
                bai: bai,
                trangThai: trangThai,
                badgeAi: badge,
                thongBaoTrangThai: 'thông báo trạng thái không hiện khi đóng',
                onYeuCauAi: () {},
                onHuyAi: () => huy++,
                onThuLaiAi: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(nhanBadge), findsOneWidget, reason: nhanBadge);
      expect(find.text('Luận sâu — năm 2026'), findsOneWidget);
      expect(
        find.text(
          trangThai == TrangThaiLuanSau.ai
              ? 'Khung app dựng · đoạn nối AI (bản thử nghiệm)'
              : 'Thử nghiệm — chưa duyệt chuyên gia · khung app dựng',
        ),
        findsOneWidget,
        reason: 'nhãn nguồn $nhanBadge',
      );
      // Đóng: không nội dung luận, không dải nhịp/thẻ tháng,
      // không thông báo trạng thái (chỉ badge nói trạng thái).
      for (final lo in [
        bai.cauKhuynhHuong,
        bai.thuanNhat,
        bai.canChuY,
        'Luận tổng năm',
        '1 V',
        'thông báo trạng thái không hiện khi đóng',
      ]) {
        expect(find.textContaining(lo), findsNothing, reason: lo);
      }
      // Badge semantics chữ đầy đủ + liveRegion; nút mở expanded.
      expect(
        tester.getSemantics(find.byKey(const ValueKey('luan-sau-badge-ai'))),
        matchesSemantics(
          label: 'Trạng thái AI: $nhanBadge',
          isLiveRegion: true,
        ),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('luan-sau-nut-mo-dong'))),
        matchesSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
          label: 'Mở Luận sâu',
        ),
      );
      // Nút hủy chỉ khi đang chạy, vẫn thấy ở trạng thái đóng.
      if (trangThai == TrangThaiLuanSau.dangTai) {
        final nutHuy = find.byKey(const ValueKey('luan-sau-nut-huy-khi-dong'));
        expect(nutHuy, findsOneWidget);
        expect(tester.getSize(nutHuy).height, greaterThanOrEqualTo(48));
        await tester.tap(find.text('Hủy lượt AI'));
        expect(huy, 1);
      } else {
        expect(find.text('Hủy lượt AI'), findsNothing);
      }
    }
    handle.dispose();
  });

  Future<void> bomNoi(
    WidgetTester tester, {
    ChatAiLuanSauFn? chatAi,
    TuViChart? chart,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: LuanSauNoiSection(chart: chart ?? laCH1(), chatAi: chatAi),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('đang chạy thu gọn: badge + hủy khi đóng, hủy xong badge hủy', (
    tester,
  ) async {
    cauHinhByok();
    final treo = Completer<PhanHoiAiLuanSau>();
    await bomNoi(tester, chatAi: (_) => treo.future);
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Nhờ AI viết đoạn nối'), 300);
    await tester.tap(find.text('Nhờ AI viết đoạn nối'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đồng ý'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Đang chạy AI…'), findsOneWidget);
    // Thu gọn trong lúc đang chạy: badge + nút hủy vẫn thấy,
    // nội dung luận không lộ.
    await tester.ensureVisible(find.text('Thu gọn Luận sâu'));
    await tester.pump();
    await tester.tap(find.text('Thu gọn Luận sâu'));
    await tester.pump();
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Đang chạy AI…'), findsOneWidget);
    expect(find.text('Hủy lượt AI'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);
    await tester.tap(find.text('Hủy lượt AI'));
    await tester.pump();
    // Request đang bay không ngắt được; phản hồi về sau hủy bị
    // bỏ, badge mới chuyển đã hủy.
    treo.complete(const PhanHoiAiLuanSau('{}'));
    await tester.pumpAndSettle();
    expect(find.text('Đã hủy — đang hiện bản offline'), findsOneWidget);
    expect(find.text('Hủy lượt AI'), findsNothing);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'nut-mo-dong-luan-sau',
    );
  });

  testWidgets('lỗi khi đóng hiện badge lỗi; một phần badge một phần', (
    tester,
  ) async {
    cauHinhByok();
    await bomNoi(tester, chatAi: (_) async => throw Exception('provider loi'));
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Nhờ AI viết đoạn nối'), 300);
    await tester.tap(find.text('Nhờ AI viết đoạn nối'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(find.text('AI lỗi — đang hiện bản offline'), findsOneWidget);
    await tester.ensureVisible(find.text('Thu gọn Luận sâu'));
    await tester.tap(find.text('Thu gọn Luận sâu'));
    await tester.pumpAndSettle();
    expect(find.text('AI lỗi — đang hiện bản offline'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);

    // AI giữ một phần (thiếu 2 đoạn nối lớp 2 cả khi thử lại):
    // badge "Đoạn nối AI x/23 slot · Bản AI một phần" + nhãn
    // nguồn AI, đóng vẫn giữ.
    PhanHoiAiLuanSau thieuHaiMuc(YeuCauAiLuanSau yeuCau) {
      final payload =
          jsonDecode(yeuCau.messages.last['content']!) as Map<String, dynamic>;
      final goc = traLoiKhungKhoa(yeuCau);
      if (payload['nhom'] != 'lop2') return goc;
      final json = jsonDecode(goc.noiDung) as Map<String, dynamic>;
      (json['doanNoi'] as List).removeRange(0, 2);
      return PhanHoiAiLuanSau(jsonEncode(json));
    }

    await tester.pumpWidget(const SizedBox());
    cauHinhByok();
    await bomNoi(tester, chatAi: (yc) async => thieuHaiMuc(yc));
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Nhờ AI viết đoạn nối'), 300);
    await tester.tap(find.text('Nhờ AI viết đoạn nối'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('slot · Bản AI một phần'),
      findsOneWidget,
    );
    expect(
      find.text('Khung app dựng · đoạn nối AI (bản thử nghiệm)'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Thu gọn Luận sâu'));
    await tester.tap(find.text('Thu gọn Luận sâu'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('slot · Bản AI một phần'),
      findsOneWidget,
    );
    expect(find.text('Luận tổng năm'), findsNothing);

    // Đổi lá số: badge về chưa chạy, thẻ về đóng.
    final laKhac = TuViEngine.lap(
      TuViInput(
        ngay: 5,
        thang: 1,
        nam: 2000,
        gio: 10,
        phut: 0,
        gioiTinh: GioiTinh.nam,
        namXem: 2027,
      ),
    );
    await bomNoi(tester, chart: laKhac);
    expect(find.text('Luận sâu — năm 2027'), findsOneWidget);
    expect(find.text('Chưa chạy AI'), findsOneWidget);
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);
  });

  testWidgets('N5: khi mở chỉ badge liveRegion; hủy đưa tiêu điểm về nút', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final bai = baiLuanSauOfflineTuLaSo(laCH1());
    var trangThai = TrangThaiLuanSau.dangTai;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: LuanSauSection(
                bai: bai,
                trangThai: trangThai,
                moBanDau: true,
                onYeuCauAi: () {},
                onHuyAi: () =>
                    setState(() => trangThai = TrangThaiLuanSau.daHuy),
                onThuLaiAi: () {},
              ),
            ),
          ),
        ),
      ),
    );
    // Đang tải có thanh tiến trình chạy liên tục: pump thường,
    // không pumpAndSettle.
    await tester.pump();
    // Badge là liveRegion duy nhất; thông báo trạng thái khi
    // mở không liveRegion (không đọc trùng).
    expect(
      tester.getSemantics(find.byKey(const ValueKey('luan-sau-badge-ai'))),
      matchesSemantics(
        label: 'Trạng thái AI: Đang chạy AI…',
        isLiveRegion: true,
      ),
    );
    await tester.ensureVisible(
      find.text('Đang chờ AI viết đoạn nối… Bản offline vẫn hiện ở trên.'),
    );
    await tester.pump();
    expect(
      tester.getSemantics(
        find.text('Đang chờ AI viết đoạn nối… Bản offline vẫn hiện ở trên.'),
      ),
      matchesSemantics(
        label: 'Đang chờ AI viết đoạn nối… Bản offline vẫn hiện ở trên.',
        isLiveRegion: false,
      ),
    );
    // Hủy khi đang mở: tiêu điểm về nút mở/thu gọn.
    final nutHuy = find.byKey(const ValueKey('luan-sau-nut-huy-khi-mo'));
    await tester.ensureVisible(nutHuy);
    await tester.pump();
    await tester.tap(nutHuy);
    await tester.pumpAndSettle();
    expect(find.text('Đã hủy — đang hiện bản offline'), findsOneWidget);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'nut-mo-dong-luan-sau',
    );
    handle.dispose();
  });

  testWidgets('N7: đổi lá khi Luận nhanh đang mở (trang điều khiển) về đóng', (
    tester,
  ) async {
    var mo = true;
    var chart = laCH1();
    final laKhac = TuViEngine.lap(
      TuViInput(
        ngay: 5,
        thang: 1,
        nam: 2000,
        gio: 10,
        phut: 0,
        gioiTinh: GioiTinh.nam,
        namXem: 2027,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(
                children: [
                  LuanNhanhCard(
                    chart: chart,
                    chiCungChon: 0,
                    onChonCung: (_) {},
                    onHoiAI: () {},
                    onChiTietCung: () {},
                    mo: mo,
                    onDoiMo: (m) => setState(() => mo = m),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => chart = laKhac),
                    child: const Text('đổi lá'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Thuận mạnh nhất'), findsOneWidget);
    await tester.ensureVisible(find.text('đổi lá'));
    await tester.tap(find.text('đổi lá'));
    await tester.pumpAndSettle();
    expect(mo, isFalse);
    expect(find.text('Mở Luận nhanh'), findsOneWidget);
    expect(find.textContaining('Thuận mạnh nhất'), findsNothing);
  });

  testWidgets('N7: lập lá thứ hai qua trang, hai thẻ về đóng', (tester) async {
    await bomTrang(tester, man: const Size(360, 1200));
    await tester.tap(find.text('Mở Luận nhanh'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mở Luận sâu'));
    await tester.tap(find.text('Mở Luận sâu'));
    await tester.pumpAndSettle();
    expect(find.text('Luận tổng năm'), findsOneWidget);
    await tester.ensureVisible(find.text('Lá số khác'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lá số khác'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lập lá số'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lập lá số'));
    await tester.pumpAndSettle();
    expect(find.text('Mở Luận nhanh'), findsOneWidget);
    expect(find.text('Mở Luận sâu'), findsOneWidget);
    expect(find.text('Luận tổng năm'), findsNothing);
    expect(find.textContaining('Thuận mạnh nhất'), findsNothing);
  });

  test('tương phản badge/nút mở/nhãn nguồn ≥4,5:1', () {
    double tiLe(Color chu, Color nen) {
      final a = chu.computeLuminance();
      final b = nen.computeLuminance();
      return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
    }

    const g = GiayDoColors.chuan;
    final mau = <String, (Color, Color)>{
      'badge chưa chạy/hủy (chuPhuDam/theNoi)': (g.chuPhuDam, g.theNoi),
      'badge đang chạy/một phần (vangDam/theNoi)': (g.vangDam, g.theNoi),
      'badge bản AI (xanhTot/theNoi)': (g.xanhTot, g.theNoi),
      'badge lỗi (doSonDam/theNoi)': (g.doSonDam, g.theNoi),
      'nút mở (doSon/the)': (g.doSon, g.the),
      'nhãn nguồn (chuPhuDam/the)': (g.chuPhuDam, g.the),
      'tiêu đề (nauMuc/the)': (g.nauMuc, g.the),
    };
    for (final e in mau.entries) {
      final r = tiLe(e.value.$1, e.value.$2);
      // ignore: avoid_print
      print('tương phản ${e.key}: ${r.toStringAsFixed(2)}:1');
      expect(r, greaterThanOrEqualTo(4.5), reason: e.key);
    }
  });

  for (final (ten, phong) in [('100', 1.0), ('130', 1.3), ('200', 2.0)]) {
    testWidgets('mẫu 360x640 phóng $ten%: đóng + mở từng thẻ, đo chiều cao', (
      tester,
    ) async {
      final khoaAnh = await bomTrang(tester, phong: phong);
      double caoThe(Finder f) => tester.getSize(f).height;
      final caoNhanhDong = caoThe(find.byType(LuanNhanhCard));
      final caoSauDong = caoThe(find.byType(LuanSauNoiSection));
      // ignore: avoid_print
      print(
        'MT-08 phóng $ten% ĐÓNG: Luận nhanh '
        '${caoNhanhDong.toStringAsFixed(1)}dp, Luận sâu '
        '${caoSauDong.toStringAsFixed(1)}dp, hai thẻ '
        '${(caoNhanhDong + caoSauDong).toStringAsFixed(1)}dp = '
        '${((caoNhanhDong + caoSauDong) / 640 * 100).toStringAsFixed(1)}% '
        'màn 640dp (chưa tính lề/khoảng cách trang)',
      );
      await renderMau(tester, khoaAnh, 'mau-mt08-360x640-phong-$ten-dong.png');

      // Mở Luận nhanh (Luận sâu vẫn đóng).
      await tester.ensureVisible(find.text('Mở Luận nhanh'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mở Luận nhanh'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // ignore: avoid_print
      print(
        'MT-08 phóng $ten% MỞ Luận nhanh: thẻ cao '
        '${caoThe(find.byType(LuanNhanhCard)).toStringAsFixed(1)}dp',
      );
      await renderMau(
        tester,
        khoaAnh,
        'mau-mt08-360x640-phong-$ten-mo-luan-nhanh.png',
      );
      await tester.ensureVisible(find.text('Thu gọn Luận nhanh'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thu gọn Luận nhanh'));
      await tester.pumpAndSettle();

      // Mở Luận sâu (Luận nhanh đóng).
      await tester.ensureVisible(find.text('Mở Luận sâu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mở Luận sâu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // ignore: avoid_print
      print(
        'MT-08 phóng $ten% MỞ Luận sâu: thẻ cao '
        '${caoThe(find.byType(LuanSauNoiSection)).toStringAsFixed(1)}dp',
      );
      await renderMau(
        tester,
        khoaAnh,
        'mau-mt08-360x640-phong-$ten-mo-luan-sau.png',
      );

      if (phong == 2.0) {
        // Cấm ellipsis mọi dòng trong hai thẻ ở phóng 200%
        // (dòng lõi/tiêu đề/nhãn nguồn/badge đều xuống dòng).
        for (final the in [
          find.byType(LuanNhanhCard),
          find.byType(LuanSauSection),
        ]) {
          for (final w
              in find
                  .descendant(of: the, matching: find.byType(Text))
                  .evaluate()) {
            final text = w.widget as Text;
            expect(
              text.overflow,
              isNot(TextOverflow.ellipsis),
              reason: 'ellipsis: ${text.data}',
            );
          }
        }
        for (final nhan in ['Thu gọn Luận sâu']) {
          final nut = find.ancestor(
            of: find.text(nhan),
            matching: find.byType(OutlinedButton),
          );
          expect(tester.getSize(nut).height, greaterThanOrEqualTo(48));
        }
      }
    });
  }
}
