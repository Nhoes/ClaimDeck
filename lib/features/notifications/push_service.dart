import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firebase Cloud Messaging (Android).
///
/// Stays dormant until `android/app/google-services.json` is added: the app
/// then runs normally without push. The FCM token goes to the ClaimInMe API,
/// which sends the pushes with the game's service account.
class PushService {
  PushService(this._prefs);

  final SharedPreferences _prefs;
  // Factory singleton; ReminderService initializes it before this runs.
  final _local = FlutterLocalNotificationsPlugin();
  bool _available = false;

  static const _kToken = 'fcm_token';
  static const _kAsked = 'push_permission_asked';

  /// Must match `channel_id` in the API's FirebaseService.
  static const _channel = AndroidNotificationChannel(
    'rewards',
    'New rewards',
    description: 'Tells you when new rewards are ready to claim',
    importance: Importance.high,
  );

  Future<void> init() async {
    if (!Platform.isAndroid) return;
    try {
      await Firebase.initializeApp();
      _available = true;
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
      FirebaseMessaging.onMessage.listen(_showInForeground);
    } catch (e) {
      if (kDebugMode) debugPrint('Push disabled, Firebase not configured: $e');
    }
  }

  /// Current token, or the last known one when FCM is slow or offline. The API
  /// clears the stored token if a registration omits it, so never drop it.
  Future<String?> token() async {
    if (!_available) return null;
    try {
      final token = await FirebaseMessaging.instance
          .getToken()
          .timeout(const Duration(seconds: 5));
      if (token != null) await _prefs.setString(_kToken, token);
    } catch (e) {
      if (kDebugMode) debugPrint('FCM token unavailable: $e');
    }
    return _prefs.getString(_kToken);
  }

  /// Fires when a token arrives that the API may not have yet.
  Stream<void> get tokenChanged => _available
      ? FirebaseMessaging.instance.onTokenRefresh
          .where((t) => t != _prefs.getString(_kToken))
      : const Stream.empty();

  /// Fires when the user opens the app from a push.
  Stream<void> get opened =>
      _available ? FirebaseMessaging.onMessageOpenedApp : const Stream.empty();

  /// Asks for notification permission once, after the user's first claim.
  Future<void> askPermissionOnce() async {
    if (!_available || _prefs.getBool(_kAsked) == true) return;
    await _prefs.setBool(_kAsked, true);
    try {
      await FirebaseMessaging.instance.requestPermission();
    } catch (_) {}
  }

  /// Android only shows pushes itself while the app is in the background.
  void _showInForeground(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _local.show(
      id: message.messageId.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          tag: n.android?.tag,
        ),
      ),
    );
  }
}
