import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_bai_luan.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_file_native.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_file_sheet.dart';

/// Test hộp xuất + kênh native mock (thiết kế mục 6/12 B3):
/// chưa xem trước khóa Lưu/Chia sẻ, đổi lựa chọn mất hiệu
/// lực snapshot, công tắc reset tắt, SAF hủy/lưu/chưa xác
/// minh, chia sẻ vượt trần không gửi.

BaiXuat baiMau() => const BaiXuatTuViAiWrap(
  BaiXuatTuViAi(
    muc: [(nhan: 'Tổng quan', noiDung: 'Cung Mệnh có Thái Dương.')],
  ),
);

const ttMau = ThongTinKemTheo(
  hoTen: 'Nguyễn Văn Mẫu',
  ngayGioSinh: '15/06/1990, 10:30 (dương lịch)',
  cauHoi: 'Năm nay thế nào?',
  tenModel: 'model-mau',
);

Future<void> bamXemTruoc(WidgetTester tester) async {
  final nut = find.byKey(const ValueKey('xuat-file-xem-truoc'));
  await tester.scrollUntilVisible(
    nut,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(nut);
  await tester.pumpAndSettle();
}

Future<void> moHop(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) => FilledButton(
            onPressed: () =>
                moHopXuatFile(context, bai: baiMau(), thongTin: ttMau),
            child: const Text('Mở hộp xuất'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở hộp xuất'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('chưa xem trước khóa Lưu/Chia sẻ, xem trước mở khóa', (
    tester,
  ) async {
    await moHop(tester);
    final luu = find.byKey(const ValueKey('xuat-file-luu'));
    final chiaSe = find.byKey(const ValueKey('xuat-file-chia-se'));
    expect(tester.widget<FilledButton>(luu).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(chiaSe).onPressed, isNull);
    // Công tắc mặc định tắt hết.
    for (final tile in tester.widgetList<Switch>(find.byType(Switch))) {
      expect(tile.value, isFalse);
    }

    await bamXemTruoc(tester);
    expect(tester.widget<FilledButton>(luu).onPressed, isNotNull);
    expect(tester.widget<OutlinedButton>(chiaSe).onPressed, isNotNull);
    expect(find.textContaining('Tên file: TinhQue-TuViAI-'), findsOneWidget);
    // Xem trước nguyên văn không kèm họ tên/model mặc định.
    expect(find.textContaining('Nguyễn Văn Mẫu'), findsNothing);
    expect(find.textContaining('model-mau'), findsNothing);
  });

  testWidgets('đổi công tắc sau xem trước khóa lại Lưu/Chia sẻ', (
    tester,
  ) async {
    await moHop(tester);
    await bamXemTruoc(tester);
    await tester.tap(find.text('Kèm họ tên'));
    await tester.pumpAndSettle();
    final luu = find.byKey(const ValueKey('xuat-file-luu'));
    expect(tester.widget<FilledButton>(luu).onPressed, isNull);
    // Xem trước lại: họ tên vào bản xem trước.
    await bamXemTruoc(tester);
    expect(tester.widget<FilledButton>(luu).onPressed, isNotNull);
    await tester.scrollUntilVisible(
      find.byType(SelectableText),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final xemTruoc = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(xemTruoc.data, contains('Họ tên: Nguyễn Văn Mẫu'));
  });

  group('kênh native mock', () {
    const kenh = MethodChannel(XuatFileNative.tenKenh);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    SnapshotXuat chup() => SnapshotXuat.dongBang(
      bai: baiMau(),
      dinhDang: DinhDangXuat.txt,
      luaChon: const LuaChonKemTheo(),
      thongTin: ttMau,
      thoiDiemXuat: DateTime(2026, 12, 16, 14, 30, 5),
      phienBanApp: '1.0.0-2018',
      maNgauNhien: 'a1b2',
    );

    tearDown(() => messenger.setMockMethodCallHandler(kenh, null));

    test('SAF lưu đạt: tên thật + kích thước khớp', () async {
      final s = chup();
      messenger.setMockMethodCallHandler(kenh, (call) async {
        expect(call.method, 'luuSaf');
        expect(call.arguments['tenFile'], s.tenFile);
        expect(call.arguments['mime'], 'text/plain');
        return {
          'trangThai': 'da_luu',
          'tenThat': 'TinhQue-TuViAI-20261216-143005-a1b2 (1).txt',
          'kichThuoc': s.dungLuongByte,
        };
      });
      final kq = await const XuatFileNative().luuSaf(s);
      expect(kq.trangThai, TrangThaiLuuSaf.daLuu);
      expect(kq.thongBao, contains('(1).txt'));
    });

    test('SAF hủy: báo trung tính chưa lưu', () async {
      messenger.setMockMethodCallHandler(
        kenh,
        (call) async => {'trangThai': 'huy'},
      );
      final kq = await const XuatFileNative().luuSaf(chup());
      expect(kq.trangThai, TrangThaiLuuSaf.huy);
    });

    test('SAF ghi xong không đọc lại được: chưa xác minh', () async {
      messenger.setMockMethodCallHandler(
        kenh,
        (call) async => {'trangThai': 'da_luu', 'tenThat': null},
      );
      final kq = await const XuatFileNative().luuSaf(chup());
      expect(kq.trangThai, TrangThaiLuuSaf.chuaXacMinh);
    });

    test('SAF ghi dở xóa không được: cảnh báo file dở', () async {
      messenger.setMockMethodCallHandler(
        kenh,
        (call) async => {'trangThai': 'loi', 'fileDoDaXoa': false},
      );
      final kq = await const XuatFileNative().luuSaf(chup());
      expect(kq.trangThai, TrangThaiLuuSaf.loi);
      expect(kq.thongBao, contains('không xóa được file dở'));
    });

    test('chia sẻ vượt trần không gọi kênh', () async {
      var daGoi = false;
      messenger.setMockMethodCallHandler(kenh, (call) async {
        daGoi = true;
        return true;
      });
      final dai = SnapshotXuat.dongBang(
        bai: BaiXuatTuViAiWrap(
          BaiXuatTuViAi(muc: [(nhan: 'Tổng quan', noiDung: 'x' * 70000)]),
        ),
        dinhDang: DinhDangXuat.txt,
        luaChon: const LuaChonKemTheo(),
        thongTin: ttMau,
        thoiDiemXuat: DateTime(2026, 12, 16),
        phienBanApp: '1.0.0-2018',
        maNgauNhien: 'a1b2',
      );
      final loi = await const XuatFileNative().chiaSeText(dai);
      expect(loi, contains('vượt trần chia sẻ text'));
      expect(daGoi, isFalse);
    });
  });

  testWidgets('phóng chữ 200% khổ 360x640 không tràn, nút chạm được', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () =>
                  moHopXuatFile(context, bai: baiMau(), thongTin: ttMau),
              child: const Text('Mở hộp xuất'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở hộp xuất'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final luu = find.byKey(const ValueKey('xuat-file-luu'));
    expect(luu, findsOneWidget);
    final rect = tester.getRect(luu);
    expect(rect.bottom, lessThanOrEqualTo(640));
    expect(find.byKey(const ValueKey('xuat-file-dong')), findsOneWidget);
    // B1: toàn bộ chữ cảnh báo cố định nằm trong rect thấy,
    // không cuộn nội bộ, nằm trên nút Chia sẻ/Lưu.
    final canhBao = find.byKey(const ValueKey('xuat-file-canh-bao-co-dinh'));
    expect(canhBao, findsOneWidget);
    expect(
      tester.widget<Text>(canhBao).data,
      'Cảnh báo: cân nhắc trước khi gửi file; xóa trong ứng '
      'dụng không xóa file ngoài.',
    );
    final rectCanhBao = tester.getRect(canhBao);
    expect(rectCanhBao.top, greaterThanOrEqualTo(0));
    expect(rectCanhBao.bottom, lessThanOrEqualTo(640));
    expect(rectCanhBao.left, greaterThanOrEqualTo(0));
    expect(rectCanhBao.right, lessThanOrEqualTo(360));
    final chiaSe = find.byKey(const ValueKey('xuat-file-chia-se'));
    expect(rectCanhBao.bottom, lessThanOrEqualTo(tester.getRect(chiaSe).top));
    expect(
      find.ancestor(of: canhBao, matching: find.byType(SingleChildScrollView)),
      findsNothing,
    );
    // Giải thích dài nằm trong danh sách cuộn chính.
    expect(
      find.textContaining('ứng dụng đích có thể cắt ngắn'),
      findsOneWidget,
    );
  });

  testWidgets('đóng rồi mở lại: công tắc reset tắt', (tester) async {
    await moHop(tester);
    await tester.tap(find.text('Kèm họ tên'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('xuat-file-dong')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở hộp xuất'));
    await tester.pumpAndSettle();
    for (final tile in tester.widgetList<Switch>(find.byType(Switch))) {
      expect(tile.value, isFalse);
    }
  });

  testWidgets('semantics công tắc/radio: nhãn + trạng thái (S2)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await moHop(tester);

    // Nhãn đọc đúng một lần (không nhân đôi label + Text con),
    // trạng thái toggled/selected khớp lựa chọn.
    void kiemCongTac(String nhan, bool bat) {
      final node = tester.getSemantics(find.bySemanticsLabel(nhan));
      final data = node.getSemanticsData();
      expect(data.label, nhan);
      expect(
        data.flagsCollection.isToggled,
        bat ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        reason: nhan,
      );
    }

    void kiemRadio(String nhan, bool chon) {
      final node = tester.getSemantics(find.bySemanticsLabel(nhan));
      final data = node.getSemanticsData();
      expect(data.label, nhan);
      expect(
        data.flagsCollection.isSelected,
        chon ? ui.Tristate.isTrue : ui.Tristate.isFalse,
        reason: nhan,
      );
    }

    kiemRadio('TXT — mở được mọi máy', true);
    kiemRadio('Markdown (.md) — cho ghi chú/Word', false);

    // Công tắc dưới nếp gấp: cuộn tới mới có trong cây semantics.
    await tester.scrollUntilVisible(
      find.text('Kèm ngày giờ sinh'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    kiemCongTac('Kèm họ tên', false);
    kiemCongTac('Kèm ngày giờ sinh', false);
    await tester.scrollUntilVisible(
      find.text('Kèm tên model'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    kiemCongTac('Kèm câu hỏi gốc', false);
    final model = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^Kèm tên model')),
    );
    expect(
      model.getSemanticsData().flagsCollection.isToggled,
      ui.Tristate.isFalse,
    );
    expect(model.getSemanticsData().label, contains('Mặc định chỉ ghi'));

    await tester.scrollUntilVisible(
      find.text('Kèm họ tên'),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kèm họ tên'));
    await tester.pumpAndSettle();
    kiemCongTac('Kèm họ tên', true);
    handle.dispose();
  });

  testWidgets('đóng hộp: tiêu điểm quay lại nút Xuất (N1/S1)', (tester) async {
    final focusNut = FocusNode(debugLabel: 'nut-xuat-test');
    addTearDown(focusNut.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              focusNode: focusNut,
              onPressed: () => moHopXuatFile(
                context,
                bai: baiMau(),
                thongTin: ttMau,
                focusQuayLai: focusNut,
              ),
              child: const Text('Xuất file bài luận'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Xuất file bài luận'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('xuat-file-dong')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('xuat-file-dong')));
    await tester.pumpAndSettle();
    expect(focusNut.hasFocus, isTrue);
  });

  testWidgets('đang xử lý lưu: vuốt/bấm ngoài không đóng hộp (S7)', (
    tester,
  ) async {
    const kenh = MethodChannel(XuatFileNative.tenKenh);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final dangCho = Completer<Map<String, Object?>>();
    messenger.setMockMethodCallHandler(kenh, (call) => dangCho.future);
    // Nháp qua path_provider: cho hỏng để lượt lưu đi đường
    // byte trong bộ nhớ (IO thật kẹt trong fake-async của
    // testWidgets), kênh SAF vẫn được gọi và chờ completer.
    const kenhPath = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(
      kenhPath,
      (call) async => throw MissingPluginException('test'),
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(kenh, null);
      messenger.setMockMethodCallHandler(kenhPath, null);
    });

    await moHop(tester);
    await bamXemTruoc(tester);
    await tester.tap(find.byKey(const ValueKey('xuat-file-luu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Bấm vùng ngoài hộp (barrier phía trên) + vuốt hộp xuống.
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('xuat-file-canh-bao-co-dinh')),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('xuat-file-luu')), findsOneWidget);
    // Nút đóng khóa khi đang xử lý.
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('xuat-file-dong')))
          .onPressed,
      isNull,
    );
    dangCho.complete({'trangThai': 'huy'});
    await tester.pumpAndSettle();
    expect(find.textContaining('Đã hủy chọn nơi lưu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('xuat-file-dong')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('xuat-file-luu')), findsNothing);
  });
}
