import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/data/kymon_dien_giai_repository.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/logic/kymon_goi_y.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/model/kymon_ten.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';
import 'package:tinhque/kymon/pages/widgets/dich_ma_horse_icon.dart';
import 'package:tinhque/kymon/pages/widgets/o_cung_kymon.dart';

import 'kymon_test_fixture.dart';

/// Trang bàn Kỳ Môn: bàn 3×3 đủ 9 cung, Nam trên, trung cung chỉ can
/// địa bàn, bấm cung mở chi tiết, không tràn ở 360×800.
void main() {
  late BanB7Mau mau;
  late KyMonDienGiai dienGiai;

  setUpAll(() async {
    mau = taiBanB7();
    // Nạp sẵn diễn giải để override provider (fake async trong
    // testWidgets không tự hoàn tất rootBundle — xem test chi
    // tiết cung).
    dienGiai = KyMonDienGiai.fromJson(
      await rootBundle.loadString('assets/data/kymon/dien_giai.json'),
    );
    // Nạp sẵn bảng cách cục (async thật) để cache static giữ
    // Future đã hoàn tất — nạp lần đầu trong fake-async của
    // testWidgets sẽ kẹt và không bao giờ hiện mục Cách cục.
    await KyMonCachCucRepository.load();
    // Nạp font Noto Sans thật của app để đo chiều rộng dòng phiếu: font
    // mặc định của flutter_test (Ahem) cho mỗi ký tự rộng đúng 1em,
    // gấp ~2 lần chữ thật nên không đo được "cắt 2 đầu" ở 360dp.
    final loader = FontLoader('Noto Sans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await loader.load();
  });

  setUp(() {
    // Luồng AI đọc settings qua SharedPreferences — mock rỗng
    // (chưa cấu hình key) cho mọi test của trang bàn.
    SharedPreferences.setMockInitialValues({});
  });

  /// BanPage là ConsumerStatefulWidget nên phải bọc ProviderScope.
  /// [textScale] mô phỏng cỡ chữ hệ thống của máy (vd 1.3 = "Lớn").
  Widget wrap(BanPage page, {double textScale = 1}) => ProviderScope(
    overrides: [kyMonDienGiaiProvider.overrideWith((ref) async => dienGiai)],
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: page,
    ),
  );

  BanPage banDayDu() => BanPage(
    ban: mau.ban,
    cachCuc: mau.cachCuc,
    goiYHuong: mau.goiYHuong,
    goiYGio: mau.goiYGio,
  );

  /// Tìm đoạn văn trong RichText (tiêu đề gợi ý vẽ bằng RichText nên
  /// find.text không thấy).
  Finder timRichText(String text) => find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText().contains(text),
  );

  testWidgets('fixture B7 parse đúng model thật của làn A', (tester) async {
    final ban = mau.ban;
    expect(ban.cung.length, 9);
    expect(batTu(ban), 'Bính Ngọ / Canh Tý / Kỷ Mùi / Nhâm Thân');
    expect(tenVietTiet(ban.tiet), 'Đại Tuyết');
    expect(moTaCuc(ban), 'Âm độn 1 cục');
    expect(tenVietNguyen(ban.nguyen), 'Hạ Nguyên');
    expect(nhanTrucPhu(ban), 'Trực phù: Thiên Bồng Lạc Cung 6');
    expect(nhanTrucSu(ban), 'Trực sử: Hưu Môn Lạc Cung 2');
    expect(tenViet(ban.canGiua), 'Quý');
    // Trung cung chỉ có can địa bàn Quý.
    final trung = ban.cungTheoSo(5)!;
    expect(trung.canDiaBan, ThienCan.quy);
    expect(trung.than, isNull);
    expect(trung.monThienBan, isNull);
    // "Cầm Quý" chỉ ở Ly 9.
    final ly = ban.cungTheoSo(9)!;
    expect(ly.canGiuaGui, ThienCan.quy);
    expect(ly.coThienCam, isTrue);
    // Cách cục fixture rỗng: theo định nghĩa Phản Ngâm chuẩn
    // (sao/môn đến cung đối diện cung gốc, đổi 12/12/2026) bàn B7
    // không có Phục/Phản Ngâm — 4 cung thiên can khắc can địa cũ
    // (2, 6, 8, 9) không còn gọi là Phản Ngâm.
    expect(mau.cachCuc, isEmpty);
    expect(mau.goiYHuong.length, 3);
  });

  testWidgets('bàn 3×3 đủ 9 cung, Nam (Ly 9) ở hàng trên giữa', (tester) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    final oCung = tester.widgetList<OCungKyMon>(find.byType(OCungKyMon));
    expect(oCung.length, 9);
    // Thứ tự hiển thị: Tốn 4 · Ly 9 · Khôn 2 / Chấn 3 · Trung 5 · Đoài 7 /
    // Cấn 8 · Khảm 1 · Càn 6 — Ly 9 đứng đầu hàng trên giữa.
    expect([for (final o in oCung) o.cung.soCung], [4, 9, 2, 3, 5, 7, 8, 1, 6]);
    expect(
      find.text('Nam trên · Bắc dưới — theo Lạc Thư, ngược bản đồ thường'),
      findsOneWidget,
    );
  });

  testWidgets('trung cung chỉ hiện can địa bàn + số 5 (mẫu mới)', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    final oTrung = find.byWidgetPredicate(
      (w) => w is OCungKyMon && w.cung.soCung == 5,
    );
    expect(oTrung, findsOneWidget);
    expect(
      find.descendant(of: oTrung, matching: find.text('Quý')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: oTrung, matching: find.text('5')),
      findsOneWidget,
    );
    // Mẫu đã duyệt (phân tích §3.3 + ảnh mẫu): trung cung chỉ "Quý"
    // + số 5, KHÔNG còn chữ "Trung cung" — làn A đã bỏ ở ô cung.
    expect(
      find.descendant(of: oTrung, matching: find.text('Trung cung')),
      findsNothing,
    );
    // Không sao/cửa/thần, không dòng "Cầm …" ở trung cung.
    expect(
      find.descendant(of: oTrung, matching: find.textContaining('Thiên')),
      findsNothing,
    );
    expect(
      find.descendant(of: oTrung, matching: find.textContaining('Môn')),
      findsNothing,
    );
    expect(
      find.descendant(of: oTrung, matching: find.textContaining('Cầm')),
      findsNothing,
    );
  });

  testWidgets('khối thông tin bàn đủ phương pháp, tiết khí, bát tự, trực', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    expect(find.text('Chuyển Bàn – Sách Bổ'), findsOneWidget);
    // 'Đại Tuyết' hiện cả ở khối thông tin lẫn dải phiếu đầu bàn.
    expect(find.textContaining('Đại Tuyết'), findsWidgets);
    expect(
      find.text('Bính Ngọ / Canh Tý / Kỷ Mùi / Nhâm Thân'),
      findsOneWidget,
    );
    expect(find.text('Trực phù: Thiên Bồng Lạc Cung 6'), findsOneWidget);
    expect(find.text('Trực sử: Hưu Môn Lạc Cung 2'), findsOneWidget);
    expect(find.text('Âm độn 1 cục · Hạ Nguyên'), findsOneWidget);
    // Giờ xem hiển thị theo múi giờ máy test (fixture ghi +07:00) —
    // chỉ kiểm ngày + nhãn múi giờ, không ghim giờ tuyệt đối.
    expect(find.textContaining('ngày 11/12/2026'), findsWidgets);
    expect(find.textContaining('(giờ đồng hồ VN, UTC+7)'), findsOneWidget);
    // 'Không vong' hiện cả ở khối thông tin lẫn dòng chú giải huy hiệu.
    expect(find.textContaining('Không vong'), findsWidgets);
    // Nhãn cảnh báo ca biên đã gỡ 12/12/2026 → không ghi chú nào.
    expect(find.textContaining('chưa kiểm chứng'), findsNothing);
  });

  testWidgets('bấm cung mở bottom sheet chi tiết', (tester) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    // Ô thứ 2 trong lưới = Ly 9 (cuộn tới rồi mới bấm — lưới nằm dưới
    // khối thông tin bàn nên ở màn test mặc định nó ở ngoài màn hình).
    await tester.ensureVisible(find.byType(OCungKyMon).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OCungKyMon).at(1));
    await tester.pumpAndSettle();

    expect(find.text('Ly 9 · ☲ · Nam · Hỏa'), findsOneWidget);
    expect(find.text('Lục Hợp'), findsWidgets);
  });

  testWidgets(
    'cách cục hiện dưới bàn kèm mức Phản Ngâm, bấm vào xem diễn giải',
    (tester) async {
      // Bàn thật 01/01/2026 02:00: Phản Ngâm mức chỉ môn (cửa
      // thiên bàn đến cung đối diện cung gốc toàn bàn, sao không).
      final ban = KyMonEngine.lap(
        KyMonInput(thoiDiem: DateTime(2026, 1, 1, 2)),
      );
      await tester.pumpWidget(wrap(BanPage(ban: ban)));
      await tester.pumpAndSettle();
      // Bảng cách cục nạp từ asset (async thật) — chờ nạp xong
      // rồi mới khẳng định, tránh flaky khi chạy cả bộ test.
      for (var i = 0; i < 30 && find.text('Cách cục').evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }

      expect(find.text('Cách cục'), findsOneWidget);
      expect(find.text('Phản Ngâm (chỉ môn)'), findsOneWidget);
      expect(find.textContaining('Toàn bàn ·'), findsOneWidget);
      expect(find.textContaining('Truyền thống cho là hung'), findsOneWidget);

      await tester.ensureVisible(find.text('Phản Ngâm (chỉ môn)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Phản Ngâm (chỉ môn)'));
      await tester.pumpAndSettle();
      expect(find.text('Phản Ngâm (chỉ môn) — toàn bàn'), findsOneWidget);
      expect(find.textContaining('đến cung đối diện cung gốc'), findsWidgets);
    },
  );

  testWidgets('bàn B7 không còn mục Cách cục (can khắc không phải Phản Ngâm)', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();
    expect(find.text('Cách cục'), findsNothing);
    expect(find.textContaining('Phản Ngâm'), findsNothing);
  });

  testWidgets('gợi ý 3 hướng + 3 khung giờ + câu giải thích bắt buộc', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    expect(find.text('Gợi ý'), findsOneWidget);
    expect(
      find.text('Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo.'),
      findsOneWidget,
    );
    // Top 3 thật theo KyMonGoiY (Khảm 1 +3, Đoài 7 +3, Khôn 2 +2;
    // Ly 9 cũng +2 nhưng hòa điểm lấy cung số nhỏ trước).
    expect(timRichText('Hướng Bắc (Khảm 1)'), findsOneWidget);
    expect(timRichText('Hướng Tây (Đoài 7)'), findsOneWidget);
    expect(timRichText('Hướng Tây Nam (Khôn 2)'), findsOneWidget);
    expect(timRichText('Hướng Nam (Ly 9)'), findsNothing);
    // Fixture đã có khung giờ thật (3 khung đầu đều +5, lấy khung sớm).
    expect(find.text('Khung giờ tốt:'), findsOneWidget);
    expect(timRichText('Giờ Tý (23:00–01:00)'), findsOneWidget);
    expect(timRichText('Giờ Sửu (01:00–03:00)'), findsOneWidget);
    expect(timRichText('Giờ Dần (03:00–05:00)'), findsOneWidget);
  });

  testWidgets('khung giờ tốt hiện khi có dữ liệu gợi ý giờ', (tester) async {
    await tester.pumpWidget(
      wrap(
        BanPage(
          ban: mau.ban,
          goiYGio: const [
            KyMonGoiYHienThi(
              tieuDe: 'Giờ Thân (15–17h)',
              giaiThich: 'Khai Môn, Thiên Tâm.',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Khung giờ tốt:'), findsOneWidget);
    expect(timRichText('Giờ Thân (15–17h)'), findsOneWidget);
  });

  testWidgets('ghi chú giao tiết khí hiện ở khung giờ tốt (bug N1)', (
    tester,
  ) async {
    // 07/12/2026: giao Đại Tuyết 09:52 nằm trong khung Tỵ
    // 09:00–11:00 và khung này lọt top-3, nên ghi chú "bàn đổi
    // trong khung" trong lyDo phải hiện trên UI — trước đây
    // ban_page bỏ lyDo, chỉ hiện hướng tốt nhất.
    final input = KyMonInput(thoiDiem: DateTime(2026, 12, 7, 12));
    final top3 = KyMonGoiY.goiYKhungGio(
      input,
      lapBan: (dt) => KyMonEngine.lap(KyMonInput(thoiDiem: dt)),
    ).take(3);
    expect(
      top3.any((k) => k.lyDo.any((l) => l.contains('giao tiết khí'))),
      isTrue,
      reason: 'tiền điều kiện: khung giao tiết phải trong top-3',
    );

    await tester.pumpWidget(wrap(BanPage(ban: KyMonEngine.lap(input))));
    await tester.pumpAndSettle();

    expect(find.text('Khung giờ tốt:'), findsOneWidget);
    expect(timRichText('Giờ Tỵ (09:00–11:00)'), findsOneWidget);
    expect(
      timRichText('bàn đổi ngay trong khung giờ này (giao tiết khí)'),
      findsOneWidget,
    );
  });

  testWidgets('zoom +/−/đặt lại đổi mức hiển thị', (tester) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.zoom_in));
    await tester.pumpAndSettle();
    expect(find.text('125%'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.zoom_out));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.zoom_in));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt lại'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets(
    'nút AI chưa cấu hình key thì báo rõ, nút Cách lập bàn mở dialog',
    (tester) async {
      await tester.pumpWidget(wrap(banDayDu()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Diễn giải AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Diễn giải AI'));
      await tester.pumpAndSettle();
      // Chưa có API key trong settings test → báo cấu hình, không gọi AI.
      expect(find.text('Chưa cấu hình AI'), findsOneWidget);
      expect(
        find.textContaining('Vào Cài đặt để điền API key'),
        findsOneWidget,
      );
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Cách lập bàn này'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cách lập bàn này'));
      await tester.pumpAndSettle();
      expect(find.text('Cách lập bàn này'), findsWidgets);
      expect(find.textContaining('Trụ năm đổi tại Lập Xuân'), findsOneWidget);
      // Đoạn liệt kê ca biên mang nhãn cảnh báo đã gỡ 12/12/2026.
      expect(find.textContaining('chưa kiểm chứng'), findsNothing);
    },
  );

  testWidgets('dải phiếu đầu bàn 2 dòng trên bàn 3×3 (mẫu B7)', (tester) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    // Giờ hiển thị theo múi giờ máy test (fixture ghi +07:00) — dựng
    // chuỗi kỳ vọng từ chính DateTime local của bàn, không ghim giờ
    // tuyệt đối (cùng cách test khối thông tin bàn đã làm).
    String haiChuSo(int n) => n.toString().padLeft(2, '0');
    final gio = mau.ban.input.thoiDiem;
    final giao = mau.ban.gioGiaoTiet;
    final dong1 =
        '${haiChuSo(gio.hour)}:${haiChuSo(gio.minute)} · '
        '${gio.day}/${gio.month}/${gio.year} · '
        'Đại Tuyết (giao ${haiChuSo(giao.hour)}:${haiChuSo(giao.minute)}) · '
        'Âm Độn Nhất Cục';
    const dong2 = 'Hạ Nguyên · ★ Thiên Bồng 6 · ◆ Hưu Môn 2 · ○ Tuất Hợi';

    final phieu = find.byKey(const Key('phieu-dau-ban'));
    expect(phieu, findsOneWidget);
    // Dòng 1: giờ lập + tiết khí (+ giờ giao tiết) + cục.
    expect(
      find.descendant(of: phieu, matching: find.text(dong1)),
      findsOneWidget,
    );
    // Dòng 2: nguyên + trực phù/sử + không vong giờ (ký hiệu ★◆○
    // như dòng chú giải dưới bàn).
    expect(
      find.descendant(of: phieu, matching: find.text(dong2)),
      findsOneWidget,
    );
    // Phiếu nằm trên bàn 3×3.
    final tamPhieu = tester.getCenter(phieu).dy;
    final tamBan = tester.getCenter(find.byType(OCungKyMon).first).dy;
    expect(tamPhieu, lessThan(tamBan));
  });

  testWidgets('dòng chú giải huy hiệu dưới bàn', (tester) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    // Chú giải giờ là Row trộn Text + hình ngựa (chủ nhân chốt
    // 12/12/2026: Dịch Mã là hình ngựa vàng, không còn ký hiệu ➤).
    expect(
      find.text('★ Trực phù · ◆ Trực sử · ○ Không vong · '),
      findsOneWidget,
    );
    expect(find.text(' Dịch mã'), findsOneWidget);
    // Ngựa xuất hiện 2 lần: 1 ở hàng huy hiệu ô Tốn 4 (fixture B7
    // chỉ cung 4 có Dịch Mã) + 1 ở dòng chú giải dưới bàn.
    expect(find.byType(DichMaHorseIcon), findsNWidgets(2));
    expect(find.textContaining('➤'), findsNothing);
    // Chú giải nằm dưới bàn 3×3 (lấy vị trí ngựa thấp nhất = ngựa
    // ở dòng chú giải).
    final tamBan = tester.getCenter(find.byType(OCungKyMon).first).dy;
    final tamNguaChuGiai = [0, 1]
        .map((i) => tester.getCenter(find.byType(DichMaHorseIcon).at(i)).dy)
        .reduce((a, b) => a > b ? a : b);
    expect(tamNguaChuGiai, greaterThan(tamBan));
  });

  testWidgets('phiếu đầu bàn không ellipsis, chú giải không cắt ở 360dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    // Phiếu đầu bàn KHÔNG được cắt chữ (P0 đối chiếu 12/12/2026):
    // không maxLines, không ellipsis — hẹp thì xuống dòng.
    final rongPhieu = tester
        .getSize(find.byKey(const Key('phieu-dau-ban')))
        .width;
    final dongPhieu = tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(const Key('phieu-dau-ban')),
        matching: find.byType(Text),
      ),
    );
    expect(dongPhieu.length, 2);
    for (final dong in dongPhieu) {
      expect(dong.maxLines, isNull, reason: 'Phiếu còn maxLines: ${dong.data}');
      expect(
        dong.overflow,
        isNot(TextOverflow.ellipsis),
        reason: 'Phiếu còn ellipsis: ${dong.data}',
      );
    }
    // Chú giải giờ là Row (2 Text + hình ngựa): đo tổng chiều rộng
    // 2 đoạn chữ bằng TextPainter + rộng ngựa 13dp, phải vừa 1 dòng.
    double rongChu(String text, TextStyle style) {
      final ve = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(fontFamily: 'Noto Sans'),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: rongPhieu);
      expect(
        ve.didExceedMaxLines,
        isFalse,
        reason: 'Dòng chú giải bị cắt ở 360dp: $text',
      );
      return ve.width;
    }

    final kieuChuGiai =
        tester.widget<Text>(find.text(' Dịch mã')).style ?? const TextStyle();
    final rongChuGiai =
        rongChu('★ Trực phù · ◆ Trực sử · ○ Không vong · ', kieuChuGiai) +
        13 +
        rongChu(' Dịch mã', kieuChuGiai);
    expect(
      rongChuGiai,
      lessThanOrEqualTo(rongPhieu),
      reason: 'Dòng chú giải + hình ngựa vượt chiều rộng ở 360dp',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('bàn 07:15 12/12/2026 ở 320dp + cỡ chữ 1.3: phiếu đủ chữ, '
      'ô không gãy từ', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Bàn đối chiếu web 07:15 12/12/2026 (Âm Độn Nhất Cục, Hạ
    // Nguyên, Thiên Anh 8, Cảnh Môn 3, không vong giờ Thân Dậu).
    final ban = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 12, 12, 7, 15)),
    );
    expect(ban.amDan, isTrue);
    expect(ban.cuc, 1);
    await tester.pumpWidget(wrap(BanPage(ban: ban), textScale: 1.3));
    await tester.pumpAndSettle();

    // Dải đầu bàn hiện ĐỦ thông tin, không cắt "..." (lỗi P0 cũ
    // mất "Âm Độn Nhất Cục" + "○ Thân Dậu").
    final phieu = find.byKey(const Key('phieu-dau-ban'));
    for (final chu in [
      'Âm Độn Nhất Cục',
      'Hạ Nguyên',
      '★ Thiên Anh 8',
      '◆ Cảnh Môn 3',
      '○ Thân Dậu',
    ]) {
      expect(
        find.descendant(of: phieu, matching: find.textContaining(chu)),
        findsOneWidget,
        reason: 'Phiếu đầu bàn thiếu "$chu"',
      );
    }
    expect(find.textContaining('…'), findsNothing);

    // Tên trong ô hiện đủ 1 dòng, không gãy "Nhâ/m", không ngắt
    // "Thương Môn"/"Thiên Nhậm", "Kỷ" không rơi dòng riêng
    // (1 dòng 11sp ≈ 16dp; 2 dòng ≈ 32dp).
    await tester.ensureVisible(find.byType(OCungKyMon).first);
    await tester.pumpAndSettle();
    for (final chu in ['Nhâm', 'Thương Môn', 'Thiên Nhậm', 'Kỷ']) {
      final tim = find.descendant(
        of: find.byType(OCungKyMon),
        matching: find.text(chu),
      );
      expect(tim, findsWidgets, reason: 'Thiếu "$chu" trong bàn');
      for (var i = 0; i < tim.evaluate().length; i++) {
        expect(
          tester.getSize(tim.at(i)).height,
          lessThan(20),
          reason: '"$chu" xuống 2 dòng ở 320dp + cỡ chữ 1.3',
        );
      }
    }
    // Hình ngựa Dịch Mã (Cấn 8) không bị cắt mép phải của ô.
    final nguaTrongO = find.descendant(
      of: find.byType(OCungKyMon),
      matching: find.byType(DichMaHorseIcon),
    );
    expect(nguaTrongO, findsOneWidget);
    final oCan8 = find.byWidgetPredicate(
      (w) => w is OCungKyMon && w.cung.soCung == 8,
    );
    expect(
      tester.getRect(nguaTrongO).right,
      lessThanOrEqualTo(tester.getRect(oCan8).right - 3),
      reason: 'Ngựa Dịch Mã sát/cắt mép phải ô Cấn 8',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('không tràn ở 360×800', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(OCungKyMon), findsNWidgets(9));
    expect(find.byKey(const Key('phieu-dau-ban')), findsOneWidget);
    // Ngựa: 1 ở ô Tốn 4 + 1 ở dòng chú giải.
    expect(find.byType(DichMaHorseIcon), findsNWidgets(2));
    expect(find.text(' Dịch mã'), findsOneWidget);
    // Cuộn xuống cuối vẫn không tràn. ensureVisible trước để drag
    // chạm đúng widget trong khung (S1: drag trượt mục tiêu ngoài
    // Size(360,800) mà test vẫn đạt giả).
    await tester.ensureVisible(find.text('Gợi ý'));
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    final offsetSauEnsure = scrollable.position.pixels;
    expect(offsetSauEnsure, greaterThan(0), reason: 'ensureVisible đã cuộn');
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Drag chạm đúng vùng cuộn: offset giảm thật.
    expect(scrollable.position.pixels, lessThan(offsetSauEnsure));
  });

  testWidgets('cả 9 ô vuông hẳn, không bo tròn (lưới viền chung)', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    // Kiểm ở tầng BanPage (tích hợp), không chỉ khai báo shape trong
    // OCungKyMon: mọi ô render ra đều có borderRadius.zero.
    final vatLieu = tester.widgetList<Material>(
      find.descendant(
        of: find.byType(OCungKyMon),
        matching: find.byType(Material),
      ),
    );
    expect(vatLieu.length, 9);
    for (final m in vatLieu) {
      expect(m.shape, isA<RoundedRectangleBorder>());
      expect(
        (m.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.zero,
      );
    }
  });

  testWidgets('zoom 80% không tràn (ô hẹp, tên dài tự co chữ vừa ô)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(banDayDu()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.zoom_out));
    await tester.pumpAndSettle();
    expect(find.text('80%'), findsOneWidget);
    // Ô chỉ còn ~87dp: "Thương Môn"/"Thiên Nhậm" tự co chữ vừa ô
    // (FittedBox scaleDown) thay vì xuống dòng, không lỗi tràn.
    expect(tester.takeException(), isNull);
    expect(find.text('Thương Môn'), findsOneWidget);
    expect(find.text('Thiên Nhậm'), findsWidgets);
  });

  testWidgets('chưa có bàn thì hiện trạng thái trống, không sập', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const BanPage()));
    await tester.pumpAndSettle();

    expect(find.text('Chưa có bàn để hiển thị.'), findsOneWidget);
    expect(find.byType(OCungKyMon), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
