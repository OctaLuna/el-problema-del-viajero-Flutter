import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/algorithm_step.dart';
import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import '../algorithms/nearest_neighbor.dart';
import '../algorithms/brute_force.dart';
import '../algorithms/two_opt.dart';
import '../utils/graph_utils.dart';
import 'graph_provider.dart';

enum AlgorithmId { nearestNeighbor, bruteForce, twoOpt }

enum SimulationStatus { idle, running, paused, finished }

class SimulatorState {
  const SimulatorState({
    this.selectedAlgorithm = AlgorithmId.nearestNeighbor,
    this.status = SimulationStatus.idle,
    this.speedMultiplier = 1.0,
    this.currentStep,
    this.stepCount = 0,
    this.bestDistance = double.infinity,
    this.bestRoute = const [],
    this.description = '',
    this.activeNodeId,
    this.activeEdgeId,
    this.visitedNodes = const [],
  });

  final AlgorithmId selectedAlgorithm;
  final SimulationStatus status;
  final double speedMultiplier;
  final AlgorithmStep? currentStep;
  final int stepCount;
  final double bestDistance;
  final List<String> bestRoute;
  final String description;
  final String? activeNodeId;
  final String? activeEdgeId;
  final List<String> visitedNodes;

  Duration get stepDelay {
    final base = const Duration(milliseconds: 800);
    return Duration(
        milliseconds: (base.inMilliseconds / speedMultiplier).round());
  }

  SimulatorState copyWith({
    AlgorithmId? selectedAlgorithm,
    SimulationStatus? status,
    double? speedMultiplier,
    AlgorithmStep? Function()? currentStep,
    int? stepCount,
    double? bestDistance,
    List<String>? bestRoute,
    String? description,
    String? Function()? activeNodeId,
    String? Function()? activeEdgeId,
    List<String>? visitedNodes,
  }) {
    return SimulatorState(
      selectedAlgorithm: selectedAlgorithm ?? this.selectedAlgorithm,
      status: status ?? this.status,
      speedMultiplier: speedMultiplier ?? this.speedMultiplier,
      currentStep: currentStep != null ? currentStep() : this.currentStep,
      stepCount: stepCount ?? this.stepCount,
      bestDistance: bestDistance ?? this.bestDistance,
      bestRoute: bestRoute ?? this.bestRoute,
      description: description ?? this.description,
      activeNodeId: activeNodeId != null ? activeNodeId() : this.activeNodeId,
      activeEdgeId: activeEdgeId != null ? activeEdgeId() : this.activeEdgeId,
      visitedNodes: visitedNodes ?? this.visitedNodes,
    );
  }
}

class SimulatorNotifier extends StateNotifier<SimulatorState> {
  SimulatorNotifier(this._ref) : super(const SimulatorState());

  final Ref _ref;
  StreamSubscription<AlgorithmStep>? _subscription;

  void selectAlgorithm(AlgorithmId id) {
    if (state.status == SimulationStatus.running) return;
    state = state.copyWith(selectedAlgorithm: id);
  }

  void setSpeed(double multiplier) {
    state = state.copyWith(speedMultiplier: multiplier);
  }

  void start() {
    if (state.status == SimulationStatus.running) return;
    final graphState = _ref.read(graphProvider);
    final nodes = graphState.nodeList;
    final edges = graphState.edgeList;

    if (nodes.length < 2) return;

    final snapshot = buildAdjacencyMatrix(nodes, edges);
    final stream = _buildStream(
        state.selectedAlgorithm, nodes, edges, snapshot);

    _ref.read(graphProvider.notifier).clearSimulationState();

    _subscription = stream
        .asyncMap((step) async {
          await Future.delayed(state.stepDelay);
          return step;
        })
        .listen(
          _applyStep,
          onDone: () {
            state = state.copyWith(status: SimulationStatus.finished);
          },
        );

    state = state.copyWith(
      status: SimulationStatus.running,
      stepCount: 0,
      bestDistance: double.infinity,
      bestRoute: [],
      visitedNodes: [],
    );
  }

  void pause() {
    if (state.status != SimulationStatus.running) return;
    _subscription?.pause();
    state = state.copyWith(status: SimulationStatus.paused);
  }

  void resume() {
    if (state.status != SimulationStatus.paused) return;
    _subscription?.resume();
    state = state.copyWith(status: SimulationStatus.running);
  }

  void reset() {
    _subscription?.cancel();
    _subscription = null;
    _ref.read(graphProvider.notifier).clearSimulationState();
    state = const SimulatorState(
      selectedAlgorithm: AlgorithmId.nearestNeighbor,
    );
  }

  void _applyStep(AlgorithmStep step) {
    state = state.copyWith(
      currentStep: () => step,
      stepCount: state.stepCount + 1,
      bestDistance: step.bestDistance < state.bestDistance
          ? step.bestDistance
          : state.bestDistance,
      bestRoute: step.bestRoute.isNotEmpty ? step.bestRoute : state.bestRoute,
      description: step.description,
      activeNodeId: () => step.activeNodeId,
      activeEdgeId: () => step.activeEdgeId,
      visitedNodes: step.visitedNodes,
    );

    _ref.read(graphProvider.notifier).applySimulationStep(
          visitedNodes: step.visitedNodes,
          activeNodeId: step.activeNodeId,
          activeEdgeId: step.activeEdgeId,
          bestRoute: step.bestRoute,
        );
  }

  Stream<AlgorithmStep> _buildStream(
    AlgorithmId id,
    List<GraphNode> nodes,
    List<GraphEdge> edges,
    GraphSnapshot snapshot,
  ) {
    switch (id) {
      case AlgorithmId.nearestNeighbor:
        return nearestNeighborStream(nodes, edges, snapshot);
      case AlgorithmId.bruteForce:
        return bruteForceStream(nodes, edges, snapshot);
      case AlgorithmId.twoOpt:
        return twoOptStream(nodes, edges, snapshot);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final simulatorProvider =
    StateNotifierProvider<SimulatorNotifier, SimulatorState>(
  (ref) => SimulatorNotifier(ref),
);
