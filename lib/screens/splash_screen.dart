import 'dart:async';
import 'package:flutter/material.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class SplashScreen extends StatefulWidget {
  final ShadowStore store;
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.store, required this.onFinished});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeIn);
    _c.forward();
    _t = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) widget.onFinished();
    });
  }
  @override
  void dispose() { _t?.cancel(); _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final s = widget.store.strings;
    return Scaffold(
      body: GradientBackdrop(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ShadowLogo(size: 112),
                const SizedBox(height: 22),
                Text(s.t('app_name'), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30)),
                const SizedBox(height: 8),
                Text(s.t('splash_sub'), style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 28),
                const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6, color: Color(0xFF14B8A6))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
