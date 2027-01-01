import 'dart:math' as math;
import '../geometry.dart';
import '../geometry_engine.dart';
import '../objects/objects.dart';
import '../transform.dart';
import 'constraint.dart';

/// Intersection of two geometric objects (Line-Line, Line-Circle, Circle-Circle).
class IntersectionConstraint extends Constraint {
  final int index;
  bool _hiddenBecauseUndefined = false;

  /// True when the constraint's objects do not currently intersect.
  bool get isUndefined => _hiddenBecauseUndefined;

  IntersectionConstraint({
    required super.id,
    required String obj1Id,
    required String obj2Id,
    required String pointId,
    this.index = 0,
  }) : super(inputIds: [obj1Id, obj2Id], outputIds: [pointId]);

  @override
  String get type => 'intersection';

  String get obj1Id => inputIds[0];
  String get obj2Id => inputIds[1];
  String get pointId => outputIds[0];

  double _dist(HyperbolicPoint a, HyperbolicPoint b, GeometryKind geometry) {
    switch (geometry) {
      case GeometryKind.euclidean:
        return EuclideanGeometry.distance(a, b);
      case GeometryKind.spherical:
        return SphericalGeometry.distance(
          SphericalGeometry.fromDiskCoords(a.x, a.y),
          SphericalGeometry.fromDiskCoords(b.x, b.y),
        );
      case GeometryKind.hyperbolic:
        return a.hyperbolicDistance(b);
    }
  }

  bool _onLineStyle(
    LineObject lineObj,
    HyperbolicPoint pt,
    GeometryKind geometry,
  ) {
    if (lineObj.lineStyle == LineStyle.fullLine ||
        lineObj.p1 == null ||
        lineObj.p2 == null) {
      return true;
    }
    final p1 = lineObj.p1!;
    final p2 = lineObj.p2!;
    if (geometry == GeometryKind.spherical &&
        lineObj.lineStyle == LineStyle.ray) {
      final s1 = SphericalGeometry.fromDiskCoords(p1.x, p1.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2.x, p2.y);
      final sp = SphericalGeometry.fromDiskCoords(pt.x, pt.y);
      final normal = s1.greatCircleNormal(s2);
      if (normal == null) return true;
      final tangent = normal.cross(s1);
      return sp.dot(tangent) >= -1e-3;
    }
    final d12 = _dist(p1, p2, geometry);
    final d1p = _dist(p1, pt, geometry);
    final dp2 = _dist(pt, p2, geometry);
    if (lineObj.lineStyle == LineStyle.segment) {
      return (d1p + dp2 - d12).abs() <= 1e-3;
    }
    // LineStyle.ray: pt must lie on the ray starting at p1 through p2
    // (either between p1 and p2, or past p2 so p2 lies between p1 and pt).
    return (d1p + dp2 - d12).abs() <= 1e-3 || (d12 + dp2 - d1p).abs() <= 1e-3;
  }

  List<HyperbolicPoint> _intersectSphericalLineCircle(
    LineObject lineObj,
    CircleObject circleObj,
  ) {
    if (lineObj.p1 == null || lineObj.p2 == null || circleObj.circle == null) {
      return const [];
    }
    final n = SphericalGeometry.fromDiskCoords(lineObj.p1!.x, lineObj.p1!.y)
        .greatCircleNormal(
          SphericalGeometry.fromDiskCoords(lineObj.p2!.x, lineObj.p2!.y),
        );
    if (n == null) return const [];
    final c = SphericalGeometry.fromDiskCoords(
      circleObj.circle!.hyperbolicCenter.x,
      circleObj.circle!.hyperbolicCenter.y,
    );
    final d = math.cos(circleObj.circle!.hyperbolicRadius);
    return intersectSpherePlanes(n, 0.0, c, d);
  }

  List<HyperbolicPoint> _intersectSphericalCircles(
    CircleObject c1Obj,
    CircleObject c2Obj,
  ) {
    if (c1Obj.circle == null || c2Obj.circle == null) return const [];
    final c1 = SphericalGeometry.fromDiskCoords(
      c1Obj.circle!.hyperbolicCenter.x,
      c1Obj.circle!.hyperbolicCenter.y,
    );
    final c2 = SphericalGeometry.fromDiskCoords(
      c2Obj.circle!.hyperbolicCenter.x,
      c2Obj.circle!.hyperbolicCenter.y,
    );
    final d1 = math.cos(c1Obj.circle!.hyperbolicRadius);
    final d2 = math.cos(c2Obj.circle!.hyperbolicRadius);
    return intersectSpherePlanes(c1, d1, c2, d2);
  }

  /// Intersects two planes `n1 · x = d1` and `n2 · x = d2` with the unit sphere.
  static List<HyperbolicPoint> intersectSpherePlanes(
    SpherePoint n1,
    double d1,
    SpherePoint n2,
    double d2,
  ) {
    final cross = n1.cross(n2);
    final crossSq = cross.normSquared;
    if (crossSq < 1e-12) return const [];
    final n1n2 = n1.dot(n2);
    final denom = 1.0 - n1n2 * n1n2;
    if (denom < 1e-12) return const [];

    final a = (d1 - d2 * n1n2) / denom;
    final b = (d2 - d1 * n1n2) / denom;
    final px = a * n1.x + b * n2.x;
    final py = a * n1.y + b * n2.y;
    final pz = a * n1.z + b * n2.z;
    final pSq = px * px + py * py + pz * pz;
    final hSq = 1.0 - pSq;
    if (hSq < -1e-6) return const [];
    if (hSq <= 1e-9) {
      return [
        SphericalGeometry.toDiskCoords(SpherePoint.normalized(px, py, pz)),
      ];
    }
    final t = math.sqrt(hSq / crossSq);
    return [
      SphericalGeometry.toDiskCoords(
        SpherePoint.normalized(
          px + t * cross.x,
          py + t * cross.y,
          pz + t * cross.z,
        ),
      ),
      SphericalGeometry.toDiskCoords(
        SpherePoint.normalized(
          px - t * cross.x,
          py - t * cross.y,
          pz - t * cross.z,
        ),
      ),
    ];
  }

  List<HyperbolicPoint> _intersectLineCircleByGeometry(
    LineObject lineObj,
    CircleObject circleObj,
    GeometryKind geometry,
  ) {
    if (geometry == GeometryKind.euclidean) {
      if (lineObj.p1 == null ||
          lineObj.p2 == null ||
          circleObj.circle == null) {
        return const [];
      }
      return EuclideanGeometry.lineCircleIntersections(
        lineObj.p1!,
        lineObj.p2!,
        circleObj.circle!.hyperbolicCenter,
        circleObj.circle!.hyperbolicRadius / 2.0,
      );
    }
    if (geometry == GeometryKind.spherical) {
      return _intersectSphericalLineCircle(lineObj, circleObj);
    }
    if (lineObj.line == null || circleObj.circle == null) return const [];
    return intersectLineCircle(lineObj.line!, circleObj.circle!);
  }

  List<HyperbolicPoint> computeIntersections(ConstraintLookup lookup) {
    final obj1 = lookup.getObject(obj1Id);
    final obj2 = lookup.getObject(obj2Id);
    if (obj1 == null || obj2 == null) return const [];

    List<HyperbolicPoint> raw = const [];
    if (obj1 is LineObject && obj2 is LineObject) {
      if (lookup.geometry == GeometryKind.euclidean) {
        if (obj1.p1 != null &&
            obj1.p2 != null &&
            obj2.p1 != null &&
            obj2.p2 != null) {
          final hit = EuclideanGeometry.lineIntersection(
            obj1.p1!,
            obj1.p2!,
            obj2.p1!,
            obj2.p2!,
          );
          raw = hit != null ? [hit] : const [];
        }
      } else if (lookup.geometry == GeometryKind.spherical) {
        if (obj1.p1 != null &&
            obj1.p2 != null &&
            obj2.p1 != null &&
            obj2.p2 != null) {
          final n1 = SphericalGeometry.fromDiskCoords(obj1.p1!.x, obj1.p1!.y)
              .greatCircleNormal(
                SphericalGeometry.fromDiskCoords(obj1.p2!.x, obj1.p2!.y),
              );
          final n2 = SphericalGeometry.fromDiskCoords(obj2.p1!.x, obj2.p1!.y)
              .greatCircleNormal(
                SphericalGeometry.fromDiskCoords(obj2.p2!.x, obj2.p2!.y),
              );
          if (n1 != null && n2 != null) {
            final hits = SpherePoint.greatCircleIntersections(n1, n2);
            if (hits != null) {
              raw = [
                SphericalGeometry.toDiskCoords(hits.$1),
                SphericalGeometry.toDiskCoords(hits.$2),
              ];
            }
          }
        }
      } else if (obj1.line != null && obj2.line != null) {
        raw = intersectLineLine(obj1.line!, obj2.line!);
      }
    } else if (obj1 is LineObject && obj2 is CircleObject) {
      raw = _intersectLineCircleByGeometry(obj1, obj2, lookup.geometry);
    } else if (obj1 is CircleObject && obj2 is LineObject) {
      raw = _intersectLineCircleByGeometry(obj2, obj1, lookup.geometry);
    } else if (obj1 is CircleObject && obj2 is CircleObject) {
      if (lookup.geometry == GeometryKind.euclidean) {
        if (obj1.circle != null && obj2.circle != null) {
          raw = EuclideanGeometry.circleCircleIntersections(
            obj1.circle!.hyperbolicCenter,
            obj1.circle!.hyperbolicRadius / 2.0,
            obj2.circle!.hyperbolicCenter,
            obj2.circle!.hyperbolicRadius / 2.0,
          );
        }
      } else if (lookup.geometry == GeometryKind.spherical) {
        raw = _intersectSphericalCircles(obj1, obj2);
      } else if (obj1.circle != null && obj2.circle != null) {
        raw = intersectCircleCircle(obj1.circle!, obj2.circle!);
      }
    }
    if (raw.isEmpty) return const [];
    return raw.where((pt) {
      if (obj1 is LineObject && !_onLineStyle(obj1, pt, lookup.geometry)) {
        return false;
      }
      if (obj2 is LineObject && !_onLineStyle(obj2, pt, lookup.geometry)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  void evaluate(ConstraintLookup lookup) {
    final ptObj = lookup.getPoint(pointId);
    if (ptObj == null) return;

    final intersections = computeIntersections(lookup);
    if (index < 0 || index >= intersections.length) {
      if (ptObj.visible) {
        ptObj.visible = false;
        _hiddenBecauseUndefined = true;
      }
      return;
    }

    if (_hiddenBecauseUndefined) {
      ptObj.visible = true;
      _hiddenBecauseUndefined = false;
    }
    if (lookup.geometry == GeometryKind.spherical) {
      ptObj.setSpherePoint(
        SphericalGeometry.fromDiskCoords(
          intersections[index].x,
          intersections[index].y,
        ),
      );
    } else {
      ptObj.point = intersections[index];
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    map['index'] = index;
    return map;
  }

  factory IntersectionConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return IntersectionConstraint(
      id: json['id'] as String,
      obj1Id: inputs[0],
      obj2Id: inputs[1],
      pointId: outputs[0],
      index: (json['index'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  IntersectionConstraint clone() => IntersectionConstraint(
    id: id,
    obj1Id: obj1Id,
    obj2Id: obj2Id,
    pointId: pointId,
    index: index,
  );
}
