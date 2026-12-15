import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/health_status.dart';
import 'dart:async';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static final _notificationTaps = StreamController<int>.broadcast();

  static const int _maxActiveNotifications = 30;

  static final List<int> _notificationOrder = [];

  static Future<void> _notificationQueue = Future<void>.value();

  static int _notificationGeneration = 0;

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

    await _plugin.cancelAll();

    _initialized = true;

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static Future<void> _showHealthAlert({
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

    

    try {
      final hasCapacity = await _ensureCapacity(deviceId);

      if (!hasCapacity) return;

      await _plugin.show(
        deviceId,
        emergency
            ? 'Emergency: Runner #$deviceId'
            : 'Warning: Runner #$deviceId',
        message,
        NotificationDetails(android: androidDetails),
        payload: deviceId.toString(),
      );
      _notificationOrder.remove(deviceId);
      _notificationOrder.add(deviceId);
    } catch (error) {
      debugPrint('Notification error: $error');
    }

    
  }

  static Future<void> showHealthAlert({
    required int deviceId,
    required HealthStatus status,
    required String message,
  }) {
    final generation = _notificationGeneration;

    _notificationQueue = _notificationQueue.then((_) async {
      if (generation != _notificationGeneration) return;

      try {
        await _showHealthAlert(
          deviceId: deviceId,
          status: status,
          message: message,
        );

        await Future<void>.delayed(const Duration(milliseconds: 300));
      } catch (error) {
        debugPrint('Notification queue error: $error');
      }
    });

    return _notificationQueue;
  }

  static Future<bool> _ensureCapacity(int deviceId) async {
    final active = await _plugin.getActiveNotifications();

    final activeIds = active
        .map((notification) => notification.id)
        .whereType<int>()
        .toSet();

    // Remove notifications already dismissed by the user.
    _notificationOrder.removeWhere((id) => !activeIds.contains(id));

    // Existing notifications can be updated.
    if (activeIds.contains(deviceId)) {
      return true;
    }

    if (active.length < _maxActiveNotifications) {
      return true;
    }

    // Remove the oldest notification.
    if (_notificationOrder.isEmpty) return false;

    final oldestId = _notificationOrder.first;

    await _plugin.cancel(oldestId);

    // Give Android time to process the cancellation.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final remaining = await _plugin.getActiveNotifications();

    if (remaining.any((n) => n.id == oldestId)) {
      return false;
    }

    _notificationOrder.remove(oldestId);

    return remaining.length < _maxActiveNotifications;
  }

  static void _onNotificationTapped(NotificationResponse response) {
    final deviceId = int.tryParse(response.payload ?? '');

    if (deviceId == null) return;

    _notificationTaps.add(deviceId);
  }

  static Future<void> cancel(int deviceId) {
    _notificationQueue = _notificationQueue.then((_) async {
      if (!_initialized) return;

      try {
        await _plugin.cancel(deviceId);
        _notificationOrder.remove(deviceId);
      } catch (error) {
        debugPrint('Notification cancellation error: $error');
      }
    });

    return _notificationQueue;
  }

  static Future<void> clearAll() {
    _notificationGeneration++;

    _notificationQueue = _notificationQueue.then((_) async {
      if (!_initialized) return;

      try {
        await _plugin.cancelAll();
        _notificationOrder.clear();
      } catch (error) {
        debugPrint('Notification clear error: $error');
      }
    });

    return _notificationQueue;
  }
}
