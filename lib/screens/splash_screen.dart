import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class SplashScreen extends StatefulWidget {
  final ShadowStore store;
  const SplashScreen({super.key, required this.store});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.strings;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const MeshBackground(),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ScaleTransition(
              scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
              child: const ShadowLogo(size: 84),
            ),
            const SizedBox(height: 18),
            FadeTransition(
              opacity: _c,
              child: Column(children: [
                Text(s.t('app_name'), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(s.t('splash_sub'), style: TextStyle(color: G.muted(context), fontSize: 14)),
              ]),
            ),
            const SizedBox(height: 26),
            const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6, color: G.teal)),
          ]),
        ),
      ]),
    );
  }
}
