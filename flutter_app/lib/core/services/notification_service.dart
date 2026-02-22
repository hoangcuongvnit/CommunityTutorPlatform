import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/tutor/data/tutor_profile_service.dart';

/// Handles Firebase Cloud Messaging setup and local notification display.
///
/// Call [NotificationService.instance.initialize] once in [main].
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // FCM calls this when the app is in the background/terminated.
  // Heavy work should be done here if needed; for now just log.
  print('[FCM Background] ${message.messageId}');
}

class NotificationService {
  NotificationService._();

  static const NotificationService instance = NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _localNotif = FlutterLocalNotificationsPlugin();

  // Android notification channel for match invitations
  static const AndroidNotificationChannel _matchChannel =
      AndroidNotificationChannel(
    'match_invitations',
    'Match Invitations',
    description: 'Notifications when the system matches you to a student.',
    importance: Importance.high,
    enableVibration: true,
    playSound: true,
  );

  // ── Initialise ───────────────────────────────────────────────

  Future<void> initialize() async {
    // Register background handler before anything else
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    // Request permissions (iOS / web)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Create the Android channel
    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_matchChannel);

    // Initialise local notifications plugin
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Register FCM token and persist to DB
    await _refreshAndSaveToken();

    // Handle token refresh
    _fcm.onTokenRefresh.listen(_saveToken);

    // Foreground messages → show local notification
    FirebaseMessaging.onMessage.listen(_showLocalNotification);

    // App opened from a notification (background → foreground)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpen);

    // App launched from a terminated notification
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) _handleNotificationOpen(initialMessage);
  }

  // ── Token Management ─────────────────────────────────────────

  Future<void> _refreshAndSaveToken() async {
    final token = await _fcm.getToken();
    if (token != null) await _saveToken(token);
  }

  Future<void> _saveToken(String token) async {
    print('[FCM] Token: $token');
    await TutorProfileService().updateFcmToken(token);
  }

  // ── Foreground Notification Display ─────────────────────────

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotif.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _matchChannel.id,
          _matchChannel.name,
          channelDescription: _matchChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['match_id'],
    );
  }

  // ── Deep-Link on Tap ─────────────────────────────────────────

  void _onNotificationTap(NotificationResponse response) {
    // TODO: Navigate to MatchesPage using the match_id payload
    print('[Notification Tapped] payload: ${response.payload}');
  }

  void _handleNotificationOpen(RemoteMessage message) {
    print('[FCM Opened] type: ${message.data['type']}');
    // TODO: Route to /matches using a navigator key if needed
  }
}
