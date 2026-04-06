import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firestore_service.dart';
import 'auth_service.dart';

/// Top-level background message handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  // await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final authService = ref.watch(authServiceProvider);
  return PushNotificationService(firestoreService, authService);
});

class PushNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirestoreService _firestoreService;
  final AuthService _authService;

  PushNotificationService(this._firestoreService, this._authService);

  Future<void> initialize() async {
    // 1. Request permissions for iOS and newer Android versions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else {
      print('User declined or has not accepted permission');
      return;
    }

    // 2. Initialize local notifications for foreground display
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // 3. Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 4. Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showForegroundNotification(message);
    });

    // 5. Check if the app was opened from a notification
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleNotificationClick(message.data);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message.data);
    });

    // 6. Save the token to Firestore for the current user
    await _saveTokenToDatabase();

    // 7. Listen for token refreshes
    _messaging.onTokenRefresh.listen((newToken) {
      _updateTokenInDatabase(newToken);
    });
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final payloadData = jsonDecode(response.payload!);
      _handleNotificationClick(payloadData);
    }
  }

  void _handleNotificationClick(Map<String, dynamic> data) {
    // Optional: Use GoRouter here depending on what's in the data.
    // e.g., if data['type'] == 'substitution', nav to substitution screen
    print('Notification clicked with data: $data');
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null && android != null) {
      const androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'edu_schedule_channel_id',
        'EduSchedule Notifications',
        channelDescription: 'Notifications for substitutions and leaves',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      const iosPlatformChannelSpecifics = DarwinNotificationDetails();
      const platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
      );

      await _localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: platformChannelSpecifics,
        payload: jsonEncode(message.data),
      );
    }
  }

  Future<void> _saveTokenToDatabase() async {
    final currentUserId = _authService.currentUserId;
    if (currentUserId == null) return;

    // Using user uid to fetch the user doc, assuming it maps out
    String? token = await _messaging.getToken();
    if (token != null) {
      await _updateTokenInDatabase(token);
    }
  }

  Future<void> _updateTokenInDatabase(String token) async {
    final currentUserId = _authService.currentUserId;
    if (currentUserId == null) return;

    try {
      // We will perform a partial update to set fcmToken.
      await _firestoreService.updateUserFcmToken(currentUserId, token);
      print("FCM Token saved: $token");
    } catch (e) {
      print("Failed to save FCM token: $e");
    }
  }
}
