import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/health_status.dart';
import 'dart:async';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static final _notificationTaps = StreamController<int>.broadcast();

  static Stream<int> get notificationTaps => _notificationTaps.stream;

  static Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static Future<void> showHealthAlert({
    required int deviceId,
    required HealthStatus status,
    required String message,
  }) async {
    if (!_initialized) return;

    final emergency = status == HealthStatus.emergency;

    final androidDetails = AndroidNotificationDetails(
      emergency ? 'health_emergencies' : 'health_warnings',
      emergency ? 'Health emergencies' : 'Health warnings',
      channelDescription: 'Runner health alerts',
      importance: emergency ? Importance.high : Importance.defaultImportance,
      priority: emergency ? Priority.high : Priority.defaultPriority,
      playSound: emergency,
      enableVibration: emergency,
      visibility: NotificationVisibility.private,
    );

    debugPrint(
      'NOTIFICATION REQUEST: '
      'Runner $deviceId, '
      'Status: ${status.name}, '
      'Message: $message',
    );

    try {
      await _plugin.show(
        deviceId,
        emergency
            ? 'Emergency: Runner #$deviceId'
            : 'Warning: Runner #$deviceId',
        message,
        NotificationDetails(android: androidDetails),
        payload: deviceId.toString(),
      );
    } catch (error) {
      debugPrint('Notification error: $error');
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    final deviceId = int.tryParse(response.payload ?? '');

    if (deviceId == null) return;

    _notificationTaps.add(deviceId);
  }

  static Future<void> clearAll() async {
    if (!_initialized) return;

    await _plugin.cancelAll();
  }
}
