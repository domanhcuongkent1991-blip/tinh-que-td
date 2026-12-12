import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/kymon/logic/kymon_engine.dart';
import 'package:tinhque/kymon/model/kymon_model.dart';
import 'package:tinhque/kymon/pages/widgets/dich_ma_horse_icon.dart';
import 'package:tinhque/kymon/pages/widgets/o_cung_kymon.dart';

import 'kymon_test_fixture.dart';

/// Widget ô cung Kỳ Môn sau khi code lại theo mẫu B7 đã duyệt
/// (phân tích mẫu §3.2–§3.4): khối giữa 2 cột lệch, một cỡ chữ cố
/// định từng tầng, KHÔNG ellipsis cho tên môn/tinh/can.
///
/// Số đo bằng font thật của app (Noto Sans Bold, nạp bằng FontLoader
/// trong setUpAll — không nạp thì test dùng font Ahem, mỗi ký tự
/// rộng 1em, mọi tên dài đều "tràn" giả):
/// - Ô thật trên màn 360dp: (360 − padding trang 16×2 − khe lưới
///   6×2)/3 ≈ 105dp; cao = 105/0.8 ≈ 132dp (tỉ lệ lưới 0.8).
/// - 12sp + cột 75/25 theo phân tích §3.2–§3.3 KHÔNG vừa: tên dài
///   nhất cột trái là "Thương Môn" 74.0dp (không phải "Thiên Nhậm"
///   70.7dp), can phải rộng nhất là "Nhâm" 34.5dp (không phải
///   "~12dp" như §3.2 ước) — một hàng cần ≥ 108.5dp > ô 105dp.
/// - Widget dùng 11sp + letterSpacing 0 + cột 68/32 (flex 17:8):
///   "Thương Môn" 67.8dp, "Nhâm" 31.7dp (tổng 99.5dp). Độ dư quá
///   mỏng nên máy thật cỡ chữ lớn vỡ chữ (đối chiếu 12/12/2026) —
///   từ đó ô cố định textScaler 1.0 + mỗi dòng FittedBox scaleDown
///   + padding ngang 4dp; test dưới ghim màn 320dp + cỡ chữ 1.3.
void main() {
  late BanB7Mau mau;

  setUpAll(() async {
    // Nạp font thật của app (Noto Sans — font body trong AppTheme) để đo
    // độ rộng chữ đúng như máy thật; không nạp thì test dùng font
    // Ahem (mỗi ký tự rộng 1em) và mọi tên dài đều "tràn" giả.
    // `loadAppFonts` chưa có trong flutter_test của SDK này nên nạp
    // tay bằng FontLoader từ asset đã khai trong pubspec.
    final inter = FontLoader('Noto Sans')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    await inter.load();
    mau = taiBanB7();
  });

  /// Bơm 1 ô cung đúng kích thước ô thật trên màn 360dp.
  Future<void> pumpCung(
    WidgetTester tester,
    CungKyMon cung, {
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 105,
              height: 132,
              child: OCungKyMon(cung: cung, onTap: onTap),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Toàn bộ chữ phải hiện trong 1 ô: thần / môn / can thiên /
  /// tinh / can địa / sao địa / cung-số-cửa (+ Cầm nếu có).
  const Map<int, List<String>> chuDuKien = {
    1: [
      'Cửu Thiên',
      'Đỗ Môn',
      'Canh',
      'Thiên Nhậm',
      'Mậu',
      'Thiên Bồng',
      'Khảm · 1 · Hưu',
    ],
    2: [
      'Thái Âm',
      'Hưu Môn',
      'Tân',
      'Thiên Trụ',
      'Ất',
      'Thiên Nhuế',
      'Khôn · 2 · Tử',
    ],
    3: [
      'Huyền Vũ',
      'Tử Môn',
      'Đinh',
      'Thiên Phụ',
      'Bính',
      'Thiên Xung',
      'Chấn · 3 · Thương',
    ],
    4: [
      'Bạch Hổ',
      'Kinh Môn',
      'Kỷ',
      'Thiên Anh',
      'Đinh',
      'Thiên Phụ',
      'Tốn · 4 · Đỗ',
    ],
    6: [
      'Trực Phù',
      'Thương Môn',
      'Mậu',
      'Thiên Bồng',
      'Nhâm',
      'Thiên Tâm',
      'Càn · 6 · Khai',
    ],
    7: [
      'Đằng Xà',
      'Sinh Môn',
      'Nhâm',
      'Thiên Tâm',
      'Tân',
      'Thiên Trụ',
      'Đoài · 7 · Kinh',
    ],
    8: [
      'Cửu Địa',
      'Cảnh Môn',
      'Bính',
      'Thiên Xung',
      'Canh',
      'Thiên Nhậm',
      'Cấn · 8 · Sinh',
    ],
    9: [
      'Lục Hợp',
      'Khai Môn',
      'Ất',
      'Thiên Nhuế',
      'Kỷ',
      'Thiên Anh',
      'Ly · 9 · Cảnh',
      'Cầm Quý',
    ],
  };

  /// Môn / tinh / can thiên / can địa của từng cung (phải hiện 1 dòng).
  const Map<int, List<String>> monTinhCan = {
    1: ['Đỗ Môn', 'Thiên Nhậm', 'Canh', 'Mậu'],
    2: ['Hưu Môn', 'Thiên Trụ', 'Tân', 'Ất'],
    3: ['Tử Môn', 'Thiên Phụ', 'Đinh', 'Bính'],
    4: ['Kinh Môn', 'Thiên Anh', 'Kỷ', 'Đinh'],
    6: ['Thương Môn', 'Thiên Bồng', 'Mậu', 'Nhâm'],
    7: ['Sinh Môn', 'Thiên Tâm', 'Nhâm', 'Tân'],
    8: ['Cảnh Môn', 'Thiên Xung', 'Bính', 'Canh'],
    9: ['Khai Môn', 'Thiên Nhuế', 'Ất', 'Kỷ'],
  };

  Finder textTrongOCung() =>
      find.descendant(of: find.byType(OCungKyMon), matching: find.byType(Text));

  testWidgets('B7: tên dài hiện đủ 1 dòng, không ellipsis, không tràn', (
    tester,
  ) async {
    for (final so in [1, 2, 3, 4, 6, 7, 8, 9]) {
      final cung = mau.ban.cungTheoSo(so)!;
      await pumpCung(tester, cung);

      // Mọi chữ phải có mặt (tên dài không bị cắt thành "...").
      for (final chu in chuDuKien[so]!) {
        expect(find.text(chu), findsOneWidget, reason: 'cung $so thiếu "$chu"');
      }
      // Không còn ellipsis ở bất kỳ Text nào trong ô.
      for (final t in tester.widgetList<Text>(textTrongOCung())) {
        expect(
          t.overflow,
          isNot(TextOverflow.ellipsis),
          reason: 'cung $so còn ellipsis ở "${t.data}"',
        );
      }
      // Môn/tinh/can hiện trên đúng 1 dòng (11sp 1 dòng ≈ 16dp;
      // xuống 2 dòng ≈ 32dp).
      for (final chu in monTinhCan[so]!) {
        final cao = tester.getSize(find.text(chu)).height;
        expect(cao, lessThan(20), reason: 'cung $so "$chu" xuống 2 dòng');
      }
      expect(tester.takeException(), isNull, reason: 'cung $so tràn ô');
    }
  });

  testWidgets('tên dài nhất: Thiên Nhậm, Kinh Môn, Kỷ hiện đủ', (tester) async {
    // Tốn 4: môn thiên Kinh + can thiên Kỷ.
    await pumpCung(tester, mau.ban.cungTheoSo(4)!);
    expect(find.text('Kinh Môn'), findsOneWidget);
    expect(find.text('Kỷ'), findsOneWidget);
    expect(tester.getSize(find.text('Kinh Môn')).height, lessThan(20));
    expect(tester.takeException(), isNull);

    // Khảm 1: tinh thiên Thiên Nhậm (tên dài nhất).
    await pumpCung(tester, mau.ban.cungTheoSo(1)!);
    expect(find.text('Thiên Nhậm'), findsOneWidget);
    expect(tester.getSize(find.text('Thiên Nhậm')).height, lessThan(20));
    expect(tester.takeException(), isNull);

    // Cấn 8: sao địa Thiên Nhậm + can địa Canh.
    await pumpCung(tester, mau.ban.cungTheoSo(8)!);
    expect(find.text('Thiên Nhậm'), findsOneWidget);
    expect(find.text('Canh'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Ly 9: can địa Kỷ.
    await pumpCung(tester, mau.ban.cungTheoSo(9)!);
    expect(find.text('Kỷ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('khối giữa chia 2 cột lệch ~68/32, màu đúng tầng', (
    tester,
  ) async {
    await pumpCung(tester, mau.ban.cungTheoSo(4)!);

    // 2 cột lệch: trái flex 17 (môn/tinh), phải flex 8 (can) —
    // 75/25 không vừa can "Nhâm" (xem doc đầu file).
    final flexes = tester
        .widgetList<Expanded>(
          find.descendant(
            of: find.byType(OCungKyMon),
            matching: find.byType(Expanded),
          ),
        )
        .map((e) => e.flex)
        .toList();
    expect(flexes, [17, 8]);

    Text layText(String chu) => tester.widget<Text>(find.text(chu));

    // Thần 13sp đậm, vàng hổ phách.
    final than = layText('Bạch Hổ').style!;
    expect(than.fontSize, 13);
    expect(than.fontWeight, FontWeight.w700);
    expect(than.color, const Color(0xFFF5B942));

    // Môn/tinh 11sp đậm, hồng.
    for (final chu in ['Kinh Môn', 'Thiên Anh']) {
      final style = layText(chu).style!;
      expect(style.fontSize, 11, reason: chu);
      expect(style.fontWeight, FontWeight.w700, reason: chu);
      expect(style.color, const Color(0xFFF472B6), reason: chu);
    }

    // Can 11sp đậm, màu theo ngũ hành: Kỷ Thổ vàng, Đinh Hỏa đỏ.
    final ky = layText('Kỷ').style!;
    expect(ky.fontSize, 11);
    expect(ky.fontWeight, FontWeight.w700);
    expect(ky.color, const Color(0xFFFBBF24));
    expect(layText('Đinh').style!.color, const Color(0xFFF87171));

    // Sao địa + cung/số/cửa 10.5sp, xanh nhạt.
    for (final chu in ['Thiên Phụ', 'Tốn · 4 · Đỗ']) {
      final style = layText(chu).style!;
      expect(style.fontSize, 10.5, reason: chu);
      expect(style.color, const Color(0xFF93C5FD), reason: chu);
    }
  });

  testWidgets('Cầm Quý chỉ ở Ly 9, ngay dưới khối 2 cột', (tester) async {
    // Ly 9: Cầm Quý đứng ngay dưới khối 2 cột, trước sao địa.
    await pumpCung(tester, mau.ban.cungTheoSo(9)!);
    final cam = tester.widget<Text>(find.text('Cầm Quý'));
    expect(cam.style!.fontSize, 11);
    expect(cam.style!.fontWeight, FontWeight.w700);
    expect(cam.style!.color, const Color(0xFF60A5FA));

    final thuTu = tester
        .widgetList<Text>(textTrongOCung())
        .map((t) => t.data ?? '')
        .toList();
    expect(
      thuTu.indexOf('Cầm Quý'),
      lessThan(thuTu.indexOf('Thiên Anh')),
      reason: 'Cầm Quý phải đứng trước sao địa bàn, thứ tự: $thuTu',
    );

    // Các cung khác không có dòng Cầm.
    for (final so in [1, 2, 3, 4, 6, 7, 8]) {
      await pumpCung(tester, mau.ban.cungTheoSo(so)!);
      expect(find.textContaining('Cầm'), findsNothing, reason: 'cung $so');
    }
  });

  testWidgets('trung cung chỉ Quý 24sp + số 5, bỏ chữ Trung cung', (
    tester,
  ) async {
    await pumpCung(tester, mau.ban.cungTheoSo(5)!);

    final quy = tester.widget<Text>(find.text('Quý'));
    expect(quy.style!.fontSize, 24);
    expect(quy.style!.fontWeight, FontWeight.w700);
    expect(quy.style!.color, const Color(0xFF7CB3FF));
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Trung cung'), findsNothing);
    expect(find.textContaining('Thiên'), findsNothing);
    expect(find.textContaining('Môn'), findsNothing);
    expect(find.textContaining('Cầm'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nền tint + viền theo ngũ hành của cung, không bo tròn', (
    tester,
  ) async {
    // Ly 9 Hỏa: nền #2B1A20, viền đỏ Hỏa alpha 0.35.
    await pumpCung(tester, mau.ban.cungTheoSo(9)!);
    Material layMaterial() => tester.widget<Material>(
      find.descendant(
        of: find.byType(OCungKyMon),
        matching: find.byType(Material),
      ),
    );
    expect(layMaterial().color, const Color(0xFF2B1A20));
    expect(layMaterial().shape, isA<RoundedRectangleBorder>());
    final vienLy = layMaterial().shape! as RoundedRectangleBorder;
    expect(vienLy.borderRadius, BorderRadius.zero);
    expect(vienLy.side.color, const Color(0xFFF87171).withValues(alpha: 0.35));

    // Khảm 1 Thủy: nền #152238, viền xanh Thủy alpha 0.35.
    await pumpCung(tester, mau.ban.cungTheoSo(1)!);
    expect(layMaterial().color, const Color(0xFF152238));
    expect(
      (layMaterial().shape! as RoundedRectangleBorder).side.color,
      const Color(0xFF60A5FA).withValues(alpha: 0.35),
    );

    // Tốn 4 Mộc: nền #16281C, viền xanh lá Mộc alpha 0.35.
    await pumpCung(tester, mau.ban.cungTheoSo(4)!);
    expect(layMaterial().color, const Color(0xFF16281C));
    expect(
      (layMaterial().shape! as RoundedRectangleBorder).side.color,
      const Color(0xFF4ADE80).withValues(alpha: 0.35),
    );
  });

  testWidgets('bấm cung gọi onTap', (tester) async {
    var daBam = false;
    await pumpCung(tester, mau.ban.cungTheoSo(9)!, onTap: () => daBam = true);
    await tester.tap(find.byType(OCungKyMon));
    expect(daBam, isTrue);
  });

  testWidgets('màn 320dp + cỡ chữ hệ thống 1.3: tên đủ 1 dòng, không gãy từ, '
      'ngựa không cắt mép', (tester) async {
    // Bàn đối chiếu 07:15 12/12/2026 — đúng các ô từng vỡ chữ:
    // Ly 9 "Nhâm" gãy + "Kỷ" rơi dòng, Càn 6 "Nhâm" gãy, Khảm 1
    // "Thương Môn" ngắt dòng, Đoài 7 "Thiên Nhậm" ngắt dòng,
    // Cấn 8 ngựa Dịch Mã nghi cắt mép phải.
    final ban = KyMonEngine.lap(
      KyMonInput(thoiDiem: DateTime(2026, 12, 12, 7, 15)),
    );
    // Ô trên màn 320dp: (320 − padding trang 16×2)/3 = 96dp;
    // cao tối thiểu 184dp như lưới bàn thật.
    Future<void> pump320(CungKyMon cung) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 96,
                height: 184,
                child: OCungKyMon(cung: cung),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    const chuMotDong = {
      9: ['Kinh Môn', 'Nhâm', 'Thiên Tâm', 'Kỷ'],
      6: ['Sinh Môn', 'Bính', 'Thiên Xung', 'Nhâm'],
      1: ['Thương Môn', 'Đinh', 'Thiên Phụ', 'Mậu'],
      7: ['Hưu Môn', 'Canh', 'Thiên Trụ', 'Tân', 'Thiên Nhậm'],
      8: ['Đỗ Môn', 'Kỷ', 'Thiên Anh', 'Canh', 'Thiên Nhậm'],
    };
    for (final e in chuMotDong.entries) {
      await pump320(ban.cungTheoSo(e.key)!);
      for (final chu in e.value) {
        final tim = find.text(chu);
        expect(tim, findsOneWidget, reason: 'cung ${e.key} thiếu "$chu"');
        // Đủ 1 dòng: cao chữ < 20dp (2 dòng ≈ 32dp).
        expect(
          tester.getSize(tim).height,
          lessThan(20),
          reason: 'cung ${e.key} "$chu" xuống 2 dòng',
        );
        // Không ellipsis, không softWrap (cấm gãy từ).
        final t = tester.widget<Text>(tim);
        expect(t.overflow, isNot(TextOverflow.ellipsis));
        expect(t.softWrap, isFalse, reason: '"$chu" còn softWrap');
        expect(t.maxLines, 1);
      }
      // Chữ nằm trọn trong ô (không tràn ra ngoài mép).
      final rectO = tester.getRect(find.byType(OCungKyMon));
      for (final t in tester.widgetList<Text>(textTrongOCung())) {
        if ((t.data ?? '').isEmpty) continue;
        final r = tester.getRect(find.text(t.data!));
        expect(
          r.left,
          greaterThanOrEqualTo(rectO.left - 0.5),
          reason: 'cung ${e.key} "${t.data}" tràn mép trái',
        );
        expect(
          r.right,
          lessThanOrEqualTo(rectO.right + 0.5),
          reason: 'cung ${e.key} "${t.data}" tràn mép phải',
        );
      }
      expect(tester.takeException(), isNull, reason: 'cung ${e.key} tràn');
    }

    // Ngựa Dịch Mã ở Cấn 8: nguyên hình, không cắt mép phải.
    await pump320(ban.cungTheoSo(8)!);
    final ngua = find.byType(DichMaHorseIcon);
    expect(ngua, findsOneWidget);
    final rectO = tester.getRect(find.byType(OCungKyMon));
    final rectNgua = tester.getRect(ngua);
    expect(rectNgua.right, lessThanOrEqualTo(rectO.right - 3));
    expect(rectNgua.left, greaterThanOrEqualTo(rectO.left));
    expect(tester.takeException(), isNull);
  });
}
