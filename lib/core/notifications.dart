import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Real notification plumbing:
/// - FCM foreground messages are shown as local notifications.
/// - The background handler keeps the isolate light (no UI).
/// - Tapping a notification returns its payload (chat id) to the app.
class ShadowNotifications {
  ShadowNotifications._();
  static final ShadowNotifications instance = ShadowNotifications._();

  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const String channelId = 'shadow_messages';
  static const String channelName = 'الرسائل';

  Future<void> init({required void Function(String? chatId) onTap}) async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _local.initialize(
      settings,
      onDidReceiveNotificationResponse: (resp) => onTap(resp.payload),
    );
    final androidImpl = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(const AndroidNotificationChannel(
      channelId,
      channelName,
      description: 'إشعارات الرسائل الجديدة في Shadow Chat',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    ));
    await androidImpl?.requestNotificationsPermission();
    _ready = true;
  }

  Future<void> show({required String title, required String body, String? payload}) async {
    if (!_ready) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
        icon: '@mipmap/ic_launcher',
        color: const Color(0xFF7C5CFF),
      ),
    );
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    await _local.cancelAll();
  }
}

/// Must stay top-level/static. Runs when a push arrives while the app is
/// in the background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    return;
  }
  final chatId = message.data['chatId']?.toString();
  final title = message.notification?.title ?? message.data['title']?.toString() ?? 'Shadow Chat';
  final body = message.notification?.body ?? message.data['body']?.toString() ?? '';
  if (body.isEmpty) return;
  await ShadowNotifications.instance.init(onTap: (_) {});
  await ShadowNotifications.instance.show(
    title: title,
    body: body,
    payload: chatId != null ? jsonEncode({'chatId': chatId}) : null,
  );
}
