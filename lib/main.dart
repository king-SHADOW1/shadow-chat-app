import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ShadowStore();
  await store.load();
  runApp(ShadowChatApp(store: store));
}

class ShadowChatApp extends StatelessWidget {
  final ShadowStore store;
  const ShadowChatApp({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final isAr = store.isAr;
        return MaterialApp(
          title: store.strings.t('app_name'),
          debugShowCheckedModeBanner: false,
          locale: Locale(store.languageCode),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: store.materialThemeMode,
          theme: buildShadowTheme(isAr: isAr, brightness: Brightness.light),
          darkTheme: buildShadowTheme(isAr: isAr, brightness: Brightness.dark),
          builder: (context, child) {
            return Directionality(
              textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _SplashGate(store: store),
        );
      },
    );
  }
}

class _SplashGate extends StatefulWidget {
  final ShadowStore store;
  const _SplashGate({required this.store});
  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _done = false;
  @override
  Widget build(BuildContext context) {
    if (!_done) {
      return SplashScreen(store: widget.store, onFinished: () => setState(() => _done = true));
    }
    return widget.store.isLoggedIn ? HomeShell(store: widget.store) : AuthScreen(store: widget.store);
  }
}
