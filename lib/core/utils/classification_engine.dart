import '../../domain/models/glucose_reading.dart';
import '../../domain/models/blood_pressure_reading.dart';
import '../../domain/models/traffic_light_status.dart';

/// Clasificación basada en guías ADA para embarazo (diabetes gestacional).
/// Umbrales más estrictos que diabetes tipo 2 general.
class ClassificationEngine {
  ClassificationEngine._();

  // ── Glucosa ──────────────────────────────────────────────────────────────

  static GlucoseClassification classifyGlucose(
    double value,
    GlucoseTag tag,
  ) {
    switch (tag) {
      case GlucoseTag.fasting:
        if (value < 60) return GlucoseClassification.low;
        if (value <= 95) return GlucoseClassification.normal;
        if (value <= 105) return GlucoseClassification.elevated;
        if (value <= 126) return GlucoseClassification.high;
        return GlucoseClassification.critical;

      case GlucoseTag.postMeal1h:
        if (value < 70) return GlucoseClassification.low;
        if (value <= 140) return GlucoseClassification.normal;
        if (value <= 160) return GlucoseClassification.elevated;
        if (value <= 200) return GlucoseClassification.high;
        return GlucoseClassification.critical;

      case GlucoseTag.postMeal2h:
        if (value < 70) return GlucoseClassification.low;
        if (value <= 120) return GlucoseClassification.normal;
        if (value <= 140) return GlucoseClassification.elevated;
        if (value <= 180) return GlucoseClassification.high;
        return GlucoseClassification.critical;

      default:
        if (value < 60) return GlucoseClassification.low;
        if (value <= 130) return GlucoseClassification.normal;
        if (value <= 160) return GlucoseClassification.elevated;
        if (value <= 200) return GlucoseClassification.high;
        return GlucoseClassification.critical;
    }
  }

  // ── Presión Arterial ─────────────────────────────────────────────────────

  static BPClassification classifyBP(int systolic, int diastolic) {
    if (systolic < 90 || diastolic < 60) return BPClassification.low;
    if (systolic >= 180 || diastolic >= 120) {
      return BPClassification.hypertensiveCrisis;
    }
    if (systolic >= 160 || diastolic >= 110) return BPClassification.highStage2;
    if (systolic >= 140 || diastolic >= 90) return BPClassification.highStage1;
    if (systolic >= 130 || diastolic >= 80) return BPClassification.elevated;
    return BPClassification.normal;
  }

  // ── Semáforo General ─────────────────────────────────────────────────────

  static TrafficLightStatus computeOverallStatus({
    GlucoseClassification? glucose,
    BPClassification? bp,
  }) {
    final gLevel = glucose?.index ?? 0;
    final bLevel = _bpLevel(bp);
    final max = gLevel > bLevel ? gLevel : bLevel;

    if (max <= 1) return TrafficLightStatus.green;
    if (max <= 3) return TrafficLightStatus.yellow;
    return TrafficLightStatus.red;
  }

  static int _bpLevel(BPClassification? bp) => switch (bp) {
        BPClassification.normal           => 0,
        BPClassification.low              => 1,
        BPClassification.elevated         => 2,
        BPClassification.highStage1       => 3,
        BPClassification.highStage2       => 4,
        BPClassification.hypertensiveCrisis => 5,
        null                              => 0,
      };
}