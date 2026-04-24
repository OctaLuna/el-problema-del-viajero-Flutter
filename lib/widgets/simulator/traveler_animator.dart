import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/algorithm_step.dart';
import '../../providers/graph_provider.dart';
import '../../providers/simulator_provider.dart';
import '../../utils/geometry.dart';
import '../graph/graph_canvas.dart';

class SimulatorCanvas extends ConsumerStatefulWidget {
  const SimulatorCanvas({super.key});

  @override
  ConsumerState<SimulatorCanvas> createState() => _SimulatorCanvasState();
}

class _SimulatorCanvasState extends ConsumerState<SimulatorCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progress;

  Offset? _travelerOffset;
  String? _activeEdgeId;

  Offset? _pathSrc;
  Offset? _pathCp;
  Offset? _pathTgt;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    )..addListener(_updateTravelerPosition);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateTravelerPosition() {
    if (_pathSrc == null || _pathCp == null || _pathTgt == null) return;
    final pos = quadraticBezierPoint(
        _pathSrc!, _pathCp!, _pathTgt!, _progress.value);
    setState(() => _travelerOffset = pos);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SimulatorState>(simulatorProvider, (prev, next) {
      final step = next.currentStep;

      // Reset on null (simulation cleared)
      if (step == null) {
        _controller.stop();
        setState(() {
          _travelerOffset = null;
          _activeEdgeId = null;
          _pathSrc = _pathCp = _pathTgt = null;
        });
        return;
      }

      switch (step.type) {
        case StepType.traverseEdge:
          if (step.activeEdgeId != null) {
            // Pass fromNodeId so we animate in the correct direction
            _startTraverseAnimation(
              edgeId: step.activeEdgeId!,
              fromNodeId: step.activeNodeId,
            );
          }
        case StepType.visitNode:
          if (step.activeNodeId != null) {
            _snapToNode(step.activeNodeId!);
          }
        case StepType.done:
          // Snap to the origin node to complete the circuit
          if (step.activeNodeId != null) {
            _snapToNode(step.activeNodeId!);
          }
        case StepType.updateBest:
        case StepType.compareRoute:
        case StepType.improve2opt:
          // No traveler movement for evaluation steps
          break;
      }
    });

    return GraphCanvas(
      isSimulatorMode: true,
      travelerOffset: _travelerOffset,
      travelerEdgeId: _activeEdgeId,
    );
  }

  /// Starts the bezier animation in the correct direction.
  ///
  /// [fromNodeId] tells us which end of the edge is the origin of the traversal.
  /// The edge may be stored as A→B in the graph but traversed as B→A by the
  /// algorithm. Without this, the dot would jump to the wrong end and animate
  /// backwards.
  void _startTraverseAnimation({
    required String edgeId,
    String? fromNodeId,
  }) {
    final graphState = ref.read(graphProvider);
    final edge = graphState.edges[edgeId];
    if (edge == null) return;

    final nodeA = graphState.nodes[edge.sourceId];
    final nodeB = graphState.nodes[edge.targetId];
    if (nodeA == null || nodeB == null) return;

    // Determine traversal direction: from → to
    // If fromNodeId matches the stored target, the traversal is reversed.
    final bool reversed =
        fromNodeId != null && fromNodeId == edge.targetId;

    final Offset srcPos = reversed ? nodeB.offset : nodeA.offset;
    final Offset tgtPos = reversed ? nodeA.offset : nodeB.offset;

    // Negate controlOffset when reversed so the bezier arc looks identical
    // (computeControlPoint(B, A, -offset) == computeControlPoint(A, B, offset))
    final double offset =
        reversed ? -edge.controlOffset : edge.controlOffset;

    final cp = computeControlPoint(srcPos, tgtPos, offset);

    // Stop any in-progress animation before starting a new one
    _controller.stop();

    _pathSrc = srcPos;
    _pathCp = cp;
    _pathTgt = tgtPos;
    _activeEdgeId = edgeId;

    final stepDelay =
        ref.read(simulatorProvider).stepDelay.inMilliseconds;
    _controller.duration = Duration(
      milliseconds: (stepDelay * 0.85).round().clamp(120, 2000),
    );

    // Put the dot at the start of this edge immediately (no jump)
    setState(() => _travelerOffset = srcPos);

    _controller.forward(from: 0);
  }

  void _snapToNode(String nodeId) {
    _controller.stop();
    final node = ref.read(graphProvider).nodes[nodeId];
    if (node == null) return;
    setState(() {
      _travelerOffset = node.offset;
      _activeEdgeId = null;
      _pathSrc = _pathCp = _pathTgt = null;
    });
  }
}
