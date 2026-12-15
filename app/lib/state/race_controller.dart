import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/websocket_service.dart';
import '../services/notification_service.dart';
import 'race_store.dart';
import 'health_alert_controller.dart';

class RaceController extends ChangeNotifier {
  final WebSocketService _service;

  final RaceStore store = RaceStore();

  final alerts = HealthAlertController(mode: AlertMode.all);

  StreamSubscription? _timeSubscription;
  StreamSubscription? _eventSubscription;

  Timer? _refreshTimer;
  Timer? _reconnectTimer;

  static const _inactivityTimeout = Duration(seconds: 10);
  static const _reconnectDelay = Duration(seconds: 5);

  DateTime? _lastTimeReportAt;

  bool _disposed = false;
  bool _hasChanges = false;
  bool _connecting = false;
  bool _recovering = false;

  String _connectionStatus = 'Connecting...';

  String get connectionStatus => _connectionStatus;

  bool get isConnected => _connectionStatus == 'Connected';

  bool get isReconnecting => _recovering;

  RaceController({required String serverUrl})
    : _service = WebSocketService(baseUrl: serverUrl);

  Future<void> connect() async {
    if (_disposed || _connecting || isConnected) return;

    _connecting = true;

    _connectionStatus = _recovering ? 'Reconnecting...' : 'Connecting...';

    notifyListeners();

    try {
      await _service.connect();

      if (_disposed) {
        await _service.disconnect();
        return;
      }

      _lastTimeReportAt = DateTime.now();

      _timeSubscription = _service.timeReports.listen(
        (report) {
          if (_disposed || !isConnected) return;

          _lastTimeReportAt = DateTime.now();

          try {
            store.processTimeReport(report);

            if (alerts.mode == AlertMode.all) {
              _evaluateAlerts(report.deviceId);
            }

            _hasChanges = true;
          } catch (error) {
            debugPrint('Time report processing error: $error');
          }
        },
        onError: _onError,
        onDone: _onDisconnected,
      );

      _eventSubscription = _service.eventReports.listen(
        (report) {
          if (_disposed || !isConnected) return;

          try {
            store.processEventReport(report);

            _evaluateAlerts(report.deviceId);

            _hasChanges = true;
          } catch (error) {
            debugPrint('Event report processing error: $error');
          }
        },
        onError: _onError,
        onDone: _onDisconnected,
      );

      _recovering = false;
      _connectionStatus = 'Connected';

      _startRefreshTimer();

      notifyListeners();
    } catch (error) {
      debugPrint('Race connection error: $error');

      _connecting = false;

      await _handleConnectionLoss();
    } finally {
      _connecting = false;
    }
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();

    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed || !isConnected) return;

      final lastReport = _lastTimeReportAt;

      if (lastReport != null &&
          DateTime.now().difference(lastReport) >= _inactivityTimeout) {
        unawaited(_handleConnectionLoss());
        return;
      }

      if (_hasChanges) {
        _hasChanges = false;
        notifyListeners();
      }
    });
  }

  Future<void> _handleConnectionLoss() async {
    if (_disposed || _connecting) return;

    // Prevent multiple recovery operations.
    if (_connectionStatus == 'Connection lost' ||
        _connectionStatus == 'Waiting to reconnect...') {
      return;
    }

    _recovering = true;
    _connectionStatus = 'Connection lost';

    _refreshTimer?.cancel();
    _reconnectTimer?.cancel();

    notifyListeners();

    unawaited(NotificationService.clearAll());

    await _closeConnections();

    if (_disposed) return;

    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed) return;

    _reconnectTimer?.cancel();

    _connectionStatus = 'Waiting to reconnect...';

    _reconnectTimer = Timer(_reconnectDelay, () {
      unawaited(connect());
    });

    notifyListeners();
  }

  Future<void> shutdown() async {
    _disposed = true;

    _refreshTimer?.cancel();
    _reconnectTimer?.cancel();

    await _closeConnections();
  }

  Future<void> _closeConnections() async {
    final timeSubscription = _timeSubscription;
    final eventSubscription = _eventSubscription;

    _timeSubscription = null;
    _eventSubscription = null;

    try {
      await Future.wait([
        if (timeSubscription != null) timeSubscription.cancel(),
        if (eventSubscription != null) eventSubscription.cancel(),
      ]);
    } catch (error) {
      debugPrint('Subscription cleanup error: $error');
    }

    await _service.disconnect();
  }

  void _onError(Object error) {
    if (_disposed) return;

    debugPrint('Race stream error: $error');

    unawaited(_handleConnectionLoss());
  }

  void _onDisconnected() {
    unawaited(_handleConnectionLoss());
  }

  void _evaluateAlerts(int deviceId) {
    final runner = store.getRunner(deviceId);

    if (runner != null) {
      alerts.evaluate(runner);
    }
  }

  @override
  @override
  void dispose() {
    if (!_disposed) {
      unawaited(shutdown());
    }

    super.dispose();
  }

  Future<void> restartMonitoring() async {
    if (_disposed) return;

    final previousMode = alerts.mode;

    // Temporarily prevent new notifications.
    alerts.setMode(AlertMode.disabled);

    await NotificationService.clearAll();

    if (_disposed) return;

    // Reset all monitoring data.
    store.clear();
    alerts.reset();

    // Restore notification preferences.
    alerts.setMode(previousMode);

    _hasChanges = false;

    notifyListeners();
  }
}
