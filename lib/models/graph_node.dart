import 'package:flutter/material.dart';

@immutable
class GraphNode {
  const GraphNode({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    this.isHighlighted = false,
    this.isVisited = false,
    this.isActive = false,
    this.isPending = false,
  });

  final String id;
  final String label;
  final double x;
  final double y;
  final bool isHighlighted;
  final bool isVisited;
  final bool isActive;
  final bool isPending;

  Offset get offset => Offset(x, y);

  GraphNode copyWith({
    String? id,
    String? label,
    double? x,
    double? y,
    bool? isHighlighted,
    bool? isVisited,
    bool? isActive,
    bool? isPending,
  }) {
    return GraphNode(
      id: id ?? this.id,
      label: label ?? this.label,
      x: x ?? this.x,
      y: y ?? this.y,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      isVisited: isVisited ?? this.isVisited,
      isActive: isActive ?? this.isActive,
      isPending: isPending ?? this.isPending,
    );
  }

  GraphNode clearSimState() => copyWith(
        isHighlighted: false,
        isVisited: false,
        isActive: false,
        isPending: false,
      );
}
