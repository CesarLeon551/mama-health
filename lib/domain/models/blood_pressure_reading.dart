enum BPClassification {
  low('Baja', '#2196F3'),
  normal('Normal', '#4CAF50'),
  elevated('Elevada', '#FF9800'),
  highStage1('HTA Estadio 1', '#FF5722'),
  highStage2('HTA Estadio 2', '#F44336'),
  hypertensiveCrisis('Crisis Hipertensiva', '#9C27B0');

  const BPClassification(this.label, this.colorHex);
  final String label;
  final String colorHex;
}