import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';
import 'charts_notifier.dart';

class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends ConsumerState<ChartsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gráficas'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: '💉 Glucosa'),
            Tab(text: '🫀 Presión Arterial'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: const [
          _GlucoseTab(),
          _BPTab(),
        ],
      ),
    );
  }
}

// ── Tab Glucosa ───────────────────────────────────────────────────────────────

class _GlucoseTab extends ConsumerWidget {
  const _GlucoseTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(glucoseChartProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.spots.isEmpty) {
      return const _EmptyChart(
        emoji: '💉',
        message: 'Aún no hay lecturas de glucosa.\nRegistra tu primera lectura.',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gráfica principal
          _GlucoseChart(state: state),
          const SizedBox(height: 16),

          // Stats
          _StatsRow(
            items: [
              _StatItem('📊 Promedio', '${state.average.toStringAsFixed(1)}', 'mg/dL',
                  Theme.of(context).colorScheme.primary),
              _StatItem('⬆️ Máximo', '${state.max.toStringAsFixed(1)}', 'mg/dL',
                  Colors.red),
              _StatItem('⬇️ Mínimo', '${state.min.toStringAsFixed(1)}', 'mg/dL',
                  Colors.green),
            ],
          ),
          const SizedBox(height: 12),

          // Leyenda
          _ClassificationLegend(),
        ],
      ),
    );
  }
}

class _GlucoseChart extends StatelessWidget {
  const _GlucoseChart({required this.state});
  final GlucoseChartState state;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd/MM', 'es_MX');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: Text(
                'Glucosa — Últimas ${state.spots.length} lecturas',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  // Líneas de referencia horizontal
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      // Meta ayuno
                      HorizontalLine(
                        y: 95,
                        color: Colors.green.withOpacity(0.7),
                        strokeWidth: 1.5,
                        dashArray: [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (_) => 'Meta 95',
                          style: const TextStyle(
                              color: Colors.green,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      // Límite alto
                      HorizontalLine(
                        y: 140,
                        color: Colors.red.withOpacity(0.7),
                        strokeWidth: 1.5,
                        dashArray: [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          alignment: Alignment.topRight,
                          labelResolver: (_) => 'Límite 140',
                          style: const TextStyle(
                              color: Colors.red,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.shade100,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
                          style: const TextStyle(
                              fontSize: 9, color: Colors.grey),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= state.readings.length) {
                            return const SizedBox.shrink();
                          }
                          // Mostrar solo algunos labels para no saturar
                          if (idx % 3 != 0 && idx != state.readings.length - 1) {
                            return const SizedBox.shrink();
                          }
                          final dt = DateTime.fromMillisecondsSinceEpoch(
                              state.readings[idx].timestamp);
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              dateFmt.format(dt),
                              style: const TextStyle(
                                  fontSize: 9, color: Colors.grey),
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
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                      left:   BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: state.spots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: const Color(0xFFE91E63),
                      barWidth: 2.5,
                      // Puntos coloreados por clasificación
                      dotData: FlDotData(
                        getDotPainter: (spot, _, __, ___) {
                          final idx = spot.x.toInt();
                          if (idx >= state.readings.length) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color: const Color(0xFFE91E63),
                              strokeWidth: 1.5,
                              strokeColor: Colors.white,
                            );
                          }
                          final r   = state.readings[idx];
                          final tag = GlucoseTag.values.firstWhere(
                              (t) => t.name == r.tag);
                          final cls = ClassificationEngine.classifyGlucose(
                              r.value, tag);
                          final color = Color(
                            int.parse(
                              cls.colorHex.replaceFirst('#', 'FF'),
                              radix: 16,
                            ),
                          );
                          return FlDotCirclePainter(
                            radius: 4.5,
                            color: color,
                            strokeWidth: 1.5,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0xFFE91E63).withOpacity(0.06),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab Presión Arterial ──────────────────────────────────────────────────────

class _BPTab extends ConsumerWidget {
  const _BPTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bpChartProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.systolicSpots.isEmpty) {
      return const _EmptyChart(
        emoji: '🫀',
        message:
            'Aún no hay lecturas de presión.\nRegistra tu primera lectura.',
      );
    }

    final dateFmt = DateFormat('dd/MM', 'es_MX');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 12),
                    child: Text(
                      'Presión Arterial — Últimas ${state.systolicSpots.length} lecturas',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: 140,
                              color: Colors.red.withOpacity(0.6),
                              strokeWidth: 1.5,
                              dashArray: [6, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                labelResolver: (_) => 'Límite 140',
                                style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            HorizontalLine(
                              y: 90,
                              color: Colors.orange.withOpacity(0.6),
                              strokeWidth: 1.5,
                              dashArray: [6, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                labelResolver: (_) => 'Límite 90',
                                style: const TextStyle(
                                    color: Colors.orange,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: Colors.grey.shade100,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 42,
                              getTitlesWidget: (v, _) => Text(
                                '${v.toInt()}',
                                style: const TextStyle(
                                    fontSize: 9, color: Colors.grey),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: 1,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 ||
                                    idx >= state.readings.length) {
                                  return const SizedBox.shrink();
                                }
                                if (idx % 3 != 0 &&
                                    idx != state.readings.length - 1) {
                                  return const SizedBox.shrink();
                                }
                                final dt =
                                    DateTime.fromMillisecondsSinceEpoch(
                                        state.readings[idx].timestamp);
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    dateFmt.format(dt),
                                    style: const TextStyle(
                                        fontSize: 9, color: Colors.grey),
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
                        borderData: FlBorderData(
                          show: true,
                          border: Border(
                            bottom:
                                BorderSide(color: Colors.grey.shade200),
                            left: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        lineBarsData: [
                          // Sistólica
                          LineChartBarData(
                            spots: state.systolicSpots,
                            isCurved: true,
                            color: Colors.red,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              getDotPainter: (_, __, ___, ____) =>
                                  FlDotCirclePainter(
                                radius: 4,
                                color: Colors.red,
                                strokeWidth: 1.5,
                                strokeColor: Colors.white,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.red.withOpacity(0.05),
                            ),
                          ),
                          // Diastólica
                          LineChartBarData(
                            spots: state.diastolicSpots,
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 2.5,
                            dotData: FlDotData(
                              getDotPainter: (_, __, ___, ____) =>
                                  FlDotCirclePainter(
                                radius: 4,
                                color: Colors.blue,
                                strokeWidth: 1.5,
                                strokeColor: Colors.white,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.05),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats
          _StatsRow(
            items: [
              _StatItem('⬆️ Sistólica promedio',
                  '${state.avgSystolic.toStringAsFixed(0)}', 'mmHg',
                  Colors.red),
              _StatItem('⬇️ Diastólica promedio',
                  '${state.avgDiastolic.toStringAsFixed(0)}', 'mmHg',
                  Colors.blue),
              _StatItem('📈 Sistólica máx',
                  '${state.maxSystolic}', 'mmHg',
                  Colors.orange),
            ],
          ),
          const SizedBox(height: 12),

          // Leyenda
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: Colors.red,  label: 'Sistólica'),
                  const SizedBox(width: 24),
                  _LegendDot(color: Colors.blue, label: 'Diastólica'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets compartidos ───────────────────────────────────────────────────────

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.emoji, required this.message});
  final String emoji;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.items});
  final List<_StatItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items
          .map((item) => Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.label,
                            style: const TextStyle(
                                fontSize: 10, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          item.value,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: item.color,
                          ),
                        ),
                        Text(item.unit,
                            style: const TextStyle(
                                fontSize: 9, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _StatItem {
  const _StatItem(this.label, this.value, this.unit, this.color);
  final String label;
  final String value;
  final String unit;
  final Color  color;
}

class _ClassificationLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clasificación de puntos',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: GlucoseClassification.values.map((cls) {
                final color = Color(
                  int.parse(
                    cls.colorHex.replaceFirst('#', 'FF'),
                    radix: 16,
                  ),
                );
                return _LegendDot(color: color, label: cls.label);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color  color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
}