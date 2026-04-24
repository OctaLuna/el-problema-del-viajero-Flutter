import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/graph_provider.dart';
import '../../providers/simulator_provider.dart';
import '../../providers/ui_provider.dart';
import '../ui/app_button.dart';
import '../ui/app_slider.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.isSimulator,
  });

  final Widget child;
  final bool isSimulator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(context, ref),
      body: child,
      bottomNavigationBar: _BottomNav(isSimulator: isSimulator),
      floatingActionButton:
          isSimulator ? _SimFab() : _EditorFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, WidgetRef ref) {
    if (isSimulator) {
      return _SimulatorAppBar();
    }
    return _EditorAppBar();
  }
}

// ─── Editor AppBar ────────────────────────────────────────────────────────────

class _EditorAppBar extends ConsumerWidget
    implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(editorModeProvider);
    final graphState = ref.watch(graphProvider);
    final notifier = ref.read(graphProvider.notifier);

    return AppBar(
      backgroundColor: AppColors.sidebarBg,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.welcomeAccent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Center(
              child: Text('T',
                  style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14)),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Editor de Grafos',
            style: TextStyle(
              color: AppColors.sidebarText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      actions: [
        // Mode chip
        _ModeChip(mode: mode),
        const SizedBox(width: 4),
        // Clear all
        if (graphState.nodes.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded,
                color: AppColors.btnDanger, size: 22),
            onPressed: () => _confirmClear(context, notifier),
            tooltip: 'Eliminar todo',
          ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.sidebarBorder),
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, GraphNotifier notifier) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.sidebarBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.sidebarBorder),
        ),
        title: const Text('¿Eliminar todo?',
            style: TextStyle(color: AppColors.sidebarText)),
        content: const Text('Se eliminarán todos los nodos y aristas.',
            style: TextStyle(color: AppColors.sidebarMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar',
                style: TextStyle(color: AppColors.sidebarMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar',
                style: TextStyle(color: AppColors.btnDanger)),
          ),
        ],
      ),
    );
    if (confirm == true) notifier.clearGraph();
  }
}

class _ModeChip extends ConsumerWidget {
  const _ModeChip({required this.mode});
  final EditorMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (label, color) = switch (mode) {
      EditorMode.select => ('Seleccionar', AppColors.sidebarMuted),
      EditorMode.addNode => ('+ Nodo', AppColors.welcomeAccent),
      EditorMode.addEdge => ('+ Arista', AppColors.nodeActive),
    };
    return GestureDetector(
      onTap: () => _showModeSheet(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showModeSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.sidebarBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditorToolsSheet(),
    );
  }
}

// ─── Simulator AppBar ─────────────────────────────────────────────────────────

class _SimulatorAppBar extends ConsumerWidget
    implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sim = ref.watch(simulatorProvider);

    final statusColor = switch (sim.status) {
      SimulationStatus.running => AppColors.nodeVisited,
      SimulationStatus.paused => AppColors.nodeActive,
      SimulationStatus.finished => AppColors.welcomeAccent,
      SimulationStatus.idle => AppColors.sidebarMuted,
    };

    return AppBar(
      backgroundColor: AppColors.sidebarBg,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.welcomeAccent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Center(
              child: Icon(Icons.route_rounded, color: AppColors.white, size: 16),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Simulador TSP',
            style: TextStyle(
              color: AppColors.sidebarText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      actions: [
        if (sim.bestDistance != double.infinity)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: Text(
                sim.bestDistance.toStringAsFixed(0),
                style: const TextStyle(
                  color: AppColors.edgeBest,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.4)),
          ),
          child: Text(
            _statusLabel(sim.status),
            style: TextStyle(
                color: statusColor, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.sidebarBorder),
      ),
    );
  }

  String _statusLabel(SimulationStatus s) => switch (s) {
        SimulationStatus.idle => 'Inactivo',
        SimulationStatus.running => 'Ejecutando',
        SimulationStatus.paused => 'Pausado',
        SimulationStatus.finished => 'Completado',
      };
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.isSimulator});
  final bool isSimulator;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(top: BorderSide(color: AppColors.sidebarBorder, width: 1)),
      ),
      child: NavigationBar(
        backgroundColor: AppColors.sidebarBg,
        indicatorColor: AppColors.sidebarActive,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        selectedIndex: isSimulator ? 1 : 0,
        onDestinationSelected: (i) {
          if (i == 0) context.go('/editor');
          if (i == 1) context.go('/simulator');
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.device_hub_outlined, color: AppColors.sidebarMuted),
            selectedIcon:
                Icon(Icons.device_hub_rounded, color: AppColors.sidebarText),
            label: 'Editor',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined, color: AppColors.sidebarMuted),
            selectedIcon:
                Icon(Icons.route_rounded, color: AppColors.sidebarText),
            label: 'Simulador',
          ),
        ],
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}

// ─── Editor FAB (Speed Dial) ──────────────────────────────────────────────────

class _EditorFab extends ConsumerStatefulWidget {
  @override
  ConsumerState<_EditorFab> createState() => _EditorFabState();
}

class _EditorFabState extends ConsumerState<_EditorFab>
    with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _ctrl;
  late final Animation<double> _expand;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 220));
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(editorModeProvider);
    final modeNotifier = ref.read(editorModeProvider.notifier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Sub-buttons
        ScaleTransition(
          scale: _expand,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _FabOption(
                icon: Icons.linear_scale_rounded,
                label: 'Arista',
                isActive: mode == EditorMode.addEdge,
                color: AppColors.nodeActive,
                onTap: () {
                  modeNotifier.state = EditorMode.addEdge;
                  _toggle();
                },
              ),
              const SizedBox(height: 10),
              _FabOption(
                icon: Icons.add_circle_outline_rounded,
                label: 'Nodo',
                isActive: mode == EditorMode.addNode,
                color: AppColors.welcomeAccent,
                onTap: () {
                  modeNotifier.state = EditorMode.addNode;
                  _toggle();
                },
              ),
              const SizedBox(height: 10),
              _FabOption(
                icon: Icons.mouse_rounded,
                label: 'Seleccionar',
                isActive: mode == EditorMode.select,
                color: AppColors.sidebarMuted,
                onTap: () {
                  modeNotifier.state = EditorMode.select;
                  _toggle();
                },
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
        // Main FAB
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: AppColors.sidebarBg,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.sidebarBorder),
          ),
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: const Duration(milliseconds: 220),
            child: Icon(
              _open ? Icons.close_rounded : Icons.tune_rounded,
              color: AppColors.sidebarText,
            ),
          ),
        ),
      ],
    );
  }
}

class _FabOption extends StatelessWidget {
  const _FabOption({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.sidebarBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? color : AppColors.sidebarBorder,
              ),
            ),
            child: Text(label,
                style: TextStyle(
                    color: isActive ? color : AppColors.sidebarMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isActive
                  ? color.withValues(alpha: 0.15)
                  : AppColors.sidebarHover,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isActive ? color : AppColors.sidebarBorder),
            ),
            child: Icon(icon, color: isActive ? color : AppColors.sidebarMuted,
                size: 18),
          ),
        ],
      ),
    );
  }
}

// ─── Simulator FAB ────────────────────────────────────────────────────────────

class _SimFab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sim = ref.watch(simulatorProvider);
    final notifier = ref.read(simulatorProvider.notifier);

    final isRunning = sim.status == SimulationStatus.running;
    final isPaused = sim.status == SimulationStatus.paused;
    final isFinished = sim.status == SimulationStatus.finished;
    final isIdle = sim.status == SimulationStatus.idle;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Controls sheet button
        FloatingActionButton.small(
          heroTag: 'sim_settings',
          onPressed: () => _showSimSheet(context, ref),
          backgroundColor: AppColors.sidebarBg,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.sidebarBorder),
          ),
          child: const Icon(Icons.settings_rounded,
              color: AppColors.sidebarText, size: 18),
        ),
        const SizedBox(height: 10),
        // Main play/pause/restart
        FloatingActionButton(
          heroTag: 'sim_main',
          onPressed: () {
            if (isIdle) {
              notifier.start();
            } else if (isRunning) {
              notifier.pause();
            } else if (isPaused) {
              notifier.resume();
            } else if (isFinished) {
              notifier.reset();
            }
          },
          backgroundColor: isFinished
              ? AppColors.sidebarHover
              : AppColors.welcomeAccent,
          elevation: 4,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: Icon(
            isRunning
                ? Icons.pause_rounded
                : isFinished
                    ? Icons.refresh_rounded
                    : Icons.play_arrow_rounded,
            color: AppColors.white,
            size: 26,
          ),
        ),
      ],
    );
  }

  void _showSimSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.sidebarBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SimulatorSheet(),
    );
  }
}

// ─── Editor Tools Bottom Sheet ────────────────────────────────────────────────

class _EditorToolsSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(editorModeProvider);
    final modeNotifier = ref.read(editorModeProvider.notifier);
    final graphState = ref.watch(graphProvider);
    final graphNotifier = ref.read(graphProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHandle(),
            const SizedBox(height: 16),
            _sheetLabel('HERRAMIENTAS'),
            const SizedBox(height: 12),
            Row(
              children: [
                _ToolTile(
                  icon: Icons.mouse_rounded,
                  label: 'Seleccionar',
                  isActive: mode == EditorMode.select,
                  onTap: () {
                    modeNotifier.state = EditorMode.select;
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 10),
                _ToolTile(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Nodo',
                  isActive: mode == EditorMode.addNode,
                  activeColor: AppColors.welcomeAccent,
                  onTap: () {
                    modeNotifier.state = EditorMode.addNode;
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 10),
                _ToolTile(
                  icon: Icons.linear_scale_rounded,
                  label: 'Arista',
                  isActive: mode == EditorMode.addEdge,
                  activeColor: AppColors.nodeActive,
                  onTap: () {
                    modeNotifier.state = EditorMode.addEdge;
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _sheetLabel('INFO'),
            const SizedBox(height: 8),
            Row(
              children: [
                _StatChip(
                    label: 'Nodos', value: '${graphState.nodes.length}'),
                const SizedBox(width: 8),
                _StatChip(
                    label: 'Aristas', value: '${graphState.edges.length}'),
              ],
            ),
            const SizedBox(height: 20),
            if (graphState.nodes.isNotEmpty)
              AppButton(
                label: 'Eliminar todo',
                variant: AppButtonVariant.danger,
                icon: Icons.delete_sweep_rounded,
                fullWidth: true,
                onPressed: () async {
                  Navigator.pop(context);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.sidebarBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.sidebarBorder),
                      ),
                      title: const Text('¿Eliminar todo?',
                          style:
                              TextStyle(color: AppColors.sidebarText)),
                      content: const Text(
                          'Se eliminarán todos los nodos y aristas.',
                          style:
                              TextStyle(color: AppColors.sidebarMuted)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancelar',
                              style: TextStyle(
                                  color: AppColors.sidebarMuted)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Eliminar',
                              style:
                                  TextStyle(color: AppColors.btnDanger)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) graphNotifier.clearGraph();
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Simulator Bottom Sheet ───────────────────────────────────────────────────

class _SimulatorSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sim = ref.watch(simulatorProvider);
    final notifier = ref.read(simulatorProvider.notifier);
    final graphNotifier = ref.read(graphProvider.notifier);
    final graphState = ref.watch(graphProvider);
    final isRunning = sim.status == SimulationStatus.running;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHandle(),
            const SizedBox(height: 16),
            // TSP info banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.welcomeAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.welcomeAccent.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.welcomeAccent, size: 15),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'El viajante parte de un nodo, visita todos los demás exactamente una vez y regresa al origen por el camino más corto.',
                      style: TextStyle(
                          color: AppColors.sidebarMuted,
                          fontSize: 11,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Complete graph button
            if (graphState.nodes.length >= 2)
              AppButton(
                label: 'Completar grafo',
                icon: Icons.hub_rounded,
                variant: AppButtonVariant.secondary,
                fullWidth: true,
                onPressed: isRunning
                    ? null
                    : () {
                        graphNotifier.completeGraph();
                        Navigator.pop(context);
                      },
              ),
            if (graphState.nodes.length >= 2) const SizedBox(height: 16),
            _sheetLabel('ALGORITMO'),
            const SizedBox(height: 12),
            _AlgoRow(
              selected: sim.selectedAlgorithm,
              onSelect: (id) => notifier.selectAlgorithm(id),
              isRunning: sim.status == SimulationStatus.running,
            ),
            const SizedBox(height: 20),
            AppSlider(
              label: 'Velocidad',
              valueLabel: '${sim.speedMultiplier.toStringAsFixed(2)}x',
              value: sim.speedMultiplier,
              min: 0.25,
              max: 4.0,
              onChanged: notifier.setSpeed,
            ),
            const SizedBox(height: 20),
            _sheetLabel('ESTADÍSTICAS'),
            const SizedBox(height: 8),
            Row(
              children: [
                _StatChip(label: 'Pasos', value: '${sim.stepCount}'),
                const SizedBox(width: 8),
                _StatChip(
                  label: 'Mejor dist.',
                  value: sim.bestDistance == double.infinity
                      ? '—'
                      : sim.bestDistance.toStringAsFixed(0),
                  highlight: sim.bestDistance != double.infinity,
                ),
              ],
            ),
            if (sim.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.sidebarHover,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.sidebarBorder),
                ),
                child: Text(
                  sim.description,
                  style: const TextStyle(
                    color: AppColors.sidebarMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlgoRow extends StatelessWidget {
  const _AlgoRow({
    required this.selected,
    required this.onSelect,
    required this.isRunning,
  });

  final AlgorithmId selected;
  final ValueChanged<AlgorithmId> onSelect;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _AlgoChip(
            label: 'Vecino más cercano',
            sublabel: 'O(n²)',
            algo: AlgorithmId.nearestNeighbor,
            selected: selected,
            onTap: isRunning ? null : () => onSelect(AlgorithmId.nearestNeighbor),
          ),
          const SizedBox(width: 8),
          _AlgoChip(
            label: 'Fuerza bruta',
            sublabel: 'max 10 nodos',
            algo: AlgorithmId.bruteForce,
            selected: selected,
            onTap: isRunning ? null : () => onSelect(AlgorithmId.bruteForce),
          ),
          const SizedBox(width: 8),
          _AlgoChip(
            label: '2-opt',
            sublabel: 'O(n²)',
            algo: AlgorithmId.twoOpt,
            selected: selected,
            onTap: isRunning ? null : () => onSelect(AlgorithmId.twoOpt),
          ),
        ],
      ),
    );
  }
}

class _AlgoChip extends StatelessWidget {
  const _AlgoChip({
    required this.label,
    required this.sublabel,
    required this.algo,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final AlgorithmId algo;
  final AlgorithmId selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = algo == selected;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.welcomeAccent.withValues(alpha: 0.15)
              : AppColors.sidebarHover,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? AppColors.welcomeAccent
                : AppColors.sidebarBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                  color: isActive
                      ? AppColors.welcomeAccent
                      : AppColors.sidebarText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: 2),
            Text(sublabel,
                style: const TextStyle(
                    color: AppColors.sidebarMuted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

Widget _sheetHandle() => Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.sidebarBorder,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );

Widget _sheetLabel(String text) => Text(
      text,
      style: const TextStyle(
        color: AppColors.sidebarMuted,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.activeColor = AppColors.sidebarText,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: 0.12)
                : AppColors.sidebarHover,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? activeColor : AppColors.sidebarBorder,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: isActive ? activeColor : AppColors.sidebarMuted,
                  size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                    color: isActive ? activeColor : AppColors.sidebarMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip(
      {required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.edgeBest.withValues(alpha: 0.1)
            : AppColors.sidebarHover,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color:
              highlight ? AppColors.edgeBest : AppColors.sidebarBorder,
        ),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                color: highlight ? AppColors.edgeBest : AppColors.sidebarText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              )),
          Text(label,
              style: const TextStyle(
                  color: AppColors.sidebarMuted, fontSize: 10)),
        ],
      ),
    );
  }
}
