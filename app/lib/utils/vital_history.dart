import 'dart:collection';

import '../models/vital_sample.dart';

class VitalHistory {
  final Duration duration;

  final Queue<VitalSample> _samples = Queue<VitalSample>();

  VitalHistory({this.duration = const Duration(minutes: 10)});

  int get length => _samples.length;

  List<VitalSample> get samples => List.unmodifiable(_samples);

  void add(VitalSample sample) {
    _samples.addLast(sample);

    final cutoff = sample.timestamp - duration.inMilliseconds;

    while (_samples.isNotEmpty && _samples.first.timestamp <= cutoff) {
      _samples.removeFirst();
    }
  }

  void clear() {
    _samples.clear();
  }
}
