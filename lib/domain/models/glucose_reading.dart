enum GlucoseTag {
  fasting('Ayuno'),
  postMeal1h('Postprandial 1h'),
  postMeal2h('Postprandial 2h'),
  random('Aleatoria'),
  bedtime('Antes de dormir');

  const GlucoseTag(this.displayName);
  final String displayName;
}

enum GlucoseClassification {
  low('Bajo', '#2196F3'),
  normal('Normal', '#4CAF50'),
  elevated('Elevado', '#FF9800'),
  high('Alto', '#F44336'),
  critical('Crítico', '#9C27B0');

  const GlucoseClassification(this.label, this.colorHex);
  final String label;
  final String colorHex;
}