import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/core/utils/alert_engine.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';
import 'package:mama_health/domain/models/health_alert.dart';
import 'package:mama_health/domain/models/traffic_light_status.dart';

class DashboardState {
  const DashboardState({
    this.trafficLight = TrafficLightStatus.green,
    this.latestGlucose,
    this.latestBP,
    this.alerts = const [],
    this.pregnancyWeek = 0,
    this.userName = '',
  });

  final TrafficLightStatus trafficLight;
  final String? latestGlucose;
  final String? latestBP;
  final List<HealthAlert> alerts;
  final int pregnancyWeek;
  final String userName;
}

final dashboardProvider = Provider<DashboardState>((ref) {
  final glucoseAsync = ref.watch(glucoseStreamProvider);
  final bpAsync = ref.watch(bloodPressureStreamProvider);
  final profileAsync = ref.watch(userProfileStreamProvider);

  final glucoseList = glucoseAsync.valueOrNull ?? [];
  final bpList = bpAsync.valueOrNull ?? [];
  final profile = profileAsync.valueOrNull;

  final latestG = glucoseList.isNotEmpty ? glucoseList.first : null;
  final latestBP = bpList.isNotEmpty ? bpList.first : null;

  final gTag = latestG != null
      ? GlucoseTag.values.firstWhere((t) => t.name == latestG.tag)
      : null;

  final gClass = latestG != null
      ? ClassificationEngine.classifyGlucose(latestG.value, gTag!)
      : null;
  final bClass = latestBP != null
      ? ClassificationEngine.classifyBP(latestBP.systolic, latestBP.diastolic)
      : null;

  final glucoseAlerts = AlertEngine.analyzeGlucose(glucoseList.take(10).toList());
  final bpAlerts = AlertEngine.analyzeBloodPressure(bpList.take(10).toList());
  final allAlerts = [...glucoseAlerts, ...bpAlerts]
    ..sort((a, b) => b.severity.priority.compareTo(a.severity.priority));

  // Calcular semana de embarazo
  int week = 0;
  if (profile != null) {
    final startDate =
        DateTime.fromMillisecondsSinceEpoch(profile.pregnancyStartDate);
    week = DateTime.now().difference(startDate).inDays ~/ 7;
  }

  return DashboardState(
    trafficLight: ClassificationEngine.computeOverallStatus(
      glucose: gClass,
      bp: bClass,
    ),
    latestGlucose:
        latestG != null ? '${latestG.value.toStringAsFixed(1)} mg/dL' : null,
    latestBP: latestBP != null
        ? '${latestBP.systolic}/${latestBP.diastolic} mmHg'
        : null,
    alerts: allAlerts,
    pregnancyWeek: week,
    userName: profile?.name ?? '',
  );
});