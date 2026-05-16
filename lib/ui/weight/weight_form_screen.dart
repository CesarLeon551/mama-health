import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// ── Notifier ──────────────────────────────────────────────────────────────────

class WeightFormState {
  const WeightFormState({
    this.isLoading   = false,
    this.saveSuccess = false,
    this.error,
    this.valueError,
  });
  final bool    isLoading;
  final bool    saveSuccess;
  final String? error;
  final String? valueError;

  WeightFormState copyWith({
    bool?   isLoading,
    bool?   saveSuccess,
    String? error,
    String? valueError,
  }) =>
      WeightFormState(
        isLoading:   isLoading   ?? this.isLoading,
        saveSuccess: saveSuccess ?? this.saveSuccess,
        error:       error       ?? this.error,
        valueError:  valueError  ?? this.valueError,
      );
}

class WeightFormNotifier extends Notifier<WeightFormState> {
  @override
  WeightFormState build() => const WeightFormState();

  Future<void> save({
    required String valueStr,
    String notes = '',
  }) async {
    final value = double.tryParse(valueStr);
    if (value == null) {
      state = state.copyWith(valueError: 'Ingresa un número válido');
      return;
    }
    final error = _validate(value);
    if (error != null) {
      state = state.copyWith(valueError: error);
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      await ref.read(weightRepositoryProvider).insertReading(
            weightKg: value,
            notes: notes,
          );
      state = state.copyWith(isLoading: false, saveSuccess: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  String? _validate(double v) {
    if (v < 30)  return 'Valor muy bajo (mín. 30 kg)';
    if (v > 200) return 'Valor muy alto (máx. 200 kg)';
    return null;
  }
}

final weightFormProvider =
    NotifierProvider<WeightFormNotifier, WeightFormState>(
        WeightFormNotifier.new);

// ── Pantalla ──────────────────────────────────────────────────────────────────

class WeightFormScreen extends ConsumerStatefulWidget {
  const WeightFormScreen({super.key});

  @override
  ConsumerState<WeightFormScreen> createState() => _WeightFormScreenState();
}

class _WeightFormScreenState extends ConsumerState<WeightFormScreen> {
  final _valueCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState   = ref.watch(weightFormProvider);
    final weightAsync = ref.watch(weightStreamProvider);

    ref.listen(weightFormProvider, (_, next) {
      if (next.saveSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Peso registrado'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Peso')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Formulario ───────────────────────────────────────────────
            TextField(
              controller: _valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Peso *',
                suffixText: 'kg',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.monitor_weight_outlined),
                errorText: formState.valueError,
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
                hintText: 'Ej: Después de desayunar...',
              ),
            ),
            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: formState.isLoading
                  ? null
                  : () => ref.read(weightFormProvider.notifier).save(
                        valueStr: _valueCtrl.text,
                        notes: _notesCtrl.text,
                      ),
              icon: formState.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label: Text(
                  formState.isLoading ? 'Guardando...' : 'Guardar Peso'),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
            ),

            const SizedBox(height: 24),

            // ── Gráfica de ganancia de peso ──────────────────────────────
            weightAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (readings) {
                if (readings.length < 2) return const SizedBox.shrink();
                return _WeightGainChart(readings: readings);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Gráfica de ganancia gestacional ──────────────────────────────────────────

class _WeightGainChart extends StatelessWidget {
  const _WeightGainChart({required this.readings});
  final List<WeightReading> readings;

  @override
  Widget build(BuildContext context) {
    final sorted = readings.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final spots = sorted.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.weightKg))
        .toList();

    final initial = sorted.first.weightKg;
    final current = sorted.last.weightKg;
    final gain    = current - initial;
    final dateFmt = DateFormat('dd/MM', 'es_MX');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('⚖️ Ganancia de peso',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: gain > 0
                        ? Colors.orange.shade50
                        : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          gain > 0 ? Colors.orange : Colors.green,
                    ),
                  ),
                  child: Text(
                    '${gain >= 0 ? '+' : ''}${gain.toStringAsFixed(1)} kg',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: gain > 0 ? Colors.orange : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Peso inicial: ${initial.toStringAsFixed(1)} kg  ·  Actual: ${current.toStringAsFixed(1)} kg',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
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
                          '${v.toStringAsFixed(1)}',
                          style: const TextStyle(
                              fontSize: 8, color: Colors.grey),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (v, _) {
                          final idx = v.toInt();
                          if (idx < 0 || idx >= sorted.length) {
                            return const SizedBox.shrink();
                          }
                          if (idx % 3 != 0 &&
                              idx != sorted.length - 1) {
                            return const SizedBox.shrink();
                          }
                          final dt =
                              DateTime.fromMillisecondsSinceEpoch(
                                  sorted[idx].timestamp);
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              dateFmt.format(dt),
                              style: const TextStyle(
                                  fontSize: 8, color: Colors.grey),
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
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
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
                        color: Colors.blue.withOpacity(0.07),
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