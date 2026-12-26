import 'dart:async';

import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Official opening screen: calm fade + rise, brand teal gradient.
class SplashScreen extends StatefulWidget {
  final ShadowStore store;
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.store, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    _c.forward();
    _t = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [ShadowPalette.tealDark, ShadowPalette.bgDark]
                : [ShadowPalette.tealDark, ShadowPalette.teal],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ShadowLogo(size: 116),
                  const SizedBox(height: 22),
                  Text(
                    s.t('app_name'),
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.t('splash_sub'),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  const SizedBox(
                    width: 26, height: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
