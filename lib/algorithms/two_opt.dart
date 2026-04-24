import '../models/algorithm_step.dart';
import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import '../utils/graph_utils.dart';

Stream<AlgorithmStep> twoOptStream(
  List<GraphNode> nodes,
  List<GraphEdge> edges,
  GraphSnapshot snapshot,
) async* {
  if (nodes.isEmpty) return;
  final matrix = snapshot.matrix;
  final nodeOrder = snapshot.nodeOrder;
  final n = nodes.length;
  int iteration = 0;

  // Build initial route with nearest neighbor (no yields)
  List<int> route = _nearestNeighborRoute(n, matrix);
  double currentDist = routeDistance([...route, route[0]], matrix);

  yield AlgorithmStep(
    type: StepType.updateBest,
    visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
    bestRoute: [...route.map((i) => nodeOrder[i].id), nodeOrder[route[0]].id],
    bestDistance: currentDist,
    currentDistance: currentDist,
    description:
        'Ruta inicial (vecino más cercano): ${currentDist.toStringAsFixed(1)}',
    iteration: iteration++,
  );

  bool improved = true;
  int pass = 0;

  while (improved) {
    improved = false;
    pass++;

    for (int i = 0; i < n - 1; i++) {
      for (int j = i + 2; j < n; j++) {
        if (i == 0 && j == n - 1) continue;

        final newRoute = _twoOptSwap(route, i + 1, j);
        final newDist = routeDistance([...newRoute, newRoute[0]], matrix);

        yield AlgorithmStep(
          type: StepType.compareRoute,
          candidateRoute: [
            ...newRoute.map((i) => nodeOrder[i].id),
            nodeOrder[newRoute[0]].id
          ],
          visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
          bestRoute: [
            ...route.map((i) => nodeOrder[i].id),
            nodeOrder[route[0]].id
          ],
          bestDistance: currentDist,
          currentDistance: newDist,
          description:
              'Pasada $pass — probando swap(${nodes[route[i]].label}, ${nodes[route[j]].label}): ${newDist.toStringAsFixed(1)}',
          iteration: iteration++,
        );

        if (newDist < currentDist - 1e-10) {
          route = newRoute;
          currentDist = newDist;
          improved = true;

          yield AlgorithmStep(
            type: StepType.improve2opt,
            visitedNodes: route.map((i) => nodeOrder[i].id).toList(),
            bestRoute: [
              ...route.map((i) => nodeOrder[i].id),
              nodeOrder[route[0]].id
            ],
            bestDistance: currentDist,
            currentDistance: currentDist,
            description:
                '¡Mejora! Nueva distancia: ${currentDist.toStringAsFixed(1)}',
            iteration: iteration++,
          );
        }
      }
    }
  }

  yield AlgorithmStep(
    type: StepType.done,
    visitedNodes: nodes.map((n) => n.id).toList(),
    bestRoute: [...route.map((i) => nodeOrder[i].id), nodeOrder[route[0]].id],
    bestDistance: currentDist,
    currentDistance: currentDist,
    description: '¡Optimizado 2-opt! Distancia: ${currentDist.toStringAsFixed(1)}',
    iteration: iteration,
  );
}

List<int> _nearestNeighborRoute(int n, AdjacencyMatrix matrix) {
  final visited = <int>{0};
  final route = [0];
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
    route.add(nearest);
    visited.add(nearest);
  }
  return route;
}

List<int> _twoOptSwap(List<int> route, int i, int j) {
  return [
    ...route.sublist(0, i),
    ...route.sublist(i, j + 1).reversed,
    ...route.sublist(j + 1),
  ];
}
