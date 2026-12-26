import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shadow Chat v3 theme — real messenger look (WhatsApp/Telegram-inspired):
/// deep teal-green primary, warm chat wallpaper, clean white cards,
/// lively but professional. Cairo font for Arabic, Inter for English.
class ShadowPalette {
  static const Color teal = Color(0xFF00A884); // WhatsApp-like green-teal
  static const Color tealDark = Color(0xFF008069);
  static const Color tealLight = Color(0xFF25D366);
  static const Color gold = Color(0xFFD4AF37);
  static const Color verifiedBlue = Color(0xFF1DA1F2);
  static const Color danger = Color(0xFFEA0038);

  // Dark
  static const Color bgDark = Color(0xFF0B141A);
  static const Color surfaceDark = Color(0xFF111B21);
  static const Color cardDark = Color(0xFF202C33);
  static const Color bubbleInDark = Color(0xFF202C33);
  static const Color bubbleOutDark = Color(0xFF005C4B);
  static const Color wallpaperDark = Color(0xFF0B141A);

  // Light
  static const Color bgLight = Color(0xFFF0F2F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color bubbleInLight = Color(0xFFFFFFFF);
  static const Color bubbleOutLight = Color(0xFFD9FDD3);
  static const Color wallpaperLight = Color(0xFFEAE6DF);
}

TextTheme _buildTextTheme(bool isAr, Brightness b) {
  final base = isAr ? GoogleFonts.cairo() : GoogleFonts.inter();
  final defaults = ThemeData(brightness: b).textTheme;
  final color = b == Brightness.dark ? Colors.white : const Color(0xFF111B21);
  final muted = b == Brightness.dark
      ? const Color(0xFF8696A0)
      : const Color(0xFF667781);
  TextStyle? s(TextStyle? src,
          {FontWeight? w, Color? c, double? size, double? height}) =>
      src?.copyWith(
        fontFamily: base.fontFamily,
        color: c ?? color,
        fontWeight: w ?? src.fontWeight,
        fontSize: size ?? src.fontSize,
        height: height ?? src.height,
      );
  return defaults.copyWith(
    headlineMedium: s(defaults.headlineMedium, w: FontWeight.w800, size: 28),
    titleLarge: s(defaults.titleLarge, w: FontWeight.w800, size: 20),
    titleMedium: s(defaults.titleMedium, w: FontWeight.w700, size: 16),
    titleSmall: s(defaults.titleSmall, w: FontWeight.w700, size: 14),
    bodyLarge: s(defaults.bodyLarge, size: 16, height: 1.4),
    bodyMedium: s(defaults.bodyMedium, size: 14.5, height: 1.4),
    bodySmall: s(defaults.bodySmall, c: muted, size: 12.5),
    labelLarge: s(defaults.labelLarge, w: FontWeight.w700),
    labelMedium: s(defaults.labelMedium, c: muted, w: FontWeight.w600, size: 12),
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
    secondary: ShadowPalette.tealDark,
    surface: isDark ? ShadowPalette.surfaceDark : ShadowPalette.surfaceLight,
    onSurface: isDark ? Colors.white : const Color(0xFF111B21),
    error: ShadowPalette.danger,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? ShadowPalette.bgDark : ShadowPalette.bgLight,
    fontFamily: isAr
        ? GoogleFonts.cairo().fontFamily
        : GoogleFonts.inter().fontFamily,
    textTheme: _buildTextTheme(isAr, brightness),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? ShadowPalette.surfaceDark : ShadowPalette.tealDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        fontFamily: isAr ? GoogleFonts.cairo().fontFamily : GoogleFonts.inter().fontFamily,
      ),
    ),
    cardTheme: CardThemeData(
      color: isDark ? ShadowPalette.cardDark : ShadowPalette.surfaceLight,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? ShadowPalette.cardDark : ShadowPalette.surfaceLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: ShadowPalette.teal, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ShadowPalette.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ShadowPalette.teal),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ShadowPalette.teal,
      foregroundColor: Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? ShadowPalette.surfaceDark : Colors.white,
      indicatorColor: ShadowPalette.teal.withValues(alpha: 0.22),
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : const Color(0xFF111B21),
        fontFamily: isAr ? GoogleFonts.cairo().fontFamily : GoogleFonts.inter().fontFamily,
      )),
      iconTheme: WidgetStatePropertyAll(IconThemeData(
        color: isDark ? const Color(0xFF8696A0) : const Color(0xFF54656F),
      )),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      selectedColor: ShadowPalette.teal.withValues(alpha: 0.25),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : const Color(0xFF111B21),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? ShadowPalette.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? ShadowPalette.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? ShadowPalette.cardDark : const Color(0xFF111B21),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : const Color(0xFF111B21),
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 13,
        color: isDark ? const Color(0xFF8696A0) : const Color(0xFF667781),
      ),
    ),
    dividerColor: isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFF111B21).withValues(alpha: 0.08),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return ShadowPalette.teal;
        return null;
      }),
    ),
  );
}

/// Chat wallpaper color (subtle pattern base like WhatsApp).
Color chatWallpaper(Brightness b) =>
    b == Brightness.dark ? ShadowPalette.wallpaperDark : ShadowPalette.wallpaperLight;
Color bubbleIn(Brightness b) =>
    b == Brightness.dark ? ShadowPalette.bubbleInDark : ShadowPalette.bubbleInLight;
Color bubbleOut(Brightness b) =>
    b == Brightness.dark ? ShadowPalette.bubbleOutDark : ShadowPalette.bubbleOutLight;

LinearGradient chatWallpaperGradient(Brightness b) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: b == Brightness.dark
          ? const [Color(0xFF0B141A), Color(0xFF111B21), Color(0xFF0B141A)]
          : const [Color(0xFFEAE6DF), Color(0xFFF0F2F5), Color(0xFFE5E0D8)],
    );
