import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../models/graph_node.dart';
import '../../models/graph_edge.dart';
import '../../providers/graph_provider.dart';
import '../../utils/geometry.dart';
import '../ui/node_rename_dialog.dart';

class EdgeLabelsOverlay extends ConsumerWidget {
  const EdgeLabelsOverlay({
    super.key,
    required this.nodes,
    required this.edges,
    this.isSimulatorMode = false,
  });

  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final bool isSimulatorMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodeMap = {for (final n in nodes) n.id: n};
    final notifier = ref.read(graphProvider.notifier);

    return Stack(
      children: [
        for (final edge in edges)
          _EdgeLabel(
            edge: edge,
            nodeMap: nodeMap,
            isSimulatorMode: isSimulatorMode,
            onEditWeight: (newWeight) {
              notifier.updateEdgeWeight(edge.id, newWeight);
            },
          ),
      ],
    );
  }
}

class _EdgeLabel extends StatelessWidget {
  const _EdgeLabel({
    required this.edge,
    required this.nodeMap,
    required this.isSimulatorMode,
    required this.onEditWeight,
  });

  final GraphEdge edge;
  final Map<String, GraphNode> nodeMap;
  final bool isSimulatorMode;
  final ValueChanged<double> onEditWeight;

  @override
  Widget build(BuildContext context) {
    final src = nodeMap[edge.sourceId];
    final tgt = nodeMap[edge.targetId];
    if (src == null || tgt == null) return const SizedBox.shrink();

    final labelPos = bezierMidpoint(src.offset, tgt.offset, edge.controlOffset);

    Color labelBg = AppColors.sidebarBg;
    Color labelText = AppColors.sidebarMuted;

    if (edge.isBestRoute) {
      labelBg = AppColors.edgeBest;
      labelText = AppColors.white;
    } else if (edge.isHighlighted) {
      labelBg = AppColors.edgeHighlighted;
      labelText = AppColors.white;
    }

    return Positioned(
      left: labelPos.dx - 22,
      top: labelPos.dy - 11,
      child: GestureDetector(
        onTap: isSimulatorMode
            ? null
            : () async {
                final result = await showWeightDialog(context, edge.weight);
                if (result != null) {
                  final w = double.tryParse(result);
                  if (w != null && w > 0) onEditWeight(w);
                }
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: labelBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: edge.isBestRoute || edge.isHighlighted
                  ? Colors.transparent
                  : AppColors.sidebarBorder,
              width: 1,
            ),
          ),
          child: Text(
            edge.weight.toStringAsFixed(0),
            style: TextStyle(
              color: labelText,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
