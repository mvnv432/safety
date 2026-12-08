import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/time_based_report.dart';
import '../models/event_based_report.dart';

class WebSocketService {
  final String baseUrl;

  late final WebSocketChannel _timeChannel;
  late final WebSocketChannel _eventChannel;

  WebSocketService({required this.baseUrl});

  Future<void> connect() async {
    _timeChannel = WebSocketChannel.connect(
      Uri.parse('$baseUrl/time_based_reports'),
    );

    _eventChannel = WebSocketChannel.connect(
      Uri.parse('$baseUrl/event_based_reports'),
    );

    await Future.wait([_timeChannel.ready, _eventChannel.ready]);
  }

  Stream<TimeBasedReport> get timeReports {
    return _timeChannel.stream.map((message) {
      final json = jsonDecode(message as String) as Map<String, dynamic>;

      return TimeBasedReport.fromJson(json);
    });
  }

  Stream<EventBasedReport> get eventReports {
    return _eventChannel.stream.map((message) {
      final json = jsonDecode(message as String) as Map<String, dynamic>;

      return EventBasedReport.fromJson(json);
    });
  }

  Future<void> disconnect() async {
    await Future.wait([_timeChannel.sink.close(), _eventChannel.sink.close()]);
  }
}
