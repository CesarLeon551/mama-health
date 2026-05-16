import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

// ── Modelos de estado ─────────────────────────────────────────────────────────

class GlucoseChartState {
  const GlucoseChartState({
    this.spots         = const [],
    this.readings      = const [],
    this.average       = 0,
    this.max           = 0,
    this.min           = 0,
    this.isLoading     = true,
  });

  final List<FlSpot>           spots;
  final List<GlucoseReading>   readings;   // para colorear puntos
  final double                 average;
  final double                 max;
  final double                 min;
  final bool                   isLoading;
}

class BPChartState {
  const BPChartState({
    this.systolicSpots  = const [],
    this.diastolicSpots = const [],
    this.readings       = const [],
    this.avgSystolic    = 0,
    this.avgDiastolic   = 0,
    this.maxSystolic    = 0,
    this.isLoading      = true,
  });

  final List<FlSpot>               systolicSpots;
  final List<FlSpot>               diastolicSpots;
  final List<BloodPressureReading> readings;
  final double                     avgSystolic;
  final double                     avgDiastolic;
  final int                        maxSystolic;
  final bool                       isLoading;
}

// ── Providers ─────────────────────────────────────────────────────────────────

final glucoseChartProvider = Provider<GlucoseChartState>((ref) {
  final glucoseAsync = ref.watch(glucoseStreamProvider);
  final readings     = glucoseAsync.valueOrNull ?? [];

  if (readings.isEmpty) {
    return const GlucoseChartState(isLoading: false);
  }

  // Últimas 14 lecturas ordenadas de más antigua a más reciente
  final sorted = readings.take(14).toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  // Convertir a FlSpot
  final spots = sorted.asMap().entries.map((e) {
    return FlSpot(e.key.toDouble(), e.value.value);
  }).toList();

  // Estadísticas
  final values  = sorted.map((r) => r.value).toList();
  final avg     = values.reduce((a, b) => a + b) / values.length;
  final maxVal  = values.reduce((a, b) => a > b ? a : b);
  final minVal  = values.reduce((a, b) => a < b ? a : b);

  return GlucoseChartState(
    spots:     spots,
    readings:  sorted,
    average:   avg,
    max:       maxVal,
    min:       minVal,
    isLoading: false,
  );
});

final bpChartProvider = Provider<BPChartState>((ref) {
  final bpAsync = ref.watch(bloodPressureStreamProvider);
  final readings = bpAsync.valueOrNull ?? [];

  if (readings.isEmpty) {
    return const BPChartState(isLoading: false);
  }

  final sorted = readings.take(14).toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  final systolicSpots = sorted.asMap().entries
      .map((e) => FlSpot(e.key.toDouble(), e.value.systolic.toDouble()))
      .toList();

  final diastolicSpots = sorted.asMap().entries
      .map((e) => FlSpot(e.key.toDouble(), e.value.diastolic.toDouble()))
      .toList();

  final avgSys = sorted.map((r) => r.systolic).reduce((a, b) => a + b) /
      sorted.length;
  final avgDia = sorted.map((r) => r.diastolic).reduce((a, b) => a + b) /
      sorted.length;
  final maxSys = sorted.map((r) => r.systolic).reduce((a, b) => a > b ? a : b);

  return BPChartState(
    systolicSpots:  systolicSpots,
    diastolicSpots: diastolicSpots,
    readings:       sorted,
    avgSystolic:    avgSys,
    avgDiastolic:   avgDia,
    maxSystolic:    maxSys,
    isLoading:      false,
  );
});