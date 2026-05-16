import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/utils/pdf_generator.dart';
import 'package:printing/printing.dart';
import 'package:mama_health/core/providers/providers.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _toDate   = DateTime.now();
  bool _isGenerating = false;
  final _dateFmt = DateFormat('dd/MM/yyyy');

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _fromDate : _toDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
  }

  Future<void> _generatePdf() async {
    setState(() => _isGenerating = true);
    try {
      final glucoseAsync = ref.read(glucoseStreamProvider).valueOrNull ?? [];
      final bpAsync =
          ref.read(bloodPressureStreamProvider).valueOrNull ?? [];
      final profile =
          ref.read(userProfileStreamProvider).valueOrNull;

      // Filtrar por rango de fechas seleccionado
      final startMs = _fromDate.millisecondsSinceEpoch;
      final endMs   = DateTime(
        _toDate.year, _toDate.month, _toDate.day, 23, 59, 59,
      ).millisecondsSinceEpoch;

      final filteredGlucose = glucoseAsync
          .where((r) =>
              r.timestamp >= startMs && r.timestamp <= endMs)
          .toList();
      final filteredBP = bpAsync
          .where((r) =>
              r.timestamp >= startMs && r.timestamp <= endMs)
          .toList();

      final pdfBytes = await PdfGenerator.generate(
        PdfReportData(
          glucoseReadings: filteredGlucose,
          bpReadings: filteredBP,
          fromDate: _fromDate,
          toDate: _toDate,
          profile: profile,
        ),
      );

      // Mostrar preview con opción de compartir/imprimir
      await Printing.layoutPdf(onLayout: (_) => pdfBytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final glucoseCount =
        ref.watch(glucoseStreamProvider).valueOrNull?.length ?? 0;
    final bpCount =
        ref.watch(bloodPressureStreamProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Exportar Reporte PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Encabezado ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.tertiary,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.picture_as_pdf,
                      color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text(
                    'Reporte Médico Profesional',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Incluye glucosa, presión arterial,\n'
                    'estadísticas y observaciones automáticas',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Selector de fechas ───────────────────────────────────────
            Text('Período del reporte',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DatePickerCard(
                    label: 'Desde',
                    date: _fromDate,
                    fmt: _dateFmt,
                    onTap: () => _pickDate(true),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward),
                ),
                Expanded(
                  child: _DatePickerCard(
                    label: 'Hasta',
                    date: _toDate,
                    fmt: _dateFmt,
                    onTap: () => _pickDate(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Presets rápidos
            Wrap(
              spacing: 8,
              children: [
                _QuickRange('7 días', 7, this),
                _QuickRange('14 días', 14, this),
                _QuickRange('30 días', 30, this),
                _QuickRange('Este mes', -1, this),
              ],
            ),
            const SizedBox(height: 24),

            // ── Resumen de contenido ─────────────────────────────────────
            Text('Contenido del reporte',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _ContentItem(
                icon: '💉',
                label: 'Glucosa',
                count: glucoseCount),
            _ContentItem(
                icon: '🫀',
                label: 'Presión arterial',
                count: bpCount),
            const _ContentItem(
                icon: '📊',
                label: 'Estadísticas y promedios',
                count: -1),
            const _ContentItem(
                icon: '💡',
                label: 'Observaciones automáticas',
                count: -1),
            const SizedBox(height: 24),

            // ── Botón de generación ──────────────────────────────────────
            FilledButton.icon(
              onPressed: _isGenerating ? null : _generatePdf,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
              label: Text(
                _isGenerating
                    ? 'Generando PDF...'
                    : 'Generar y compartir PDF',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'El PDF se puede compartir por WhatsApp, email o imprimir directamente.',
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _DatePickerCard extends StatelessWidget {
  const _DatePickerCard({
    required this.label,
    required this.date,
    required this.fmt,
    required this.onTap,
  });
  final String label;
  final DateTime date;
  final DateFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
                color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(fmt.format(date),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        ),
      );
}

class _QuickRange extends StatelessWidget {
  const _QuickRange(this.label, this.days, this.state);
  final String label;
  final int days;
  final _ExportScreenState state;

  @override
  Widget build(BuildContext context) => ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: () {
          final now = DateTime.now();
          if (days == -1) {
            // ignore: invalid_use_of_protected_member
            state.setState(() {
              state._fromDate = DateTime(now.year, now.month, 1);
              state._toDate = now;
            });
          } else {
            // ignore: invalid_use_of_protected_member
            state.setState(() {
              state._fromDate =
                  now.subtract(Duration(days: days));
              state._toDate = now;
            });
          }
        },
      );
}

class _ContentItem extends StatelessWidget {
  const _ContentItem({
    required this.icon,
    required this.label,
    required this.count,
  });
  final String icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    style: const TextStyle(fontSize: 14))),
            if (count >= 0)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$count',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              )
            else
              Icon(Icons.check_circle_outline,
                  color: Colors.green.shade600, size: 20),
          ],
        ),
      );
}