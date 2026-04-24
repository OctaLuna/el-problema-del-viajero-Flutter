enum StepType {
  visitNode,
  traverseEdge,
  updateBest,
  compareRoute,
  improve2opt,
  done,
}

class AlgorithmStep {
  const AlgorithmStep({
    required this.type,
    required this.visitedNodes,
    required this.bestRoute,
    required this.bestDistance,
    required this.currentDistance,
    required this.description,
    required this.iteration,
    this.activeNodeId,
    this.activeEdgeId,
    this.candidateRoute = const [],
  });

  final StepType type;
  final String? activeNodeId;
  final String? activeEdgeId;
  final List<String> visitedNodes;
  final List<String> bestRoute;
  final List<String> candidateRoute;
  final double bestDistance;
  final double currentDistance;
  final String description;
  final int iteration;

  static AlgorithmStep initial() => const AlgorithmStep(
        type: StepType.visitNode,
        visitedNodes: [],
        bestRoute: [],
        bestDistance: double.infinity,
        currentDistance: 0,
        description: '',
        iteration: 0,
      );
}
