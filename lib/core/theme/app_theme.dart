import 'package:material_ui/material_ui.dart';

/// Palette "Đêm huyền bí" — design doc mục 11.
///
/// Màu luôn truy cập qua `Theme.of(context)`; CẤM hardcode hex trong widget.
abstract final class AppTheme {
  // ── Dark identity (spec mục 11) ────────────────────────────────
  static const darkSurface = Color(0xFF0F0F23);
  static const darkSurfaceContainer = Color(0xFF1B1B30);
  static const darkOnSurface = Color(0xFFF8FAFC);
  static const darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const darkPrimary = Color(0xFFCA8A04); // vàng kim
  static const darkOutline = Color(0xFF4338CA);
  static const darkError = Color(0xFFEF4444);
  static const darkGradientTop = Color(0xFF0F0F23);
  static const darkGradientBottom = Color(0xFF1E1B4B);

  // ── Light identity (spec mục 11) ───────────────────────────────
  static const lightSurface = Color(0xFFFAF5FF);
  static const lightSurfaceContainer = Color(0xFFFFFFFF);
  static const lightOnSurface = Color(0xFF1E1B4B);
  static const lightOnSurfaceVariant = Color(0xFF6B7280);
  static const lightPrimary = Color(0xFF7C3AED);
  static const lightOutline = Color(0xFFD8B4FE);
  static const lightError = Color(0xFFDC2626);

  static const displayFont = 'Cormorant'; // display — đã xác minh đủ glyph VI
  static const bodyFont = 'Inter'; // body (fallback Cormorant Garamond nếu thiếu)

  /// Nền gradient cho Scaffold dark: #0F0F23 → #1E1B4B (trên → dưới).
  static const darkScaffoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [darkGradientTop, darkGradientBottom],
  );

  /// Nền gradient cho Scaffold light: #FAF5FF → #FFFFFF.
  static const lightScaffoldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [lightSurface, Color(0xFFFFFFFF)],
  );

  static TextTheme _textTheme(Brightness brightness) {
    final base =
        (brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light())
            .textTheme;
    final body = base.apply(fontFamily: bodyFont);
    return body.copyWith(
      displayLarge: base.displayLarge?.apply(fontFamily: displayFont),
      displayMedium: base.displayMedium?.apply(fontFamily: displayFont),
      displaySmall: base.displaySmall?.apply(fontFamily: displayFont),
      headlineLarge: base.headlineLarge?.apply(fontFamily: displayFont),
      headlineMedium: base.headlineMedium?.apply(fontFamily: displayFont),
      headlineSmall: base.headlineSmall?.apply(fontFamily: displayFont),
      titleLarge: base.titleLarge?.apply(fontFamily: displayFont),
      titleMedium: base.titleMedium?.apply(fontFamily: displayFont),
    );
  }

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          surface: darkSurface,
          surfaceContainer: darkSurfaceContainer,
          onSurface: darkOnSurface,
          onSurfaceVariant: darkOnSurfaceVariant,
          primary: darkPrimary,
          onPrimary: darkSurface,
          secondary: darkOutline,
          onSecondary: darkOnSurface,
          outline: darkOutline,
          error: darkError,
          onError: darkOnSurface,
        ),
        textTheme: _textTheme(Brightness.dark),
        scaffoldBackgroundColor: darkSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: darkOnSurface,
          titleTextStyle: TextStyle(
            fontFamily: displayFont,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: darkOnSurface,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: darkSurfaceContainer.withValues(alpha: 0.85),
          indicatorColor: darkPrimary.withValues(alpha: 0.18),
          iconTheme: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? const IconThemeData(color: darkPrimary)
                  : const IconThemeData(color: darkOnSurfaceVariant)),
          labelTextStyle: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? const TextStyle(
                      fontFamily: bodyFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: darkPrimary)
                  : const TextStyle(
                      fontFamily: bodyFont, fontSize: 12, color: darkOnSurfaceVariant)),
        ),
        cardTheme: CardThemeData(
          color: darkSurfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: darkOutline, width: 1),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: darkOnSurface,
            side: const BorderSide(color: darkOutline),
            minimumSize: const Size(88, 44),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: darkPrimary,
            foregroundColor: darkSurface,
            minimumSize: const Size(88, 44),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: darkSurfaceContainer,
          contentTextStyle: TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: darkOnSurface),
          behavior: SnackBarBehavior.floating,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkSurfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: darkOutline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: darkOutline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: darkPrimary, width: 2),
          ),
          labelStyle: const TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: darkOnSurfaceVariant),
          hintStyle: const TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: darkOnSurfaceVariant),
        ),
      );

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          surface: lightSurface,
          surfaceContainer: lightSurfaceContainer,
          onSurface: lightOnSurface,
          onSurfaceVariant: lightOnSurfaceVariant,
          primary: lightPrimary,
          onPrimary: Color(0xFFFFFFFF),
          secondary: lightOutline,
          onSecondary: lightOnSurface,
          outline: lightOutline,
          error: lightError,
          onError: Color(0xFFFFFFFF),
        ),
        textTheme: _textTheme(Brightness.light),
        scaffoldBackgroundColor: lightSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: lightOnSurface,
          titleTextStyle: TextStyle(
            fontFamily: displayFont,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: lightOnSurface,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: lightSurfaceContainer.withValues(alpha: 0.85),
          indicatorColor: lightPrimary.withValues(alpha: 0.15),
          iconTheme: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? const IconThemeData(color: lightPrimary)
                  : const IconThemeData(color: lightOnSurfaceVariant)),
          labelTextStyle: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? const TextStyle(
                      fontFamily: bodyFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: lightPrimary)
                  : const TextStyle(
                      fontFamily: bodyFont, fontSize: 12, color: lightOnSurfaceVariant)),
        ),
        cardTheme: CardThemeData(
          color: lightSurfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: lightOutline, width: 1),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: lightOnSurface,
            side: const BorderSide(color: lightOutline),
            minimumSize: const Size(88, 44),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: lightPrimary,
            foregroundColor: Color(0xFFFFFFFF),
            minimumSize: const Size(88, 44),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: lightSurfaceContainer,
          contentTextStyle: TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: lightOnSurface),
          behavior: SnackBarBehavior.floating,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: lightSurfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: lightOutline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: lightOutline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: lightPrimary, width: 2),
          ),
          labelStyle: const TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: lightOnSurfaceVariant),
          hintStyle: const TextStyle(
              fontFamily: bodyFont, fontSize: 14, color: lightOnSurfaceVariant),
        ),
      );
}
