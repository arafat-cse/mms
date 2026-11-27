import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../models/models.dart';

/// Glucose line chart with the member's target band shaded and dots coloured by result.
class GlucoseChart extends StatelessWidget {
  const GlucoseChart({super.key, required this.points, this.low, this.high, required this.days});

  final List<ChartPoint> points;
  final int? low;
  final int? high;
  final int days;

  static double _x(DateTime t) => t.millisecondsSinceEpoch / Duration.millisecondsPerHour;

  static Color _levelColor(String level) => switch (level) {
        'low' => AppColors.red,
        'high' => AppColors.amber,
        _ => AppColors.green,
      };

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(height: 120, child: Center(child: Text(context.l.noReadingsPeriod)));
    }
    final sorted = [...points]..sort((a, b) => a.time.compareTo(b.time));
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final start = end.subtract(Duration(days: days));
    final values = sorted.map((p) => p.value).toList();
    final maxY = [...values, high ?? 0].reduce((a, b) => a > b ? a : b) + 30.0;
    final minY = ([...values, low ?? 400].reduce((a, b) => a < b ? a : b) - 30.0).clamp(0, 600).toDouble();
    final step = days <= 7 ? 24.0 : (days <= 14 ? 48.0 : 120.0);
    final outline = Theme.of(context).colorScheme.outline;
    final locale = context.localeName;

    return SizedBox(
      height: 240,
      child: LineChart(
        LineChartData(
          minX: _x(start),
          maxX: _x(end),
          minY: minY,
          maxY: maxY,
          rangeAnnotations: RangeAnnotations(
            horizontalRangeAnnotations: [
              if (low != null && high != null)
                HorizontalRangeAnnotation(
                  y1: low!.toDouble(),
                  y2: high!.toDouble(),
                  color: AppColors.green.withValues(alpha: 0.12),
                ),
            ],
          ),
          gridData: const FlGridData(drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (v, meta) => Text(context.n(v.round()), style: TextStyle(fontSize: 10, color: outline)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: step,
                reservedSize: 28,
                getTitlesWidget: (v, meta) {
                  final t = DateTime.fromMillisecondsSinceEpoch((v * Duration.millisecondsPerHour).round());
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(DateFormat('d/M', locale).format(t), style: TextStyle(fontSize: 10, color: outline)),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${context.n(sorted[s.spotIndex].value)} mg/dL\n'
                    '${DateFormat('d MMM HH:mm', locale).format(sorted[s.spotIndex].time)}',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final p in sorted) FlSpot(_x(p.time), p.value.toDouble())],
              color: AppColors.secondary,
              barWidth: 2,
              dotData: FlDotData(
                getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
                  radius: 4,
                  color: _levelColor(sorted[index].level),
                  strokeWidth: 1,
                  strokeColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
