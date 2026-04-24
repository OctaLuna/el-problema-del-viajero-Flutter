import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/ui_provider.dart';
import '../../providers/graph_provider.dart';
import '../../providers/simulator_provider.dart';
import '../ui/app_button.dart';
import '../ui/app_slider.dart';

class Sidebar extends ConsumerWidget {
  const Sidebar({super.key, required this.isSimulator});

  final bool isSimulator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 220,
      color: AppColors.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const Divider(color: AppColors.sidebarBorder, height: 1),
          _buildNavTabs(context, ref),
          const Divider(color: AppColors.sidebarBorder, height: 1),
          Expanded(
            child: isSimulator
                ? _SimulatorControls()
                : _EditorControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.welcomeAccent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'T',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TSP Visualizer',
                style: TextStyle(
                  color: AppColors.sidebarText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Problema del viajante',
                style: TextStyle(
                  color: AppColors.sidebarMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavTabs(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: [
          _NavItem(
            icon: Icons.device_hub_rounded,
            label: 'Editor',
            isActive: !isSimulator,
            onTap: () => context.go('/editor'),
          ),
          const SizedBox(height: 4),
          _NavItem(
            icon: Icons.route_rounded,
            label: 'Simulador TSP',
            isActive: isSimulator,
            onTap: () => context.go('/simulator'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.sidebarActive : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive
                    ? AppColors.sidebarText
                    : AppColors.sidebarMuted,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? AppColors.sidebarText
                      : AppColors.sidebarMuted,
                  fontSize: 13,
                  fontWeight:
                      isActive ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Editor Controls ─────────────────────────────────────────────────────────

class _EditorControls extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(editorModeProvider);
    final graphState = ref.watch(graphProvider);
    final notifier = ref.read(graphProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('HERRAMIENTAS'),
          const SizedBox(height: 8),
          _ModeButton(
            icon: Icons.mouse_rounded,
            label: 'Seleccionar',
            mode: EditorMode.select,
            currentMode: mode,
            onTap: () =>
                ref.read(editorModeProvider.notifier).state = EditorMode.select,
          ),
          const SizedBox(height: 4),
          _ModeButton(
            icon: Icons.add_circle_outline_rounded,
            label: 'Agregar nodo',
            mode: EditorMode.addNode,
            currentMode: mode,
            onTap: () => ref.read(editorModeProvider.notifier).state =
                EditorMode.addNode,
          ),
          const SizedBox(height: 4),
          _ModeButton(
            icon: Icons.linear_scale_rounded,
            label: 'Agregar arista',
            mode: EditorMode.addEdge,
            currentMode: mode,
            onTap: () => ref.read(editorModeProvider.notifier).state =
                EditorMode.addEdge,
          ),
          const SizedBox(height: 20),
          _sectionLabel('INFORMACIÓN'),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Nodos',
            value: '${graphState.nodes.length}',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            label: 'Aristas',
            value: '${graphState.edges.length}',
          ),
          const SizedBox(height: 20),
          _sectionLabel('ACCIONES'),
          const SizedBox(height: 8),
          AppButton(
            label: 'Eliminar todo',
            variant: AppButtonVariant.danger,
            icon: Icons.delete_sweep_rounded,
            fullWidth: true,
            onPressed: graphState.nodes.isEmpty
                ? null
                : () => _confirmClear(context, notifier),
          ),
          const SizedBox(height: 20),
          _sectionLabel('AYUDA'),
          const SizedBox(height: 8),
          _HelpItem(text: 'Doble clic en canvas → crear nodo'),
          _HelpItem(text: 'Arrastrar nodo → mover'),
          _HelpItem(text: 'Modo arista → clic en 2 nodos'),
          _HelpItem(text: 'Arrastrar handle → curvar arista'),
          _HelpItem(text: 'Clic en peso → editar distancia'),
          _HelpItem(text: 'Clic derecho → opciones'),
        ],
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
        title: const Text(
          '¿Eliminar todo?',
          style: TextStyle(color: AppColors.sidebarText),
        ),
        content: const Text(
          'Se eliminarán todos los nodos y aristas.',
          style: TextStyle(color: AppColors.sidebarMuted),
        ),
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

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.label,
    required this.mode,
    required this.currentMode,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final EditorMode mode;
  final EditorMode currentMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = mode == currentMode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.sidebarActive : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isActive
                ? Border.all(color: AppColors.sidebarBorder)
                : null,
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 15,
                  color: isActive
                      ? AppColors.sidebarText
                      : AppColors.sidebarMuted),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? AppColors.sidebarText
                      : AppColors.sidebarMuted,
                  fontSize: 12,
                  fontWeight:
                      isActive ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Simulator Controls ───────────────────────────────────────────────────────

class _SimulatorControls extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sim = ref.watch(simulatorProvider);
    final notifier = ref.read(simulatorProvider.notifier);

    final isRunning = sim.status == SimulationStatus.running;
    final isPaused = sim.status == SimulationStatus.paused;
    final isFinished = sim.status == SimulationStatus.finished;
    final isIdle = sim.status == SimulationStatus.idle;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('ALGORITMO'),
          const SizedBox(height: 8),
          _AlgoButton(
            label: 'Vecino más cercano',
            sublabel: 'O(n²)',
            algo: AlgorithmId.nearestNeighbor,
            current: sim.selectedAlgorithm,
            onTap: () => notifier.selectAlgorithm(AlgorithmId.nearestNeighbor),
          ),
          const SizedBox(height: 4),
          _AlgoButton(
            label: 'Fuerza bruta',
            sublabel: 'O(n!) · max 10',
            algo: AlgorithmId.bruteForce,
            current: sim.selectedAlgorithm,
            onTap: () => notifier.selectAlgorithm(AlgorithmId.bruteForce),
          ),
          const SizedBox(height: 4),
          _AlgoButton(
            label: '2-opt',
            sublabel: 'O(n²) por pasada',
            algo: AlgorithmId.twoOpt,
            current: sim.selectedAlgorithm,
            onTap: () => notifier.selectAlgorithm(AlgorithmId.twoOpt),
          ),
          const SizedBox(height: 20),
          _sectionLabel('CONTROLES'),
          const SizedBox(height: 8),
          if (isIdle || isFinished)
            AppButton(
              label: isFinished ? 'Reiniciar' : 'Iniciar',
              icon: isFinished ? Icons.refresh_rounded : Icons.play_arrow_rounded,
              fullWidth: true,
              onPressed: isFinished ? notifier.reset : notifier.start,
            ),
          if (isRunning) ...[
            AppButton(
              label: 'Pausar',
              icon: Icons.pause_rounded,
              variant: AppButtonVariant.secondary,
              fullWidth: true,
              onPressed: notifier.pause,
            ),
            const SizedBox(height: 6),
            AppButton(
              label: 'Reiniciar',
              icon: Icons.stop_rounded,
              variant: AppButtonVariant.danger,
              fullWidth: true,
              onPressed: notifier.reset,
            ),
          ],
          if (isPaused) ...[
            AppButton(
              label: 'Continuar',
              icon: Icons.play_arrow_rounded,
              fullWidth: true,
              onPressed: notifier.resume,
            ),
            const SizedBox(height: 6),
            AppButton(
              label: 'Reiniciar',
              icon: Icons.stop_rounded,
              variant: AppButtonVariant.danger,
              fullWidth: true,
              onPressed: notifier.reset,
            ),
          ],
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
          _sectionLabel('ESTADÍSTICAS'),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Estado',
            value: _statusLabel(sim.status),
          ),
          const SizedBox(height: 4),
          _InfoRow(
            label: 'Pasos',
            value: '${sim.stepCount}',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            label: 'Mejor distancia',
            value: sim.bestDistance == double.infinity
                ? '—'
                : sim.bestDistance.toStringAsFixed(1),
          ),
          if (sim.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.sidebarHover,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.sidebarBorder),
              ),
              child: Text(
                sim.description,
                style: const TextStyle(
                  color: AppColors.sidebarMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _statusLabel(SimulationStatus s) {
    switch (s) {
      case SimulationStatus.idle:
        return 'Inactivo';
      case SimulationStatus.running:
        return 'Ejecutando';
      case SimulationStatus.paused:
        return 'Pausado';
      case SimulationStatus.finished:
        return 'Completado';
    }
  }
}

class _AlgoButton extends StatelessWidget {
  const _AlgoButton({
    required this.label,
    required this.sublabel,
    required this.algo,
    required this.current,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final AlgorithmId algo;
  final AlgorithmId current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = algo == current;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.sidebarActive : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  isActive ? AppColors.sidebarBorder : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? AppColors.welcomeAccent
                      : AppColors.sidebarBorder,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isActive
                            ? AppColors.sidebarText
                            : AppColors.sidebarMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      sublabel,
                      style: const TextStyle(
                        color: AppColors.sidebarMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared helpers ───────────────────────────────────────────────────────────

Widget _sectionLabel(String text) => Text(
      text,
      style: const TextStyle(
        color: AppColors.sidebarMuted,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.sidebarMuted, fontSize: 12)),
        Text(value,
            style: const TextStyle(
                color: AppColors.sidebarText,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 4, color: AppColors.sidebarMuted),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  color: AppColors.sidebarMuted, fontSize: 11, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
