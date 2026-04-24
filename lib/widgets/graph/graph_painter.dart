import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/graph_node.dart';
import '../../models/graph_edge.dart';
import '../../utils/geometry.dart';

const double kNodeRadius = 22.0;
const double kControlHandleRadius = 7.0;
const double kEdgeStrokeWidth = 2.0;
const double kEdgeActiveWidth = 3.5;

class GraphPainter extends CustomPainter {
  GraphPainter({
    required this.nodes,
    required this.edges,
    this.pendingEdgeSourceId,
    this.draggingControlEdgeId,
    this.showControlHandles = true,
    this.isSimulatorMode = false,
    this.travelerOffset,
    this.travelerEdgeId,
  });

  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final String? pendingEdgeSourceId;
  final String? draggingControlEdgeId;
  final bool showControlHandles;
  final bool isSimulatorMode;
  final Offset? travelerOffset;
  final String? travelerEdgeId;

  @override
  void paint(Canvas canvas, Size size) {
    _drawEdges(canvas);
    _drawNodes(canvas);
    if (travelerOffset != null) {
      _drawTraveler(canvas, travelerOffset!);
    }
  }

  void _drawEdges(Canvas canvas) {
    final nodeMap = {for (final n in nodes) n.id: n};

    for (final edge in edges) {
      final src = nodeMap[edge.sourceId];
      final tgt = nodeMap[edge.targetId];
      if (src == null || tgt == null) continue;

      final srcOff = src.offset;
      final tgtOff = tgt.offset;
      final cp = computeControlPoint(srcOff, tgtOff, edge.controlOffset);

      // Choose paint
      Color strokeColor;
      double strokeWidth = kEdgeStrokeWidth;

      if (edge.isBestRoute) {
        strokeColor = AppColors.edgeBest;
        strokeWidth = kEdgeActiveWidth;
      } else if (edge.isHighlighted) {
        strokeColor = AppColors.edgeHighlighted;
        strokeWidth = kEdgeActiveWidth;
      } else if (edge.isTraversed) {
        strokeColor = AppColors.edgeTraversed;
        strokeWidth = kEdgeActiveWidth - 0.5;
      } else {
        strokeColor = AppColors.edgeDefault;
      }

      final paint = Paint()
        ..color = strokeColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Shorten the path to not overlap node circles
      final adjustedSrc = _shortenToward(srcOff, cp, kNodeRadius);
      final adjustedTgt = _shortenToward(tgtOff, cp, kNodeRadius);

      final path = Path()
        ..moveTo(adjustedSrc.dx, adjustedSrc.dy)
        ..quadraticBezierTo(cp.dx, cp.dy, adjustedTgt.dx, adjustedTgt.dy);

      canvas.drawPath(path, paint);

      // Control handle (only in editor mode)
      if (!isSimulatorMode && showControlHandles) {
        _drawControlHandle(canvas, cp, edge.id == draggingControlEdgeId);
      }
    }
  }

  void _drawControlHandle(Canvas canvas, Offset cp, bool isDragging) {
    final handlePaint = Paint()
      ..color = isDragging
          ? AppColors.sidebarText
          : AppColors.sidebarMuted.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = AppColors.sidebarBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(cp, kControlHandleRadius, handlePaint);
    canvas.drawCircle(cp, kControlHandleRadius, borderPaint);
  }

  void _drawNodes(Canvas canvas) {
    for (final node in nodes) {
      final center = node.offset;

      // Shadow
      if (!isSimulatorMode || node.isActive || node.isVisited) {
        final shadowPaint = Paint()
          ..color = Colors.black.withValues(alpha: 0.08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawCircle(center, kNodeRadius + 2, shadowPaint);
      }

      // Node fill
      Color fillColor = AppColors.nodeFill;
      Color strokeColor = AppColors.nodeStroke;
      double strokeWidth = 2.0;

      if (node.isActive) {
        fillColor = AppColors.nodeActive;
        strokeColor = AppColors.nodeActive;
        strokeWidth = 3.0;
      } else if (node.isVisited) {
        fillColor = AppColors.nodeVisited.withValues(alpha: 0.15);
        strokeColor = AppColors.nodeVisited;
        strokeWidth = 2.5;
      } else if (node.isPending) {
        strokeColor = AppColors.nodePending;
        strokeWidth = 2.5;
      } else if (node.isHighlighted) {
        strokeColor = AppColors.nodeHighlight;
        strokeWidth = 2.5;
      }

      // Glow for active node in simulator
      if (node.isActive) {
        final glowPaint = Paint()
          ..color = AppColors.nodeActive.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
        canvas.drawCircle(center, kNodeRadius + 6, glowPaint);
      }

      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;

      canvas.drawCircle(center, kNodeRadius, fillPaint);
      canvas.drawCircle(center, kNodeRadius, borderPaint);

      // Label
      final labelColor = node.isActive
          ? AppColors.white
          : (node.isVisited ? AppColors.nodeVisited : AppColors.nodeStroke);

      final textPainter = TextPainter(
        text: TextSpan(
          text: node.label,
          style: TextStyle(
            color: labelColor,
            fontSize: node.label.length > 2 ? 10 : 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        center - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawTraveler(Canvas canvas, Offset pos) {
    // Glow
    final glowPaint = Paint()
      ..color = AppColors.travelerGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawCircle(pos, 18, glowPaint);

    // Traveler dot
    final paint = Paint()
      ..color = AppColors.traveler
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pos, 10, paint);

    // White center
    final innerPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pos, 4, innerPaint);
  }

  /// Shortens a point toward [toward] by [amount] pixels.
  Offset _shortenToward(Offset from, Offset toward, double amount) {
    final dir = toward - from;
    final dist = dir.distance;
    if (dist <= amount) return from;
    return from + dir / dist * amount;
  }

  @override
  bool shouldRepaint(GraphPainter old) {
    return old.nodes != nodes ||
        old.edges != edges ||
        old.pendingEdgeSourceId != pendingEdgeSourceId ||
        old.draggingControlEdgeId != draggingControlEdgeId ||
        old.travelerOffset != travelerOffset ||
        old.travelerEdgeId != travelerEdgeId;
  }
}
