import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'bp_form_notifier.dart';

class BPFormScreen extends ConsumerStatefulWidget {
  const BPFormScreen({super.key});

  @override
  ConsumerState<BPFormScreen> createState() => _BPFormScreenState();
}

class _BPFormScreenState extends ConsumerState<BPFormScreen> {
  final _systolicCtrl  = TextEditingController();
  final _diastolicCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _notesCtrl     = TextEditingController();
  String _selectedArm  = 'LEFT';

  @override
  void dispose() {
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    _heartRateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _onValuesChanged() {
    ref.read(bpFormProvider.notifier).onValuesChanged(
          _systolicCtrl.text,
          _diastolicCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bpFormProvider);

    ref.listen(bpFormProvider, (_, next) {
      if (next.saveSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Presión arterial registrada'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Presión Arterial')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Tip informativo ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Siéntate 5 min antes de medir. '
                      'Usa el brazo a nivel del corazón.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Fila: Sistólica / Diastólica ─────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _systolicCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _onValuesChanged(),
                    decoration: InputDecoration(
                      labelText: 'Sistólica',
                      helperText: 'Número de arriba',
                      suffixText: 'mmHg',
                      border: const OutlineInputBorder(),
                      errorText: state.systolicError,
                      prefixIcon: const Icon(Icons.arrow_upward),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('/',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _diastolicCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _onValuesChanged(),
                    decoration: InputDecoration(
                      labelText: 'Diastólica',
                      helperText: 'Número de abajo',
                      suffixText: 'mmHg',
                      border: const OutlineInputBorder(),
                      errorText: state.diastolicError,
                      prefixIcon: const Icon(Icons.arrow_downward),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Clasificación en vivo ────────────────────────────────────
            if (state.liveClassification != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(
                    int.parse(
                      state.liveClassification!.colorHex
                          .replaceFirst('#', 'FF'),
                      radix: 16,
                    ),
                  ).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Color(
                      int.parse(
                        state.liveClassification!.colorHex
                            .replaceFirst('#', 'FF'),
                        radix: 16,
                      ),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monitor_heart_outlined),
                    const SizedBox(width: 8),
                    Text(
                      state.liveClassification!.label,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // ── Frecuencia cardíaca (opcional) ───────────────────────────
            TextField(
              controller: _heartRateCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Frecuencia cardíaca (opcional)',
                suffixText: 'bpm',
                border: const OutlineInputBorder(),
                errorText: state.heartRateError,
                prefixIcon: const Icon(Icons.favorite_border),
              ),
            ),
            const SizedBox(height: 16),

            // ── Selección de brazo ───────────────────────────────────────
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'LEFT',
                  label: Text('Brazo izquierdo'),
                  icon: Icon(Icons.swipe_left_outlined),
                ),
                ButtonSegment(
                  value: 'RIGHT',
                  label: Text('Brazo derecho'),
                  icon: Icon(Icons.swipe_right_outlined),
                ),
              ],
              selected: {_selectedArm},
              onSelectionChanged: (s) =>
                  setState(() => _selectedArm = s.first),
            ),
            const SizedBox(height: 16),

            // ── Notas ────────────────────────────────────────────────────
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
                hintText:
                    'Ej: Me sentía nerviosa, acababa de caminar...',
              ),
            ),
            const SizedBox(height: 24),

            // ── Botón guardar ────────────────────────────────────────────
            FilledButton.icon(
              onPressed: state.isLoading
                  ? null
                  : () => ref.read(bpFormProvider.notifier).save(
                        systolicStr: _systolicCtrl.text,
                        diastolicStr: _diastolicCtrl.text,
                        heartRateStr: _heartRateCtrl.text,
                        arm: _selectedArm,
                        notes: _notesCtrl.text,
                      ),
              icon: state.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label:
                  Text(state.isLoading ? 'Guardando...' : 'Guardar'),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
            ),

            // ── Error general ────────────────────────────────────────────
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(
                state.error!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}