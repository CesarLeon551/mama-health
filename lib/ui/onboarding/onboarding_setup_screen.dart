import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/ui/profile/profile_notifier.dart';
import 'package:intl/intl.dart';

class OnboardingSetupScreen extends ConsumerStatefulWidget {
  const OnboardingSetupScreen({super.key});

  @override
  ConsumerState<OnboardingSetupScreen> createState() =>
      _OnboardingSetupScreenState();
}

class _OnboardingSetupScreenState
    extends ConsumerState<OnboardingSetupScreen> {
  final _nameCtrl       = TextEditingController();
  final _doctorCtrl     = TextEditingController();
  DateTime? _startDate;
  final _dateFmt = DateFormat('dd MMMM yyyy', 'es_MX');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doctorCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 70)),
      firstDate: DateTime.now().subtract(const Duration(days: 280)),
      lastDate: DateTime.now(),
      helpText: 'Primer día de tu último período menstrual',
      confirmText: 'Confirmar',
      cancelText: 'Cancelar',
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(profileFormProvider);

    // Redirigir al dashboard al guardar exitosamente
    ref.listen(profileFormProvider, (_, next) {
      if (next.saveSuccess) context.go('/');
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE91E63), Color(0xFFFCE4EC)],
            stops: [0.0, 0.35],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Encabezado ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      '👤',
                      style: TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Cuéntanos sobre ti',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Esta información personaliza tus alertas y reportes',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // ── Formulario ─────────────────────────────────────────────
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Nombre
                        _buildLabel('Tu nombre *'),
                        TextField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: 'Ej: María González',
                            prefixIcon: const Icon(Icons.person_outline),
                            errorText: formState.nameError,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Fecha de inicio de embarazo
                        _buildLabel('Fecha de inicio del embarazo *'),
                        _buildLabel(
                          '(Primer día de tu último período menstrual)',
                          small: true,
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: Text(
                            _startDate != null
                                ? _dateFmt.format(_startDate!)
                                : 'Seleccionar fecha',
                            style: TextStyle(
                              color: _startDate != null
                                  ? Colors.black87
                                  : Colors.grey,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            side: BorderSide(
                              color: formState.dateError != null
                                  ? Colors.red
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                        if (formState.dateError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 12),
                            child: Text(
                              formState.dateError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),

                        // Semana calculada en tiempo real
                        if (_startDate != null) ...[
                          const SizedBox(height: 10),
                          _WeekPreview(startDate: _startDate!),
                        ],

                        const SizedBox(height: 18),

                        // Médico (opcional)
                        _buildLabel('Nombre de tu médico (opcional)'),
                        TextField(
                          controller: _doctorCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'Ej: Dra. López Ramírez',
                            prefixIcon:
                                Icon(Icons.medical_services_outlined),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Botón guardar
                        FilledButton(
                          onPressed: formState.isLoading
                              ? null
                              : () => ref
                                  .read(profileFormProvider.notifier)
                                  .save(
                                    name: _nameCtrl.text,
                                    pregnancyStartDate: _startDate,
                                    doctorName: _doctorCtrl.text,
                                  ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                          ),
                          child: formState.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  '¡Empezar!  🚀',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),

                        if (formState.error != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            formState.error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool small = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          text,
          style: TextStyle(
            fontSize: small ? 11 : 13,
            fontWeight: small ? FontWeight.normal : FontWeight.w600,
            color: small ? Colors.grey : Colors.black87,
          ),
        ),
      );
}

// ── Widget de preview de semana gestacional ───────────────────────────────────
class _WeekPreview extends StatelessWidget {
  const _WeekPreview({required this.startDate});
  final DateTime startDate;

  @override
  Widget build(BuildContext context) {
    final weeks = DateTime.now().difference(startDate).inDays ~/ 7;
    final trimester = weeks <= 12
        ? '1er Trimestre'
        : weeks <= 26
            ? '2do Trimestre'
            : '3er Trimestre';

    // Validación
    if (weeks < 0 || weeks > 42) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: const Text(
          '⚠️ Fecha fuera de rango gestacional',
          style: TextStyle(color: Colors.red, fontSize: 12),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE4EC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE91E63).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('🤱', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Semana $weeks de embarazo',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63),
                  fontSize: 14,
                ),
              ),
              Text(
                trimester,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.pink.shade300,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}