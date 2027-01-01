import 'dart:math' as math;
import '../geometry.dart';
import '../geometry_engine.dart';
import '../objects/objects.dart';
import '../transform.dart';
import 'constraint.dart';
import 'intersection_constraints.dart';

/// A free point constraint.
///
/// If [xNumberId] and [yNumberId] are provided, the point is driven by those two
/// numbers. Otherwise, the point is directly positioned by the user.
class FreePointConstraint extends Constraint {
  final String? xNumberId;
  final String? yNumberId;

  FreePointConstraint({
    required super.id,
    required String pointId,
    this.xNumberId,
    this.yNumberId,
  }) : super(
         inputIds: [
           if (xNumberId != null) xNumberId,
           if (yNumberId != null) yNumberId,
         ],
         outputIds: [pointId],
       );

  @override
  String get type => 'freePoint';

  String get pointId => outputIds.first;

  @override
  void evaluate(ConstraintLookup lookup) {
    final ptObj = lookup.getPoint(pointId);
    if (ptObj == null) return;

    if (xNumberId != null && yNumberId != null) {
      final xNum = lookup.getNumber(xNumberId!);
      final yNum = lookup.getNumber(yNumberId!);
      if (xNum != null && yNum != null) {
        ptObj.point = HyperbolicPoint(xNum.value, yNum.value);
        ptObj.spherePoint = null;
      }
    }

    // Clamp point strictly inside unit disk (hyperbolic mode only):
    if (lookup.geometry == GeometryKind.hyperbolic &&
        !ptObj.point.isInsideDisk) {
      final unit = ptObj.point.normalized();
      ptObj.point = HyperbolicPoint.nearBoundary(unit.x, unit.y, 1e-12);
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    if (xNumberId != null) map['xNumberId'] = xNumberId;
    if (yNumberId != null) map['yNumberId'] = yNumberId;
    return map;
  }

  factory FreePointConstraint.fromJson(Map<String, dynamic> json) {
    final outputs = List<String>.from(json['outputIds'] as List);
    return FreePointConstraint(
      id: json['id'] as String,
      pointId: outputs.first,
      xNumberId: json['xNumberId'] as String?,
      yNumberId: json['yNumberId'] as String?,
    );
  }

  @override
  FreePointConstraint clone() => FreePointConstraint(
    id: id,
    pointId: pointId,
    xNumberId: xNumberId,
    yNumberId: yNumberId,
  );
}

/// A point constrained to lie on a hyperbolic line/segment.
///
/// If [lineId] is a full line, [paramNumberId] represents hyperbolic arc length
/// from the point on the line closest to the origin. If [lineId] is a segment,
/// [paramNumberId] represents the fractional distance in [0, 1].
class PointOnLineConstraint extends Constraint {
  PointOnLineConstraint({
    required super.id,
    required String lineId,
    required String paramNumberId,
    required String pointId,
  }) : super(inputIds: [lineId, paramNumberId], outputIds: [pointId]);

  @override
  String get type => 'pointOnLine';

  String get lineId => inputIds[0];
  String get paramNumberId => inputIds[1];
  String get pointId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final lineObj = lookup.getLine(lineId);
    final paramNum = lookup.getNumber(paramNumberId);
    final ptObj = lookup.getPoint(pointId);
    if (lineObj == null || paramNum == null || ptObj == null) return;

    if (lookup.geometry == GeometryKind.euclidean) {
      final p1 = lineObj.p1;
      final p2 = lineObj.p2;
      if (p1 == null || p2 == null) return;
      if (lineObj.lineStyle == LineStyle.segment) {
        final t = paramNum.value;
        ptObj.point = HyperbolicPoint(
          p1.x + t * (p2.x - p1.x),
          p1.y + t * (p2.y - p1.y),
        );
      } else {
        final dx = p2.x - p1.x;
        final dy = p2.y - p1.y;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len < 1e-12) return;
        final s = paramNum.value / 2.0;
        ptObj.point = HyperbolicPoint(p1.x + s * dx / len, p1.y + s * dy / len);
      }
      return;
    }

    if (lookup.geometry == GeometryKind.spherical) {
      final p1 = lineObj.p1;
      final p2 = lineObj.p2;
      if (p1 == null || p2 == null) return;
      final s1 = SphericalGeometry.fromDiskCoords(p1.x, p1.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2.x, p2.y);
      final n = s1.greatCircleNormal(s2);
      if (n == null) return;
      final tan = n.cross(s1);
      final tanNorm = tan.norm;
      if (tanNorm < 1e-12) return;
      final u = SpherePoint.normalized(
        tan.x / tanNorm,
        tan.y / tanNorm,
        tan.z / tanNorm,
      );
      final angle = lineObj.lineStyle == LineStyle.segment
          ? paramNum.value * s1.arcLength(s2)
          : paramNum.value;
      final c = math.cos(angle);
      final s = math.sin(angle);
      ptObj.setSpherePoint(
        SpherePoint.normalized(
          c * s1.x + s * u.x,
          c * s1.y + s * u.y,
          c * s1.z + s * u.z,
        ),
      );
      return;
    }

    if (lineObj.line == null) return;

    if (lineObj.lineStyle == LineStyle.segment &&
        lineObj.p1 != null &&
        lineObj.p2 != null) {
      final segment = HyperbolicSegment(lineObj.p1!, lineObj.p2!);
      ptObj.point = segment.pointAtFraction(paramNum.value);
    } else {
      // For a line, treat param.value as distance along line:
      final line = lineObj.line!;
      HyperbolicPoint pRef;
      if (line.isDiameter) {
        pRef = const HyperbolicPoint.origin();
      } else {
        final double d = line.euclideanCenter.magnitude;
        final double rClosest = d - line.euclideanRadius;
        pRef = line.euclideanCenter.normalized().scale(rClosest);
      }

      // Translate pRef to origin:
      final mobius = MobiusTransform.translationOnly(pRef);
      // Direction along line in transformed space:
      final normal = line.normalAt(pRef);
      final tangent = mobius
          .apply(pRef + HyperbolicPoint(-normal.y, normal.x).scale(0.01))
          .normalized();

      final double targetRho = paramNum.value;
      final double targetR = hyperbolicDistanceToRadius(targetRho.abs());
      final sign = targetRho >= 0 ? 1.0 : -1.0;
      final targetAtOrigin = tangent.scale(targetR * sign);

      ptObj.point = mobius.inverse(targetAtOrigin);
    }
  }

  factory PointOnLineConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return PointOnLineConstraint(
      id: json['id'] as String,
      lineId: inputs[0],
      paramNumberId: inputs[1],
      pointId: outputs[0],
    );
  }

  @override
  PointOnLineConstraint clone() => PointOnLineConstraint(
    id: id,
    lineId: lineId,
    paramNumberId: paramNumberId,
    pointId: pointId,
  );
}

/// A point constrained to lie on a hyperbolic circle at angle [angleNumberId].
class PointOnCircleConstraint extends Constraint {
  PointOnCircleConstraint({
    required super.id,
    required String circleId,
    required String angleNumberId,
    required String pointId,
  }) : super(inputIds: [circleId, angleNumberId], outputIds: [pointId]);

  @override
  String get type => 'pointOnCircle';

  String get circleId => inputIds[0];
  String get angleNumberId => inputIds[1];
  String get pointId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final circleObj = lookup.getCircle(circleId);
    final angleNum = lookup.getNumber(angleNumberId);
    final ptObj = lookup.getPoint(pointId);
    if (circleObj == null || angleNum == null || ptObj == null) return;
    if (circleObj.circle == null) return;

    final c = circleObj.circle!.hyperbolicCenter;
    final rho = circleObj.circle!.hyperbolicRadius;
    final theta = angleNum.value;
    if (lookup.geometry == GeometryKind.euclidean) {
      final r = rho / 2.0;
      ptObj.point = HyperbolicPoint(
        c.x + r * math.cos(theta),
        c.y + r * math.sin(theta),
      );
      return;
    }
    if (lookup.geometry == GeometryKind.spherical) {
      final sc = SphericalGeometry.fromDiskCoords(c.x, c.y);
      final ref = sc.z.abs() < 0.9
          ? const SpherePoint(0, 0, 1)
          : const SpherePoint(1, 0, 0);
      final d = ref.dot(sc);
      final e1 = SpherePoint.normalized(
        ref.x - d * sc.x,
        ref.y - d * sc.y,
        ref.z - d * sc.z,
      );
      final e2 = sc.cross(e1);
      final ct = math.cos(theta);
      final st = math.sin(theta);
      final dir = SpherePoint(
        ct * e1.x + st * e2.x,
        ct * e1.y + st * e2.y,
        ct * e1.z + st * e2.z,
      );
      final cr = math.cos(rho);
      final sr = math.sin(rho);
      ptObj.setSpherePoint(
        SpherePoint.normalized(
          cr * sc.x + sr * dir.x,
          cr * sc.y + sr * dir.y,
          cr * sc.z + sr * dir.z,
        ),
      );
      return;
    }

    ptObj.point = circleObj.circle!.pointAtAngle(theta);
  }

  factory PointOnCircleConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return PointOnCircleConstraint(
      id: json['id'] as String,
      circleId: inputs[0],
      angleNumberId: inputs[1],
      pointId: outputs[0],
    );
  }

  @override
  PointOnCircleConstraint clone() => PointOnCircleConstraint(
    id: id,
    circleId: circleId,
    angleNumberId: angleNumberId,
    pointId: pointId,
  );
}

/// A point constrained to be the hyperbolic midpoint of two points.
class MidpointConstraint extends Constraint {
  MidpointConstraint({
    required super.id,
    required String p1Id,
    required String p2Id,
    required String pointId,
  }) : super(inputIds: [p1Id, p2Id], outputIds: [pointId]);

  @override
  String get type => 'midpoint';

  String get p1Id => inputIds[0];
  String get p2Id => inputIds[1];
  String get pointId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final p1 = lookup.getPoint(p1Id);
    final p2 = lookup.getPoint(p2Id);
    final pt = lookup.getPoint(pointId);
    if (p1 == null || p2 == null || pt == null) return;

    if (p1.point == p2.point) {
      pt.point = p1.point;
      return;
    }

    if (lookup.geometry == GeometryKind.euclidean) {
      pt.point = EuclideanGeometry.midpoint(p1.point, p2.point);
      return;
    }
    if (lookup.geometry == GeometryKind.spherical) {
      final s1 = SphericalGeometry.fromDiskCoords(p1.point.x, p1.point.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2.point.x, p2.point.y);
      final mid = s1.midpoint(s2);
      if (mid != null) {
        pt.setSpherePoint(mid);
      }
      return;
    }

    pt.point = HyperbolicSegment(p1.point, p2.point).midpoint;
  }

  factory MidpointConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return MidpointConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      p2Id: inputs[1],
      pointId: outputs[0],
    );
  }

  @override
  MidpointConstraint clone() =>
      MidpointConstraint(id: id, p1Id: p1Id, p2Id: p2Id, pointId: pointId);
}

/// A point constrained to form an equilateral triangle with [p1Id] and [p2Id].
class EquilateralPointConstraint extends Constraint {
  EquilateralPointConstraint({
    required super.id,
    required String p1Id,
    required String p2Id,
    required String pointId,
  }) : super(inputIds: [p1Id, p2Id], outputIds: [pointId]);

  @override
  String get type => 'equilateralPoint';

  String get p1Id => inputIds[0];
  String get p2Id => inputIds[1];
  String get pointId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final p1 = lookup.getPoint(p1Id);
    final p2 = lookup.getPoint(p2Id);
    final pt = lookup.getPoint(pointId);
    if (p1 == null || p2 == null || pt == null) return;
    if (p1.point == p2.point) return;

    final List<HyperbolicPoint> intersections;
    if (lookup.geometry == GeometryKind.euclidean) {
      final r = p1.point.euclideanDistance(p2.point);
      intersections = EuclideanGeometry.circleCircleIntersections(
        p1.point,
        r,
        p2.point,
        r,
      );
    } else if (lookup.geometry == GeometryKind.spherical) {
      final s1 = SphericalGeometry.fromDiskCoords(p1.point.x, p1.point.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2.point.x, p2.point.y);
      final d = math.cos(s1.arcLength(s2));
      intersections = IntersectionConstraint.intersectSpherePlanes(
        s1,
        d,
        s2,
        d,
      );
    } else {
      final c1 = HyperbolicCircle.fromPoints(p1.point, p2.point);
      final c2 = HyperbolicCircle.fromPoints(p2.point, p1.point);
      intersections = intersectCircleCircle(c1, c2);
    }
    if (intersections.isEmpty) return;

    if (intersections.length == 1) {
      if (lookup.geometry == GeometryKind.spherical) {
        pt.setSpherePoint(
          SphericalGeometry.fromDiskCoords(
            intersections.first.x,
            intersections.first.y,
          ),
        );
      } else {
        pt.point = intersections.first;
      }
      return;
    }

    // Select the intersection that maintains positive (counterclockwise) orientation:
    final dx = p2.point.x - p1.point.x;
    final dy = p2.point.y - p1.point.y;
    final target = intersections.firstWhere(
      (p) => dx * (p.y - p1.point.y) - dy * (p.x - p1.point.x) > 0,
      orElse: () => intersections.first,
    );
    if (lookup.geometry == GeometryKind.spherical) {
      pt.setSpherePoint(SphericalGeometry.fromDiskCoords(target.x, target.y));
    } else {
      pt.point = target;
    }
  }

  factory EquilateralPointConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return EquilateralPointConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      p2Id: inputs[1],
      pointId: outputs[0],
    );
  }

  @override
  EquilateralPointConstraint clone() => EquilateralPointConstraint(
    id: id,
    p1Id: p1Id,
    p2Id: p2Id,
    pointId: pointId,
  );
}

/// A summit vertex of a Saccheri quadrilateral on base [p1Id]-[p2Id] with leg
/// length d([p1Id], [heightPointId]). [index] = 0 gives the vertex above
/// [p1Id]; [index] = 1 gives the vertex above [p2Id] on the same side of the
/// base line.
class SaccheriSummitConstraint extends Constraint {
  final int index;

  SaccheriSummitConstraint({
    required super.id,
    required String p1Id,
    required String p2Id,
    required String heightPointId,
    required String pointId,
    this.index = 0,
  }) : super(inputIds: [p1Id, p2Id, heightPointId], outputIds: [pointId]);

  @override
  String get type => 'saccheriSummit';

  String get p1Id => inputIds[0];
  String get p2Id => inputIds[1];
  String get heightPointId => inputIds[2];
  String get pointId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final aObj = lookup.getPoint(p1Id);
    final bObj = lookup.getPoint(p2Id);
    final hObj = lookup.getPoint(heightPointId);
    final outObj = lookup.getPoint(pointId);
    if (aObj == null || bObj == null || hObj == null || outObj == null) return;
    if (aObj.point == bObj.point) return;

    final double h = aObj.point.hyperbolicDistance(hObj.point);
    if (h <= 1e-9) {
      outObj.point = index == 0 ? aObj.point : bObj.point;
      return;
    }

    // Map A -> origin and B -> positive x-axis.
    final m1 = MobiusTransform.translationOnly(aObj.point);
    final b1 = m1.apply(bObj.point);
    final mobius = MobiusTransform(translation: aObj.point, rotation: -b1.arg);
    final bPrime = mobius.apply(bObj.point);
    final hPrime = mobius.apply(hObj.point);
    final double side = hPrime.y < -1e-9 ? -1.0 : 1.0;
    final double t = hyperbolicDistanceToRadius(h);

    if (index == 0) {
      outObj.point = mobius.inverse(HyperbolicPoint(0.0, side * t));
    } else {
      final mB = MobiusTransform.translationOnly(bPrime);
      final cPrime = mB.inverse(HyperbolicPoint(0.0, side * t));
      outObj.point = mobius.inverse(cPrime);
    }
  }

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'index': index};

  factory SaccheriSummitConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return SaccheriSummitConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      p2Id: inputs[1],
      heightPointId: inputs[2],
      pointId: outputs[0],
      index: (json['index'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  SaccheriSummitConstraint clone() => SaccheriSummitConstraint(
    id: id,
    p1Id: p1Id,
    p2Id: p2Id,
    heightPointId: heightPointId,
    pointId: pointId,
    index: index,
  );
}
