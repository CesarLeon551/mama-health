import 'package:flutter/material.dart';

enum TrafficLightStatus {
  green('🟢', 'Todo bien', Color(0xFF4CAF50)),
  yellow('🟡', 'Atención', Color(0xFFFF9800)),
  red('🔴', 'Consulta a tu médico', Color(0xFFF44336));

  const TrafficLightStatus(this.emoji, this.label, this.color);
  final String emoji;
  final String label;
  final Color color;
}