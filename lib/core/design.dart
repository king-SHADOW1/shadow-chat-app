import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pulse.dart';

/// Glass design system v4 — small sizes, soft blur, alive on every tap.
class G {
  static const teal = Color(0xFF00C2A8);
  static const tealDark = Color(0xFF009E8C);
  static const violet = Color(0xFF7C6CFF);
  static const pink = Color(0xFFFF6B9D);
  static const gold = Color(0xFFFFB020);
  static const blue = Color(0xFF3FA9F5);
  static const verified = Color(0xFF1DA1F2);
  static const danger = Color(0xFFFF4D5E);
  static const green = Color(0xFF25D366);

  static const rSm = 14.0;
  static const rMd = 20.0;
  static const rLg = 28.0;

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

  static Color glass(BuildContext c, {double a = 0.14}) =>
      (isDark(c) ? Colors.white : Colors.black).withValues(alpha: a);

  static Color ink(BuildContext c) =>
      isDark(c) ? const Color(0xFFF4F7FA) : const Color(0xFF14212B);
  static Color muted(BuildContext c) =>
      isDark(c) ? const Color(0xFF9FB0BE) : const Color(0xFF6B7C8D);

  static BoxDecoration glassCard(BuildContext c, {double a = 0.12, double r = rMd}) {
    return BoxDecoration(
      color: glass(c, a: a),
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: glass(c, a: isDark(c) ? 0.16 : 0.10)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: isDark(c) ? 0.18 : 0.06), blurRadius: 18, offset: const Offset(0, 8)),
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

/// Animated gradient mesh background with two soft drifting blobs.
class MeshBackground extends StatefulWidget {
  final Widget? child;
  const MeshBackground({super.key, this.child});
  @override
  State<MeshBackground> createState() => _MeshBackgroundState();
}

class _MeshBackgroundState extends State<MeshBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat(reverse: true);
  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final dark = G.isDark(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        return Container(
          decoration: BoxDecoration(gradient: G.mesh(dark)),
          child: Stack(children: [
            if (widget.child != null) widget.child!,
            Positioned(
              top: -70 + t * 40,
              left: -50 + t * 30,
              child: _blob(G.teal.withValues(alpha: dark ? 0.20 : 0.16), 190),
            ),
            Positioned(
              bottom: -60 - t * 30,
              right: -40 - t * 20,
              child: _blob(G.violet.withValues(alpha: dark ? 0.16 : 0.13), 170),
            ),
            Positioned(
              top: 160 - t * 25,
              right: 30 + t * 15,
              child: _blob(G.pink.withValues(alpha: dark ? 0.10 : 0.08), 110),
            ),
          ]),
        );
      },
    );
  }

  Widget _blob(Color c, double s) => Container(
        width: s, height: s,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      );
}

/// Frosted glass surface.
class GlassBox extends StatelessWidget {
  final Widget child;
  final double r;
  final double a;
  final EdgeInsetsGeometry? padding;
  final double blur;
  const GlassBox({super.key, required this.child, this.r = G.rMd, this.a = 0.12, this.padding, this.blur = 14});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: G.glassCard(context, a: a, r: r),
          child: child,
        ),
      ),
    );
  }
}

/// Small alive button: scales down + haptic on press. Never over-wide.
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
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Small gradient primary button (compact, centered, never a full bar).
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
        constraints: const BoxConstraints(minWidth: 168, maxWidth: 300),
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(colors: enabled ? const [G.teal, G.tealDark] : [G.muted(context), G.muted(context)]),
          boxShadow: enabled
              ? [BoxShadow(color: G.teal.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 7))]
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

ThemeData buildGlassTheme({required bool isAr, required Brightness b}) {
  final base = isAr ? GoogleFonts.cairo() : GoogleFonts.inter();
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: G.teal,
    brightness: b,
    surface: dark ? const Color(0xFF0E1B26) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: base.fontFamily,
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B), fontFamily: base.fontFamily),
      bodyMedium: TextStyle(color: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B), fontFamily: base.fontFamily),
      bodySmall: TextStyle(color: dark ? const Color(0xFF9FB0BE) : const Color(0xFF6B7C8D), fontSize: 12.5, fontFamily: base.fontFamily),
      titleMedium: TextStyle(color: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B), fontWeight: FontWeight.w800, fontFamily: base.fontFamily),
      titleLarge: TextStyle(color: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B), fontWeight: FontWeight.w900, fontFamily: base.fontFamily),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B),
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: dark ? const Color(0xFFF4F7FA) : const Color(0xFF14212B), fontFamily: base.fontFamily),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? Colors.white.withValues(alpha: 0.07) : Colors.white.withValues(alpha: 0.65),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.08))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.08))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: G.teal, width: 1.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFF16232F) : const Color(0xFF14212B),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    }),
  );
}
