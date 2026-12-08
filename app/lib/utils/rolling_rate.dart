import 'dart:collection';

class RollingRate {
  final int windowSize;

  final Queue<List<int>> _reports = Queue<List<int>>();

  RollingRate({this.windowSize = 5}) : assert(windowSize > 0);

  void add(List<int> timestamps) {
    _reports.addLast(timestamps);

    if (_reports.length > windowSize) {
      _reports.removeFirst();
    }
  }

  bool get isReady => _reports.length == windowSize;

  double? get perMinute {
    if (!isReady) return null;

    final timestamps = _reports.expand((report) => report).toSet().toList()
      ..sort();

    if (timestamps.length < 2) {
      return timestamps.length * 60.0 / windowSize;
    }

    final duration = timestamps.last - timestamps.first;

    if (duration <= 0) return null;

    return 60000.0 * (timestamps.length - 1) / duration;
  }

  void clear() {
    _reports.clear();
  }
}
