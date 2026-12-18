import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

/// -----------------------------------------------------------------------
/// pubspec.yaml me ye add karo (agar already na ho):
/// flutter_local_notifications: ^17.2.3
/// -----------------------------------------------------------------------

/// IMPORTANT: Ye function TOP-LEVEL hona chahiye (class ke bahar).
/// main.dart me FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler)
/// isi function ko point karega — isliye ye file main.dart me import karo.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ye alag isolate me chalta hai, agar Firebase.initializeApp() yaha
  // bhi zaroori pade to uncomment karo:
  // await Firebase.initializeApp();
  debugPrint('BG Message: ${message.messageId}');
  debugPrint('BG Data: ${message.data}');
}

class NotificationService extends GetxService {
  static NotificationService get to => Get.find();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';
  static const String _channelDesc =
      'Used for showing important push notifications.';

  String? fcmToken;

  Future<NotificationService> init() async {
    await _initialize();
    return this;
  }

  Future<void> _initialize() async {
    try{
      // Request permission (Android 13+/iOS)
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Get FCM Token
      fcmToken = await _messaging.getToken();
      print("FCM TOKEN => $fcmToken");

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((token) {
        fcmToken = token;
        print("NEW FCM TOKEN => $token");
        // TODO: Send updated token to backend
        // sendTokenToServer();
      });

      // ---- Notification display setup ----
      await _initLocalNotifications();
      await _createAndroidChannel();
      _listenForegroundMessages();
      _listenNotificationOpenedApp();
      await _checkInitialMessage();
    }catch(e){
      debugPrint('❌ NotificationService initialize error: $e');
      // Get.snackbar(
      //   'Error',
      //   '$e',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    }

  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          final data = jsonDecode(response.payload!) as Map<String, dynamic>;
          _handleNotificationTap(data);
        }
      },
    );
  }

  /// Android 8+ me channel banana zaroori hai warna notification nahi dikhega
  Future<void> _createAndroidChannel() async {
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// App FOREGROUND me ho tab FCM khud kuch nahi dikhata,
  /// isliye manually local notification trigger karni padti hai
  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message: ${message.messageId}');
      _showLocalNotification(message);
    });
  }

  /// App background me ho (minimized) aur user tap kare
  void _listenNotificationOpenedApp() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notification opened app: ${message.data}');
      _handleNotificationTap(message.data);
    });
  }

  /// App terminated (band) state se notification tap karke open hua ho
  Future<void> _checkInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App opened from terminated via notification');
      Future.delayed(const Duration(milliseconds: 800), () {
        _handleNotificationTap(initialMessage.data);
      });
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: android?.smallIcon ?? '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// Apne hisaab se navigation logic yaha likho
  void _handleNotificationTap(Map<String, dynamic> data) {
    debugPrint('Notification tapped with data: $data');

    final type = data['type'];
    switch (type) {
      case 'booking':
        final bookingId = data['bookingId'];
        // Get.toNamed(AppRoutes.bookingDetails, arguments: {'bookingId': bookingId});
        break;
      case 'payment':
      // Get.toNamed(AppRoutes.paymentStatus, arguments: data);
        break;
      default:
      // Get.toNamed(AppRoutes.notifications);
        break;
    }
  }

  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? "";
    }
  }

  String get deviceType => Platform.isAndroid ? "android" : "ios";
}


// class NotificationService extends GetxService {
//   static NotificationService get to => Get.find();
//
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//
//   String? fcmToken;
//
//   Future<NotificationService> init() async {
//     await _initialize();
//     return this;
//   }
//
//   Future<void> _initialize() async {
//     // Request permission (Android 13+/iOS)
//     await _messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//
//     // Get FCM Token
//     fcmToken = await _messaging.getToken();
//
//     print("FCM TOKEN => $fcmToken");
//
//     // Listen for token refresh
//     _messaging.onTokenRefresh.listen((token) {
//       fcmToken = token;
//       print("NEW FCM TOKEN => $token");
//
//       // TODO: Send updated token to backend
//       // sendTokenToServer();
//     });
//   }
//
//   Future<String> getDeviceId() async {
//     final deviceInfo = DeviceInfoPlugin();
//
//     if (Platform.isAndroid) {
//       final androidInfo = await deviceInfo.androidInfo;
//       return androidInfo.id;
//     } else {
//       final iosInfo = await deviceInfo.iosInfo;
//       return iosInfo.identifierForVendor ?? "";
//     }
//   }
//
//   String get deviceType => Platform.isAndroid ? "android" : "ios";
// }