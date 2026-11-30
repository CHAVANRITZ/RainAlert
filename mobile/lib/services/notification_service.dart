
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static StreamSubscription<String>? _registrationSubscription;

  // Must match the device ID stored in MongoDB.
  static const String deviceId = 'RAIN-ESP32-001';

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'rainalert_channel',
    'RainAlert Notifications',
    description: 'Notifications about rain detection and rain status changes.',
    importance: Importance.max,
  );

  // Initialize local notifications.
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings: settings,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  // Request notification permission.
  static Future<void> requestPermission() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Display a notification while the app is open.
  static Future<void> showNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title ?? 'RainAlert',
      body: notification.body ?? 'Rain status updated.',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  // Handle messages received in the background.
  @pragma('vm:entry-point')
  static Future<void> handleBackgroundMessage(
    RemoteMessage message,
  ) async {
    // Firebase handles background notification messages automatically.
  }

  // Listen for Firebase registration and upload the FID.
  static void listenForRegistration() {
    _registrationSubscription?.cancel();

    _registrationSubscription =
        FirebaseMessaging.instance.onRegistered.listen(
      (installationId) async {
        debugPrint('Firebase Installation ID: $installationId');

        try {
          await ApiService.registerFirebaseDevice(
            deviceId: deviceId,
            firebaseInstallationId: installationId,
          );

          debugPrint('Firebase device registered with RainAlert backend.');
        } catch (error) {
          debugPrint('Backend device registration failed: $error');
        }
      },
      onError: (error) {
        debugPrint('Firebase registration error: $error');
      },
    );

    debugPrint('Firebase registration listener started.');
  }

  // Register this app installation with Firebase.
  static Future<void> registerDevice() async {
    try {
      debugPrint('Registering device with Firebase...');

      await FirebaseMessaging.instance.register();

      debugPrint('Firebase device registration request completed.');
    } catch (error) {
      debugPrint('Firebase registration failed: $error');
    }
  }
}
