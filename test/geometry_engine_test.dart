import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hyperbolic/constraints/constraints.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/geometry_engine.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/transform.dart';

void main() {
  group('EuclideanGeometry', () {
    test('distance and midpoint', () {
      const a = HyperbolicPoint(0, 0);
      const b = HyperbolicPoint(3, 4);
      expect(EuclideanGeometry.distance(a, b), closeTo(10.0, 1e-12));
      final m = EuclideanGeometry.midpoint(a, b);
      expect(m.x, closeTo(1.5, 1e-12));
      expect(m.y, closeTo(2.0, 1e-12));
    });

    test('lineIntersection handles intersecting and parallel lines', () {
      final hit = EuclideanGeometry.lineIntersection(
        const HyperbolicPoint(0, 0),
        const HyperbolicPoint(2, 2),
        const HyperbolicPoint(0, 2),
        const HyperbolicPoint(2, 0),
      );
      expect(hit, isNotNull);
      expect(hit!.x, closeTo(1.0, 1e-12));
      expect(hit.y, closeTo(1.0, 1e-12));

      final parallel = EuclideanGeometry.lineIntersection(
        const HyperbolicPoint(0, 0),
        const HyperbolicPoint(1, 0),
        const HyperbolicPoint(0, 1),
        const HyperbolicPoint(1, 1),
      );
      expect(parallel, isNull);
    });

    test('lineCircleIntersections and circleCircleIntersections', () {
      final lc = EuclideanGeometry.lineCircleIntersections(
        const HyperbolicPoint(-2, 0),
        const HyperbolicPoint(2, 0),
        const HyperbolicPoint(0, 0),
        1.0,
      );
      expect(lc.length, 2);
      expect(lc[0].x, closeTo(-1.0, 1e-12));
      expect(lc[1].x, closeTo(1.0, 1e-12));

      final cc = EuclideanGeometry.circleCircleIntersections(
        const HyperbolicPoint(0, 0),
        1.0,
        const HyperbolicPoint(1, 0),
        1.0,
      );
      expect(cc.length, 2);
      expect(cc[0].x, closeTo(0.5, 1e-12));
      expect(cc[0].y.abs(), closeTo(math.sqrt(3) / 2, 1e-12));
    });

    test('angleAtVertex computes right angle', () {
      final angle = EuclideanGeometry.angleAtVertex(
        const HyperbolicPoint(1, 0),
        const HyperbolicPoint(0, 0),
        const HyperbolicPoint(0, 1),
      );
      expect(angle, closeTo(math.pi / 2, 1e-12));
    });
  });

  group('SphericalGeometry', () {
    test('sampleGeodesic ray is a half great circle (length pi)', () {
      const a = SpherePoint(1, 0, 0);
      const b = SpherePoint(0, 1, 0);
      final ray = SphericalGeometry.sampleGeodesic(
        a,
        b,
        style: LineStyle.ray,
        segments: 32,
      );
      expect(ray.first.arcLength(ray.last), closeTo(math.pi, 1e-9));
      for (final p in ray) {
        expect(p.norm, closeTo(1.0, 1e-12));
      }
    });

    test('sampleCircle wraps cleanly for radius > pi', () {
      const northPole = SpherePoint(0, 0, 1);
      final pts = SphericalGeometry.sampleCircle(
        northPole,
        math.pi * 1.25,
        segments: 24,
      );
      for (final p in pts) {
        expect(p.norm, closeTo(1.0, 1e-12));
        expect(p.arcLength(northPole), closeTo(math.pi * 0.75, 1e-9));
      }
    });

    test('fromDiskCoords maps origin to north pole', () {
      final sp = SphericalGeometry.fromDiskCoords(0, 0);
      expect(sp.x, closeTo(0.0, 1e-12));
      expect(sp.y, closeTo(0.0, 1e-12));
      expect(sp.z, closeTo(1.0, 1e-12));
    });
  });

  group('CoordinateTransform 3D sphere rotation', () {
    test(
      'rotateSphere and unrotateSphere are inverses and round-trip JSON',
      () {
        final t = CoordinateTransform()..rotateSphereBy(const Offset(120, -60));
        expect(t.sphereYaw, isNot(0.0));
        expect(t.spherePitch, isNot(0.0));

        final p = SpherePoint.normalized(0.3, -0.5, 0.8);
        final back = t.unrotateSphere(t.rotateSphere(p));
        expect(back.x, closeTo(p.x, 1e-12));
        expect(back.y, closeTo(p.y, 1e-12));
        expect(back.z, closeTo(p.z, 1e-12));

        final roundTripped =
            jsonDecode(jsonEncode(t.toJson())) as Map<String, dynamic>;
        final loaded = CoordinateTransform()..loadFromJson(roundTripped);
        expect(loaded.sphereYaw, closeTo(t.sphereYaw, 1e-12));
        expect(loaded.spherePitch, closeTo(t.spherePitch, 1e-12));

        loaded.resetAll();
        expect(loaded.sphereYaw, 0.0);
        expect(loaded.spherePitch, 0.0);
      },
    );
  });

  group('ConstraintGraph geometry dispatch', () {
    test('Euclidean distance, angle, and parallel line intersection', () {
      final g = ConstraintGraph()..geometry = GeometryKind.euclidean;
      g.addObject(
        PointObject(id: 'a', name: 'A', point: const HyperbolicPoint(0, 0)),
      );
      g.addObject(
        PointObject(id: 'b', name: 'B', point: const HyperbolicPoint(0.3, 0.4)),
      );
      g.addObject(
        PointObject(id: 'c', name: 'C', point: const HyperbolicPoint(0, 0.5)),
      );
      g.addObject(
        PointObject(id: 'd', name: 'D', point: const HyperbolicPoint(0.3, 0.9)),
      );
      g.addObject(LineObject(id: 'l1', name: 'L1'));
      g.addObject(LineObject(id: 'l2', name: 'L2'));
      g.addObject(PointObject(id: 'x', name: 'X'));
      g.addObject(NumberObject(id: 'dist', name: 'd'));

      g.addConstraint(
        LineThroughPointsConstraint(
          id: 'c1',
          p1Id: 'a',
          p2Id: 'b',
          lineId: 'l1',
        ),
      );
      g.addConstraint(
        LineThroughPointsConstraint(
          id: 'c2',
          p1Id: 'c',
          p2Id: 'd',
          lineId: 'l2',
        ),
      );
      g.addConstraint(
        IntersectionConstraint(
          id: 'c3',
          obj1Id: 'l1',
          obj2Id: 'l2',
          pointId: 'x',
        ),
      );
      g.addConstraint(
        DistanceMeasurementConstraint(
          id: 'c4',
          p1Id: 'a',
          p2Id: 'b',
          numberId: 'dist',
        ),
      );
      g.evaluateAll();

      expect(g.getNumber('dist')!.value, closeTo(1.0, 1e-12));
      expect(g.getPoint('x')!.visible, isFalse);
    });

    test('Spherical distance and lat/lon coordinate measurement', () {
      final g = ConstraintGraph()..geometry = GeometryKind.spherical;
      // Origin maps to north pole (lat = pi/2)
      g.addObject(
        PointObject(id: 'np', name: 'NP', point: const HyperbolicPoint(0, 0)),
      );
      // (1, 0) on disk maps to equator (1, 0, 0) (lat = 0, lon = 0)
      g.addObject(
        PointObject(id: 'eq', name: 'EQ', point: const HyperbolicPoint(1, 0)),
      );
      g.addObject(NumberObject(id: 'dist', name: 'd'));
      g.addObject(NumberObject(id: 'lat', name: 'lat'));
      g.addObject(NumberObject(id: 'lon', name: 'lon'));

      g.addConstraint(
        DistanceMeasurementConstraint(
          id: 'c1',
          p1Id: 'np',
          p2Id: 'eq',
          numberId: 'dist',
        ),
      );
      g.addConstraint(
        CoordinateMeasurementConstraint(
          id: 'c2',
          pointId: 'np',
          numberId: 'lat',
          coordinate: 'x',
        ),
      );
      g.addConstraint(
        CoordinateMeasurementConstraint(
          id: 'c3',
          pointId: 'eq',
          numberId: 'lon',
          coordinate: 'y',
        ),
      );
      g.evaluateAll();

      expect(g.getNumber('dist')!.value, closeTo(math.pi / 2, 1e-12));
      expect(g.getNumber('lat')!.value, closeTo(math.pi / 2, 1e-12));
      expect(g.getNumber('lon')!.value, closeTo(0.0, 1e-12));
    });

    test('Spherical dragPoint preserves back-hemisphere coordinates', () {
      final backPt = SphericalGeometry.unprojectOrthographic(
        0.3,
        0.4,
        backHalf: true,
      );
      expect(backPt.z, lessThan(0.0));
      final diskTarget = SphericalGeometry.toDiskCoords(backPt);
      expect(diskTarget.magnitude, greaterThan(1.0));

      final g = ConstraintGraph()..geometry = GeometryKind.spherical;
      g.addObject(PointObject(id: 'p', name: 'P', point: diskTarget));
      g.dragPoint('p', diskTarget);
      final after = SphericalGeometry.fromDiskCoords(
        g.getPoint('p')!.point.x,
        g.getPoint('p')!.point.y,
      );
      expect(after.x, closeTo(backPt.x, 1e-9));
      expect(after.y, closeTo(backPt.y, 1e-9));
      expect(after.z, closeTo(backPt.z, 1e-9));
    });
  });

  group('Tangent-plane geometry conversion', () {
    test('round-trips small points accurately across all geometry pairs', () {
      const p = HyperbolicPoint(0.05, -0.03);
      for (final from in GeometryKind.values) {
        for (final to in GeometryKind.values) {
          final there = EuclideanGeometry.convertPoint(p, from: from, to: to);
          final back = EuclideanGeometry.convertPoint(
            there,
            from: to,
            to: from,
          );
          expect(back.x, closeTo(p.x, 1e-12));
          expect(back.y, closeTo(p.y, 1e-12));
        }
      }
    });

    test('small measured distances match closely across all geometries', () {
      const a = HyperbolicPoint(0.01, 0.02);
      const b = HyperbolicPoint(-0.02, 0.01);
      final dEuc = EuclideanGeometry.distance(a, b);
      final dHyp = a.hyperbolicDistance(b);
      final dSph = SphericalGeometry.distance(
        SphericalGeometry.fromDiskCoords(a.x, a.y),
        SphericalGeometry.fromDiskCoords(b.x, b.y),
      );
      expect(dHyp, closeTo(dEuc, 1e-3));
      expect(dSph, closeTo(dEuc, 1e-3));
    });

    test('nudges spherical south pole points to (0.01, 0, -0.99)', () {
      final nudged = EuclideanGeometry.guardSouthPole(
        const SpherePoint(0.0, 0.0, -1.0),
      );
      final expected = SpherePoint.normalized(0.01, 0.0, -0.99);
      expect(nudged.x, closeTo(expected.x, 1e-12));
      expect(nudged.y, closeTo(expected.y, 1e-12));
      expect(nudged.z, closeTo(expected.z, 1e-12));
    });

    test('large Euclidean point maps strictly inside hyperbolic disk', () {
      final hyp = EuclideanGeometry.convertPoint(
        const HyperbolicPoint(50.0, -30.0),
        from: GeometryKind.euclidean,
        to: GeometryKind.hyperbolic,
      );
      expect(hyp.isInsideDisk, isTrue);
    });

    test(
      'setNumberValue solves spherical distance beyond pi/2 (up to 3.0)',
      () {
        final g = ConstraintGraph()..geometry = GeometryKind.spherical;
        g.addObject(
          PointObject(
            id: 'a',
            name: 'A',
            point: const HyperbolicPoint(0.0, 0.0),
          ),
        );
        g.addObject(
          PointObject(
            id: 'b',
            name: 'B',
            point: const HyperbolicPoint(0.4, 0.0),
          ),
        );
        g.addObject(NumberObject(id: 'r', name: 'R', min: 0.0, max: 15.0));
        g.addConstraint(
          DistanceMeasurementConstraint(
            id: 'd1',
            p1Id: 'a',
            p2Id: 'b',
            numberId: 'r',
          ),
        );
        g.evaluateAll();

        final ok = g.setNumberValue('r', 3.0);
        expect(ok, isTrue);
        expect(g.getNumber('r')!.value, closeTo(3.0, 1e-3));
      },
    );

    test('spherical setNumberValue moves A and B equally and caps at pi', () {
      final g = ConstraintGraph()..geometry = GeometryKind.spherical;
      const startA = HyperbolicPoint(0.0, 0.0);
      const startB = HyperbolicPoint(0.85, 0.0);
      final sA0 = SphericalGeometry.fromDiskCoords(startA.x, startA.y);
      final sB0 = SphericalGeometry.fromDiskCoords(startB.x, startB.y);
      g.addObject(PointObject(id: 'a', name: 'A', point: startA));
      g.addObject(PointObject(id: 'b', name: 'B', point: startB));
      g.addObject(NumberObject(id: 'r', name: 'R', min: 0.0, max: 15.0));
      g.addConstraint(
        DistanceMeasurementConstraint(
          id: 'd1',
          p1Id: 'a',
          p2Id: 'b',
          numberId: 'r',
        ),
      );
      g.evaluateAll();

      expect(g.setNumberValue('r', 2.0), isTrue);
      expect(g.getNumber('r')!.value, closeTo(2.0, 1e-6));
      final sA1 = SphericalGeometry.fromDiskCoords(
        g.getPoint('a')!.point.x,
        g.getPoint('a')!.point.y,
      );
      final sB1 = SphericalGeometry.fromDiskCoords(
        g.getPoint('b')!.point.x,
        g.getPoint('b')!.point.y,
      );
      expect(sA1.arcLength(sA0), closeTo(sB1.arcLength(sB0), 1e-6));

      // Asking beyond pi caps cleanly at pi (antipodal points, no overshoot).
      expect(g.setNumberValue('r', 5.0), isTrue);
      expect(g.getNumber('r')!.value, closeTo(math.pi, 0.02));
    });
  });

  group('Native SpherePoint storage & JSON', () {
    test(
      'PointObject round-trips exact (0, 0, -1) in JSON without singularity',
      () {
        const pole = SpherePoint(0.0, 0.0, -1.0);
        final pt = PointObject(id: 'sp', name: 'SP')..setSpherePoint(pole);
        final json =
            jsonDecode(jsonEncode(pt.toJson())) as Map<String, dynamic>;
        expect(
          (json['point'] as Map<String, dynamic>)['z'],
          closeTo(-1.0, 1e-12),
        );

        final restored = PointObject.fromJson(json);
        expect(restored.spherePoint, isNotNull);
        expect(restored.spherePoint!.x, closeTo(0.0, 1e-12));
        expect(restored.spherePoint!.y, closeTo(0.0, 1e-12));
        expect(restored.spherePoint!.z, closeTo(-1.0, 1e-12));
      },
    );

    test('Euclidean PointObject stores plain (x, y) without z', () {
      final pt = PointObject(
        id: 'ep',
        name: 'EP',
        point: const HyperbolicPoint(2.5, -1.25),
      );
      final json = jsonDecode(jsonEncode(pt.toJson())) as Map<String, dynamic>;
      final ptMap = json['point'] as Map<String, dynamic>;
      expect(ptMap.containsKey('z'), isFalse);
      expect(ptMap['x'], closeTo(2.5, 1e-12));
      expect(ptMap['y'], closeTo(-1.25, 1e-12));
    });

    test('dragging A with locked spherical distance R moves B and keeps R', () {
      final g = ConstraintGraph()..geometry = GeometryKind.spherical;
      final a = PointObject(id: 'a', name: 'A')
        ..setSpherePoint(const SpherePoint(1, 0, 0));
      final b = PointObject(id: 'b', name: 'B')
        ..setSpherePoint(const SpherePoint(0, 1, 0));
      final r = NumberObject(id: 'r', name: 'R', min: 0.0, max: 15.0);
      g.addObject(a);
      g.addObject(b);
      g.addObject(r);
      g.addConstraint(
        DistanceMeasurementConstraint(
          id: 'd1',
          p1Id: 'a',
          p2Id: 'b',
          numberId: 'r',
        ),
      );
      g.evaluateAll();
      final lockedR = r.value;
      expect(lockedR, closeTo(math.pi / 2, 1e-9));
      r.locked = true;

      final newA = SpherePoint.normalized(0.6, 0.2, 0.8);
      final moved = g.dragPoint(
        'a',
        SphericalGeometry.toDiskCoords(newA),
        sphereTarget: newA,
      );
      expect(moved, isTrue);
      expect(r.value, closeTo(lockedR, 1e-4));
      expect(
        a.effectiveSpherePoint.arcLength(b.effectiveSpherePoint),
        closeTo(lockedR, 1e-4),
      );
    });

    test('convertToSphere and convertFromSphere round-trip small points', () {
      const p = HyperbolicPoint(0.08, -0.05);
      for (final kind in [GeometryKind.euclidean, GeometryKind.hyperbolic]) {
        final sp = EuclideanGeometry.convertToSphere(p, from: kind);
        expect(sp.norm, closeTo(1.0, 1e-12));
        final back = EuclideanGeometry.convertFromSphere(sp, to: kind);
        expect(back.x, closeTo(p.x, 1e-12));
        expect(back.y, closeTo(p.y, 1e-12));
      }
    });
  });
}
