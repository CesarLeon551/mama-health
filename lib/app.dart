import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/ui/onboarding/onboarding_setup_screen.dart';

import 'ui/dashboard/dashboard_screen.dart';
import 'ui/glucose/glucose_form_screen.dart';
import 'ui/blood_pressure/bp_form_screen.dart';
import 'ui/history/history_screen.dart';
import 'ui/charts/charts_screen.dart';
import 'ui/export/export_screen.dart';
import 'ui/profile/profile_screen.dart';
import 'ui/food/food_screen.dart';
import 'ui/onboarding/onboarding_screen.dart';
import 'ui/weight/weight_form_screen.dart';
import 'ui/reminders/reminders_screen.dart';

// ── Provider del router (necesita acceso a Riverpod para redirect) ────────────
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,

    // Redirigir a onboarding si no hay perfil creado
    redirect: (context, state) async {
      // Solo redirigir en la ruta raíz
      if (state.uri.path != '/') return null;
      final profile = ref.read(userProfileStreamProvider).valueOrNull;
      final hasProfile =
          await ref.read(profileRepositoryProvider).profileExists();
      if (!hasProfile) return '/onboarding';
      return null;
    },

    routes: [
      // ── Onboarding ────────────────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        // ✅ Nueva ruta para el formulario de setup inicial
        path: '/onboarding/setup',
        builder: (_, __) => const OnboardingSetupScreen(),
      ),

      // ── Shell con Bottom Nav ──────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          // Tab 0: Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const DashboardScreen(),
              ),
            ],
          ),

          // Tab 1: Registrar
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/register',
                builder: (_, __) => const RegisterMenuScreen(),
                routes: [
                  GoRoute(
                    path: 'glucose',
                    builder: (_, __) => const GlucoseFormScreen(),
                  ),
                  GoRoute(
                    path: 'bloodpressure',
                    builder: (_, __) => const BPFormScreen(),
                  ),
                  GoRoute(
                     path: 'weight',
                    builder: (_, __) => const WeightFormScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Tab 2: Historial
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (_, __) => const HistoryScreen(),
              ),
            ],
          ),

          // Tab 3: Gráficas
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/charts',
                builder: (_, __) => const ChartsScreen(),
              ),
            ],
          ),

          // Tab 4: Más opciones
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (_, __) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'food',
                    builder: (_, __) => const FoodScreen(),
                  ),
                  GoRoute(
                    path: 'reminders',
                    builder: (_, __) => const RemindersScreen(),
                  ),
                  GoRoute(
                    path: 'export',
                    builder: (_, __) => const ExportScreen(),
                  ),
                  GoRoute(
                    path: 'profile',
                    builder: (_, __) => const ProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// ── Shell principal con Bottom NavigationBar ──────────────────────────────────
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          // Volver a la raíz del branch al re-seleccionar
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Registrar',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Historial',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Gráficas',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_outlined),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'Más',
          ),
        ],
      ),
    );
  }
}

// ── Pantalla "Registrar" (menú de opciones) ───────────────────────────────────
class RegisterMenuScreen extends StatelessWidget {
  const RegisterMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RegisterOption(
            emoji: '💉',
            title: 'Glucosa',
            subtitle: 'Ayuno, postprandial, aleatoria',
            color: const Color(0xFFE91E63),
            onTap: () => context.push('/register/glucose'),
          ),
          const SizedBox(height: 12),
          _RegisterOption(
            emoji: '🫀',
            title: 'Presión Arterial',
            subtitle: 'Sistólica, diastólica y FC',
            color: const Color(0xFFF44336),
            onTap: () => context.push('/register/bloodpressure'),
          ),
          const SizedBox(height: 12),
          _RegisterOption(
            emoji: '⚖️',
            title: 'Peso',
            subtitle: 'Control de ganancia de peso',
            color: const Color(0xFF2196F3),
            onTap: () => context.push('/register/weight'),
          ),
          const SizedBox(height: 12),
          _RegisterOption(
            emoji: '🍽️',
            title: 'Alimentos',
            subtitle: 'Registro rápido de comidas',
            color: const Color(0xFF795548),
            onTap: () => context.push('/more/food'),
          ),
        ],
      ),
    );
  }
}

class _RegisterOption extends StatelessWidget {
  const _RegisterOption({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      );
}

// ── Pantalla "Más" ────────────────────────────────────────────────────────────
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Más opciones')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Registro de alimentos'),
            subtitle: const Text('Comidas de hoy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/food'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text('Exportar Reporte PDF'),
            subtitle: const Text('Formato médico profesional'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/export'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Mi Perfil'),
            subtitle: const Text('Nombre, semana de embarazo, médico'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/profile'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Recordatorios'),
            subtitle: const Text('Configura alertas diarias'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/reminders'), // ← activado
          ),
        ],
      ),
    );
  }
}

// ── MaterialApp ───────────────────────────────────────────────────────────────
class MamaHealthApp extends ConsumerWidget {
  const MamaHealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'MamaHealth',
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.nunitoTextTheme(),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: ThemeMode.system,
    );
  }
}
