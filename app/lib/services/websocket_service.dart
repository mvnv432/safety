import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/time_based_report.dart';
import '../models/event_based_report.dart';

class WebSocketService {
  final String baseUrl;

  WebSocketChannel? _timeChannel;
  WebSocketChannel? _eventChannel;

  WebSocketService({required this.baseUrl});

  Future<void> connect() async {
    _timeChannel = WebSocketChannel.connect(
      Uri.parse('$baseUrl/time_based_reports'),
    );

    _eventChannel = WebSocketChannel.connect(
      Uri.parse('$baseUrl/event_based_reports'),
    );

    await Future.wait([_timeChannel!.ready, _eventChannel!.ready])
        .timeout(const Duration(seconds: 10));
  }

  Stream<TimeBasedReport> get timeReports {
    return _timeChannel!.stream
        .map<TimeBasedReport?>((message) {
          try {
            final json = jsonDecode(message as String) as Map<String, dynamic>;

            return TimeBasedReport.fromJson(json);
          } catch (error) {
            debugPrint('Invalid time report: $error');
            return null;
          }
        })
        .where((report) => report != null)
        .cast<TimeBasedReport>();
  }

  Stream<EventBasedReport> get eventReports {
    return _eventChannel!.stream
        .map<EventBasedReport?>((message) {
          try {
            final json = jsonDecode(message as String) as Map<String, dynamic>;

            return EventBasedReport.fromJson(json);
          } catch (error) {
            debugPrint('Invalid event report: $error');
            return null;
          }
        })
        .where((report) => report != null)
        .cast<EventBasedReport>();
  }

  Future<void> disconnect() async {
    final timeChannel = _timeChannel;
    final eventChannel = _eventChannel;

    _timeChannel = null;
    _eventChannel = null;

    await Future.wait([
      _closeChannel(timeChannel),
      _closeChannel(eventChannel),
    ]);
  }

  Future<void> _closeChannel(WebSocketChannel? channel) async {
    if (channel == null) return;

    try {
      await channel.sink.close().timeout(const Duration(seconds: 3));
    } catch (error) {
      debugPrint('WebSocket close error: $error');
    }
  }
}
