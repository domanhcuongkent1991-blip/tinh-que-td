import 'dart:ui' show Tristate;
// Hồi quy soát độc lập chuyến Hướng 1 bản 2010 (0 chặn, 10 nên sửa
// + bug nhỏ): semantics nút đọc một lần, lỗi nạp Cài đặt/Gieo,
// phụ đề theo chế độ gieo, zoom Kỳ Môn to chữ, nút điền ngày giờ
// Tử Vi có xác nhận, bàn Kỳ Môn trống về được trang lập bàn.
import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/settings/settings_page.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/data/que_data_loader.dart';
import 'package:tinhque/kinhdich/logic/lunar_service.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/pages/gieo_page.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';
import 'package:tinhque/kinhdich/pages/que_chi_tiet_page.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/ban_page.dart';
import 'package:tinhque/kymon/pages/widgets/o_cung_kymon.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Semantics nút (bug 3)', () {
    testWidgets('nút chính: nhãn một lần + có hành động chạm', (tester) async {
      final handle = tester.ensureSemantics();
      var bam = 0;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: GiayDoPrimaryButton(label: 'Lưu', onPressed: () => bam++),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Lưu'), findsOneWidget);
      final node = tester.getSemantics(find.bySemanticsLabel('Lưu'));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'TalkBack kích hoạt được nút',
      );
      await tester.tap(find.text('Lưu'));
      expect(bam, 1);
      handle.dispose();
    });

    testWidgets('nút icon tắt: enabled=false trong semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Scaffold(
            body: GiayDoIconButton(
              icon: GiayDoIconType.sau,
              tooltip: 'Tháng sau',
              onPressed: null,
            ),
          ),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Tháng sau'));
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(
        node.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
        reason: 'nút tắt phải báo disabled cho trình đọc màn hình',
      );
      handle.dispose();
    });
  });

  group('Cài đặt lỗi nạp (bug 5)', () {
    testWidgets('lỗi → trạng thái lỗi, Thử lại nạp được', (tester) async {
      var lan = 0;
      await tester.pumpWidget(
        _app(
          SettingsPage(
            loader: () async {
              lan++;
              if (lan == 1) throw StateError('kho an toàn lỗi');
              return const AppSettings(
                aiApiKey: '',
                aiBaseUrl: '',
                aiModel: 'mau-thu',
                namChiMoc: 'tet',
                tyMoNgayMoi: false,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa nạp được cài đặt'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa nạp được cài đặt'), findsNothing);
      expect(find.text('mau-thu'), findsOneWidget);
    });

    testWidgets('lỗi → Dùng mặc định mở form mặc định', (tester) async {
      await tester.pumpWidget(
        _app(SettingsPage(loader: () async => throw StateError('lỗi'))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dùng mặc định'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa nạp được cài đặt'), findsNothing);
      expect(find.text('Khóa API (API key)'), findsOneWidget);
    });
  });

  group('Gieo lỗi nạp âm lịch (bug 5)', () {
    testWidgets('lỗi → báo lỗi + Thử lại, không kẹt Đang nạp', (tester) async {
      var lan = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: _app(
            GieoPage(
              napAmLich: () async {
                lan++;
                if (lan == 1) throw StateError('lỗi nạp');
                return (
                  lunar: const LunarInfo(
                    yearChiIndex: 1,
                    month: 11,
                    day: 4,
                    leapMonth: 0,
                  ),
                  hourChi: 1,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Chưa nạp được ngày âm lịch'), findsOneWidget);
      expect(find.textContaining('Đang nạp ngày âm lịch'), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ngày 4 tháng 11 âm lịch'), findsOneWidget);
      // Hủy Timer 30 giây trước khi kết thúc test.
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Phụ đề kết quả theo chế độ (bug 6)', () {
    testWidgets('gieo hai số không còn phụ đề Mai Hoa', (tester) async {
      final handle = tester.ensureSemantics();
      final all64 = await QueDataLoader.loadAll();
      final kq = KetQuaGieo(
        queGoc: all64.firstWhere((q) => q.kingWen == 33),
        queBien: all64.firstWhere((q) => q.kingWen == 56),
        haoDong: 5,
        thoiDiem: DateTime(2026, 12, 12, 20, 30),
        cheDo: 'soNgauNhien',
      );
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(child: _app(KetQuaPage(ketQua: kq))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kinh Dịch · Hai số tùy hứng'), findsOneWidget);
      expect(find.text('Kinh Dịch · Mai Hoa'), findsNothing);

      // Bug nhỏ cuối chuyến: nút Quy ước là nút semantics riêng, có
      // onTap cho TalkBack, nhãn một lần (không gộp dòng Riêng tư,
      // không đọc trùng tooltip). Kiểm ngay trên lần pump này —
      // pump KetQuaPage lần hai trong cùng file từng treo timeout.
      final nutQuyUoc = find.bySemanticsLabel(RegExp(r'^Quy ước tính quẻ\.'));
      expect(nutQuyUoc, findsOneWidget, reason: 'không đọc trùng quy ước');
      final nodeQuyUoc = tester.getSemantics(nutQuyUoc);
      expect(nodeQuyUoc.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(
        nodeQuyUoc.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'TalkBack kích hoạt được tooltip quy ước',
      );
      handle.dispose();

      // Bug 4: thanh tab chi tiết quẻ ghim có nền gradient giấy đặc,
      // không trong suốt (chữ cuộn dưới không chồng chữ tab).
      await tester.pumpWidget(
        _app(QueChiTietPage(que: all64.firstWhere((q) => q.kingWen == 1))),
      );
      // Không pumpAndSettle: thân màn có spinner nạp nội dung quẻ.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final tabBar = find.byType(TabBar);
      expect(tabBar, findsOneWidget);
      final khung = tester.widget<Container>(
        find.ancestor(of: tabBar, matching: find.byType(Container)).first,
      );
      final trangTri = khung.decoration as BoxDecoration?;
      expect(trangTri?.gradient, isNotNull, reason: 'nền không trong suốt');
      expect(trangTri?.border, isNotNull);
    });
  });

  group('Zoom Kỳ Môn to chữ (bug 8)', () {
    CungKyMon cungMau() => CungKyMon(
      soCung: 8,
      than: BatThan.trucPhu,
      monThienBan: BatMon.thuong,
      tinhThienBan: CuuTinh.thienNham,
      canThienBan: ThienCan.nham,
      canDiaBan: ThienCan.nham,
      tinhDiaBan: CuuTinh.thienNham,
      monDiaBan: BatMon.thuong,
    );

    Future<double> coChu(WidgetTester tester, double tiLe, double rong) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SizedBox(
              width: rong,
              height: rong * 1.6,
              child: OCungKyMon(cung: cungMau(), tiLeChu: tiLe, onTap: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      return tester.getSize(find.text('Thương Môn')).height;
    }

    testWidgets('tiLeChu 2 chữ cao gấp đôi tiLeChu 1', (tester) async {
      final mot = await coChu(tester, 1, 120);
      final hai = await coChu(tester, 2, 240);
      expect(hai, greaterThan(mot * 1.8));
    });
  });

  group('Bàn Kỳ Môn trống (bug nhỏ)', () {
    testWidgets('không pop được thì về /kymon', (tester) async {
      final router = GoRouter(
        initialLocation: '/ban',
        routes: [
          GoRoute(path: '/ban', builder: (_, _) => const BanPage()),
          GoRoute(
            path: '/kymon',
            builder: (_, _) => const Scaffold(body: Text('TRANG_LAP_BAN')),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa có bàn để hiển thị'), findsOneWidget);
      await tester.tap(find.text('Về trang lập bàn'));
      await tester.pumpAndSettle();
      expect(find.text('TRANG_LAP_BAN'), findsOneWidget);
    });
  });

  group('Tử Vi điền ngày giờ hiện tại (bug 10)', () {
    testWidgets('form có dữ liệu: hỏi xác nhận, Giữ nguyên không ghi đè', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(child: _app(const LaSoPage())));
      await tester.pumpAndSettle();

      expect(find.text('Điền ngày giờ hiện tại'), findsOneWidget);
      expect(find.text('Ngay bây giờ'), findsNothing);

      await tester.enterText(find.widgetWithText(TextField, 'Ngày'), '15');
      await tester.ensureVisible(find.text('Điền ngày giờ hiện tại'));
      await tester.tap(find.text('Điền ngày giờ hiện tại'));
      await tester.pumpAndSettle();
      expect(find.text('Điền ngày giờ hiện tại?'), findsOneWidget);

      await tester.tap(find.text('Giữ nguyên'));
      await tester.pumpAndSettle();
      final oNgay = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Ngày'),
      );
      expect(oNgay.controller?.text, '15', reason: 'không ghi đè khi hủy');
    });
  });

  group('Hai bug nhỏ cuối chuyến 2010', () {
    testWidgets('phụ đề màn Gieo trung tính, đúng cả hai chế độ', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: _app(
            GieoPage(
              napAmLich: () async => (
                lunar: const LunarInfo(
                  yearChiIndex: 1,
                  month: 11,
                  day: 4,
                  leapMonth: 0,
                ),
                hourChi: 1,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kinh Dịch · Gieo quẻ'), findsOneWidget);
      expect(find.text('Kinh Dịch · Mai Hoa'), findsNothing);
      // Hủy Timer 30 giây trước khi kết thúc test.
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Widget lịch lớn (bug 1 + letterSpacing)', () {
    test('dải giờ 6 ô một dòng (Hướng A 2012), header letterSpacing nhỏ', () {
      final lon = File('android/app/src/main/res/layout/widget_lich_lon.xml')
          .readAsStringSync();
      // Bản 2012 thay tv_gio_tot một dòng chữ bằng dải 6 ô tv_gio_0..5,
      // mỗi ô đúng một dòng để không tràn/cắt ở khổ thật.
      final daiGio = lon.substring(lon.indexOf('@+id/dai_gio'));
      for (var i = 0; i < 6; i++) {
        expect(daiGio, contains('@+id/tv_gio_$i'));
      }
      expect('android:maxLines="1"'.allMatches(daiGio).length,
          greaterThanOrEqualTo(6));
      for (final ten in ['widget_lich_lon.xml', 'widget_lich_nho.xml']) {
        final xml = File('android/app/src/main/res/layout/$ten')
            .readAsStringSync();
        expect(xml, isNot(contains('android:letterSpacing="0.08"')));
      }
    });
  });
}
