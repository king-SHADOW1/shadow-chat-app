import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pulse.dart';

/// Shadow Chat design system v6 — deep violet identity (see reference):
/// dark navy-violet background, violet gradient accents, soft rounded cards,
/// calm typography. `teal` is kept as a legacy alias for the primary violet
/// so every existing widget recolors automatically.
class G {
  // Brand: deep violet gradient family.
  static const violet = Color(0xFF7C5CFF);
  static const violetDeep = Color(0xFF5B21B6);
  static const violetDark = Color(0xFF4C1D95);
  static const violetLight = Color(0xFFA78BFA);
  static const teal = violet; // legacy alias -> primary violet
  static const tealDark = violetDeep; // legacy alias
  static const telegram = Color(0xFF8B7CFF);
  static const pink = Color(0xFFFF6B9D);
  static const gold = Color(0xFFFFB020);
  static const blue = Color(0xFF60A5FA);
  static const verified = Color(0xFF5B8CFF);
  static const danger = Color(0xFFFF4D6D);
  static const green = Color(0xFF2FE6A7);

  static const rSm = 14.0;
  static const rMd = 22.0;
  static const rLg = 28.0;

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetLight, violet, violetDeep],
  );

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

  static Color ink(BuildContext c) => isDark(c) ? const Color(0xFFF2F3FF) : const Color(0xFF171233);
  static Color muted(BuildContext c) => isDark(c) ? const Color(0xFF8A90B8) : const Color(0xFF6E6A8A);
  static Color surface(BuildContext c) => isDark(c) ? const Color(0xFF151A33) : Colors.white;
  static Color cardBg(BuildContext c) => surface(c);
  static Color appBg(BuildContext c) => isDark(c) ? const Color(0xFF0D1026) : const Color(0xFFF4F2FF);
  static Color chatBg(BuildContext c) => isDark(c) ? const Color(0xFF0D1026) : const Color(0xFFEDEBFF);
  static Color divider(BuildContext c) => isDark(c) ? const Color(0xFF232946) : const Color(0xFFE4E0FF);
  static Color inputFill(BuildContext c) => isDark(c) ? const Color(0xFF1B2140) : const Color(0xFFF0EEFF);

  static Color sentBubble(BuildContext c) => isDark(c) ? const Color(0xFF6D28D9) : const Color(0xFF7C5CFF);
  static LinearGradient sentBubbleGradient(BuildContext c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark(c)
            ? const [Color(0xFF8B5CF6), Color(0xFF6D28D9)]
            : const [Color(0xFF7C5CFF), Color(0xFF5B21B6)],
      );
  static Color receivedBubble(BuildContext c) => isDark(c) ? const Color(0xFF1B2140) : Colors.white;

  /// Kept for API compatibility with older widgets: returns a soft tint.
  static Color glass(BuildContext c, {double a = 0.14}) =>
      (isDark(c) ? Colors.white : Colors.black).withValues(alpha: a);

  static BoxDecoration glassCard(BuildContext c, {double a = 0.12, double r = rMd}) {
    return BoxDecoration(
      color: surface(c),
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: divider(c).withValues(alpha: 0.7)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: isDark(c) ? 0.22 : 0.05), blurRadius: 12, offset: const Offset(0, 4)),
      ],
    );
  }

  static LinearGradient mesh(bool dark) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF0A0D20), Color(0xFF171038), Color(0xFF0D1026), Color(0xFF0A0D20)]
            : const [Color(0xFFF3F0FF), Color(0xFFEDE9FF), Color(0xFFF8F4FF), Color(0xFFFFFFFF)],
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
          Positioned(top: -70, left: -50, child: _blob(G.violet.withValues(alpha: dark ? 0.18 : 0.12), 190)),
          Positioned(bottom: -60, right: -40, child: _blob(G.violetDeep.withValues(alpha: dark ? 0.16 : 0.10), 170)),
          Positioned(top: 160, right: 30, child: _blob(G.violetLight.withValues(alpha: dark ? 0.10 : 0.08), 110)),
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

/// Calm chat wallpaper: deep violet-tinted solid + very faint dot pattern.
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
          painter: _DotsPainter(G.violet.withValues(alpha: dark ? 0.05 : 0.06)),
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

/// Solid elevated card (no BackdropFilter — lists stay buttery smooth).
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

/// Primary button: violet gradient pill, compact and centered.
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
        constraints: const BoxConstraints(minWidth: 168, maxWidth: 340),
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: enabled ? G.brandGradient : null,
          color: enabled ? null : G.muted(context).withValues(alpha: 0.35),
          boxShadow: enabled
              ? [BoxShadow(color: G.violet.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))]
              : null,
        ),
        child: Center(
          child: loading
              ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 7)],
                  Text(label, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w700)),
                ]),
        ),
      ),
    );
  }
}

ThemeData buildAppTheme({required bool isAr, required Brightness b}) {
  final base = isAr ? GoogleFonts.cairo() : GoogleFonts.inter();
  final dark = b == Brightness.dark;
  final inkC = dark ? const Color(0xFFF2F3FF) : const Color(0xFF171233);
  final mutedC = dark ? const Color(0xFF8A90B8) : const Color(0xFF6E6A8A);
  final bgC = dark ? const Color(0xFF0D1026) : const Color(0xFFF4F2FF);
  final surfC = dark ? const Color(0xFF151A33) : Colors.white;
  final scheme = ColorScheme.fromSeed(
    seedColor: G.violet,
    brightness: b,
    primary: G.violet,
    secondary: G.violetLight,
    surface: surfC,
    onSurface: inkC,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: bgC,
    fontFamily: base.fontFamily,
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: inkC, fontFamily: base.fontFamily),
      bodyMedium: TextStyle(color: inkC, fontFamily: base.fontFamily),
      bodySmall: TextStyle(color: mutedC, fontSize: 12.5, fontFamily: base.fontFamily),
      titleMedium: TextStyle(color: inkC, fontWeight: FontWeight.w700, fontFamily: base.fontFamily),
      titleLarge: TextStyle(color: inkC, fontWeight: FontWeight.w800, fontFamily: base.fontFamily),
      headlineSmall: TextStyle(color: inkC, fontWeight: FontWeight.w800, fontFamily: base.fontFamily),
      headlineMedium: TextStyle(color: inkC, fontWeight: FontWeight.w800, fontFamily: base.fontFamily),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bgC,
      foregroundColor: inkC,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: inkC, fontFamily: base.fontFamily),
      iconTheme: IconThemeData(color: dark ? const Color(0xFFF2F3FF) : const Color(0xFF6E6A8A)),
    ),
    dividerTheme: DividerThemeData(color: dark ? const Color(0xFF232946) : const Color(0xFFE4E0FF), thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1B2140) : const Color(0xFFF0EEFF),
      hintStyle: TextStyle(color: mutedC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: G.violet, width: 1.4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFF1B2140) : const Color(0xFF171233),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      selectedColor: G.violet,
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
