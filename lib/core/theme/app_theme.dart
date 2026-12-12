import 'package:material_ui/material_ui.dart';

/// Token màu giấy dó ấm (phong cách A, chốt 12/12/2026) — truy cập qua
/// `Theme.of(context).extension<GiayDoColors>()` hoặc hằng số [AppTheme].
/// CẤM hardcode hex trong widget; cần màu mới thì thêm token tại đây kèm
/// đo tương phản (skill `tinh-que-giay-do`).
///
/// Tương phản đo thật (WCAG, 12/12/2026):
/// - nâu mực trên nền giấy 11,36:1, trên thẻ 12,70:1, trên thẻ chọn 10,49:1
/// - đỏ son trên nền 4,89:1, trên thẻ 5,47:1; trắng trên đỏ son 5,90:1
/// - chữ phụ #6B5636 trên nền 5,78:1, trên thẻ 6,47:1 (đạt AA chữ nhỏ;
///   sửa vi phạm mẫu A dùng nâu xám ~4,33:1)
/// - xanh tốt #256B4C trên nền 5,29:1, trên thẻ 5,92:1; trắng trên xanh 6,39:1
/// - vàng nghệ 2,52:1 trên nền, 2,81:1 trên thẻ: CHỈ trang trí/đường kẻ/
///   biểu tượng lớn, CẤM làm chữ (sửa vi phạm eyebrow vàng nghệ của mẫu A).
@immutable
class GiayDoColors extends ThemeExtension<GiayDoColors> {
  const GiayDoColors({
    required this.nenGiay,
    required this.the,
    required this.theChon,
    required this.nauMuc,
    required this.chuPhu,
    required this.doSon,
    required this.vangNghe,
    required this.xanhTot,
    required this.vienThe,
  });

  /// Nền màn hình giấy dó.
  final Color nenGiay;

  /// Nền thẻ, ô lịch, hộp thoại.
  final Color the;

  /// Nền ô/ngày đang chọn.
  final Color theChon;

  /// Chữ chính, tiêu đề.
  final Color nauMuc;

  /// Chữ phụ (đạt AA trên nền lẫn thẻ).
  final Color chuPhu;

  /// Nhấn chính, ngày lễ/Chủ nhật, nút chính, mức "Xấu".
  final Color doSon;

  /// Trang trí, đường kẻ, biểu tượng lớn — không làm chữ.
  final Color vangNghe;

  /// Mức "Tốt", hoàng đạo.
  final Color xanhTot;

  /// Viền thẻ (trang trí).
  final Color vienThe;

  static const chuan = GiayDoColors(
    nenGiay: Color(0xFFF3E9D2),
    the: Color(0xFFFBF6E9),
    theChon: Color(0xFFEFE0BE),
    nauMuc: Color(0xFF3B2A1A),
    chuPhu: Color(0xFF6B5636),
    doSon: Color(0xFFB33A2B),
    vangNghe: Color(0xFFC08A2D),
    xanhTot: Color(0xFF256B4C),
    vienThe: Color(0xFFD8C49A),
  );

  @override
  GiayDoColors copyWith({
    Color? nenGiay,
    Color? the,
    Color? theChon,
    Color? nauMuc,
    Color? chuPhu,
    Color? doSon,
    Color? vangNghe,
    Color? xanhTot,
    Color? vienThe,
  }) => GiayDoColors(
    nenGiay: nenGiay ?? this.nenGiay,
    the: the ?? this.the,
    theChon: theChon ?? this.theChon,
    nauMuc: nauMuc ?? this.nauMuc,
    chuPhu: chuPhu ?? this.chuPhu,
    doSon: doSon ?? this.doSon,
    vangNghe: vangNghe ?? this.vangNghe,
    xanhTot: xanhTot ?? this.xanhTot,
    vienThe: vienThe ?? this.vienThe,
  );

  @override
  GiayDoColors lerp(ThemeExtension<GiayDoColors>? other, double t) {
    if (other is! GiayDoColors) return this;
    return GiayDoColors(
      nenGiay: Color.lerp(nenGiay, other.nenGiay, t)!,
      the: Color.lerp(the, other.the, t)!,
      theChon: Color.lerp(theChon, other.theChon, t)!,
      nauMuc: Color.lerp(nauMuc, other.nauMuc, t)!,
      chuPhu: Color.lerp(chuPhu, other.chuPhu, t)!,
      doSon: Color.lerp(doSon, other.doSon, t)!,
      vangNghe: Color.lerp(vangNghe, other.vangNghe, t)!,
      xanhTot: Color.lerp(xanhTot, other.xanhTot, t)!,
      vienThe: Color.lerp(vienThe, other.vienThe, t)!,
    );
  }
}

/// Lối tắt lấy token giấy dó từ context.
extension GiayDoColorsX on BuildContext {
  GiayDoColors get giayDo =>
      Theme.of(this).extension<GiayDoColors>() ?? GiayDoColors.chuan;
}

/// Theme giấy dó ấm — đợt này ÉP SÁNG toàn app (quyết 12/12/2026 xử lý
/// điểm chặn C3 phản biện). Chế độ tối phong cách B (đêm chàm) làm đợt
/// sau dùng chung bố cục; [dark] tạm trả cùng theme sáng để hệ thống ở
/// chế độ tối cũng không rơi về nhận diện cũ.
abstract final class AppTheme {
  static const nenGiay = Color(0xFFF3E9D2);
  static const the = Color(0xFFFBF6E9);
  static const theChon = Color(0xFFEFE0BE);
  static const nauMuc = Color(0xFF3B2A1A);
  static const chuPhu = Color(0xFF6B5636);
  static const doSon = Color(0xFFB33A2B);
  static const vangNghe = Color(0xFFC08A2D);
  static const xanhTot = Color(0xFF256B4C);
  static const vienThe = Color(0xFFD8C49A);

  static const displayFont = 'Noto Serif'; // tiêu đề — đủ glyph VI (OFL)
  static const bodyFont = 'Noto Sans'; // nội dung — đủ glyph VI (OFL)

  /// Bo góc thẻ thống nhất toàn app.
  static const boGocThe = 16.0;

  /// Nền Scaffold giấy dó (phẳng, đúng mẫu A — không gradient).
  static const scaffoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [nenGiay, nenGiay],
  );

  static TextTheme _textTheme() {
    final base = ThemeData.light().textTheme.apply(
      fontFamily: bodyFont,
      bodyColor: nauMuc,
      displayColor: nauMuc,
    );
    TextStyle? serif(TextStyle? s) =>
        s?.apply(fontFamily: displayFont, color: nauMuc);
    return base.copyWith(
      displayLarge: serif(base.displayLarge),
      displayMedium: serif(base.displayMedium),
      displaySmall: serif(base.displaySmall),
      headlineLarge: serif(base.headlineLarge),
      headlineMedium: serif(base.headlineMedium),
      headlineSmall: serif(base.headlineSmall),
      titleLarge: serif(base.titleLarge),
      titleMedium: serif(base.titleMedium),
      bodySmall: base.bodySmall?.copyWith(color: chuPhu),
      labelSmall: base.labelSmall?.copyWith(color: chuPhu),
    );
  }

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    extensions: const [GiayDoColors.chuan],
    colorScheme: const ColorScheme.light(
      surface: nenGiay,
      surfaceContainer: the,
      surfaceContainerHighest: theChon,
      onSurface: nauMuc,
      onSurfaceVariant: chuPhu,
      primary: doSon,
      onPrimary: Color(0xFFFFFFFF),
      secondary: vangNghe,
      onSecondary: nauMuc,
      tertiary: xanhTot,
      onTertiary: Color(0xFFFFFFFF),
      outline: vienThe,
      outlineVariant: vienThe,
      error: doSon,
      onError: Color(0xFFFFFFFF),
    ),
    textTheme: _textTheme(),
    scaffoldBackgroundColor: nenGiay,
    appBarTheme: const AppBarTheme(
      backgroundColor: nenGiay,
      elevation: 0,
      centerTitle: true,
      foregroundColor: nauMuc,
      titleTextStyle: TextStyle(
        fontFamily: displayFont,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: nauMuc,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: the,
      indicatorColor: doSon.withValues(alpha: 0.15),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const IconThemeData(color: doSon)
            : const IconThemeData(color: chuPhu),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const TextStyle(
                fontFamily: bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: doSon,
              )
            : const TextStyle(
                fontFamily: bodyFont,
                fontSize: 12,
                color: chuPhu,
              ),
      ),
    ),
    cardTheme: CardThemeData(
      color: the,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(boGocThe),
        side: const BorderSide(color: vienThe, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(color: vienThe, thickness: 1),
    chipTheme: ChipThemeData(
      backgroundColor: the,
      side: const BorderSide(color: vienThe),
      labelStyle: const TextStyle(
        fontFamily: bodyFont,
        fontSize: 13,
        color: nauMuc,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: nauMuc,
        side: const BorderSide(color: chuPhu),
        minimumSize: const Size(88, 44),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: doSon,
        foregroundColor: const Color(0xFFFFFFFF),
        minimumSize: const Size(88, 44),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: doSon,
        minimumSize: const Size(64, 44),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: nauMuc,
      contentTextStyle: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        color: the,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: the,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: vienThe),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: vienThe),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: doSon, width: 2),
      ),
      labelStyle: const TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        color: chuPhu,
      ),
      hintStyle: const TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        color: chuPhu,
      ),
    ),
  );

  /// Ép sáng đợt này: chế độ tối hệ thống vẫn dùng giấy dó sáng.
  /// Phong cách B (đêm chàm) sẽ thay thân hàm này ở đợt sau.
  static ThemeData dark() => light();
}
