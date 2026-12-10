class VitalSample {
  final int timestamp;
  final double? heartRate;
  final double? breathRate;

  const VitalSample({
    required this.timestamp,
    required this.heartRate,
    required this.breathRate,
  });
}
