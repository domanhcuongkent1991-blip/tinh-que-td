// Test giao diện Lịch (làn B): 320dp + cỡ chữ 1,3× + tháng 6 tuần
// (tháng 3/2026 bắt đầu Chủ nhật, 31 ngày → lưới thứ Hai có 6 tuần),
// thẻ Hôm nay, semantics ô ngày, chi tiết đủ trường, đổi âm↔dương.
//
// Engine giả cấp đủ trường để kiểm bố cục; dữ liệu trong fixture là
// minh họa bố cục, không phải dữ liệu lịch thật (skill giấy dó).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/lich/logic/lich_engine_lan_a.dart';
import 'package:tinhque/lich/logic/lich_engine_tam.dart';
import 'package:tinhque/lich/model/lich_ngay.dart';
import 'package:tinhque/lich/pages/doi_ngay_dialog.dart';
import 'package:tinhque/lich/pages/lich_chi_tiet_page.dart';
import 'package:tinhque/lich/pages/lich_thang_page.dart';

/// Engine giả: âm lịch thật qua vnlunar (engine tạm) + trường hiển thị
/// mẫu để kiểm chip/dấu/bố cục.
class _EngineGia extends LichEngineTam {
  const _EngineGia();

  @override
  LichNgay ngay(DateTime duong) {
    final goc = super.ngay(duong);
    final laLe = duong.month == 3 && duong.day == 8;
    return LichNgay(
      duong: goc.duong,
      amNgay: goc.amNgay,
      amThang: goc.amThang,
      amNam: goc.amNam,
      amNhuan: goc.amNhuan,
      canChiNgay: 'Giáp Tý',
      canChiThang: 'Đinh Mão',
      canChiNam: 'Bính Ngọ',
      napAmNgay: 'Hải Trung Kim',
      tuTru: 'Bính Ngọ · Tân Mão · Giáp Tý',
      hoangDao: duong.day.isOdd,
      thanNgay: duong.day.isOdd ? 'Thanh Long' : 'Huyền Vũ',
      truc: 'Kiến',
      mucDanhGia: duong.day.isOdd ? MucDanhGiaNgay.tot : MucDanhGiaNgay.binh,
      lyDoDanhGia: const ['Hoàng đạo Thanh Long', 'Trực Kiến hợp khởi sự'],
      gioHoangDao: const [
        GioHoangDao(chi: 'Tý', khungGio: '23:00–01:00'),
        GioHoangDao(chi: 'Thìn', khungGio: '07:00–09:00'),
        GioHoangDao(chi: 'Tỵ', khungGio: '09:00–11:00'),
      ],
      nenLam: const ['Khởi sự việc mới', 'Đi xa'],
      nenTranh: const ['Động thổ'],
      huongHyThan: 'Đông Nam',
      huongTaiThan: 'Đông',
      huongHacThan: 'Bắc',
      tuoiXung: const ['Ngọ'],
      tuoiHop: const ['Thân', 'Thìn'],
      tietKhiHienTai: 'Kinh Trập',
      tietKhiKeTiep: 'Xuân Phân',
      ngayGiaoTietKeTiep: DateTime(2026, 3, 20),
      ngayKy: const ['Tam Nương'],
      le: laLe ? const [LeNgay(ten: 'Quốc tế Phụ nữ')] : const [],
      saoTot: const ['Thiên Đức'],
      saoXau: const ['Nguyệt Phá'],
      soNgayDenTet: 320,
      ngayDuongTet: DateTime(2027, 2, 6),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Phông thật để đo bố cục (Ahem rộng 1em/ký tự gây tràn giả).
    final serif = FontLoader('Noto Serif')
      ..addFont(rootBundle.load('assets/fonts/NotoSerif-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSerif-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSerif-Bold.ttf'));
    await serif.load();
    final sans = FontLoader('Noto Sans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSans-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await sans.load();
  });

  Future<void> bomMan(
    WidgetTester tester,
    Widget man, {
    Size size = const Size(320, 640),
    double tiLeChu = 1.3,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(tiLeChu)),
          child: child!,
        ),
        home: man,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Lịch tháng 320dp + 1,3× + tháng 6 tuần: không tràn, thẻ Hôm nay, chọn hôm nay không thẻ dưới',
    (tester) async {
      // 15/3/2026: tháng 3/2026 bắt đầu Chủ nhật → lưới 6 tuần.
      await bomMan(
        tester,
        LichThangPage(
          engine: const _EngineGia(),
          homNay: DateTime(2026, 3, 15),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'không tràn bố cục');

      // Thẻ Hôm nay đầu màn (sentence case); icon tự vẽ Hướng 1,
      // không còn Icons.history/settings.
      expect(find.textContaining('Hôm nay ·'), findsOneWidget);
      // Thẻ Hôm nay hiện đủ khoảng giờ hoàng đạo, không chỉ giờ bắt
      // đầu (soát 2010 bug 7).
      expect(find.text('Tý · 23–01'), findsOneWidget);
      expect(find.byIcon(Icons.history), findsNothing);
      expect(find.byIcon(Icons.settings), findsNothing);
      expect(find.byTooltip('Nhắc việc & giỗ'), findsOneWidget);
      expect(find.byTooltip('Lịch sử'), findsOneWidget);
      expect(find.byTooltip('Cài đặt'), findsOneWidget);
      // Hàng thứ bắt đầu T2, CN cuối (cuộn tới lưới — thẻ Hôm nay cao
      // ở cỡ chữ 1,3×, lưới nằm dưới nếp gấp máy 320×640; ListView
      // dựng lười nên tiêu đề tháng cũng phải cuộn tới mới có).
      await tester.scrollUntilVisible(
        find.text('Tháng 3 · 2026'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Tháng 3 · 2026'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('T2'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('T2'), findsOneWidget);
      expect(find.text('CN'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Ngày chọn mặc định là hôm nay: thẻ Hôm nay đã đủ, KHÔNG có
      // thẻ dưới/nút Chi tiết lặp lại (hồi quy ảnh chụp 12/12/2026).
      expect(find.text('Chi tiết'), findsNothing);

      // Cuộn xuống cuối lưới: ô 31/3 + dòng quy ước hiện, vẫn không tràn.
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('Hoàng đạo và hắc đạo tính theo tháng âm'),
        findsOneWidget,
      );
      expect(find.text('Chi tiết'), findsNothing);
    },
  );

  testWidgets('Ô ngày semantics đủ dương + âm + hoàng/hắc + lễ', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await bomMan(
      tester,
      LichThangPage(engine: const _EngineGia(), homNay: DateTime(2026, 3, 15)),
      size: const Size(320, 900),
      tiLeChu: 1.0,
    );
    // 8/3/2026 Chủ nhật, có lễ fixture; âm lịch thật qua vnlunar.
    final am = const LichEngineTam().ngay(DateTime(2026, 3, 8));
    expect(
      find.bySemanticsLabel(
        RegExp('Chủ nhật 8 tháng 3 năm 2026, ${am.nhanAm}.*Quốc tế Phụ nữ'),
      ),
      findsOneWidget,
    );
    // 15/3 hôm nay, ngày lẻ → hoàng đạo fixture.
    expect(
      find.bySemanticsLabel(RegExp('15 tháng 3 năm 2026.*hoàng đạo.*hôm nay')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('Chọn ngày khác: thẻ gọn + nút Chi tiết, không lặp nhãn; '
      'chọn lại hôm nay thì thẻ dưới biến mất', (tester) async {
    await bomMan(
      tester,
      LichThangPage(engine: const _EngineGia(), homNay: DateTime(2026, 3, 15)),
      size: const Size(320, 900),
      tiLeChu: 1.0,
    );
    // Mặc định chọn hôm nay → không thẻ dưới.
    expect(find.text('Chi tiết'), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp('10 tháng 3 năm 2026')));
    await tester.pumpAndSettle();
    // Thẻ gọn: thứ (hoa chữ đầu) + dương, kèm nút Chi tiết.
    expect(find.textContaining('Thứ Ba 10/03/2026'), findsOneWidget);
    expect(find.text('Chi tiết'), findsOneWidget);
    final dongThe = tester.widget<Text>(find.textContaining('10/03/2026'));
    expect(dongThe.maxLines, 1, reason: 'thẻ ngày chọn gọn một dòng');
    // Thẻ gọn chỉ ghi hoàng/hắc đạo của ngày chọn (10/3 chẵn →
    // Hắc đạo), không lặp nhãn mức Tốt/Bình thường của thẻ Hôm nay
    // (15/3 lẻ → Hoàng đạo Thanh Long + Tốt).
    // "Hoàng đạo · Thanh Long" của thẻ Hôm nay đúng một; chữ
    // "Hoàng đạo"/"Hắc đạo" trần là chú thích dưới lưới lịch.
    expect(find.textContaining('Hoàng đạo · Thanh Long'), findsOneWidget);
    expect(find.textContaining('Tốt'), findsOneWidget);
    expect(find.textContaining('Hắc đạo'), findsWidgets);
    expect(find.textContaining('Bình thường'), findsNothing);

    // Chọn lại hôm nay → thẻ dưới biến mất.
    final oHomNay = find.bySemanticsLabel(
      RegExp('15 tháng 3 năm 2026.*hoàng đạo.*hôm nay'),
    );
    await tester.ensureVisible(oHomNay);
    await tester.pumpAndSettle();
    await tester.tap(oHomNay);
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết'), findsNothing);
  });

  testWidgets('Tiêu đề tháng hiện đủ năm ở 320dp + 1,3×, không co chữ', (
    tester,
  ) async {
    await bomMan(
      tester,
      LichThangPage(engine: const _EngineGia(), homNay: DateTime(2026, 12, 12)),
      size: const Size(320, 900),
      tiLeChu: 1.3,
    );
    final tieuDe = find.text('Tháng 12 · 2026');
    expect(tieuDe, findsOneWidget);
    // Chữ không bị cắt: bề rộng vẽ ra nằm trong vùng giữa hai nút
    // ‹ › (320 - lề 32 - 2 nút 48 = 192dp) và một dòng duy nhất.
    final rect = tester.getRect(tieuDe);
    expect(rect.width, lessThanOrEqualTo(192));
    // Không FittedBox co chữ nữa (soát 2010): tối đa 2 dòng,
    // phóng chữ hệ thống phải to thật.
    expect(tester.widget<Text>(tieuDe).maxLines, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Chi tiết ngày 320dp + 1,3×: số âm to, nhãn 3 mức + lý do, đủ trường, không chữ lịch báo',
    (tester) async {
      final handle = tester.ensureSemantics();
      await bomMan(
        tester,
        LichChiTietPage(
          ngayDuong: DateTime(2026, 3, 15),
          engine: const _EngineGia(),
          bayGio: DateTime(2026, 3, 15, 8, 30),
        ),
      );
      expect(tester.takeException(), isNull);
      // Số âm to: 27 tháng 1 âm (15/3/2026 qua vnlunar — kiểm bằng engine).
      final am = const LichEngineTam().ngay(DateTime(2026, 3, 15));
      expect(find.text('${am.amNgay}'), findsWidgets);
      expect(find.textContaining('Tháng ${am.amThang}'), findsWidgets);
      expect(find.textContaining('Hoàng đạo'), findsWidgets);
      expect(find.textContaining('● Tốt'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Lý do đánh giá'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Lý do đánh giá'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Giờ hoàng đạo'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Giờ hoàng đạo'), findsOneWidget);
      // Giờ Thìn 07–09 đang chạy lúc 8:30.
      expect(
        find.bySemanticsLabel(RegExp('Giờ Thìn.*đang chạy')),
        findsOneWidget,
      );
      // Thuật ngữ đã duyệt: không còn "lịch báo"/"Giờ tốt".
      expect(find.textContaining('Lịch báo'), findsNothing);
      expect(find.textContaining('lịch báo'), findsNothing);
      expect(find.textContaining('Giờ tốt'), findsNothing);

      // Cuộn từng mục: hiện đủ, không tràn (ListView dựng lười).
      for (final muc in [
        'Theo trực Kiến (tham khảo)',
        'Hướng xuất hành',
        'Ngày kỵ',
        'Tiết khí',
        'Tứ trụ (năm đổi Lập Xuân)',
        'Đổi âm – dương',
      ]) {
        await tester.scrollUntilVisible(
          find.textContaining(muc).first,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'tràn ở mục $muc');
        expect(find.textContaining(muc), findsWidgets, reason: 'thiếu $muc');
      }
      handle.dispose();
    },
  );

  testWidgets('Đổi âm↔dương: lỗi 31/2 và tháng nhuận sai năm tại chỗ', (
    tester,
  ) async {
    await bomMan(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => showDoiNgayDialog(
                context,
                engine: const LichEngineTam(),
                ngayDuongBanDau: DateTime(2026, 2, 28),
                onMoNgay: (_) {},
              ),
              child: const Text('Mở đổi ngày'),
            ),
          ),
        ),
      ),
      tiLeChu: 1.0,
    );
    await tester.tap(find.text('Mở đổi ngày'));
    await tester.pumpAndSettle();

    // Dương 31/2/2026 không tồn tại.
    await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '31');
    await tester.tap(find.text('Đổi ngày'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('không tồn tại trong dương lịch'),
      findsOneWidget,
    );

    // Âm → dương: 1/1/2026 âm = Tết 17/2/2026 dương.
    await tester.tap(find.text('Âm → Dương'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '1');
    await tester.enterText(find.widgetWithText(TextField, 'Tháng'), '1');
    await tester.enterText(find.widgetWithText(TextField, 'Năm'), '2026');
    await tester.tap(find.text('Đổi ngày'));
    await tester.pumpAndSettle();
    expect(find.textContaining('17/02/2026'), findsOneWidget);
    expect(find.text('Mở ngày này'), findsOneWidget);

    // Sửa số sau khi có kết quả: kết quả cũ + nút Mở ngày này biến
    // mất ngay (soát 2010 bug 9), không mở nhầm ngày của số cũ.
    await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '2');
    await tester.pumpAndSettle();
    expect(find.textContaining('17/02/2026'), findsNothing);
    expect(find.text('Mở ngày này'), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '1');
    await tester.tap(find.text('Đổi ngày'));
    await tester.pumpAndSettle();
    expect(find.textContaining('17/02/2026'), findsOneWidget);

    // Tháng 1 nhuận năm 2026 không có → lỗi tại chỗ.
    await tester.tap(find.text('Tháng nhuận'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đổi ngày'));
    await tester.pumpAndSettle();
    expect(find.textContaining('không có tháng 1 nhuận'), findsOneWidget);
  });

  testWidgets('Ô đệm ngoài 1900–2100 chạm không nhảy tháng (lưới 12/2100)', (
    tester,
  ) async {
    await bomMan(
      tester,
      LichThangPage(
        engine: const LichEngineLanA(),
        homNay: DateTime(2100, 12, 15),
      ),
      size: const Size(320, 900),
      tiLeChu: 1.0,
    );
    expect(find.text('Tháng 12 · 2100'), findsOneWidget);
    final oDem = find.bySemanticsLabel(RegExp('1 tháng 1 năm 2101'));
    await tester.ensureVisible(oDem);
    await tester.pumpAndSettle();
    await tester.tap(oDem);
    await tester.pumpAndSettle();
    // Vẫn ở tháng 12/2100, không mở chi tiết ngày ngoài phạm vi.
    expect(find.text('Tháng 12 · 2100'), findsOneWidget);
    expect(find.text('Tháng 1 · 2101'), findsNothing);
    expect(find.text('Chi tiết ngày'), findsNothing);
  });

  testWidgets(
    'Đổi âm Chạp 2100 sang dương 2101: báo kết quả, không nút mở chi tiết',
    (tester) async {
      await bomMan(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => showDoiNgayDialog(
                  context,
                  engine: const LichEngineLanA(),
                  ngayDuongBanDau: DateTime(2100, 12, 31),
                  onMoNgay: (_) {},
                ),
                child: const Text('Mở đổi ngày'),
              ),
            ),
          ),
        ),
        tiLeChu: 1.0,
      );
      await tester.tap(find.text('Mở đổi ngày'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Âm → Dương'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '29');
      await tester.enterText(find.widgetWithText(TextField, 'Tháng'), '12');
      await tester.enterText(find.widgetWithText(TextField, 'Năm'), '2100');
      await tester.tap(find.text('Đổi ngày'));
      await tester.pumpAndSettle();
      expect(find.textContaining('ngoài phạm vi xem chi tiết'), findsOneWidget);
      expect(find.text('Mở ngày này'), findsNothing);
    },
  );

  test('Engine tạm: lưới tháng tuần thứ Hai, đổi âm↔dương vòng tròn', () {
    const e = LichEngineTam();
    final luoi = e.luoiThang(2026, 3);
    expect(luoi.length, 42, reason: 'tháng 3/2026 lưới 6 tuần');
    expect(luoi.first.duong, DateTime(2026, 2, 23)); // thứ Hai đệm đầu
    expect(luoi.first.duong.weekday, DateTime.monday);
    // Tết 2026: 1/1 âm = 17/2/2026 dương.
    expect(e.amSangDuong(1, 1, 2026), DateTime(2026, 2, 17));
    final tet = e.ngay(DateTime(2026, 2, 17));
    expect((tet.amNgay, tet.amThang, tet.amNam), (1, 1, 2026));
    // 30 tháng thiếu / nhuận sai → null.
    expect(e.amSangDuong(1, 1, 2026, nhuan: true), isNull);
  });

  _testAdapterLanA();
}

void _testAdapterLanA() {
  test('Adapter làn A: đủ trường hiển thị, lưới tháng có dấu lễ/hoàng đạo', () {
    const e = LichEngineLanA();
    // Ví dụ trong docs/nghien-cuu/lich-api-lan-a.md (12/12/2026).
    final n = e.ngay(DateTime(2026, 12, 12));
    expect((n.amNgay, n.amThang, n.amNam), (4, 11, 2026));
    expect(n.canChiNgay, 'Canh Thân');
    expect(n.hoangDao, isTrue);
    expect(n.thanNgay, 'Thanh Long');
    expect(n.truc, 'Thành');
    expect(n.mucDanhGia, MucDanhGiaNgay.tot);
    expect(n.lyDoDanhGia, isNotEmpty);
    expect(n.gioHoangDao.length, 6);
    expect(n.soNgayDenTet, 56);
    expect(n.huongHyThan, isNotNull);
    expect(n.tuoiXung, isNotEmpty);

    final luoi = e.luoiThang(2026, 12);
    expect(luoi.length % 7, 0);
    expect(luoi.any((o) => o.hoangDao != null), isTrue);
    // Đệm ngoài phạm vi 2100 không sập.
    expect(e.luoiThang(2100, 12), isNotEmpty);
    expect(e.amSangDuong(1, 1, 2026), DateTime(2026, 2, 17));
  });
}
