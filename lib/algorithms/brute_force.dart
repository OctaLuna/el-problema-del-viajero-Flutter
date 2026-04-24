import '../models/algorithm_step.dart';
import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import '../utils/graph_utils.dart';
import '../utils/geometry.dart';

const int maxBruteForceNodes = 10;

Stream<AlgorithmStep> bruteForceStream(
  List<GraphNode> nodes,
  List<GraphEdge> edges,
  GraphSnapshot snapshot,
) async* {
  if (nodes.isEmpty) return;
  final n = nodes.length;
  if (n > maxBruteForceNodes) {
    yield AlgorithmStep(
      type: StepType.done,
      visitedNodes: const [],
      bestRoute: const [],
      bestDistance: double.infinity,
      currentDistance: 0,
      description: 'Fuerza bruta limitada a $maxBruteForceNodes nodos.',
      iteration: 0,
    );
    return;
  }

  final matrix = snapshot.matrix;
  final nodeOrder = snapshot.nodeOrder;

  List<int> bestRoute = [];
  double bestDistance = double.infinity;
  int iteration = 0;

  // Fix node 0, permute the rest
  final rest = List<int>.generate(n - 1, (i) => i + 1);

  yield AlgorithmStep(
    type: StepType.visitNode,
    activeNodeId: nodeOrder[0].id,
    visitedNodes: [nodeOrder[0].id],
    bestRoute: const [],
    bestDistance: double.infinity,
    currentDistance: 0,
    description: 'Iniciando búsqueda exhaustiva desde ${nodes[0].label}',
    iteration: iteration++,
  );

  for (final perm in permutations(rest)) {
    final route = [0, ...perm, 0];
    final dist = routeDistance(route, matrix);
    final routeIds = route.map((i) => nodeOrder[i].id).toList();

    yield AlgorithmStep(
      type: StepType.compareRoute,
      candidateRoute: routeIds,
      visitedNodes: perm.map((i) => nodeOrder[i].id).toList(),
      bestRoute: bestRoute.isEmpty
          ? const []
          : bestRoute.map((i) => nodeOrder[i].id).toList(),
      bestDistance: bestDistance,
      currentDistance: dist,
      description:
          'Evaluando ruta: ${route.map((i) => nodes[i].label).join(' → ')} = ${dist == double.infinity ? '∞' : dist.toStringAsFixed(1)}',
      iteration: iteration++,
    );

    if (dist < bestDistance) {
      bestDistance = dist;
      bestRoute = List.from(route);

      yield AlgorithmStep(
        type: StepType.updateBest,
        candidateRoute: routeIds,
        visitedNodes: perm.map((i) => nodeOrder[i].id).toList(),
        bestRoute: routeIds,
        bestDistance: bestDistance,
        currentDistance: dist,
        description:
            '¡Nueva mejor ruta! Distancia: ${bestDistance.toStringAsFixed(1)}',
        iteration: iteration++,
      );
    }
  }

  yield AlgorithmStep(
    type: StepType.done,
    visitedNodes: nodes.map((n) => n.id).toList(),
    bestRoute: bestRoute.isEmpty
        ? const []
        : bestRoute.map((i) => nodeOrder[i].id).toList(),
    bestDistance: bestDistance,
    currentDistance: bestDistance,
    description:
        '¡Completado! Óptimo global: ${bestDistance.toStringAsFixed(1)}',
    iteration: iteration,
  );
}
