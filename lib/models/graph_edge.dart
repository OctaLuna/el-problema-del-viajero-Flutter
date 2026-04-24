import 'package:flutter/material.dart';

@immutable
class GraphEdge {
  const GraphEdge({
    required this.id,
    required this.sourceId,
    required this.targetId,
    required this.weight,
    this.weightIsCustom = false,
    this.controlOffset = 0.0,
    this.isTraversed = false,
    this.isHighlighted = false,
    this.isBestRoute = false,
  });

  final String id;
  final String sourceId;
  final String targetId;
  final double weight;
  final bool weightIsCustom;

  /// Perpendicular offset from chord midpoint.
  /// Positive = curves upward (perp direction), negative = curves downward.
  final double controlOffset;

  final bool isTraversed;
  final bool isHighlighted;
  final bool isBestRoute;

  GraphEdge copyWith({
    String? id,
    String? sourceId,
    String? targetId,
    double? weight,
    bool? weightIsCustom,
    double? controlOffset,
    bool? isTraversed,
    bool? isHighlighted,
    bool? isBestRoute,
  }) {
    return GraphEdge(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      targetId: targetId ?? this.targetId,
      weight: weight ?? this.weight,
      weightIsCustom: weightIsCustom ?? this.weightIsCustom,
      controlOffset: controlOffset ?? this.controlOffset,
      isTraversed: isTraversed ?? this.isTraversed,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      isBestRoute: isBestRoute ?? this.isBestRoute,
    );
  }

  GraphEdge clearSimState() => copyWith(
        isTraversed: false,
        isHighlighted: false,
        isBestRoute: false,
      );
}
