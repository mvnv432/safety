import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../models/vital_sample.dart';
import '../theme/app_theme.dart';

enum VitalChartType { heartRate, breathRate }

class VitalHistoryChart extends StatelessWidget {
  final List<VitalSample> samples;
  final VitalChartType type;

  const VitalHistoryChart({
    super.key,
    required this.samples,
    required this.type,
  });

  bool get _isHeartRate => type == VitalChartType.heartRate;

  String get _title =>
      _isHeartRate ? 'Heart rate history' : 'Breathing rate history';

  String get _unit => _isHeartRate ? 'BPM' : 'BrPM';

  double? _value(VitalSample sample) {
    return _isHeartRate ? sample.heartRate : sample.breathRate;
  }

  double get _maximum {
    double maximum = _isHeartRate ? 200 : 100;

    for (final sample in samples) {
      final value = _value(sample);

      if (value != null && value > maximum) {
        maximum = value;
      }
    }

    return (maximum / 20).ceilToDouble() * 20;
  }

  @override
  Widget build(BuildContext context) {
    final endTime = samples.isEmpty
        ? DateTime.now()
        : DateTime.fromMillisecondsSinceEpoch(samples.last.timestamp);

    final startTime = endTime.subtract(const Duration(minutes: 10));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '$_unit · Last 10 minutes',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 230,
            child: SfCartesianChart(
              backgroundColor: Colors.transparent,
              plotAreaBorderWidth: 0,

              primaryXAxis: DateTimeAxis(
                minimum: startTime,
                maximum: endTime,
                intervalType: DateTimeIntervalType.minutes,
                interval: 2,
                rangePadding: ChartRangePadding.none,
                edgeLabelPlacement: EdgeLabelPlacement.shift,
                labelStyle: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
                majorGridLines: const MajorGridLines(width: 0),
              ),

              primaryYAxis: NumericAxis(
                minimum: 0,
                maximum: _maximum,
                interval: 20,
                labelStyle: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
                majorGridLines: MajorGridLines(
                  width: 0.5,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                plotBands: _buildPlotBands(),
              ),

              tooltipBehavior: TooltipBehavior(
                enable: true,
                format: 'point.x : point.y $_unit',
              ),

              series: <CartesianSeries<VitalSample, DateTime>>[
                LineSeries<VitalSample, DateTime>(
                  dataSource: samples,
                  xValueMapper: (sample, _) =>
                      DateTime.fromMillisecondsSinceEpoch(sample.timestamp),
                  yValueMapper: (sample, _) => _value(sample),
                  color: AppTheme.primary,
                  width: 2,
                  animationDuration: 0,
                  emptyPointSettings: const EmptyPointSettings(
                    mode: EmptyPointMode.gap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PlotBand> _buildPlotBands() {
    final lowerEmergency = _isHeartRate ? 40.0 : 25.0;
    final lowerNormal = _isHeartRate ? 60.0 : 45.0;
    final upperNormal = _isHeartRate ? 150.0 : 60.0;
    final upperEmergency = _isHeartRate ? 170.0 : 85.0;

    return [
      _band(0, lowerEmergency, AppTheme.emergency),
      _band(lowerEmergency, lowerNormal, AppTheme.warning),
      _band(lowerNormal, upperNormal, AppTheme.normal),
      _band(upperNormal, upperEmergency, AppTheme.warning),
      _band(upperEmergency, _maximum, AppTheme.emergency),
    ];
  }

  PlotBand _band(double start, double end, Color color) {
    return PlotBand(
      start: start,
      end: end,
      color: color.withValues(alpha: 0.12),
    );
  }
}
