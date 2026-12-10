import 'dart:collection';

class RollingRate {
  final int windowSize;

  final Queue<List<int>> _reports = Queue<List<int>>();

  double? _perMinute;

  RollingRate({this.windowSize = 5}) : assert(windowSize > 0);

  bool get isReady => _reports.length == windowSize;

  double? get perMinute => _perMinute;

  void add(List<int> timestamps, int reportTimestamp) {
    _reports.addLast(timestamps);

    if (_reports.length > windowSize) {
      _reports.removeFirst();
    }

    _calculateRate(reportTimestamp);
  }

  void _calculateRate(int reportTimestamp) {
    if (!isReady) {
      _perMinute = null;
      return;
    }

    final timestamps = _reports.expand((report) => report).toSet().toList()
      ..sort();

    if (timestamps.length < 2) {
      _perMinute = timestamps.length * 60.0 / windowSize;
      return;
    }

    final duration = timestamps.last - timestamps.first;

    final averageInterval = duration / (timestamps.length - 1);

    final timeSinceLast = reportTimestamp - timestamps.last;

    final effectiveInterval = timeSinceLast > averageInterval
        ? timeSinceLast.toDouble()
        : averageInterval;

    _perMinute = 60000.0 / effectiveInterval;
  }

  void clear() {
    _reports.clear();
    _perMinute = null;
  }
}
