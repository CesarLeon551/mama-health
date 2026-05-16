import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/domain/models/health_alert.dart';
import 'package:mama_health/domain/models/traffic_light_status.dart';
import 'dashboard_notifier.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    // Mostrar alerta crítica como SnackBar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final critical = state.alerts
          .where((a) => a.severity == AlertSeverity.critical)
          .firstOrNull;
      if (critical != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(critical.message),
            backgroundColor: Colors.red.shade800,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.userName.isNotEmpty ? 'Hola, ${state.userName} 👋' : 'MamaHealth',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(glucoseStreamProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Semana de embarazo
            if (state.pregnancyWeek > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Semana ${state.pregnancyWeek} de embarazo 🤱',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),

            // Semáforo
            _TrafficLightCard(status: state.trafficLight),
            const SizedBox(height: 16),

            // Últimas lecturas
            Row(
              children: [
                Expanded(
                  child: _ReadingCard(
                    icon: '💉',
                    title: 'Última Glucosa',
                    value: state.latestGlucose ?? '--',
                    onTap: () => context.push('/glucose/add'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ReadingCard(
                    icon: '🫀',
                    title: 'Última Presión',
                    value: state.latestBP ?? '--',
                    onTap: () => context.push('/bloodpressure/add'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Alertas
            if (state.alerts.isNotEmpty) ...[
              Text(
                'Alertas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...state.alerts.take(3).map((a) => _AlertTile(alert: a)),
              const SizedBox(height: 16),
            ],

            // Botones de acción
            _ActionButton(
              label: 'Registrar Glucosa',
              icon: Icons.add_circle_outline,
              onTap: () => context.push('/glucose/add'),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              label: 'Registrar Presión Arterial',
              icon: Icons.favorite_border,
              onTap: () => context.push('/bloodpressure/add'),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              label: 'Ver Historial',
              icon: Icons.history,
              outlined: true,
              onTap: () => context.push('/history'),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              label: 'Ver Gráficas',
              icon: Icons.show_chart,
              outlined: true,
              onTap: () => context.push('/charts'),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              label: 'Exportar Reporte PDF',
              icon: Icons.picture_as_pdf,
              outlined: true,
              onTap: () => context.push('/export'),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets locales ──────────────────────────────────────────────────────────

class _TrafficLightCard extends StatelessWidget {
  const _TrafficLightCard({required this.status});
  final TrafficLightStatus status;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: status.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(status.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(width: 16),
            Text(
              status.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$icon $title',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});
  final HealthAlert alert;

  @override
  Widget build(BuildContext context) {
    final color = switch (alert.severity) {
      AlertSeverity.critical => Colors.red.shade100,
      AlertSeverity.danger   => Colors.orange.shade100,
      AlertSeverity.warning  => Colors.yellow.shade100,
      AlertSeverity.info     => Colors.blue.shade50,
    };
    final iconColor = switch (alert.severity) {
      AlertSeverity.critical => Colors.red,
      AlertSeverity.danger   => Colors.orange,
      AlertSeverity.warning  => Colors.amber.shade700,
      AlertSeverity.info     => Colors.blue,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.warning_amber_rounded, color: iconColor),
        title: Text(alert.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(alert.message),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
        ),
      );
    }
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
    );
  }
}