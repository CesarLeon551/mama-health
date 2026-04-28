import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'profile_notifier.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameCtrl        = TextEditingController();
  final _doctorNameCtrl  = TextEditingController();
  final _doctorPhoneCtrl = TextEditingController();
  DateTime? _pregnancyStartDate;
  bool _isEditing = false;
  final _dateFmt = DateFormat('dd MMMM yyyy', 'es_MX');

  @override
  void initState() {
    super.initState();
    // Pre-cargar datos existentes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(userProfileStreamProvider).valueOrNull;
      if (profile != null) {
        _nameCtrl.text        = profile.name;
        _doctorNameCtrl.text  = profile.doctorName;
        _doctorPhoneCtrl.text = profile.doctorPhone;
        _pregnancyStartDate =
            DateTime.fromMillisecondsSinceEpoch(profile.pregnancyStartDate);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doctorNameCtrl.dispose();
    _doctorPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pregnancyStartDate ??
          DateTime.now().subtract(const Duration(days: 70)),
      firstDate: DateTime.now().subtract(const Duration(days: 280)),
      lastDate: DateTime.now(),
      helpText: 'Primer día de tu último período',
    );
    if (picked != null) setState(() => _pregnancyStartDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileStreamProvider);
    final formState    = ref.watch(profileFormProvider);

    ref.listen(profileFormProvider, (_, next) {
      if (next.saveSuccess) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Perfil guardado'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (profile) {
            // Calcular semana de embarazo
            int week = 0;
            if (profile != null) {
              final start = DateTime.fromMillisecondsSinceEpoch(
                  profile.pregnancyStartDate);
              week = DateTime.now().difference(start).inDays ~/ 7;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Avatar + semana ──────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        child: Text(
                          profile != null && profile.name.isNotEmpty
                              ? profile.name[0].toUpperCase()
                              : '👤',
                          style: const TextStyle(
                              fontSize: 40, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (week > 0)
                        _PregnancyWeekBadge(week: week),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Modo lectura ─────────────────────────────────────────
                if (!_isEditing && profile != null) ...[
                  _InfoCard(
                    icon: Icons.person_outline,
                    label: 'Nombre',
                    value: profile.name,
                  ),
                  _InfoCard(
                    icon: Icons.calendar_today,
                    label: 'Inicio de embarazo',
                    value: _dateFmt.format(
                        DateTime.fromMillisecondsSinceEpoch(
                            profile.pregnancyStartDate)),
                  ),
                  if (profile.doctorName.isNotEmpty)
                    _InfoCard(
                      icon: Icons.medical_services_outlined,
                      label: 'Médico tratante',
                      value: profile.doctorName,
                    ),
                  if (profile.doctorPhone.isNotEmpty)
                    _InfoCard(
                      icon: Icons.phone_outlined,
                      label: 'Teléfono del médico',
                      value: profile.doctorPhone,
                    ),
                  const SizedBox(height: 16),
                  _TargetsCard(profile: profile),
                ],

                // ── Modo edición ─────────────────────────────────────────
                if (_isEditing || profile == null) ...[
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Tu nombre *',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.person_outline),
                      errorText: formState.nameError,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fecha inicio embarazo
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      _pregnancyStartDate != null
                          ? 'Inicio: ${_dateFmt.format(_pregnancyStartDate!)}'
                          : 'Seleccionar fecha de inicio *',
                    ),
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: formState.dateError != null
                          ? const BorderSide(color: Colors.red)
                          : null,
                    ),
                  ),
                  if (formState.dateError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 12),
                      child: Text(formState.dateError!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12)),
                    ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _doctorNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del médico (opcional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medical_services_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _doctorPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono del médico (opcional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: formState.isLoading
                        ? null
                        : () => ref
                            .read(profileFormProvider.notifier)
                            .save(
                              name: _nameCtrl.text,
                              pregnancyStartDate: _pregnancyStartDate,
                              doctorName: _doctorNameCtrl.text,
                              doctorPhone: _doctorPhoneCtrl.text,
                            ),
                    icon: formState.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                        formState.isLoading ? 'Guardando...' : 'Guardar perfil'),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                  ),

                  if (_isEditing) ...[
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => setState(() => _isEditing = false),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48)),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _PregnancyWeekBadge extends StatelessWidget {
  const _PregnancyWeekBadge({required this.week});
  final int week;

  String get _trimester {
    if (week <= 12) return '1er Trimestre';
    if (week <= 26) return '2do Trimestre';
    return '3er Trimestre';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.tertiary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            'Semana $week',
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20),
          ),
          Text(
            _trimester,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon,
            color: Theme.of(context).colorScheme.primary),
        title: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _TargetsCard extends StatelessWidget {
  const _TargetsCard({required this.profile});
  final dynamic profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Metas de control',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    )),
            const Divider(),
            _TargetRow('Glucosa en ayuno',
                '< ${profile.targetGlucoseFasting.toStringAsFixed(0)} mg/dL'),
            _TargetRow('Glucosa postprandial',
                '< ${profile.targetGlucosePostMeal.toStringAsFixed(0)} mg/dL'),
            _TargetRow('Presión sistólica',
                '< ${profile.targetSystolicMax} mmHg'),
            _TargetRow('Presión diastólica',
                '< ${profile.targetDiastolicMax} mmHg'),
          ],
        ),
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      );
}