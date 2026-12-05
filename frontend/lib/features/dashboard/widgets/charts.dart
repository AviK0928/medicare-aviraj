import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/features/dashboard/models/dashboard.dart';

const chartPalette = [
  Color(0xFF0F766E),
  Color(0xFF2563EB),
  Color(0xFFF59E0B),
  Color(0xFF8B5CF6),
  Color(0xFFEF4444),
  Color(0xFF10B981),
  Color(0xFF64748B),
];

final _weekday = DateFormat('E');

double niceStep(double raw, {bool integer = false}) {
  if (raw <= 1) return 1;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in integer ? const [1, 2, 5, 10] : const [1, 2, 2.5, 5, 10]) {
    if (m * mag >= raw) return m * mag;
  }
  return 10 * mag;
}

FlTitlesData _titles(
  BuildContext context, {
  required int count,
  required DateTime Function(int i) dateAt,
  required double interval,
  String Function(double v)? left,
}) {
  final style = Theme.of(context).textTheme.labelSmall;
  const off = AxisTitles(sideTitles: SideTitles(showTitles: false));
  return FlTitlesData(
    topTitles: off,
    rightTitles: off,
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: interval,
        getTitlesWidget: (v, meta) => v >= meta.max
            ? const SizedBox.shrink()
            : Text(left?.call(v) ?? '${v.toInt()}', style: style),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 28,
        interval: 1,
        getTitlesWidget: (v, meta) {
          final i = v.toInt();
          if (i < 0 || i >= count || v != i.toDouble()) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_weekday.format(dateAt(i)), style: style),
          );
        },
      ),
    ),
  );
}

class DayBarChart extends StatelessWidget {
  const DayBarChart({super.key, required this.days});

  final List<DayCount> days;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final top = days.fold<int>(0, (m, d) => math.max(m, d.count));
    final interval = niceStep(top / 4, integer: true);
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: interval * 5,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(
            context,
            count: days.length,
            dateAt: (i) => days[i].date,
            interval: interval,
          ),
          barGroups: [
            for (final (i, d) in days.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: d.count.toDouble(),
                    color: color,
                    width: 18,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AmountLineChart extends StatelessWidget {
  const AmountLineChart({super.key, required this.days});

  final List<DayAmount> days;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final top = days.fold<double>(0, (m, d) => math.max(m, d.amount));
    final interval = niceStep(top / 4);
    final compact = NumberFormat.compact(locale: 'en_IN');
    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: interval * 5,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(
            context,
            count: days.length,
            dateAt: (i) => days[i].date,
            interval: interval,
            left: (v) => compact.format(v),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (final (i, d) in days.indexed)
                  FlSpot(i.toDouble(), d.amount),
              ],
              isCurved: true,
              preventCurveOverShooting: true,
              color: color,
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.data});

  final List<LabelValue> data;

  @override
  Widget build(BuildContext context) {
    final total = data.fold<int>(0, (s, d) => s + d.value);
    if (total == 0) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data yet')),
      );
    }
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          height: 200,
          width: 200,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 50,
              sectionsSpace: 2,
              sections: [
                for (final (i, d) in data.indexed)
                  PieChartSectionData(
                    value: d.value.toDouble(),
                    color: chartPalette[i % chartPalette.length],
                    radius: 45,
                    title: '${(d.value * 100 / total).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, d) in data.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      color: chartPalette[i % chartPalette.length],
                    ),
                    const SizedBox(width: 8),
                    Text('${d.label}  ${d.value}', style: text.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
