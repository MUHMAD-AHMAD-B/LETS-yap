import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseMessagingService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // Request Notification Permissions
  static Future<void> requestPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log("User granted permission for notifications.");
    } else {
      log("User declined or has not accepted permission.");
    }
  }

  // Get Firebase Cloud Messaging Token
  static Future<void> getFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        log("FCM Token: $token");
      } else {
        log("Failed to get FCM token.");
      }
    } catch (e) {
      log("Error getting FCM Token: $e");
    }
  }

  // Handle Incoming Messages when App is in Foreground
  static void setupOnMessageListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("New notification received: ${message.notification?.title}");
    });
  }

  // Initialize Firebase Messaging
  static Future<void> initFirebaseMessaging() async {
    await requestPermission();
    await getFCMToken();
    setupOnMessageListener();
  }
}
