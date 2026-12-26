import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Official elegant palette: deep navy + teal accent + soft gold highlights.
/// Calm and professional for both young and adult users.
class ShadowPalette {
  static const Color navy900 = Color(0xFF0B1220);
  static const Color navy850 = Color(0xFF0F1B2E);
  static const Color navy800 = Color(0xFF14243C);
  static const Color navy700 = Color(0xFF1B2F4D);
  static const Color teal = Color(0xFF14B8A6);
  static const Color tealLight = Color(0xFF2DD4BF);
  static const Color gold = Color(0xFFD4AF37);
  static const Color verifiedBlue = Color(0xFF2F80ED);
  static const Color ink900 = Color(0xFF101828);
  static const Color ink700 = Color(0xFF344054);
  static const Color ink300 = Color(0xFFD0D5DD);
  static const Color paper = Color(0xFFF7F9FC);
  static const Color cardLight = Color(0xFFFFFFFF);
}

TextTheme _textTheme(bool isAr, Brightness brightness) {
  final base = isAr
      ? GoogleFonts.tajawal()
      : GoogleFonts.inter();
  final color = brightness == Brightness.dark ? Colors.white : ShadowPalette.ink900;
  final muted = brightness == Brightness.dark
      ? Colors.white.withValues(alpha: 0.65)
      : ShadowPalette.ink700;
  final defaults = ThemeData(brightness: brightness).textTheme;
  return defaults.copyWith(
    headlineMedium: defaults.headlineMedium?.copyWith(
        fontFamily: base.fontFamily,
        color: color, fontWeight: FontWeight.w800, letterSpacing: -0.3),
    titleLarge: defaults.titleLarge?.copyWith(fontFamily: base.fontFamily, color: color, fontWeight: FontWeight.w800),
    titleMedium: defaults.titleMedium?.copyWith(fontFamily: base.fontFamily, color: color, fontWeight: FontWeight.w700),
    titleSmall: defaults.titleSmall?.copyWith(fontFamily: base.fontFamily, color: color, fontWeight: FontWeight.w700),
    bodyLarge: defaults.bodyLarge?.copyWith(fontFamily: base.fontFamily, color: color),
    bodyMedium: defaults.bodyMedium?.copyWith(fontFamily: base.fontFamily, color: color),
    bodySmall: defaults.bodySmall?.copyWith(fontFamily: base.fontFamily, color: muted),
    labelLarge: defaults.labelLarge?.copyWith(fontFamily: base.fontFamily, color: color, fontWeight: FontWeight.w700),
    labelMedium: defaults.labelMedium?.copyWith(fontFamily: base.fontFamily, color: muted, fontWeight: FontWeight.w600),
  );
}

ThemeData buildShadowTheme({required bool isAr, required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: ShadowPalette.teal,
    brightness: brightness,
  ).copyWith(
    primary: ShadowPalette.teal,
    onPrimary: Colors.white,
    secondary: ShadowPalette.gold,
    surface: isDark ? ShadowPalette.navy850 : ShadowPalette.cardLight,
    onSurface: isDark ? Colors.white : ShadowPalette.ink900,
    error: const Color(0xFFF97066),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? ShadowPalette.navy900 : ShadowPalette.paper,
    fontFamily: isAr ? GoogleFonts.tajawal().fontFamily : GoogleFonts.inter().fontFamily,
    textTheme: _textTheme(isAr, brightness),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? ShadowPalette.navy900 : ShadowPalette.paper,
      foregroundColor: isDark ? Colors.white : ShadowPalette.ink900,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : ShadowPalette.ink900,
      ),
    ),
    cardTheme: CardThemeData(
      color: isDark ? ShadowPalette.navy800 : ShadowPalette.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.07) : ShadowPalette.ink300.withValues(alpha: 0.55),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? ShadowPalette.navy800 : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : ShadowPalette.ink300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : ShadowPalette.ink300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ShadowPalette.teal, width: 1.6),
      ),
      labelStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.65) : ShadowPalette.ink700),
      hintStyle: TextStyle(color: isDark ? Colors.white.withValues(alpha: 0.4) : const Color(0xFF98A2B3)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ShadowPalette.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? ShadowPalette.navy850 : Colors.white,
      indicatorColor: ShadowPalette.teal.withValues(alpha: 0.18),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : ShadowPalette.ink900,
        ),
      ),
      iconTheme: WidgetStatePropertyAll(
        IconThemeData(color: isDark ? Colors.white.withValues(alpha: 0.75) : ShadowPalette.ink700),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      selectedColor: ShadowPalette.teal.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : ShadowPalette.ink900,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? ShadowPalette.navy850 : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? ShadowPalette.navy850 : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? ShadowPalette.navy700 : ShadowPalette.ink900,
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return ShadowPalette.teal;
        return null;
      }),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : ShadowPalette.ink900,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 13,
        color: isDark ? Colors.white.withValues(alpha: 0.6) : ShadowPalette.ink700,
      ),
    ),
    dividerColor: isDark ? Colors.white.withValues(alpha: 0.07) : ShadowPalette.ink300.withValues(alpha: 0.5),
  );
}
