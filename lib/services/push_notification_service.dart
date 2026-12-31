import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app_session_service.dart';
import 'login_api.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (!kIsWeb && Platform.isAndroid) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('PushNotificationService background init error: $e');
  }
  debugPrint('PushNotificationService background message: ${message.messageId}');
}

class PushNotificationService {
  PushNotificationService._();

  static const String defaultChannelId = 'high_importance_channel';
  static const String defaultChannelName = 'High Importance Notifications';
  static const String defaultChannelDescription =
      'Used for important TrueChit notifications.';

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    defaultChannelId,
    defaultChannelName,
    description: defaultChannelDescription,
    importance: Importance.high,
  );

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized || kIsWeb || !Platform.isAndroid) {
      return;
    }

    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('PushNotificationService Firebase.initializeApp failed: $e');
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    _initialized = true;
    unawaited(_configureMessaging());
  }

  static Future<void> _configureMessaging() async {
    try {
      const androidInitSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const initSettings = InitializationSettings(android: androidInitSettings);
      await _localNotifications.initialize(settings: initSettings);

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_androidChannel);
      await androidPlugin?.requestNotificationsPermission();

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = (await messaging.getToken())?.trim() ?? '';
      if (token.isNotEmpty) {
        await AppSessionService.setFcmToken(token);
        debugPrint('PushNotificationService FCM token: $token');
        await syncFcmToken(token: token);
      } else {
        debugPrint('PushNotificationService FCM token is empty');
      }

      messaging.onTokenRefresh.listen((newToken) async {
        final cleaned = newToken.trim();
        if (cleaned.isNotEmpty) {
          await AppSessionService.setFcmToken(cleaned);
          debugPrint('PushNotificationService FCM token refreshed: $cleaned');
          await syncFcmToken(token: cleaned);
        }
      });

      FirebaseMessaging.onMessage.listen(_showForegroundNotification);

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        debugPrint(
          'PushNotificationService notification opened app: ${message.messageId}',
        );
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
          'PushNotificationService launched from notification: ${initialMessage.messageId}',
        );
      }
    } catch (e) {
      debugPrint('PushNotificationService setup error: $e');
    }
  }

  static Future<void> syncFcmToken({String? token}) async {
    try {
      await LoginApi.updateFcmToken(fcmToken: token);
    } catch (e) {
      debugPrint('PushNotificationService syncFcmToken error: $e');
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title =
        notification?.title ?? message.data['title']?.toString() ?? '';
    final body = notification?.body ?? message.data['body']?.toString() ?? '';
    if (title.trim().isEmpty && body.trim().isEmpty) {
      return;
    }

    final id = notification?.hashCode ?? message.messageId.hashCode;
    await _localNotifications.show(
      id: id,
      title: title.isNotEmpty ? title : 'TrueChit',
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}
