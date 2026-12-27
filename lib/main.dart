import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/design.dart';
import 'core/firebase_options.dart';
import 'core/notifications.dart';
import 'core/pulse.dart';
import 'core/store.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/chat_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  if (DefaultFirebaseOptions.isFirebaseConfigured) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      firebaseReady = true;
    } catch (_) {
      // Fall back to local mode if Firebase init fails (e.g. missing config).
    }
  }
  if (firebaseReady) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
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
    await _initNotifications();
  }

  Future<void> _initNotifications() async {
    try {
      await ShadowNotifications.instance.init(onTap: _onNotificationTap);
    } catch (_) {}
    if (!DefaultFirebaseOptions.isFirebaseConfigured) return;
    try {
      FirebaseMessaging.onMessage.listen((msg) {
        final title = msg.notification?.title ?? msg.data['title']?.toString();
        final body = msg.notification?.body ?? msg.data['body']?.toString();
        if (title == null || body == null || body.isEmpty) return;
        final chatId = msg.data['chatId']?.toString();
        ShadowNotifications.instance.show(
          title: title,
          body: body,
          payload: chatId != null ? jsonEncode({'chatId': chatId}) : null,
        );
      });
      FirebaseMessaging.onMessageOpenedApp.listen((msg) => _openChatFromData(msg.data['chatId']?.toString()));
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _openChatFromData(initial.data['chatId']?.toString());
    } catch (_) {}
  }

  void _onNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) _openChatFromData(decoded['chatId']?.toString());
    } catch (_) {
      _openChatFromData(payload);
    }
  }

  void _openChatFromData(String? chatId) {
    if (chatId == null || chatId.isEmpty || !mounted) return;
    final thread = _store.threadById(chatId);
    if (thread == null) return;
    final ctx = context;
    // Defer to next frame so navigation is safe during boot.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(ctx).push(MaterialPageRoute(
        builder: (_) => ChatScreen(store: _store, threadId: chatId),
      ));
    });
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
