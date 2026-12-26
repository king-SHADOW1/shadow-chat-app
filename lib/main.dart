import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/design.dart';
import 'core/firebase_options.dart';
import 'core/pulse.dart';
import 'core/store.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.isFirebaseConfigured) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (_) {
      // Fall back to local mode if Firebase init fails (e.g. missing config).
    }
  }
  runApp(const ShadowApp());
}

class ShadowApp extends StatefulWidget {
  const ShadowApp({super.key});
  @override
  State<ShadowApp> createState() => _ShadowAppState();
}

class _ShadowAppState extends State<ShadowApp> {
  final ShadowStore _store = ShadowStore();
  bool _booted = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await _store.load();
    Pulse.soundOn = _store.soundOn;
    Pulse.hapticsOn = _store.hapticsOn;
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _booted = true);
    if (_store.isLoggedIn) {
      // Presence: online while the app is in foreground.
      _store.setOnline(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (ctx, _) {
        final isAr = _store.isAr;
        Pulse.soundOn = _store.soundOn;
        Pulse.hapticsOn = _store.hapticsOn;
        return MaterialApp(
          title: 'Shadow Chat',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(isAr: isAr, b: Brightness.light),
          darkTheme: buildAppTheme(isAr: isAr, b: Brightness.dark),
          themeMode: _store.materialThemeMode,
          locale: Locale(_store.languageCode),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: !_booted
              ? SplashScreen(store: _store)
              : _store.isLoggedIn
                  ? HomeShell(store: _store)
                  : AuthScreen(store: _store, onDone: () => setState(() {})),
        );
      },
    );
  }
}
