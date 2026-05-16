import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:mama_health/domain/models/blood_pressure_reading.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/core/utils/classification_engine.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

class PdfReportData {
  const PdfReportData({
    required this.glucoseReadings,
    required this.bpReadings,
    required this.fromDate,
    required this.toDate,
    this.profile,
  });

  final List<GlucoseReading> glucoseReadings;
  final List<BloodPressureReading> bpReadings;
  final DateTime fromDate;
  final DateTime toDate;
  final UserProfileData? profile;
}

class PdfGenerator {
  static final _dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'es_MX');
  static final _shortFmt = DateFormat('dd/MM/yyyy', 'es_MX');

  static final _pink = PdfColor.fromHex('#E91E63');
  static final _pinkLight = PdfColor.fromHex('#FCE4EC');

  static Future<Uint8List> generate(PdfReportData data) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final bold = await PdfGoogleFonts.nunitoBold();

    // ── Página 1: Resumen ──
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: bold),
        header: (_) => _buildHeader(data),
        footer: (_) => _buildFooter(),
        build: (ctx) => [
          _profileSection(data, bold),
          pw.SizedBox(height: 16),
          _summarySection(data, bold),
          pw.SizedBox(height: 16),
          _observationsSection(data, bold),
        ],
      ),
    );

    // ── Página 2: Tabla Glucosa ──
    if (data.glucoseReadings.isNotEmpty) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: font, bold: bold),
          header: (_) => _buildPageHeader('Registros de Glucosa', bold),
          footer: (_) => _buildFooter(),
          build: (_) => [_glucoseTable(data, bold)],
        ),
      );
    }

    // ── Página 3: Tabla Presión ──
    if (data.bpReadings.isNotEmpty) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: font, bold: bold),
          header: (_) => _buildPageHeader('Registros de Presión Arterial', bold),
          footer: (_) => _buildFooter(),
          build: (_) => [_bpTable(data, bold)],
        ),
      );
    }

    return doc.save();
  }

  // ── Encabezado principal ─────────────────────────────────────────────────
  static pw.Widget _buildHeader(PdfReportData data) {
    return pw.Container(
      color: _pink,
      padding: const pw.EdgeInsets.all(16),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('MamaHealth — Reporte Médico',
                  style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold)),
              pw.Text(
                'Período: ${_shortFmt.format(data.fromDate)} — ${_shortFmt.format(data.toDate)}',
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
              ),
            ],
          ),
          pw.Text(
            'Generado: ${_shortFmt.format(DateTime.now())}',
            style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPageHeader(String title, pw.Font bold) =>
      pw.Container(
        color: _pink,
        padding: const pw.EdgeInsets.all(12),
        child: pw.Text(title,
            style: pw.TextStyle(
                font: bold, color: PdfColors.white, fontSize: 16)),
      );

  static pw.Widget _buildFooter() => pw.Container(
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: PdfColors.grey300),
          ),
        ),
        padding: const pw.EdgeInsets.only(top: 6),
        child: pw.Text(
          'Generado por MamaHealth • Este reporte es informativo, '
          'no sustituye criterio médico profesional.',
          style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 8),
          textAlign: pw.TextAlign.center,
        ),
      );

  // ── Sección perfil ───────────────────────────────────────────────────────
  static pw.Widget _profileSection(PdfReportData data, pw.Font bold) {
    if (data.profile == null) return pw.SizedBox();
    final p = data.profile!;
    final week = DateTime.now()
            .difference(
                DateTime.fromMillisecondsSinceEpoch(p.pregnancyStartDate))
            .inDays ~/
        7;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Datos de la Paciente', bold),
        pw.SizedBox(height: 8),
        pw.Text('Nombre: ${p.name}'),
        pw.Text('Semana de embarazo: $week'),
        if (p.doctorName.isNotEmpty) pw.Text('Médico: ${p.doctorName}'),
      ],
    );
  }

  // ── Resumen estadístico ──────────────────────────────────────────────────
  static pw.Widget _summarySection(PdfReportData data, pw.Font bold) {
    final widgets = <pw.Widget>[_sectionTitle('Resumen del Período', bold), pw.SizedBox(height: 8)];

    if (data.glucoseReadings.isNotEmpty) {
      final values = data.glucoseReadings.map((r) => r.value).toList();
      final avg = values.reduce((a, b) => a + b) / values.length;
      final max = values.reduce((a, b) => a > b ? a : b);
      final min = values.reduce((a, b) => a < b ? a : b);
      final highCount = data.glucoseReadings.where((r) {
        final t = GlucoseTag.values.firstWhere((x) => x.name == r.tag);
        return ClassificationEngine.classifyGlucose(r.value, t).index >=
            GlucoseClassification.high.index;
      }).length;

      widgets.add(_statBox(
        bold,
        title: '💉 Glucosa',
        lines: [
          'Promedio: ${avg.toStringAsFixed(1)} mg/dL',
          'Máx: ${max.toStringAsFixed(1)} | Mín: ${min.toStringAsFixed(1)} mg/dL',
          'Total lecturas: ${data.glucoseReadings.length} | Altas: $highCount',
        ],
      ));
      widgets.add(pw.SizedBox(height: 8));
    }

    if (data.bpReadings.isNotEmpty) {
      final avgSys = data.bpReadings.map((r) => r.systolic).reduce((a, b) => a + b) /
          data.bpReadings.length;
      final avgDia = data.bpReadings.map((r) => r.diastolic).reduce((a, b) => a + b) /
          data.bpReadings.length;
      final highBP = data.bpReadings.where((r) =>
          ClassificationEngine.classifyBP(r.systolic, r.diastolic).index >=
          BPClassification.highStage1.index).length;

      widgets.add(_statBox(
        bold,
        title: '🫀 Presión Arterial',
        lines: [
          'Promedio: ${avgSys.toStringAsFixed(0)}/${avgDia.toStringAsFixed(0)} mmHg',
          'Total lecturas: ${data.bpReadings.length} | Elevadas: $highBP',
        ],
      ));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: widgets,
    );
  }

  static pw.Widget _statBox(pw.Font bold,
      {required String title, required List<String> lines}) =>
      pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: _pinkLight,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title,
                style: pw.TextStyle(font: bold, color: _pink, fontSize: 13)),
            pw.SizedBox(height: 6),
            ...lines.map((l) => pw.Text(l,
                style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800))),
          ],
        ),
      );

  // ── Observaciones automáticas ────────────────────────────────────────────
  static pw.Widget _observationsSection(PdfReportData data, pw.Font bold) {
    final obs = _generateObservations(data);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Observaciones Automáticas', bold),
        pw.SizedBox(height: 8),
        ...obs.map((o) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('• ', style: pw.TextStyle(font: bold, color: _pink)),
                  pw.Expanded(
                    child: pw.Text(o,
                        style: const pw.TextStyle(
                            fontSize: 11, color: PdfColors.grey800)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  // ── Tabla glucosa ────────────────────────────────────────────────────────
  static pw.Widget _glucoseTable(PdfReportData data, pw.Font bold) {
    final headers = ['Fecha/Hora', 'Valor', 'Tipo', 'Clasificación', 'Notas'];
    final rows = data.glucoseReadings.take(40).map((r) {
      final tag = GlucoseTag.values.firstWhere((t) => t.name == r.tag);
      final cls = ClassificationEngine.classifyGlucose(r.value, tag);
      return [
        _dateFmt.format(DateTime.fromMillisecondsSinceEpoch(r.timestamp)),
        '${r.value.toStringAsFixed(1)} mg/dL',
        tag.displayName,
        cls.label,
        r.notes.isEmpty ? '--' : r.notes.substring(0, r.notes.length.clamp(0, 30)),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(font: bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: pw.BoxDecoration(color: _pink),
      cellStyle: const pw.TextStyle(fontSize: 9),
      rowDecoration: pw.BoxDecoration(color: _pinkLight),
      oddRowDecoration: const pw.BoxDecoration(color: PdfColors.white),
    );
  }

  // ── Tabla presión ────────────────────────────────────────────────────────
  static pw.Widget _bpTable(PdfReportData data, pw.Font bold) {
    final headers = ['Fecha/Hora', 'Sistólica', 'Diastólica', 'FC', 'Clasificación'];
    final rows = data.bpReadings.take(40).map((r) {
      final cls = ClassificationEngine.classifyBP(r.systolic, r.diastolic);
      return [
        _dateFmt.format(DateTime.fromMillisecondsSinceEpoch(r.timestamp)),
        '${r.systolic} mmHg',
        '${r.diastolic} mmHg',
        r.heartRate != null ? '${r.heartRate} bpm' : '--',
        cls.label,
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(font: bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: pw.BoxDecoration(color: _pink),
      cellStyle: const pw.TextStyle(fontSize: 9),
      rowDecoration: pw.BoxDecoration(color: _pinkLight),
      oddRowDecoration: const pw.BoxDecoration(color: PdfColors.white),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  static pw.Widget _sectionTitle(String title, pw.Font bold) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style: pw.TextStyle(font: bold, color: _pink, fontSize: 14)),
          pw.Divider(color: _pink, thickness: 1),
        ],
      );

  static List<String> _generateObservations(PdfReportData data) {
    final obs = <String>[];
    if (data.glucoseReadings.isNotEmpty) {
      final values = data.glucoseReadings.map((r) => r.value).toList();
      final avg = values.reduce((a, b) => a + b) / values.length;
      final highCount = data.glucoseReadings.where((r) {
        final t = GlucoseTag.values.firstWhere((x) => x.name == r.tag);
        return ClassificationEngine.classifyGlucose(r.value, t).index >=
            GlucoseClassification.high.index;
      }).length;
      final pct = (highCount * 100 / data.glucoseReadings.length).round();

      if (pct > 50) obs.add('Más del 50% de glucosas elevadas ($pct%). Requiere atención médica urgente.');
      else if (pct > 30) obs.add('$pct% de lecturas de glucosa fueron altas. Se recomienda ajuste dietético.');
      if (avg > 110) obs.add('Glucosa promedio ${avg.toStringAsFixed(1)} mg/dL. Meta recomendada: <95 en ayuno.');
    }
    if (data.bpReadings.isNotEmpty) {
      final crises = data.bpReadings
          .where((r) => r.systolic >= 180 || r.diastolic >= 120)
          .length;
      if (crises > 0) obs.add('⚠️ Se detectaron $crises episodios de posible crisis hipertensiva.');
      final highBP = data.bpReadings.where((r) =>
          ClassificationEngine.classifyBP(r.systolic, r.diastolic).index >=
          BPClassification.highStage1.index).length;
      if (highBP > 0) obs.add('$highBP lecturas con presión arterial elevada (≥140/90 mmHg).');
    }
    if (obs.isEmpty) obs.add('Los valores en este período se encuentran dentro de rangos aceptables.');
    return obs;
  }
}