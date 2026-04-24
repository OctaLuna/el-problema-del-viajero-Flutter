import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _contentController;

  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _buttonsOpacity;
  late final Animation<Offset> _buttonsSlide;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0, 1, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );

    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );

    _buttonsOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );
    _buttonsSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _logoController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _contentController.forward();
      });
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.welcomeBg,
      body: Stack(
        children: [
          // Animated background dots
          const _BackgroundDecoration(),
          // Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    SlideTransition(
                      position: _logoSlide,
                      child: FadeTransition(
                        opacity: _logoOpacity,
                        child: const _LogoMark(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Title
                    SlideTransition(
                      position: _taglineSlide,
                      child: FadeTransition(
                        opacity: _taglineOpacity,
                        child: const Column(
                          children: [
                            Text(
                              'TSP Visualizer',
                              style: TextStyle(
                                color: AppColors.sidebarText,
                                fontSize: 42,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Visualiza y simula el Problema del Viajante.\nCrea grafos, ajusta rutas y observa\ncómo los algoritmos encuentran el camino óptimo.',
                              style: TextStyle(
                                color: AppColors.sidebarMuted,
                                fontSize: 15,
                                height: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Buttons
                    SlideTransition(
                      position: _buttonsSlide,
                      child: FadeTransition(
                        opacity: _buttonsOpacity,
                        child: Column(
                          children: [
                            _WelcomeButton(
                              label: 'Editor de Grafos',
                              sublabel:
                                  'Crea nodos, aristas y personaliza tu grafo',
                              icon: Icons.device_hub_rounded,
                              isPrimary: true,
                              onTap: () => context.go('/editor'),
                            ),
                            const SizedBox(height: 14),
                            _WelcomeButton(
                              label: 'Simular TSP',
                              sublabel:
                                  'Ejecuta algoritmos con animación en tiempo real',
                              icon: Icons.route_rounded,
                              isPrimary: false,
                              onTap: () => context.go('/simulator'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    FadeTransition(
                      opacity: _buttonsOpacity,
                      child: Text(
                        'Algoritmos: Vecino más cercano · Fuerza bruta · 2-opt',
                        style: TextStyle(
                          color: AppColors.sidebarMuted.withValues(alpha: 0.5),
                          fontSize: 11,
                          letterSpacing: 0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.welcomeAccent, Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.welcomeAccent.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.route_rounded,
          color: AppColors.white,
          size: 38,
        ),
      ),
    );
  }
}

class _WelcomeButton extends StatefulWidget {
  const _WelcomeButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  State<_WelcomeButton> createState() => _WelcomeButtonState();
}

class _WelcomeButtonState extends State<_WelcomeButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isPrimary
        ? (_hovering ? const Color(0xFF2563EB) : AppColors.welcomeAccent)
        : (_hovering ? AppColors.sidebarActive : AppColors.sidebarHover);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: widget.isPrimary
                ? null
                : Border.all(color: AppColors.sidebarBorder),
            boxShadow: widget.isPrimary && _hovering
                ? [
                    BoxShadow(
                      color: AppColors.welcomeAccent.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                color: widget.isPrimary
                    ? AppColors.white
                    : AppColors.sidebarText,
                size: 22,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: widget.isPrimary
                            ? AppColors.white
                            : AppColors.sidebarText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.sublabel,
                      style: TextStyle(
                        color: widget.isPrimary
                            ? AppColors.white.withValues(alpha: 0.75)
                            : AppColors.sidebarMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: widget.isPrimary
                    ? AppColors.white.withValues(alpha: 0.7)
                    : AppColors.sidebarMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackgroundDecoration extends StatelessWidget {
  const _BackgroundDecoration();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BgPainter(),
      size: Size.infinite,
    );
  }
}

class _BgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.sidebarBorder.withValues(alpha: 0.3);

    // Draw subtle grid
    const spacing = 60.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }

    // Glow blobs
    final glowPaint = Paint()
      ..color = AppColors.welcomeAccent.withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
    canvas.drawCircle(
        Offset(size.width * 0.2, size.height * 0.3), 250, glowPaint);
    canvas.drawCircle(
        Offset(size.width * 0.8, size.height * 0.7), 200, glowPaint);
  }

  @override
  bool shouldRepaint(_BgPainter old) => false;
}
