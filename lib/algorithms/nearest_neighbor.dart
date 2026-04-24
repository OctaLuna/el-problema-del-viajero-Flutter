import '../models/algorithm_step.dart';
import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import '../utils/graph_utils.dart';

Stream<AlgorithmStep> nearestNeighborStream(
  List<GraphNode> nodes,
  List<GraphEdge> edges,
  GraphSnapshot snapshot,
) async* {
  if (nodes.isEmpty) return;
  final matrix = snapshot.matrix;
  final nodeOrder = snapshot.nodeOrder;
  final n = nodes.length;
  final visited = <int>{};
  final route = <int>[0];
  visited.add(0);
  double totalDistance = 0;
  int iteration = 0;

  yield AlgorithmStep(
    type: StepType.visitNode,
    activeNodeId: nodeOrder[0].id,
    visitedNodes: [nodeOrder[0].id],
    bestRoute: const [],
    bestDistance: double.infinity,
    currentDistance: 0,
    description: 'Iniciando en nodo ${nodes[0].label}',
    iteration: iteration++,
  );

  while (visited.length < n) {
    final current = route.last;
    int nearest = -1;
    double nearestDist = double.infinity;

    for (int i = 0; i < n; i++) {
      if (!visited.contains(i) && matrix[current][i] < nearestDist) {
        nearest = i;
        nearestDist = matrix[current][i];
      }
    }

    if (nearest == -1) break;

    final edgeId = findEdgeId(
      nodeOrder[current].id,
      nodeOrder[nearest].id,
      edges,
    );

    yield AlgorithmStep(
      type: StepType.traverseEdge,
      activeNodeId: nodeOrder[current].id,
      activeEdgeId: edgeId,
      visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
      bestRoute: const [],
      bestDistance: double.infinity,
      currentDistance: totalDistance,
      description:
          'Moviéndose de ${nodes[current].label} → ${nodes[nearest].label} (dist: ${nearestDist.toStringAsFixed(1)})',
      iteration: iteration++,
    );

    route.add(nearest);
    visited.add(nearest);
    totalDistance += nearestDist;

    yield AlgorithmStep(
      type: StepType.visitNode,
      activeNodeId: nodeOrder[nearest].id,
      visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
      bestRoute: const [],
      bestDistance: double.infinity,
      currentDistance: totalDistance,
      description: 'Llegó a ${nodes[nearest].label}',
      iteration: iteration++,
    );
  }

  // Return to start
  final returnEdgeId = findEdgeId(
    nodeOrder[route.last].id,
    nodeOrder[0].id,
    edges,
  );
  final returnDist = matrix[route.last][0];
  if (returnDist != double.infinity) {
    totalDistance += returnDist;
  }

  final fullRoute = [...route.map((i) => nodeOrder[i].id), nodeOrder[0].id];

  yield AlgorithmStep(
    type: StepType.traverseEdge,
    activeNodeId: nodeOrder[route.last].id,
    activeEdgeId: returnEdgeId,
    visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
    bestRoute: fullRoute,
    bestDistance: totalDistance,
    currentDistance: totalDistance,
    description:
        'Regresando al inicio ${nodes[0].label} (dist: ${returnDist.toStringAsFixed(1)})',
    iteration: iteration++,
  );

  yield AlgorithmStep(
    type: StepType.done,
    activeNodeId: nodeOrder[0].id,
    visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
    bestRoute: fullRoute,
    bestDistance: totalDistance,
    currentDistance: totalDistance,
    description:
        '¡Completado! Distancia total: ${totalDistance.toStringAsFixed(1)}',
    iteration: iteration,
  );
}
