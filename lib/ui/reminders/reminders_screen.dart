import 'package:flutter/material.dart';
import 'reminder_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  // Estado de cada recordatorio
  bool _glucosaAyuno  = true;
  bool _glucosaPost   = false;
  bool _presionManana = true;
  bool _presionTarde  = true;

  TimeOfDay _horaGlucosa  = const TimeOfDay(hour: 7,  minute: 0);
  TimeOfDay _horaBPManana = const TimeOfDay(hour: 8,  minute: 0);
  TimeOfDay _horaBPTarde  = const TimeOfDay(hour: 20, minute: 0);

  Future<void> _pickTime(TimeOfDay current, ValueChanged<TimeOfDay> onPicked) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _saveAll() async {
    await ReminderService.cancelAll();

    if (_glucosaAyuno) {
      await ReminderService.scheduleDailyReminder(
        id:     ReminderService.idGlucoseFasting,
        title:  '💉 Glucosa en ayuno',
        body:   'Registra tu glucosa antes de desayunar.',
        hour:   _horaGlucosa.hour,
        minute: _horaGlucosa.minute,
      );
    }
    if (_presionManana) {
      await ReminderService.scheduleDailyReminder(
        id:     ReminderService.idBPMorning,
        title:  '🫀 Presión arterial — mañana',
        body:   'Hora de tomar tu presión arterial.',
        hour:   _horaBPManana.hour,
        minute: _horaBPManana.minute,
      );
    }
    if (_presionTarde) {
      await ReminderService.scheduleDailyReminder(
        id:     ReminderService.idBPEvening,
        title:  '🫀 Presión arterial — tarde',
        body:   'Registro vespertino de presión.',
        hour:   _horaBPTarde.hour,
        minute: _horaBPTarde.minute,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Recordatorios guardados'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recordatorios')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Info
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
                    'Los recordatorios se repiten diariamente '
                    'a la hora que configures.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Glucosa en ayuno
          _ReminderTile(
            emoji: '💉',
            title: 'Glucosa en ayuno',
            subtitle: 'Antes de desayunar',
            enabled: _glucosaAyuno,
            time: _horaGlucosa,
            onToggle: (v) => setState(() => _glucosaAyuno = v),
            onTimeTap: () => _pickTime(
              _horaGlucosa,
              (t) => setState(() => _horaGlucosa = t),
            ),
          ),
          const Divider(),

          // Glucosa postprandial
          _ReminderTile(
            emoji: '💉',
            title: 'Glucosa postprandial',
            subtitle: '2h después de comer',
            enabled: _glucosaPost,
            time: null,
            onToggle: (v) => setState(() => _glucosaPost = v),
            onTimeTap: null,
            note: 'Se activa automáticamente 2h después de registrar una comida',
          ),
          const Divider(),

          // Presión mañana
          _ReminderTile(
            emoji: '🫀',
            title: 'Presión arterial — mañana',
            subtitle: 'Registro matutino',
            enabled: _presionManana,
            time: _horaBPManana,
            onToggle: (v) => setState(() => _presionManana = v),
            onTimeTap: () => _pickTime(
              _horaBPManana,
              (t) => setState(() => _horaBPManana = t),
            ),
          ),
          const Divider(),

          // Presión tarde
          _ReminderTile(
            emoji: '🫀',
            title: 'Presión arterial — tarde',
            subtitle: 'Registro vespertino',
            enabled: _presionTarde,
            time: _horaBPTarde,
            onToggle: (v) => setState(() => _presionTarde = v),
            onTimeTap: () => _pickTime(
              _horaBPTarde,
              (t) => setState(() => _horaBPTarde = t),
            ),
          ),
          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: _saveAll,
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Guardar recordatorios'),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await ReminderService.cancelAll();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recordatorios desactivados')),
                );
              }
            },
            icon: const Icon(Icons.notifications_off_outlined),
            label: const Text('Desactivar todos'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
          ),
        ],
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.time,
    required this.onToggle,
    required this.onTimeTap,
    this.note,
  });

  final String         emoji;
  final String         title;
  final String         subtitle;
  final bool           enabled;
  final TimeOfDay?     time;
  final ValueChanged<bool> onToggle;
  final VoidCallback?  onTimeTap;
  final String?        note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(subtitle,
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              if (time != null && enabled && onTimeTap != null)
                TextButton(
                  onPressed: onTimeTap,
                  child: Text(
                    time!.format(context),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Switch(value: enabled, onChanged: onToggle),
            ],
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(left: 34, top: 2),
              child: Text(
                note!,
                style: TextStyle(
                    fontSize: 11, color: Colors.grey.shade400,
                    fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    );
  }
}