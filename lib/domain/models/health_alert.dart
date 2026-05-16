enum AlertType {
  glucoseHigh,
  glucoseLow,
  glucoseTrendUp,
  glucoseTrendDown,
  bpHigh,
  bpCritical,
  bpTrendUp,
  repeatedHighValues,
  missingReading,
}

enum AlertSeverity {
  info(0),
  warning(1),
  danger(2),
  critical(3);

  const AlertSeverity(this.priority);
  final int priority;
}

class HealthAlert {
  // ✅ Constructor normal (no const) porque DateTime.now()
  // nunca puede ser una expresión constante en Dart
  HealthAlert({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now(); // ← directo, sin const ni _Now

  final String id;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final DateTime timestamp;

  HealthAlert copyWith({
    String? id,
    AlertType? type,
    AlertSeverity? severity,
    String? title,
    String? message,
    DateTime? timestamp,
  }) =>
      HealthAlert(
        id:        id        ?? this.id,
        type:      type      ?? this.type,
        severity:  severity  ?? this.severity,
        title:     title     ?? this.title,
        message:   message   ?? this.message,
        timestamp: timestamp ?? this.timestamp,
      );

  @override
  String toString() =>
      'HealthAlert(id: $id, severity: $severity, title: $title)';
}