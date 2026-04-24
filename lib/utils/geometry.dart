import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Euclidean distance between two offsets.
double euclidean(Offset a, Offset b) => (b - a).distance;

/// Midpoint between two offsets.
Offset midpoint(Offset a, Offset b) => (a + b) / 2;

/// Computes the quadratic bezier control point given a perpendicular offset.
/// offset > 0  → curves toward the perpendicular-up direction
/// offset < 0  → curves toward the perpendicular-down direction
Offset computeControlPoint(Offset source, Offset target, double offset) {
  final mid = midpoint(source, target);
  final chord = target - source;
  final length = chord.distance;
  if (length == 0) return mid;
  final perp = Offset(-chord.dy / length, chord.dx / length);
  return mid + perp * offset;
}

/// Given a mouse position, projects it onto the perpendicular axis of the chord
/// to reverse-compute the controlOffset scalar.
double reverseComputeOffset(Offset source, Offset target, Offset mouse) {
  final mid = midpoint(source, target);
  final chord = target - source;
  final length = chord.distance;
  if (length == 0) return 0;
  final perp = Offset(-chord.dy / length, chord.dx / length);
  final vec = mouse - mid;
  return vec.dx * perp.dx + vec.dy * perp.dy;
}

/// Returns the position of a point on a quadratic bezier at parameter t ∈ [0,1].
Offset quadraticBezierPoint(Offset p0, Offset p1, Offset p2, double t) {
  final mt = 1 - t;
  return p0 * (mt * mt) + p1 * (2 * mt * t) + p2 * (t * t);
}

/// Returns the midpoint on the bezier curve (t=0.5), used for label placement.
Offset bezierMidpoint(Offset source, Offset target, double controlOffset) {
  final cp = computeControlPoint(source, target, controlOffset);
  return quadraticBezierPoint(source, cp, target, 0.5);
}

/// Returns true if [point] is within [radius] of the quadratic bezier curve
/// defined by source→target with given controlOffset. Samples the curve.
bool isNearBezier(
  Offset point,
  Offset source,
  Offset target,
  double controlOffset, {
  double radius = 8.0,
  int samples = 30,
}) {
  final cp = computeControlPoint(source, target, controlOffset);
  for (int i = 0; i <= samples; i++) {
    final t = i / samples;
    final p = quadraticBezierPoint(source, cp, target, t);
    if ((p - point).distance <= radius) return true;
  }
  return false;
}

/// Returns true if [point] is within [radius] of the given offset.
bool isNearPoint(Offset point, Offset target, {double radius = 20.0}) =>
    (point - target).distance <= radius;

/// Generates all permutations of a list. Used for brute-force TSP.
Iterable<List<T>> permutations<T>(List<T> items) sync* {
  if (items.length <= 1) {
    yield List.from(items);
    return;
  }
  for (int i = 0; i < items.length; i++) {
    final rest = [
      ...items.sublist(0, i),
      ...items.sublist(i + 1),
    ];
    for (final perm in permutations(rest)) {
      yield [items[i], ...perm];
    }
  }
}

/// Clamps [value] between [min] and [max].
double clamp(double value, double min, double max) =>
    math.max(min, math.min(max, value));
