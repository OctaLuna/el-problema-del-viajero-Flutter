import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/graph_node.dart';
import '../models/graph_edge.dart';
import '../utils/graph_utils.dart';
import '../utils/geometry.dart';

const _uuid = Uuid();

class GraphState {
  const GraphState({
    this.nodes = const {},
    this.edges = const {},
    this.pendingEdgeSourceId,
    this.draggingNodeId,
    this.draggingControlEdgeId,
    this.nodeCount = 0,
  });

  final Map<String, GraphNode> nodes;
  final Map<String, GraphEdge> edges;
  final String? pendingEdgeSourceId;
  final String? draggingNodeId;
  final String? draggingControlEdgeId;
  final int nodeCount;

  GraphState copyWith({
    Map<String, GraphNode>? nodes,
    Map<String, GraphEdge>? edges,
    String? Function()? pendingEdgeSourceId,
    String? Function()? draggingNodeId,
    String? Function()? draggingControlEdgeId,
    int? nodeCount,
  }) {
    return GraphState(
      nodes: nodes ?? this.nodes,
      edges: edges ?? this.edges,
      pendingEdgeSourceId: pendingEdgeSourceId != null
          ? pendingEdgeSourceId()
          : this.pendingEdgeSourceId,
      draggingNodeId:
          draggingNodeId != null ? draggingNodeId() : this.draggingNodeId,
      draggingControlEdgeId: draggingControlEdgeId != null
          ? draggingControlEdgeId()
          : this.draggingControlEdgeId,
      nodeCount: nodeCount ?? this.nodeCount,
    );
  }

  List<GraphNode> get nodeList => nodes.values.toList();
  List<GraphEdge> get edgeList => edges.values.toList();

  GraphSnapshot get snapshot =>
      buildAdjacencyMatrix(nodeList, edgeList);
}

class GraphNotifier extends StateNotifier<GraphState> {
  GraphNotifier() : super(const GraphState());

  void addNode(double x, double y) {
    final id = _uuid.v4();
    final label = generateNodeLabel(state.nodeCount);
    final node = GraphNode(id: id, label: label, x: x, y: y);
    state = state.copyWith(
      nodes: {...state.nodes, id: node},
      nodeCount: state.nodeCount + 1,
    );
  }

  void updateNodePosition(String id, double x, double y) {
    final node = state.nodes[id];
    if (node == null) return;
    final updated = node.copyWith(x: x, y: y);

    // Recompute auto-weights for connected edges
    final updatedEdges = Map<String, GraphEdge>.from(state.edges);
    for (final entry in updatedEdges.entries) {
      final edge = entry.value;
      if (edge.weightIsCustom) continue;
      if (edge.sourceId == id || edge.targetId == id) {
        final src = edge.sourceId == id ? updated : state.nodes[edge.sourceId]!;
        final tgt = edge.targetId == id ? updated : state.nodes[edge.targetId]!;
        updatedEdges[entry.key] =
            edge.copyWith(weight: autoWeight(src, tgt));
      }
    }

    state = state.copyWith(
      nodes: {...state.nodes, id: updated},
      edges: updatedEdges,
    );
  }

  void renameNode(String id, String label) {
    final node = state.nodes[id];
    if (node == null) return;
    state = state.copyWith(
      nodes: {...state.nodes, id: node.copyWith(label: label)},
    );
  }

  void deleteNode(String id) {
    final newNodes = Map<String, GraphNode>.from(state.nodes)..remove(id);
    final newEdges = Map<String, GraphEdge>.from(state.edges)
      ..removeWhere((_, e) => e.sourceId == id || e.targetId == id);
    state = state.copyWith(nodes: newNodes, edges: newEdges);
  }

  void clearGraph() {
    state = const GraphState();
  }

  /// Connects every pair of nodes that doesn't already have an edge.
  void completeGraph() {
    final nodes = state.nodeList;
    if (nodes.length < 2) return;
    final newEdges = Map<String, GraphEdge>.from(state.edges);
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final a = nodes[i];
        final b = nodes[j];
        final alreadyExists = newEdges.values.any(
          (e) =>
              (e.sourceId == a.id && e.targetId == b.id) ||
              (e.sourceId == b.id && e.targetId == a.id),
        );
        if (!alreadyExists) {
          final id = _uuid.v4();
          newEdges[id] = GraphEdge(
            id: id,
            sourceId: a.id,
            targetId: b.id,
            weight: autoWeight(a, b),
          );
        }
      }
    }
    state = state.copyWith(edges: newEdges);
  }

  void addEdge(String sourceId, String targetId) {
    if (sourceId == targetId) return;
    // Prevent duplicate edges
    final exists = state.edges.values.any(
      (e) =>
          (e.sourceId == sourceId && e.targetId == targetId) ||
          (e.sourceId == targetId && e.targetId == sourceId),
    );
    if (exists) return;

    final src = state.nodes[sourceId];
    final tgt = state.nodes[targetId];
    if (src == null || tgt == null) return;

    final id = _uuid.v4();
    final weight = autoWeight(src, tgt);
    final edge = GraphEdge(
      id: id,
      sourceId: sourceId,
      targetId: targetId,
      weight: weight,
    );
    state = state.copyWith(edges: {...state.edges, id: edge});
  }

  void updateEdgeWeight(String id, double weight) {
    final edge = state.edges[id];
    if (edge == null) return;
    state = state.copyWith(
      edges: {
        ...state.edges,
        id: edge.copyWith(weight: weight, weightIsCustom: true),
      },
    );
  }

  void setControlOffset(String edgeId, double offset) {
    final edge = state.edges[edgeId];
    if (edge == null) return;
    state = state.copyWith(
      edges: {
        ...state.edges,
        edgeId: edge.copyWith(controlOffset: offset),
      },
    );
  }

  void deleteEdge(String id) {
    final newEdges = Map<String, GraphEdge>.from(state.edges)..remove(id);
    state = state.copyWith(edges: newEdges);
  }

  void setPendingEdgeSource(String? id) {
    // Update node pending state
    final updatedNodes = state.nodes.map((key, node) => MapEntry(
          key,
          node.copyWith(isPending: key == id),
        ));
    state = state.copyWith(
      nodes: updatedNodes,
      pendingEdgeSourceId: () => id,
    );
  }

  void setDraggingNode(String? id) {
    state = state.copyWith(draggingNodeId: () => id);
  }

  void setDraggingControlEdge(String? id) {
    state = state.copyWith(draggingControlEdgeId: () => id);
  }

  void applySimulationStep({
    required List<String> visitedNodes,
    String? activeNodeId,
    String? activeEdgeId,
    List<String> bestRoute = const [],
  }) {
    final updatedNodes = state.nodes.map((key, node) {
      final isActive = key == activeNodeId;
      final isVisited = visitedNodes.contains(key) && !isActive;
      return MapEntry(key, node.copyWith(isActive: isActive, isVisited: isVisited));
    });

    final updatedEdges = state.edges.map((key, edge) {
      final isActive = key == activeEdgeId;
      // Check if edge is in best route
      bool inBest = false;
      for (int i = 0; i < bestRoute.length - 1; i++) {
        if ((edge.sourceId == bestRoute[i] && edge.targetId == bestRoute[i + 1]) ||
            (edge.targetId == bestRoute[i] && edge.sourceId == bestRoute[i + 1])) {
          inBest = true;
          break;
        }
      }
      return MapEntry(
          key,
          edge.copyWith(
              isHighlighted: isActive,
              isBestRoute: inBest,
              isTraversed: visitedNodes.contains(edge.sourceId) &&
                  visitedNodes.contains(edge.targetId)));
    });

    state = state.copyWith(nodes: updatedNodes, edges: updatedEdges);
  }

  void clearSimulationState() {
    final updatedNodes =
        state.nodes.map((k, v) => MapEntry(k, v.clearSimState()));
    final updatedEdges =
        state.edges.map((k, v) => MapEntry(k, v.clearSimState()));
    state = state.copyWith(nodes: updatedNodes, edges: updatedEdges);
  }

  /// Returns the node at [pos] within [radius], or null.
  String? hitTestNode(Offset pos, {double radius = 22.0}) {
    for (final node in state.nodes.values) {
      if (isNearPoint(pos, node.offset, radius: radius)) return node.id;
    }
    return null;
  }

  /// Returns the edge near [pos] within [threshold], or null.
  String? hitTestEdge(Offset pos, {double threshold = 8.0}) {
    for (final edge in state.edges.values) {
      final src = state.nodes[edge.sourceId];
      final tgt = state.nodes[edge.targetId];
      if (src == null || tgt == null) continue;
      if (isNearBezier(pos, src.offset, tgt.offset, edge.controlOffset,
          radius: threshold)) {
        return edge.id;
      }
    }
    return null;
  }

  /// Returns the control handle position for an edge.
  Offset? controlHandlePosition(String edgeId) {
    final edge = state.edges[edgeId];
    if (edge == null) return null;
    final src = state.nodes[edge.sourceId];
    final tgt = state.nodes[edge.targetId];
    if (src == null || tgt == null) return null;
    return computeControlPoint(src.offset, tgt.offset, edge.controlOffset);
  }
}

final graphProvider =
    StateNotifierProvider<GraphNotifier, GraphState>((ref) => GraphNotifier());
