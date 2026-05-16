import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/domain/models/blood_pressure_reading.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';
import 'package:mama_health/domain/models/health_alert.dart';
import 'classification_engine.dart';

class AlertEngine {
  AlertEngine._();

  static List<HealthAlert> analyzeGlucose(
    List<GlucoseReading> readings,
  ) {
    final alerts = <HealthAlert>[];
    if (readings.isEmpty) return alerts;

    final latest = readings.first;
    final tag = GlucoseTag.values.firstWhere((t) => t.name == latest.tag);
    final cls = ClassificationEngine.classifyGlucose(latest.value, tag);

    // ── Alerta por valor actual ──
    switch (cls) {
      case GlucoseClassification.critical:
        alerts.add(HealthAlert(
          id: 'glucose_critical_${latest.id}',
          type: AlertType.glucoseHigh,
          severity: AlertSeverity.critical,
          title: '⚠️ Glucosa Crítica',
          message:
              'Tu glucosa es ${latest.value} mg/dL. Contacta a tu médico de inmediato.',
        ));
      case GlucoseClassification.high:
        alerts.add(HealthAlert(
          id: 'glucose_high_${latest.id}',
          type: AlertType.glucoseHigh,
          severity: AlertSeverity.danger,
          title: 'Glucosa Alta',
          message:
              'Tu glucosa es ${latest.value} mg/dL. Revisa tu dieta y consulta a tu médico.',
        ));
      case GlucoseClassification.low:
        alerts.add(HealthAlert(
          id: 'glucose_low_${latest.id}',
          type: AlertType.glucoseLow,
          severity: AlertSeverity.danger,
          title: 'Glucosa Baja',
          message:
              'Tu glucosa es ${latest.value} mg/dL. Consume algo dulce de inmediato.',
        ));
      default:
        break;
    }

    // ── Tendencia (últimas 3 del mismo tipo) ──
    final sameTag =
        readings.where((r) => r.tag == latest.tag).take(3).toList();
    if (sameTag.length >= 3) {
      final trend = _detectTrend(sameTag.map((r) => r.value).toList());
      if (trend == _Trend.up) {
        alerts.add(HealthAlert(
          id: 'glucose_trend_up',
          type: AlertType.glucoseTrendUp,
          severity: AlertSeverity.warning,
          title: 'Tendencia al Alza',
          message: 'Tus últimas 3 lecturas de ${tag.displayName} '
              'muestran una tendencia creciente.',
        ));
      } else if (trend == _Trend.downRisky) {
        alerts.add(HealthAlert(
          id: 'glucose_trend_down',
          type: AlertType.glucoseTrendDown,
          severity: AlertSeverity.warning,
          title: 'Tendencia Descendente',
          message: 'Tus lecturas de glucosa están bajando. Monitorea de cerca.',
        ));
      }
    }

    // ── Valores altos repetidos ──
    final consecutiveHigh = readings
        .take(5)
        .where((r) {
          final t = GlucoseTag.values.firstWhere((x) => x.name == r.tag);
          return ClassificationEngine.classifyGlucose(r.value, t).index >=
              GlucoseClassification.high.index;
        })
        .length;
    if (consecutiveHigh >= 3) {
      alerts.add(HealthAlert(
        id: 'glucose_repeated_high',
        type: AlertType.repeatedHighValues,
        severity: AlertSeverity.danger,
        title: 'Valores Altos Repetidos',
        message: 'Tienes $consecutiveHigh lecturas altas recientes. '
            'Habla con tu médico sobre ajustar tu tratamiento.',
      ));
    }

    return alerts;
  }

  static List<HealthAlert> analyzeBloodPressure(
    List<BloodPressureReading> readings,
  ) {
    final alerts = <HealthAlert>[];
    if (readings.isEmpty) return alerts;

    final latest = readings.first;
    final cls = ClassificationEngine.classifyBP(
      latest.systolic,
      latest.diastolic,
    );

    switch (cls) {
      case BPClassification.hypertensiveCrisis:
        alerts.add(HealthAlert(
          id: 'bp_crisis_${latest.id}',
          type: AlertType.bpCritical,
          severity: AlertSeverity.critical,
          title: '🚨 Crisis Hipertensiva',
          message:
              'PA ${latest.systolic}/${latest.diastolic} mmHg. Ve a urgencias AHORA. '
              'Esto puede ser preeclampsia.',
        ));
      case BPClassification.highStage2:
        alerts.add(HealthAlert(
          id: 'bp_high2_${latest.id}',
          type: AlertType.bpHigh,
          severity: AlertSeverity.critical,
          title: 'Presión Muy Alta',
          message:
              'PA ${latest.systolic}/${latest.diastolic} mmHg. Contacta a tu médico hoy.',
        ));
      case BPClassification.highStage1:
        alerts.add(HealthAlert(
          id: 'bp_high1_${latest.id}',
          type: AlertType.bpHigh,
          severity: AlertSeverity.danger,
          title: 'Presión Alta',
          message:
              'PA ${latest.systolic}/${latest.diastolic} mmHg. '
              'Descansa y monitorea cada hora.',
        ));
      default:
        break;
    }

    // ── Tendencia sistólica ──
    if (readings.length >= 3) {
      final trend = _detectTrend(
        readings.take(3).map((r) => r.systolic.toDouble()).toList(),
      );
      if (trend == _Trend.up) {
        alerts.add(HealthAlert(
          id: 'bp_trend_up',
          type: AlertType.bpTrendUp,
          severity: AlertSeverity.warning,
          title: 'Presión en Aumento',
          message:
              'Tu presión arterial ha subido en las últimas 3 lecturas. '
              'Descansa y consulta a tu médico.',
        ));
      }
    }

    return alerts;
  }

  // ── Privado ──────────────────────────────────────────────────────────────

  static _Trend _detectTrend(List<double> values) {
    if (values.length < 3) return _Trend.stable;
    final isUp = values[0] > values[1] && values[1] > values[2];
    final isDown = values[0] < values[1] && values[1] < values[2];
    final delta = values[0] - values[2];
    if (isUp && delta > 15) return _Trend.up;
    if (isDown && delta < -15) return _Trend.downRisky;
    return _Trend.stable;
  }
}

enum _Trend { up, downRisky, stable }