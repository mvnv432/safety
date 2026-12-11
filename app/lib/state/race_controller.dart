import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/websocket_service.dart';
import 'race_store.dart';
import 'health_alert_controller.dart';

class RaceController extends ChangeNotifier {
  final WebSocketService _service;

  final RaceStore store = RaceStore();

  // to get all alerts use AlertMode.all (but alert fatique hits fast), default: AlertMode.eventsOnly
  final alerts = HealthAlertController(mode: AlertMode.all);

  StreamSubscription? _timeSubscription;
  StreamSubscription? _eventSubscription;

  Timer? _refreshTimer;

  bool _disposed = false;
  bool _hasChanges = false;

  String _connectionStatus = 'Connecting...';

  String get connectionStatus => _connectionStatus;

  bool get isConnected => _connectionStatus == 'Connected';



  RaceController({required String serverUrl})
    : _service = WebSocketService(baseUrl: serverUrl);

  Future<void> connect() async {
    try {
      await _service.connect();

      if (_disposed) {
        _service.disconnect();
        return;
      }

      _timeSubscription = _service.timeReports.listen(
        (report) {
          store.processTimeReport(report);

          if (alerts.mode == AlertMode.all) {
            _evaluateAlerts(report.deviceId);
          }

          _hasChanges = true;
        },
        onError: _onError,
        onDone: _onDisconnected,
      );

      _eventSubscription = _service.eventReports.listen(
        (report) {
          debugPrint(
            'EVENT: Runner ${report.deviceId}, '
            'Type: ${report.eventId}, '
            'Data: ${report.eventData}',
          );

          store.processEventReport(report);

          _evaluateAlerts(report.deviceId);

          _hasChanges = true;
        },
        onError: _onError,
        onDone: _onDisconnected,
      );

      _connectionStatus = 'Connected';
      notifyListeners();

      _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_hasChanges && !_disposed) {
          _hasChanges = false;
          notifyListeners();
        }
      });
    } catch (error) {
      _onError(error);
    }
  }

  void _onError(Object error) {
    if (_disposed) return;

    debugPrint('Race connection error: $error');

    _connectionStatus = 'Connection error';
    notifyListeners();
  }

  void _onDisconnected() {
    if (_disposed) return;

    _connectionStatus = 'Disconnected';
    notifyListeners();
  }

  void _evaluateAlerts(int deviceId) {
    final runner = store.getRunner(deviceId);

    if (runner != null) {
      alerts.evaluate(runner);
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _refreshTimer?.cancel();
    _timeSubscription?.cancel();
    _eventSubscription?.cancel();

    _service.disconnect();

    super.dispose();
  }
}
