// lib/services/notification_service.dart
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

//Background message handler — must be top-level
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] Background message: ${message.notification?.title}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  static const _fcmScope =
      'https://www.googleapis.com/auth/firebase.messaging';

  // Initialize
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );
    debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);

    const channel = AndroidNotificationChannel(
      'sos_channel',
      'SOS Alerts',
      description: 'Emergency SOS alerts from JIYAN',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
    AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('[FCM] Foreground message: ${message.notification?.title}');
      _showLocalNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[FCM] Notification tapped: ${message.data}');
    });

    debugPrint('[FCM] NotificationService initialized');
  }

  //Get device FCM token
  Future<String?> getToken() async {
    try {
      final token = await _fcm.getToken();
      debugPrint('[FCM] Device token: $token');
      return token;
    } catch (e) {
      debugPrint('[FCM] Error getting token: $e');
      return null;
    }
  }

  //Show local notification while app is in foreground
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'sos_channel',
      'SOS Alerts',
      channelDescription: 'Emergency SOS alerts from JIYAN',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
    );
    const details = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      0,
      message.notification?.title ?? 'Emergency Alert',
      message.notification?.body ?? 'An emergency has been triggered.',
      details,
    );
  }

  //Show local SOS notification (used for hardware device trigger)
  Future<void> showLocalSOSNotification({
    required String title,
    required String body,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'sos_channel',
        'SOS Alerts',
        channelDescription: 'Emergency SOS alerts from JIYAN',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        color: Color(0xFFE53935),
      );
      const details = NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );
      debugPrint('[Notification] Local SOS notification shown');
    } catch (e) {
      debugPrint('[Notification] Failed to show local notification: $e');
    }
  }

  //Get OAuth2 access token from service account
  Future<String?> _getAccessToken() async {
    try {
      final jsonString =
      await rootBundle.loadString('assets/service_account.json');
      final serviceAccount = jsonDecode(jsonString) as Map<String, dynamic>;
      final accountCredentials =
      ServiceAccountCredentials.fromJson(serviceAccount);
      final client = await clientViaServiceAccount(
        accountCredentials,
        [_fcmScope],
      );
      final token = client.credentials.accessToken.data;
      client.close();
      debugPrint('[FCM] OAuth2 access token obtained');
      return token;
    } catch (e) {
      debugPrint('[FCM] Error getting access token: $e');
      return null;
    }
  }

  Future<void> sendSOSNotification({
    required List<String> contactTokens,
    required String location,
    required String triggeredBy,
    required String triggeredVia,
  }) async {
    if (contactTokens.isEmpty) {
      debugPrint('[FCM] No contact tokens to notify');
      return;
    }

    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      debugPrint('[FCM] Could not get access token — notifications not sent');
      return;
    }

    final jsonString =
    await rootBundle.loadString('assets/service_account.json');
    final serviceAccount = jsonDecode(jsonString) as Map<String, dynamic>;
    final projectId = serviceAccount['project_id'] as String;
    final fcmUrl =
        'https://fcm.googleapis.com/v1/projects/$projectId/messages:send';

    // Choose notification body based on trigger source
    String notificationBody;
    if (triggeredVia == 'hardware device') {
      notificationBody = 'SOS from wearable device at: $location';
    } else {
      notificationBody = '$triggeredBy needs help! Location: $location';
    }

    for (final token in contactTokens) {
      try {
        final response = await http.post(
          Uri.parse(fcmUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode({
            'message': {
              'token': token,
              'notification': {
                'title': '\u{1F6A8} Emergency SOS Alert',
                'body': notificationBody,
              },
              'data': {
                'type': 'sos_alert',
                'location': location,
                'triggeredVia': triggeredVia,
              },
              'android': {
                'priority': 'high',
                'notification': {
                  'channel_id': 'sos_channel',
                  'notification_priority': 'PRIORITY_MAX',
                  'visibility': 'PUBLIC',
                  'sound': 'default',
                },
              },
            },
          }),
        );

        if (response.statusCode == 200) {
          debugPrint('[FCM] Notification sent successfully to: $token');
        } else {
          debugPrint(
              '[FCM] Failed: ${response.statusCode} ${response.body}');
        }
      } catch (e) {
        debugPrint('[FCM] Error sending to token $token: $e');
      }
    }
  }

  // Send SOS via FCM to contacts (used for hardware device trigger)
  Future<void> sendHardwareSOSNotification({
    required List<String> contactTokens,
    required String location,
  }) async {
    await sendSOSNotification(
      contactTokens: contactTokens,
      location: location,
      triggeredBy: 'Wearable Device',
      triggeredVia: 'hardware device',
    );
  }
}