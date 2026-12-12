import 'package:material_ui/material_ui.dart';

/// Token Hướng 1 “Giấy dó tinh xảo” (chủ nhân duyệt 12/12/2026).
/// Mọi màu giao diện lấy từ đây; vàng nghệ chỉ trang trí, vàng đậm mới
/// được làm chữ nhỏ. Nền gradient + vân giấy ở component dùng chung.
@immutable
class GiayDoColors extends ThemeExtension<GiayDoColors> {
  const GiayDoColors({
    required this.nenGiay,
    required this.nenDau,
    required this.nenCuoi,
    required this.the,
    required this.theNoi,
    required this.theChon,
    required this.theHeroDau,
    required this.theHeroCuoi,
    required this.nauMuc,
    required this.chuPhu,
    required this.chuPhuDam,
    required this.doSon,
    required this.doSonDam,
    required this.vangNghe,
    required this.vangDam,
    required this.xanhTot,
    required this.vienThe,
    required this.vienDam,
    required this.bongAm,
  });

  final Color nenGiay;
  final Color nenDau;
  final Color nenCuoi;
  final Color the;
  final Color theNoi;
  final Color theChon;
  final Color theHeroDau;
  final Color theHeroCuoi;
  final Color nauMuc;
  final Color chuPhu;
  final Color chuPhuDam;
  final Color doSon;
  final Color doSonDam;
  final Color vangNghe;
  final Color vangDam;
  final Color xanhTot;
  final Color vienThe;
  final Color vienDam;
  final Color bongAm;

  static const chuan = GiayDoColors(
    nenGiay: Color(0xFFF3E6C8),
    nenDau: Color(0xFFFAF0D8),
    nenCuoi: Color(0xFFEDDCB8),
    the: Color(0xFFFFF9EC),
    theNoi: Color(0xFFFFFDF6),
    theChon: Color(0xFFF1DFBA),
    theHeroDau: Color(0xFFFFFDF6),
    theHeroCuoi: Color(0xFFF5E3BC),
    nauMuc: Color(0xFF38271A),
    chuPhu: Color(0xFF6B5138),
    chuPhuDam: Color(0xFF5D4A2E),
    doSon: Color(0xFFA93226),
    doSonDam: Color(0xFF8F281D),
    vangNghe: Color(0xFFC08A2D),
    vangDam: Color(0xFF7A5A1F),
    xanhTot: Color(0xFF256B4C),
    vienThe: Color(0xFFDEC99E),
    vienDam: Color(0xFFC9AE7E),
    bongAm: Color(0x29654319),
  );

  @override
  GiayDoColors copyWith({
    Color? nenGiay,
    Color? nenDau,
    Color? nenCuoi,
    Color? the,
    Color? theNoi,
    Color? theChon,
    Color? theHeroDau,
    Color? theHeroCuoi,
    Color? nauMuc,
    Color? chuPhu,
    Color? chuPhuDam,
    Color? doSon,
    Color? doSonDam,
    Color? vangNghe,
    Color? vangDam,
    Color? xanhTot,
    Color? vienThe,
    Color? vienDam,
    Color? bongAm,
  }) => GiayDoColors(
    nenGiay: nenGiay ?? this.nenGiay,
    nenDau: nenDau ?? this.nenDau,
    nenCuoi: nenCuoi ?? this.nenCuoi,
    the: the ?? this.the,
    theNoi: theNoi ?? this.theNoi,
    theChon: theChon ?? this.theChon,
    theHeroDau: theHeroDau ?? this.theHeroDau,
    theHeroCuoi: theHeroCuoi ?? this.theHeroCuoi,
    nauMuc: nauMuc ?? this.nauMuc,
    chuPhu: chuPhu ?? this.chuPhu,
    chuPhuDam: chuPhuDam ?? this.chuPhuDam,
    doSon: doSon ?? this.doSon,
    doSonDam: doSonDam ?? this.doSonDam,
    vangNghe: vangNghe ?? this.vangNghe,
    vangDam: vangDam ?? this.vangDam,
    xanhTot: xanhTot ?? this.xanhTot,
    vienThe: vienThe ?? this.vienThe,
    vienDam: vienDam ?? this.vienDam,
    bongAm: bongAm ?? this.bongAm,
  );

  @override
  GiayDoColors lerp(ThemeExtension<GiayDoColors>? other, double t) {
    if (other is! GiayDoColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return GiayDoColors(
      nenGiay: c(nenGiay, other.nenGiay),
      nenDau: c(nenDau, other.nenDau),
      nenCuoi: c(nenCuoi, other.nenCuoi),
      the: c(the, other.the),
      theNoi: c(theNoi, other.theNoi),
      theChon: c(theChon, other.theChon),
      theHeroDau: c(theHeroDau, other.theHeroDau),
      theHeroCuoi: c(theHeroCuoi, other.theHeroCuoi),
      nauMuc: c(nauMuc, other.nauMuc),
      chuPhu: c(chuPhu, other.chuPhu),
      chuPhuDam: c(chuPhuDam, other.chuPhuDam),
      doSon: c(doSon, other.doSon),
      doSonDam: c(doSonDam, other.doSonDam),
      vangNghe: c(vangNghe, other.vangNghe),
      vangDam: c(vangDam, other.vangDam),
      xanhTot: c(xanhTot, other.xanhTot),
      vienThe: c(vienThe, other.vienThe),
      vienDam: c(vienDam, other.vienDam),
      bongAm: c(bongAm, other.bongAm),
    );
  }
}

extension GiayDoColorsX on BuildContext {
  GiayDoColors get giayDo =>
      Theme.of(this).extension<GiayDoColors>() ?? GiayDoColors.chuan;
}

abstract final class AppTheme {
  static const nenGiay = Color(0xFFF3E6C8);
  static const nenDau = Color(0xFFFAF0D8);
  static const nenCuoi = Color(0xFFEDDCB8);
  static const the = Color(0xFFFFF9EC);
  static const theNoi = Color(0xFFFFFDF6);
  static const theChon = Color(0xFFF1DFBA);
  static const nauMuc = Color(0xFF38271A);
  static const chuPhu = Color(0xFF6B5138);
  static const chuPhuDam = Color(0xFF5D4A2E);
  static const doSon = Color(0xFFA93226);
  static const doSonDam = Color(0xFF8F281D);
  static const vangNghe = Color(0xFFC08A2D);
  static const vangDam = Color(0xFF7A5A1F);
  static const xanhTot = Color(0xFF256B4C);
  static const vienThe = Color(0xFFDEC99E);
  static const vienDam = Color(0xFFC9AE7E);
  static const displayFont = 'Noto Serif';
  static const bodyFont = 'Noto Sans';
  static const boGocThe = 24.0;
  static const boGocNut = 18.0;
  static const leMan = 18.0;
  static const leManHep = 16.0;

  static const scaffoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [nenDau, nenGiay, nenCuoi],
    stops: [0, 0.48, 1],
  );
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFDF6), Color(0xFFF8EAC9), Color(0xFFF5E3BC)],
  );
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [doSon, doSonDam],
  );

  static TextStyle _s(
    double size,
    double height, {
    FontWeight weight = FontWeight.w400,
    String family = bodyFont,
    Color color = nauMuc,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    color: color,
  );

  static TextTheme _textTheme() => TextTheme(
    displayLarge: _s(48, 56, weight: FontWeight.w600, family: displayFont),
    displayMedium: _s(40, 48, weight: FontWeight.w600, family: displayFont),
    displaySmall: _s(34, 42, weight: FontWeight.w600, family: displayFont),
    headlineLarge: _s(30, 38, weight: FontWeight.w600, family: displayFont),
    headlineMedium: _s(27, 34, weight: FontWeight.w600, family: displayFont),
    headlineSmall: _s(23, 30, weight: FontWeight.w600, family: displayFont),
    titleLarge: _s(20, 27, weight: FontWeight.w600, family: displayFont),
    titleMedium: _s(18, 25, weight: FontWeight.w600),
    titleSmall: _s(16, 22, weight: FontWeight.w600),
    bodyLarge: _s(16, 24),
    bodyMedium: _s(16, 24),
    bodySmall: _s(13, 19, color: chuPhuDam),
    labelLarge: _s(15, 22, weight: FontWeight.w600),
    labelMedium: _s(14, 20, weight: FontWeight.w600),
    labelSmall: _s(13, 18, weight: FontWeight.w600),
  );

  static ThemeData light() {
    final shapeNut = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(boGocNut),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      extensions: const [GiayDoColors.chuan],
      colorScheme: const ColorScheme.light(
        surface: nenGiay,
        surfaceContainerLowest: theNoi,
        surfaceContainerLow: the,
        surfaceContainer: the,
        surfaceContainerHigh: theChon,
        surfaceContainerHighest: theChon,
        onSurface: nauMuc,
        onSurfaceVariant: chuPhuDam,
        primary: doSon,
        onPrimary: Colors.white,
        primaryContainer: theChon,
        onPrimaryContainer: doSonDam,
        secondary: vangDam,
        onSecondary: Colors.white,
        secondaryContainer: theChon,
        onSecondaryContainer: nauMuc,
        tertiary: xanhTot,
        onTertiary: Colors.white,
        outline: vienDam,
        outlineVariant: vienThe,
        error: doSonDam,
        onError: Colors.white,
      ),
      textTheme: _textTheme(),
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: nenGiay,
      dividerColor: vienThe,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: nauMuc,
        titleSpacing: 4,
        titleTextStyle: _s(
          20,
          27,
          weight: FontWeight.w600,
          family: displayFont,
        ),
        iconTheme: const IconThemeData(color: nauMuc, size: 24),
        actionsIconTheme: const IconThemeData(color: nauMuc, size: 24),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: theNoi,
        surfaceTintColor: Colors.transparent,
        shadowColor: GiayDoColors.chuan.bongAm,
        elevation: 8,
        indicatorColor: doSon.withValues(alpha: 0.13),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? doSon : chuPhuDam,
            size: 24,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => _s(
            12.5,
            16,
            weight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? doSon : chuPhuDam,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: the,
        surfaceTintColor: Colors.transparent,
        shadowColor: GiayDoColors.chuan.bongAm,
        elevation: 3,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(boGocThe),
          side: const BorderSide(color: vienThe),
        ),
      ),
      dividerTheme: const DividerThemeData(color: vienThe, thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: theNoi,
        selectedColor: theChon,
        disabledColor: theChon.withValues(alpha: 0.55),
        side: const BorderSide(color: vienDam),
        labelStyle: _s(14, 20, weight: FontWeight.w600),
        secondaryLabelStyle: _s(14, 20, weight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        showCheckmark: false,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: nauMuc,
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: nauMuc,
          backgroundColor: theNoi.withValues(alpha: 0.72),
          side: const BorderSide(color: vienDam),
          minimumSize: const Size(88, 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: _s(15, 22, weight: FontWeight.w600),
          shape: shapeNut,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: doSon,
          foregroundColor: Colors.white,
          disabledBackgroundColor: chuPhu.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(88, 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: _s(15, 22, weight: FontWeight.w600, color: Colors.white),
          shape: shapeNut,
          elevation: 2,
          shadowColor: GiayDoColors.chuan.bongAm,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: theNoi,
          foregroundColor: nauMuc,
          minimumSize: const Size(88, 52),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: _s(15, 22, weight: FontWeight.w600),
          shape: shapeNut,
          elevation: 2,
          shadowColor: GiayDoColors.chuan.bongAm,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: doSon,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: _s(15, 22, weight: FontWeight.w600, color: doSon),
          shape: shapeNut,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: nauMuc,
          selectedForegroundColor: Colors.white,
          selectedBackgroundColor: doSon,
          backgroundColor: theNoi,
          side: const BorderSide(color: vienDam),
          minimumSize: const Size(72, 48),
          textStyle: _s(14, 20, weight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: theNoi,
        surfaceTintColor: Colors.transparent,
        shadowColor: GiayDoColors.chuan.bongAm,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: vienThe),
        ),
        titleTextStyle: _s(
          20,
          27,
          weight: FontWeight.w600,
          family: displayFont,
        ),
        contentTextStyle: _s(16, 24),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: theNoi,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: theNoi,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          side: BorderSide(color: vienThe),
        ),
        showDragHandle: true,
        dragHandleColor: vienDam,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: nauMuc,
        contentTextStyle: _s(15, 22, color: theNoi),
        actionTextColor: const Color(0xFFF3C96B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: theNoi,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: vienDam),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: vienDam),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: doSon, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: doSonDam, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: doSonDam, width: 2),
        ),
        labelStyle: _s(15, 22, color: chuPhuDam),
        floatingLabelStyle: _s(14, 20, weight: FontWeight.w600, color: doSon),
        hintStyle: _s(15, 22, color: chuPhu),
        helperStyle: _s(13, 19, color: chuPhuDam),
        errorStyle: _s(13, 19, color: doSonDam),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        titleTextStyle: _s(16, 22, weight: FontWeight.w600),
        subtitleTextStyle: _s(14, 20, color: chuPhuDam),
        iconColor: chuPhuDam,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        iconColor: doSon,
        collapsedIconColor: chuPhuDam,
        textColor: nauMuc,
        collapsedTextColor: nauMuc,
        shape: Border(),
        collapsedShape: Border(),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: doSon,
        unselectedLabelColor: chuPhuDam,
        indicatorColor: doSon,
        dividerColor: vienThe,
        labelStyle: _s(14, 20, weight: FontWeight.w600, color: doSon),
        unselectedLabelStyle: _s(
          14,
          20,
          weight: FontWeight.w500,
          color: chuPhuDam,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : theNoi,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? xanhTot : vienDam,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? doSon : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: const BorderSide(color: vienDam, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? doSon : chuPhuDam,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: nauMuc,
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: _s(13, 18, color: theNoi),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: theNoi,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: vienThe),
        ),
        textStyle: _s(15, 22),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: theNoi,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: theChon,
        headerForegroundColor: nauMuc,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: theNoi,
        hourMinuteTextColor: nauMuc,
        dialHandColor: doSon,
        dialBackgroundColor: theChon,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: doSon,
        linearTrackColor: theChon,
        circularTrackColor: theChon,
      ),
    );
  }

  /// Hướng 3 đêm chàm chưa duyệt; hệ thống tối vẫn dùng Hướng 1 sáng.
  static ThemeData dark() => light();
}
