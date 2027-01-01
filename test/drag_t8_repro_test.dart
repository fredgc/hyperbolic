import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hyperbolic/constraints/constraints.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/geometry_engine.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/transform.dart';

void main() {
  for (final geom in GeometryKind.values) {
    test('Tutorial 8 drag x1 preserves circle center at P ($geom)', () {
      final graph = ConstraintGraph()..geometry = geom;

      final a = PointObject(
        id: 'A',
        name: 'A',
        point: const HyperbolicPoint(-0.4, 0.0),
      );
      final b = PointObject(
        id: 'B',
        name: 'B',
        point: const HyperbolicPoint(0.4, 0.0),
      );
      final p = PointObject(
        id: 'P',
        name: 'P',
        point: const HyperbolicPoint(0.0, 0.35),
      );
      final p1 = PointObject(
        id: 'p1',
        name: 'p1',
        point: const HyperbolicPoint(0.2, -0.2),
      );
      final l = LineObject(id: 'L', name: 'L');
      final c1 = CircleObject(id: 'c1', name: 'c1');
      final x1 = PointObject(id: 'x1', name: 'x1');
      final x2 = PointObject(id: 'x2', name: 'x2');

      for (final o in [a, b, p, p1, l, c1, x1, x2]) {
        graph.addObject(o);
      }
      if (geom == GeometryKind.spherical) {
        for (final pt in [a, b, p, p1]) {
          pt.setSpherePoint(
            SphericalGeometry.fromDiskCoords(pt.point.x, pt.point.y),
          );
        }
      }
      graph.addConstraint(
        LineThroughPointsConstraint(
          id: 'cL',
          p1Id: 'A',
          p2Id: 'B',
          lineId: 'L',
        ),
      );
      graph.addConstraint(
        CircleCenterPointConstraint(
          id: 'cc1',
          centerId: 'P',
          pointOnCircleId: 'p1',
          circleId: 'c1',
        ),
      );
      graph.addConstraint(
        IntersectionConstraint(
          id: 'ix1',
          obj1Id: 'c1',
          obj2Id: 'L',
          pointId: 'x1',
          index: 0,
        ),
      );
      graph.addConstraint(
        IntersectionConstraint(
          id: 'ix2',
          obj1Id: 'c1',
          obj2Id: 'L',
          pointId: 'x2',
          index: 1,
        ),
      );
      graph.evaluateAll();

      final initialX1 = x1.point;
      final target = initialX1 + const HyperbolicPoint(0.15, 0.1);
      final moved = graph.dragPoint('x1', target);

      final centerDiff = (c1.circle!.hyperbolicCenter - p.point).magnitude;
      final radiusActual = switch (geom) {
        GeometryKind.euclidean => EuclideanGeometry.distance(p.point, p1.point),
        GeometryKind.spherical => SphericalGeometry.distance(
          p.effectiveSpherePoint,
          p1.effectiveSpherePoint,
        ),
        GeometryKind.hyperbolic => p.point.hyperbolicDistance(p1.point),
      };
      final radiusDiff = (c1.circle!.hyperbolicRadius - radiusActual).abs();

      // ignore: avoid_print
      print(
        '[$geom] moved=$moved P=${p.point} circCenter=${c1.circle!.hyperbolicCenter} '
        'centerDiff=$centerDiff radiusDiff=$radiusDiff '
        'x1: $initialX1 -> ${x1.point} p1=${p1.point} A=${a.point} B=${b.point}',
      );

      expect(
        centerDiff,
        lessThan(1e-6),
        reason: 'Circle center drifted from P',
      );
      expect(
        radiusDiff,
        lessThan(1e-6),
        reason: 'Circle radius drifted from d(P, p1)',
      );
      if (geom == GeometryKind.spherical) {
        final spCenter = SphericalGeometry.fromDiskCoords(
          c1.circle!.hyperbolicCenter.x,
          c1.circle!.hyperbolicCenter.y,
        );
        expect(
          p.effectiveSpherePoint.arcLength(spCenter),
          lessThan(1e-6),
          reason: 'P.effectiveSpherePoint desynced from circle center',
        );
      }
    });
  }
}
