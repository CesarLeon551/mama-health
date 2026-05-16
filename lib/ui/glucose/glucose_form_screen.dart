import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';
import 'glucose_form_notifier.dart';

class GlucoseFormScreen extends ConsumerStatefulWidget {
  const GlucoseFormScreen({super.key});

  @override
  ConsumerState<GlucoseFormScreen> createState() => _GlucoseFormScreenState();
}

class _GlucoseFormScreenState extends ConsumerState<GlucoseFormScreen> {
  final _valueCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  GlucoseTag _selectedTag = GlucoseTag.fasting;

  @override
  void dispose() {
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(glucoseFormProvider);

    // Navegar atrás al guardar exitosamente
    ref.listen(glucoseFormProvider, (_, next) {
      if (next.saveSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Glucosa registrada'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Glucosa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tipo de medición
            DropdownButtonFormField<GlucoseTag>(
              value: _selectedTag,
              decoration: const InputDecoration(
                labelText: 'Tipo de medición',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_outline),
              ),
              items: GlucoseTag.values
                  .map((tag) => DropdownMenuItem(
                        value: tag,
                        child: Text(tag.displayName),
                      ))
                  .toList(),
              onChanged: (tag) {
                setState(() => _selectedTag = tag!);
                ref
                    .read(glucoseFormProvider.notifier)
                    .onValueChanged(_valueCtrl.text, _selectedTag);
              },
            ),
            const SizedBox(height: 16),

            // Valor + Clasificación en vivo
            TextField(
              controller: _valueCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Glucosa (mg/dL)',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.bloodtype_outlined),
                suffixText: 'mg/dL',
                errorText: formState.valueError,
              ),
              onChanged: (v) => ref
                  .read(glucoseFormProvider.notifier)
                  .onValueChanged(v, _selectedTag),
            ),
            const SizedBox(height: 8),

            // Badge de clasificación en tiempo real
            if (formState.liveClassification != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(
                    int.parse(
                      formState.liveClassification!.colorHex
                          .replaceFirst('#', 'FF'),
                      radix: 16,
                    ),
                  ).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Color(
                      int.parse(
                        formState.liveClassification!.colorHex
                            .replaceFirst('#', 'FF'),
                        radix: 16,
                      ),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 12),
                    const SizedBox(width: 8),
                    Text(
                      formState.liveClassification!.label,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Notas
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
                hintText: 'Ej: Desayuné avena, me siento cansada...',
              ),
            ),
            const SizedBox(height: 24),

            // Botón guardar
            FilledButton.icon(
              onPressed: formState.isLoading
                  ? null
                  : () => ref.read(glucoseFormProvider.notifier).save(
                        valueStr: _valueCtrl.text,
                        tag: _selectedTag,
                        notes: _notesCtrl.text,
                      ),
              icon: formState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(formState.isLoading ? 'Guardando...' : 'Guardar'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}