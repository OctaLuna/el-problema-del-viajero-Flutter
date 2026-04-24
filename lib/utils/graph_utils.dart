import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import 'geometry.dart';

typedef AdjacencyMatrix = List<List<double>>;

class NodeIndex {
  const NodeIndex({required this.id, required this.index});
  final String id;
  final int index;
}

class GraphSnapshot {
  const GraphSnapshot({required this.matrix, required this.nodeOrder});
  final AdjacencyMatrix matrix;
  final List<NodeIndex> nodeOrder;
}

/// Builds an adjacency matrix from nodes and edges.
/// Uses Euclidean distance if edge weight is not custom, otherwise edge.weight.
/// Missing edges get double.infinity.
GraphSnapshot buildAdjacencyMatrix(
  List<GraphNode> nodes,
  List<GraphEdge> edges,
) {
  final n = nodes.length;
  final nodeOrder = List<NodeIndex>.generate(
    n,
    (i) => NodeIndex(id: nodes[i].id, index: i),
  );
  final idToIndex = {for (final ni in nodeOrder) ni.id: ni.index};

  final matrix = List.generate(
    n,
    (_) => List<double>.filled(n, double.infinity),
  );

  for (final edge in edges) {
    final i = idToIndex[edge.sourceId];
    final j = idToIndex[edge.targetId];
    if (i == null || j == null) continue;
    matrix[i][j] = edge.weight;
    matrix[j][i] = edge.weight; // undirected
  }

  return GraphSnapshot(matrix: matrix, nodeOrder: nodeOrder);
}

/// Computes auto-weight for an edge as Euclidean distance between nodes.
double autoWeight(GraphNode source, GraphNode target) =>
    euclidean(source.offset, target.offset);

/// Returns total route distance (sum of edge weights along the route).
/// The route is a list of node indices; if it's a round trip, include start at end.
double routeDistance(List<int> route, AdjacencyMatrix matrix) {
  double total = 0;
  for (int i = 0; i < route.length - 1; i++) {
    final d = matrix[route[i]][route[i + 1]];
    if (d == double.infinity) return double.infinity;
    total += d;
  }
  return total;
}

/// Finds the edge ID connecting two nodes (regardless of direction).
String? findEdgeId(
  String sourceId,
  String targetId,
  List<GraphEdge> edges,
) {
  for (final edge in edges) {
    if ((edge.sourceId == sourceId && edge.targetId == targetId) ||
        (edge.sourceId == targetId && edge.targetId == sourceId)) {
      return edge.id;
    }
  }
  return null;
}

/// Generates label for new node ("A", "B", ... "Z", "AA", "AB", ...).
String generateNodeLabel(int count) {
  String label = '';
  int n = count;
  do {
    label = String.fromCharCode(65 + (n % 26)) + label;
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return label;
}
