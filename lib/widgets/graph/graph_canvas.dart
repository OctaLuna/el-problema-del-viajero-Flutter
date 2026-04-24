import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/graph_provider.dart';
import '../../providers/ui_provider.dart';
import '../../utils/geometry.dart';
import '../ui/node_rename_dialog.dart';
import 'graph_painter.dart';
import 'edge_labels_overlay.dart';

class GraphCanvas extends ConsumerStatefulWidget {
  const GraphCanvas({
    super.key,
    this.isSimulatorMode = false,
    this.travelerOffset,
    this.travelerEdgeId,
  });

  final bool isSimulatorMode;
  final Offset? travelerOffset;
  final String? travelerEdgeId;

  @override
  ConsumerState<GraphCanvas> createState() => _GraphCanvasState();
}

class _GraphCanvasState extends ConsumerState<GraphCanvas> {
  bool _isDraggingNode = false;
  bool _isDraggingControl = false;

  @override
  Widget build(BuildContext context) {
    final graphState = ref.watch(graphProvider);
    final mode = ref.watch(editorModeProvider);
    final notifier = ref.read(graphProvider.notifier);

    final cursor = _getCursor(mode, graphState);

    return MouseRegion(
      cursor: cursor,
      child: GestureDetector(
        onDoubleTapDown: widget.isSimulatorMode
            ? null
            : (details) => _onDoubleTap(details.localPosition, graphState, notifier, mode),
        onTapDown: widget.isSimulatorMode
            ? null
            : (details) => _onTap(details.localPosition, graphState, notifier, mode),
        onSecondaryTapDown: widget.isSimulatorMode
            ? null
            : (details) => _onRightClick(context, details.localPosition, graphState, notifier),
        onPanStart: widget.isSimulatorMode
            ? null
            : (details) => _onPanStart(details.localPosition, graphState, notifier),
        onPanUpdate: widget.isSimulatorMode
            ? null
            : (details) =>
                _onPanUpdate(details.localPosition, graphState, notifier),
        onPanEnd: widget.isSimulatorMode
            ? null
            : (details) => _onPanEnd(notifier),
        child: Container(
          color: AppColors.canvasBg,
          child: Stack(
            children: [
              // Grid background
              CustomPaint(
                painter: _GridPainter(),
                size: Size.infinite,
              ),
              // Main graph
              CustomPaint(
                painter: GraphPainter(
                  nodes: graphState.nodeList,
                  edges: graphState.edgeList,
                  pendingEdgeSourceId: graphState.pendingEdgeSourceId,
                  draggingControlEdgeId: graphState.draggingControlEdgeId,
                  showControlHandles: !widget.isSimulatorMode,
                  isSimulatorMode: widget.isSimulatorMode,
                  travelerOffset: widget.travelerOffset,
                  travelerEdgeId: widget.travelerEdgeId,
                ),
                child: Container(),
              ),
              // Edge weight labels
              EdgeLabelsOverlay(
                nodes: graphState.nodeList,
                edges: graphState.edgeList,
                isSimulatorMode: widget.isSimulatorMode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  MouseCursor _getCursor(EditorMode mode, GraphState graphState) {
    if (widget.isSimulatorMode) return SystemMouseCursors.basic;
    switch (mode) {
      case EditorMode.addNode:
        return SystemMouseCursors.precise;
      case EditorMode.addEdge:
        return SystemMouseCursors.click;
      case EditorMode.select:
        return graphState.draggingNodeId != null
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab;
    }
  }

  void _onDoubleTap(
    Offset pos,
    GraphState state,
    GraphNotifier notifier,
    EditorMode mode,
  ) {
    // Double tap on node → rename
    final nodeId = notifier.hitTestNode(pos);
    if (nodeId != null) {
      _renameNode(nodeId, state, notifier);
      return;
    }
    // Double tap on canvas → add node (regardless of mode, or if in addNode mode)
    notifier.addNode(pos.dx, pos.dy);
  }

  void _onTap(
    Offset pos,
    GraphState state,
    GraphNotifier notifier,
    EditorMode mode,
  ) {
    if (mode == EditorMode.addNode) {
      final nodeId = notifier.hitTestNode(pos);
      if (nodeId == null) {
        notifier.addNode(pos.dx, pos.dy);
      }
      return;
    }

    if (mode == EditorMode.addEdge) {
      final nodeId = notifier.hitTestNode(pos);
      if (nodeId == null) return;

      if (state.pendingEdgeSourceId == null) {
        notifier.setPendingEdgeSource(nodeId);
      } else if (state.pendingEdgeSourceId == nodeId) {
        notifier.setPendingEdgeSource(null);
      } else {
        notifier.addEdge(state.pendingEdgeSourceId!, nodeId);
        notifier.setPendingEdgeSource(null);
      }
      return;
    }

    // Select mode: clear pending on tap on canvas
    if (notifier.hitTestNode(pos) == null &&
        notifier.hitTestEdge(pos) == null) {
      notifier.setPendingEdgeSource(null);
    }
  }

  void _onRightClick(
    BuildContext context,
    Offset pos,
    GraphState state,
    GraphNotifier notifier,
  ) {
    final nodeId = notifier.hitTestNode(pos);
    if (nodeId != null) {
      _showNodeContextMenu(context, pos, nodeId, state, notifier);
      return;
    }
    final edgeId = notifier.hitTestEdge(pos);
    if (edgeId != null) {
      _showEdgeContextMenu(context, pos, edgeId, state, notifier);
    }
  }

  void _onPanStart(
    Offset pos,
    GraphState state,
    GraphNotifier notifier,
  ) {
    // Check if touching a control handle
    for (final edge in state.edgeList) {
      final handlePos = notifier.controlHandlePosition(edge.id);
      if (handlePos != null &&
          isNearPoint(pos, handlePos, radius: kControlHandleRadius + 6)) {
        notifier.setDraggingControlEdge(edge.id);
        _isDraggingControl = true;
        return;
      }
    }

    // Check if touching a node
    final nodeId = notifier.hitTestNode(pos);
    if (nodeId != null) {
      notifier.setDraggingNode(nodeId);
      _isDraggingNode = true;
      return;
    }
  }

  void _onPanUpdate(
    Offset pos,
    GraphState state,
    GraphNotifier notifier,
  ) {
    if (_isDraggingNode && state.draggingNodeId != null) {
      notifier.updateNodePosition(state.draggingNodeId!, pos.dx, pos.dy);
      return;
    }

    if (_isDraggingControl && state.draggingControlEdgeId != null) {
      final edgeId = state.draggingControlEdgeId!;
      final edge = state.edges[edgeId];
      if (edge == null) return;
      final src = state.nodes[edge.sourceId];
      final tgt = state.nodes[edge.targetId];
      if (src == null || tgt == null) return;

      final newOffset = reverseComputeOffset(src.offset, tgt.offset, pos);
      notifier.setControlOffset(edgeId, newOffset);
    }
  }

  void _onPanEnd(GraphNotifier notifier) {
    _isDraggingNode = false;
    _isDraggingControl = false;
    notifier.setDraggingNode(null);
    notifier.setDraggingControlEdge(null);
  }

  Future<void> _renameNode(
    String nodeId,
    GraphState state,
    GraphNotifier notifier,
  ) async {
    final node = state.nodes[nodeId];
    if (node == null) return;
    final newLabel = await showRenameDialog(context, node.label);
    if (newLabel != null) {
      notifier.renameNode(nodeId, newLabel);
    }
  }

  void _showNodeContextMenu(
    BuildContext context,
    Offset pos,
    String nodeId,
    GraphState state,
    GraphNotifier notifier,
  ) {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final globalPos = (context.findRenderObject() as RenderBox)
        .localToGlobal(pos, ancestor: overlay);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      color: AppColors.sidebarBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.sidebarBorder),
      ),
      items: [
        _menuItem('rename', Icons.edit_rounded, 'Renombrar'),
        _menuItem('delete', Icons.delete_rounded, 'Eliminar'),
      ],
    ).then((value) {
      if (value == 'rename') {
        _renameNode(nodeId, state, notifier);
      } else if (value == 'delete') {
        notifier.deleteNode(nodeId);
      }
    });
  }

  void _showEdgeContextMenu(
    BuildContext context,
    Offset pos,
    String edgeId,
    GraphState state,
    GraphNotifier notifier,
  ) {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final globalPos = (context.findRenderObject() as RenderBox)
        .localToGlobal(pos, ancestor: overlay);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      color: AppColors.sidebarBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.sidebarBorder),
      ),
      items: [
        _menuItem('weight', Icons.straighten_rounded, 'Editar distancia'),
        _menuItem('delete', Icons.delete_rounded, 'Eliminar arista'),
      ],
    ).then((value) async {
      if (!mounted) return;
      if (value == 'weight') {
        final edge = state.edges[edgeId];
        if (edge == null) return;
        final ctx = context;
        // ignore: use_build_context_synchronously
        final result = await showWeightDialog(ctx, edge.weight);
        if (result != null) {
          final w = double.tryParse(result);
          if (w != null && w > 0) notifier.updateEdgeWeight(edgeId, w);
        }
      } else if (value == 'delete') {
        notifier.deleteEdge(edgeId);
      }
    });
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.sidebarMuted),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.sidebarText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Grid Background ──────────────────────────────────────────────────────────

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const gridSpacing = 40.0;
    final paint = Paint()
      ..color = AppColors.canvasGrid
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
