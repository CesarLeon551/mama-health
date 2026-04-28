import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

class ChartsScreen extends ConsumerWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gráficas'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Glucosa'),
            Tab(text: 'Presión Arterial'),
          ]),
        ),
        body: const TabBarView(children: [
          _GlucoseChart(),
          _BPChart(),
        ]),
      ),
    );
  }
}

class _GlucoseChart extends ConsumerWidget {
  const _GlucoseChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glucoseAsync = ref.watch(glucoseStreamProvider);

    return glucoseAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (readings) {
        if (readings.isEmpty) {
          return const Center(
            child: Text('Aún no hay lecturas de glucosa registradas.'),
          );
        }

        // Tomar últimas 14 lecturas y ordenar por fecha
        final sorted = readings.take(14).toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        final spots = sorted
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.value))
            .toList();

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Glucosa — Últimas 14 lecturas',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: LineChart(
                  LineChartData(
                    // Líneas de referencia
                    extraLinesData: ExtraLinesData(horizontalLines: [
                      HorizontalLine(
                        y: 95,
                        color: Colors.green.withOpacity(0.7),
                        strokeWidth: 1.5,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Meta ayuno (95)',
                          style: const TextStyle(
                              color: Colors.green, fontSize: 10),
                        ),
                      ),
                      HorizontalLine(
                        y: 140,
                        color: Colors.red.withOpacity(0.7),
                        strokeWidth: 1.5,
                        dashArray: [5, 5],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Límite alto (140)',
                          style:
                              const TextStyle(color: Colors.red, fontSize: 10),
                        ),
                      ),
                    ]),
                    gridData: const FlGridData(show: true),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 46,
                          getTitlesWidget: (v, _) => Text(
                            '${v.toInt()}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) {
                            final idx = v.toInt();
                            if (idx < 0 || idx >= sorted.length) {
                              return const SizedBox.shrink();
                            }
                            final dt = DateTime.fromMillisecondsSinceEpoch(
                              sorted[idx].timestamp,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                DateFormat('dd/MM').format(dt),
                                style: const TextStyle(fontSize: 9),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: const Color(0xFFE91E63),
                        barWidth: 2.5,
                        dotData: FlDotData(
                          getDotPainter: (spot, _, __, ___) {
                            final reading = sorted[spot.x.toInt()];
                            final tag = GlucoseTag.values.firstWhere(
                              (t) => t.name == reading.tag,
                            );
                            final cls = ClassificationEngine.classifyGlucose(
                              reading.value, tag,
                            );
                            final color = Color(
                              int.parse(
                                cls.colorHex.replaceFirst('#', 'FF'),
                                radix: 16,
                              ),
                            );
                            return FlDotCirclePainter(
                              radius: 5,
                              color: color,
                              strokeWidth: 1,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: const Color(0xFFE91E63).withOpacity(0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Leyenda
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: GlucoseClassification.values
                    .map((cls) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Color(int.parse(
                                    cls.colorHex.replaceFirst('#', 'FF'),
                                    radix: 16,
                                  )),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(cls.label,
                                  style: const TextStyle(fontSize: 10)),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BPChart extends ConsumerWidget {
  const _BPChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bpAsync = ref.watch(bloodPressureStreamProvider);

    return bpAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (readings) {
        if (readings.isEmpty) {
          return const Center(
            child: Text('Aún no hay lecturas de presión registradas.'),
          );
        }
        final sorted = readings.take(14).toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        final systolicSpots = sorted
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.systolic.toDouble()))
            .toList();

        final diastolicSpots = sorted
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.diastolic.toDouble()))
            .toList();

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Presión Arterial — Últimas 14 lecturas',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: LineChart(LineChartData(
                  extraLinesData: ExtraLinesData(horizontalLines: [
                    HorizontalLine(
                      y: 140,
                      color: Colors.red.withOpacity(0.6),
                      strokeWidth: 1.5,
                      dashArray: [5, 5],
                    ),
                    HorizontalLine(
                      y: 90,
                      color: Colors.orange.withOpacity(0.6),
                      strokeWidth: 1.5,
                      dashArray: [5, 5],
                    ),
                  ]),
                  lineBarsData: [
                    LineChartBarData(
                      spots: systolicSpots,
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 2.5,
                    ),
                    LineChartBarData(
                      spots: diastolicSpots,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 2.5,
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 46,
                        getTitlesWidget: (v, _) =>
                            Text('${v.toInt()}', style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= sorted.length) {
                            return const SizedBox.shrink();
                          }
                          final dt = DateTime.fromMillisecondsSinceEpoch(
                            sorted[idx].timestamp,
                          );
                          return Text(DateFormat('dd/MM').format(dt),
                              style: const TextStyle(fontSize: 9));
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                )),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: Colors.red, label: 'Sistólica'),
                  const SizedBox(width: 16),
                  _LegendDot(color: Colors.blue, label: 'Diastólica'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);
}