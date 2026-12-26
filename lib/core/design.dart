import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pulse.dart';

/// Shadow Chat design system v5 — WhatsApp simplicity + Telegram power.
/// Solid surfaces (no heavy blur on lists), chat bubbles with tails,
/// soft shadows only where it matters, alive micro-interactions.
class G {
  // Brand: WhatsApp teal-green blended with Telegram blue accents.
  static const teal = Color(0xFF00A884); // WhatsApp green
  static const tealDark = Color(0xFF008069);
  static const telegram = Color(0xFF2AABEE);
  static const violet = Color(0xFF7C6CFF);
  static const pink = Color(0xFFFF6B9D);
  static const gold = Color(0xFFFFB020);
  static const blue = Color(0xFF3FA9F5);
  static const verified = Color(0xFF1DA1F2);
  static const danger = Color(0xFFFF4D5E);
  static const green = Color(0xFF25D366);

  static const rSm = 12.0;
  static const rMd = 18.0;
  static const rLg = 26.0;

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

  static Color ink(BuildContext c) => isDark(c) ? const Color(0xFFE9EDEF) : const Color(0xFF111B21);
  static Color muted(BuildContext c) => isDark(c) ? const Color(0xFF8696A0) : const Color(0xFF667781);
  static Color surface(BuildContext c) => isDark(c) ? const Color(0xFF111B21) : Colors.white;
  static Color appBg(BuildContext c) => isDark(c) ? const Color(0xFF0B141A) : const Color(0xFFF0F2F5);
  static Color chatBg(BuildContext c) => isDark(c) ? const Color(0xFF0B141A) : const Color(0xFFEAE2D6);
  static Color divider(BuildContext c) => isDark(c) ? const Color(0xFF1F2C34) : const Color(0xFFE9EDEF);
  static Color inputFill(BuildContext c) => isDark(c) ? const Color(0xFF1F2C34) : const Color(0xFFF0F2F5);

  static Color sentBubble(BuildContext c) => isDark(c) ? const Color(0xFF005C4B) : const Color(0xFFD9FDD3);
  static Color receivedBubble(BuildContext c) => isDark(c) ? const Color(0xFF1F2C34) : Colors.white;

  /// Kept for API compatibility with older widgets: returns a soft tint.
  static Color glass(BuildContext c, {double a = 0.14}) =>
      (isDark(c) ? Colors.white : Colors.black).withValues(alpha: a);

  static BoxDecoration glassCard(BuildContext c, {double a = 0.12, double r = rMd}) {
    return BoxDecoration(
      color: surface(c),
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: divider(c)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: isDark(c) ? 0.18 : 0.05), blurRadius: 10, offset: const Offset(0, 3)),
      ],
    );
  }

  static LinearGradient mesh(bool dark) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF07131F), Color(0xFF0B2233), Color(0xFF101A2E), Color(0xFF07131F)]
            : const [Color(0xFFEAF6FF), Color(0xFFE7FBF3), Color(0xFFF3EEFF), Color(0xFFFFF4E5)],
        stops: const [0, 0.35, 0.7, 1],
      );
}

/// Soft gradient backdrop for auth/splash — blobs stay BEHIND content.
class MeshBackground extends StatelessWidget {
  final Widget? child;
  const MeshBackground({super.key, this.child});
  @override
  Widget build(BuildContext context) {
    final dark = G.isDark(context);
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(decoration: BoxDecoration(gradient: G.mesh(dark))),
      IgnorePointer(
        child: Stack(children: [
          Positioned(top: -70, left: -50, child: _blob(G.teal.withValues(alpha: dark ? 0.16 : 0.13), 190)),
          Positioned(bottom: -60, right: -40, child: _blob(G.violet.withValues(alpha: dark ? 0.13 : 0.10), 170)),
          Positioned(top: 160, right: 30, child: _blob(G.pink.withValues(alpha: dark ? 0.08 : 0.07), 110)),
        ]),
      ),
      if (child != null) child!,
    ]);
  }

  Widget _blob(Color c, double s) => Container(
        width: s, height: s,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      );
}

/// WhatsApp-style chat wallpaper: solid color + very faint dot pattern.
class ChatBackdrop extends StatelessWidget {
  final Widget child;
  const ChatBackdrop({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final dark = G.isDark(context);
    return Stack(fit: StackFit.expand, children: [
      ColoredBox(color: G.chatBg(context)),
      IgnorePointer(
        child: CustomPaint(
          painter: _DotsPainter(dark ? Colors.white.withValues(alpha: 0.035) : Colors.black.withValues(alpha: 0.045)),
        ),
      ),
      child,
    ]);
  }
}

class _DotsPainter extends CustomPainter {
  final Color color;
  _DotsPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..style = PaintingStyle.fill;
    const step = 34.0;
    for (double y = step / 2; y < size.height; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.4, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter old) => old.color != color;
}

/// Solid elevated card (v5: no BackdropFilter — lists stay buttery smooth).
/// The `blur`/`a` params are kept for source compatibility and ignored.
class GlassBox extends StatelessWidget {
  final Widget child;
  final double r;
  final double a;
  final EdgeInsetsGeometry? padding;
  final double blur;
  const GlassBox({super.key, required this.child, this.r = G.rMd, this.a = 0.12, this.padding, this.blur = 0});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: G.glassCard(context, r: r),
      child: child,
    );
  }
}

/// Small alive button: scales down + haptic on press.
class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const TapScale({super.key, required this.child, this.onTap, this.scale = 0.96});
  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { setState(() => _down = true); Pulse.tap(); },
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Primary pill button (WhatsApp green), compact and centered.
class GButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  const GButton({super.key, required this.label, this.onPressed, this.icon, this.loading = false});
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return TapScale(
      onTap: enabled ? onPressed : null,
      child: Container(
        constraints: const BoxConstraints(minWidth: 168, maxWidth: 320),
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color: enabled ? G.teal : G.muted(context).withValues(alpha: 0.35),
          boxShadow: enabled
              ? [BoxShadow(color: G.teal.withValues(alpha: 0.32), blurRadius: 14, offset: const Offset(0, 6))]
              : null,
        ),
        child: Center(
          child: loading
              ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 7)],
                  Text(label, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
                ]),
        ),
      ),
    );
  }
}

ThemeData buildAppTheme({required bool isAr, required Brightness b}) {
  final base = isAr ? GoogleFonts.cairo() : GoogleFonts.inter();
  final dark = b == Brightness.dark;
  final inkC = dark ? const Color(0xFFE9EDEF) : const Color(0xFF111B21);
  final mutedC = dark ? const Color(0xFF8696A0) : const Color(0xFF667781);
  final scheme = ColorScheme.fromSeed(
    seedColor: G.teal,
    brightness: b,
    primary: G.teal,
    secondary: G.telegram,
    surface: dark ? const Color(0xFF111B21) : Colors.white,
    onSurface: inkC,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B141A) : const Color(0xFFF0F2F5),
    fontFamily: base.fontFamily,
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: inkC, fontFamily: base.fontFamily),
      bodyMedium: TextStyle(color: inkC, fontFamily: base.fontFamily),
      bodySmall: TextStyle(color: mutedC, fontSize: 12.5, fontFamily: base.fontFamily),
      titleMedium: TextStyle(color: inkC, fontWeight: FontWeight.w800, fontFamily: base.fontFamily),
      titleLarge: TextStyle(color: inkC, fontWeight: FontWeight.w900, fontFamily: base.fontFamily),
      headlineSmall: TextStyle(color: inkC, fontWeight: FontWeight.w900, fontFamily: base.fontFamily),
      headlineMedium: TextStyle(color: inkC, fontWeight: FontWeight.w900, fontFamily: base.fontFamily),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF111B21) : Colors.white,
      foregroundColor: inkC,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: inkC, fontFamily: base.fontFamily),
      iconTheme: IconThemeData(color: dark ? const Color(0xFFE9EDEF) : const Color(0xFF54656F)),
    ),
    dividerTheme: DividerThemeData(color: dark ? const Color(0xFF1F2C34) : const Color(0xFFE9EDEF), thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1F2C34) : const Color(0xFFF0F2F5),
      hintStyle: TextStyle(color: mutedC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: G.teal, width: 1.4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFF1F2C34) : const Color(0xFF111B21),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      selectedColor: G.teal,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    splashFactory: InkRipple.splashFactory,
  );
}

/// Backward-compatible alias.
ThemeData buildGlassTheme({required bool isAr, required Brightness b}) => buildAppTheme(isAr: isAr, b: b);

/// Frosted filter kept for the few sheets that want it (single layer only).
ImageFilter get softBlur => ImageFilter.blur(sigmaX: 14, sigmaY: 14);
