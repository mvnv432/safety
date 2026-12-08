import 'dart:collection';

class RollingAverage {
  final int windowSize;
  final Queue<int> _samples = Queue<int>();

  int _sum = 0;

  RollingAverage({this.windowSize = 5}) : assert(windowSize > 0);

  void add(int value) {
    _samples.addLast(value);
    _sum += value;

    if (_samples.length > windowSize) {
      _sum -= _samples.removeFirst();
    }
  }

  double get average {
    if (_samples.isEmpty) return 0;

    return _sum / _samples.length;
  }

  double get perMinute => average * 60;

  bool get isReady => _samples.length == windowSize;

  void clear() {
    _samples.clear();
    _sum = 0;
  }
}
