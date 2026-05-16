import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_health/core/providers/providers.dart';

// ── Modelo de cada página del onboarding ─────────────────────────────────────
class _OnboardPage {
  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
}

const _pages = [
  _OnboardPage(
    emoji: '🤱',
    title: 'Bienvenida a\nMamaHealth',
    subtitle:
        'Tu compañera de salud durante el embarazo. '
        'Controla tu glucosa y presión arterial en un solo lugar.',
    color: Color(0xFFE91E63),
  ),
  _OnboardPage(
    emoji: '💉',
    title: 'Monitorea\ntu glucosa',
    subtitle:
        'Registra tus lecturas de glucosa en ayuno y postprandial. '
        'Recibe alertas inteligentes si los valores se salen de rango.',
    color: Color(0xFF9C27B0),
  ),
  _OnboardPage(
    emoji: '🫀',
    title: 'Controla tu\npresión arterial',
    subtitle:
        'Detecta a tiempo la hipertensión gestacional y preeclampsia. '
        'Tu historial siempre disponible, sin internet.',
    color: Color(0xFFF44336),
  ),
  _OnboardPage(
    emoji: '📄',
    title: 'Reportes para\ntu médico',
    subtitle:
        'Genera un PDF profesional con tus registros, promedios '
        'y observaciones automáticas para compartir en tu consulta.',
    color: Color(0xFF2196F3),
  ),
];

// ── Pantalla principal de Onboarding ─────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skip() {
    _pageCtrl.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          // ── Páginas ────────────────────────────────────────────────────
          PageView.builder(
            controller: _pageCtrl,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _OnboardPageView(page: _pages[i]),
          ),

          // ── Skip (solo en páginas que no son la última) ────────────────
          if (!isLast)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 20,
              child: TextButton(
                onPressed: _skip,
                child: const Text(
                  'Saltar',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            ),

          // ── Controles inferiores ───────────────────────────────────────
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 32,
            left: 24,
            right: 24,
            child: Column(
              children: [
                // Indicadores de página
                _PageIndicators(
                  count: _pages.length,
                  current: _currentPage,
                  color: _pages[_currentPage].color,
                ),
                const SizedBox(height: 28),

                // Botón de acción
                if (!isLast)
                  FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _pages[_currentPage].color,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Siguiente',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  )
                else
                  // Último slide → ir a crear perfil
                  _SetupButton(accentColor: _pages[_currentPage].color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Página individual ─────────────────────────────────────────────────────────
class _OnboardPageView extends StatelessWidget {
  const _OnboardPageView({required this.page});
  final _OnboardPage page;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            page.color,
            page.color.withOpacity(0.75),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // Emoji hero con sombra suave
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    page.emoji,
                    style: const TextStyle(fontSize: 72),
                  ),
                ),
              ),
              const Spacer(),

              // Título
              Text(
                page.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 18),

              // Subtítulo
              Text(
                page.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 15,
                  height: 1.55,
                ),
              ),

              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Indicadores de página ─────────────────────────────────────────────────────
class _PageIndicators extends StatelessWidget {
  const _PageIndicators({
    required this.count,
    required this.current,
    required this.color,
  });
  final int count;
  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.white38,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ── Botón final → Crear perfil ────────────────────────────────────────────────
class _SetupButton extends ConsumerStatefulWidget {
  const _SetupButton({required this.accentColor});
  final Color accentColor;

  @override
  ConsumerState<_SetupButton> createState() => _SetupButtonState();
}

class _SetupButtonState extends ConsumerState<_SetupButton> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _isLoading ? null : _goToSetup,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: widget.accentColor,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: _isLoading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: widget.accentColor,
              ),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Comenzar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.check_circle_outline_rounded),
              ],
            ),
    );
  }

  Future<void> _goToSetup() async {
    setState(() => _isLoading = true);
    // Pequeña pausa para feedback visual
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) context.go('/onboarding/setup');
  }
}