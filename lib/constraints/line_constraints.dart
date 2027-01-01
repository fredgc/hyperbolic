import 'dart:math' as math;
import '../geometry.dart';
import '../geometry_engine.dart';
import '../objects/objects.dart';
import '../transform.dart';
import 'constraint.dart';

SpherePoint _normSphere(SpherePoint p) => SpherePoint.normalized(p.x, p.y, p.z);

/// A hyperbolic geodesic, segment, or ray through two distinct points.
class LineThroughPointsConstraint extends Constraint {
  LineThroughPointsConstraint({
    required super.id,
    required String p1Id,
    required String p2Id,
    required String lineId,
  }) : super(inputIds: [p1Id, p2Id], outputIds: [lineId]);

  @override
  String get type => 'lineThroughPoints';

  String get p1Id => inputIds[0];
  String get p2Id => inputIds[1];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final p1Obj = lookup.getPoint(p1Id);
    final p2Obj = lookup.getPoint(p2Id);
    final lineObj = lookup.getLine(lineId);
    if (p1Obj == null || p2Obj == null || lineObj == null) return;

    if (p1Obj.point == p2Obj.point) {
      // Degenerate: cannot form line with identical points
      return;
    }

    lineObj.p1 = p1Obj.point;
    lineObj.p2 = p2Obj.point;
    if (lookup.geometry == GeometryKind.hyperbolic) {
      lineObj.line = HyperbolicLine.fromPoints(p1Obj.point, p2Obj.point);
    } else {
      lineObj.line ??= HyperbolicLine.fromPoints(
        p1Obj.point.magnitudeSquared < 0.99
            ? p1Obj.point
            : const HyperbolicPoint.origin(),
        p2Obj.point.magnitudeSquared < 0.99
            ? p2Obj.point
            : const HyperbolicPoint(0.5, 0.0),
      );
    }
  }

  factory LineThroughPointsConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return LineThroughPointsConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      p2Id: inputs[1],
      lineId: outputs[0],
    );
  }

  @override
  LineThroughPointsConstraint clone() => LineThroughPointsConstraint(
    id: id,
    p1Id: p1Id,
    p2Id: p2Id,
    lineId: lineId,
  );
}

/// A line through point [pointId] forming angle [angleNumberId] with [baseLineId].
class AngleLineConstraint extends Constraint {
  AngleLineConstraint({
    required super.id,
    required String baseLineId,
    required String pointId,
    required String angleNumberId,
    required String lineId,
  }) : super(
         inputIds: [baseLineId, pointId, angleNumberId],
         outputIds: [lineId],
       );

  @override
  String get type => 'angleLine';

  String get baseLineId => inputIds[0];
  String get pointId => inputIds[1];
  String get angleNumberId => inputIds[2];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final baseLineObj = lookup.getLine(baseLineId);
    final ptObj = lookup.getPoint(pointId);
    final angleNum = lookup.getNumber(angleNumberId);
    final lineObj = lookup.getLine(lineId);
    if (baseLineObj == null ||
        ptObj == null ||
        angleNum == null ||
        lineObj == null) {
      return;
    }

    if (lookup.geometry == GeometryKind.euclidean) {
      final a = baseLineObj.p1;
      final b = baseLineObj.p2;
      if (a == null || b == null) return;
      final baseAngle = math.atan2(b.y - a.y, b.x - a.x);
      final targetAngle = baseAngle + angleNum.value;
      lineObj.p1 = ptObj.point;
      lineObj.p2 = HyperbolicPoint(
        ptObj.point.x + math.cos(targetAngle),
        ptObj.point.y + math.sin(targetAngle),
      );
      return;
    }

    if (lookup.geometry == GeometryKind.spherical) {
      final a = baseLineObj.p1;
      final b = baseLineObj.p2;
      if (a == null || b == null) return;
      final sa = SphericalGeometry.fromDiskCoords(a.x, a.y);
      final sb = SphericalGeometry.fromDiskCoords(b.x, b.y);
      final n = sa.greatCircleNormal(sb);
      if (n == null) return;
      final sp = SphericalGeometry.fromDiskCoords(ptObj.point.x, ptObj.point.y);
      final proj = n.dot(sp);
      final footRaw = SpherePoint(
        sp.x - proj * n.x,
        sp.y - proj * n.y,
        sp.z - proj * n.z,
      );
      if (footRaw.norm < 1e-12) return;
      final foot = _normSphere(footRaw);
      final baseTan = _normSphere(n.cross(foot));
      final crossTan = _normSphere(foot.cross(baseTan));
      final c = math.cos(angleNum.value);
      final s = math.sin(angleNum.value);
      final dir = SpherePoint.normalized(
        c * baseTan.x + s * crossTan.x,
        c * baseTan.y + s * crossTan.y,
        c * baseTan.z + s * crossTan.z,
      );
      final other = dir.dot(sp).abs() < 0.999999
          ? SpherePoint.normalized(
              dir.x - dir.dot(sp) * sp.x,
              dir.y - dir.dot(sp) * sp.y,
              dir.z - dir.dot(sp) * sp.z,
            )
          : n;
      lineObj.p1 = ptObj.point;
      lineObj.p2 = SphericalGeometry.toDiskCoords(other);
      return;
    }

    if (baseLineObj.line == null) return;

    final baseLine = baseLineObj.line!;
    final pt = ptObj.point;
    // Project point to baseline if needed to get tangent direction:
    final foot = baseLine.containsPoint(pt) ? pt : baseLine.projectPoint(pt);
    final baseTangent = baseLine.tangentAt(foot);
    final double baseAngle = math.atan2(baseTangent.y, baseTangent.x);

    final double targetAngle = baseAngle + angleNum.value;
    lineObj.line = HyperbolicLine.fromPointAndAngle(pt, targetAngle);
  }

  factory AngleLineConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return AngleLineConstraint(
      id: json['id'] as String,
      baseLineId: inputs[0],
      pointId: inputs[1],
      angleNumberId: inputs[2],
      lineId: outputs[0],
    );
  }

  @override
  AngleLineConstraint clone() => AngleLineConstraint(
    id: id,
    baseLineId: baseLineId,
    pointId: pointId,
    angleNumberId: angleNumberId,
    lineId: lineId,
  );
}

/// A geodesic line perpendicular to [baseLineId] passing through [pointId].
class PerpendicularLineConstraint extends Constraint {
  PerpendicularLineConstraint({
    required super.id,
    required String baseLineId,
    required String pointId,
    required String lineId,
  }) : super(inputIds: [baseLineId, pointId], outputIds: [lineId]);

  @override
  String get type => 'perpendicularLine';

  String get baseLineId => inputIds[0];
  String get pointId => inputIds[1];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final baseLineObj = lookup.getLine(baseLineId);
    final ptObj = lookup.getPoint(pointId);
    final lineObj = lookup.getLine(lineId);
    if (baseLineObj == null || ptObj == null || lineObj == null) return;

    if (lookup.geometry == GeometryKind.euclidean) {
      final a = baseLineObj.p1;
      final b = baseLineObj.p2;
      if (a == null || b == null) return;
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      if (dx * dx + dy * dy < 1e-18) return;
      final p = ptObj.point;
      lineObj.p1 = p;
      lineObj.p2 = HyperbolicPoint(p.x - dy, p.y + dx);
      return;
    }

    if (lookup.geometry == GeometryKind.spherical) {
      final a = baseLineObj.p1;
      final b = baseLineObj.p2;
      if (a == null || b == null) return;
      final sa = SphericalGeometry.fromDiskCoords(a.x, a.y);
      final sb = SphericalGeometry.fromDiskCoords(b.x, b.y);
      final n = sa.greatCircleNormal(sb);
      if (n == null) return;
      final sp = SphericalGeometry.fromDiskCoords(ptObj.point.x, ptObj.point.y);
      // If sp is a pole of the base great circle, any meridian through sp is
      // perpendicular to the base.
      final SpherePoint second;
      if (sp.cross(n).norm < 1e-9) {
        final axis = n.x.abs() < 0.9
            ? const SpherePoint(1, 0, 0)
            : const SpherePoint(0, 1, 0);
        second = _normSphere(n.cross(axis));
      } else {
        second = n;
      }
      lineObj.p1 = ptObj.point;
      lineObj.p2 = SphericalGeometry.toDiskCoords(second);
      return;
    }

    if (baseLineObj.line == null) return;

    lineObj.line = baseLineObj.line!.perpendicularAt(ptObj.point);
  }

  factory PerpendicularLineConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return PerpendicularLineConstraint(
      id: json['id'] as String,
      baseLineId: inputs[0],
      pointId: inputs[1],
      lineId: outputs[0],
    );
  }

  @override
  PerpendicularLineConstraint clone() => PerpendicularLineConstraint(
    id: id,
    baseLineId: baseLineId,
    pointId: pointId,
    lineId: lineId,
  );
}

/// A geodesic perpendicular bisector of the segment between [p1Id] and [p2Id].
class PerpendicularBisectorConstraint extends Constraint {
  PerpendicularBisectorConstraint({
    required super.id,
    required String p1Id,
    required String p2Id,
    required String lineId,
  }) : super(inputIds: [p1Id, p2Id], outputIds: [lineId]);

  @override
  String get type => 'perpendicularBisector';

  String get p1Id => inputIds[0];
  String get p2Id => inputIds[1];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final p1Obj = lookup.getPoint(p1Id);
    final p2Obj = lookup.getPoint(p2Id);
    final lineObj = lookup.getLine(lineId);
    if (p1Obj == null || p2Obj == null || lineObj == null) return;
    if (p1Obj.point == p2Obj.point) return;

    if (lookup.geometry == GeometryKind.euclidean) {
      final p1 = p1Obj.point;
      final p2 = p2Obj.point;
      final dx = p2.x - p1.x;
      final dy = p2.y - p1.y;
      if (dx * dx + dy * dy < 1e-18) return;
      final mid = HyperbolicPoint((p1.x + p2.x) / 2.0, (p1.y + p2.y) / 2.0);
      lineObj.p1 = mid;
      lineObj.p2 = HyperbolicPoint(mid.x - dy, mid.y + dx);
      return;
    }

    if (lookup.geometry == GeometryKind.spherical) {
      final s1 = SphericalGeometry.fromDiskCoords(p1Obj.point.x, p1Obj.point.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2Obj.point.x, p2Obj.point.y);
      final n = s1.greatCircleNormal(s2);
      final mid = s1.midpoint(s2);
      if (n == null || mid == null) return;
      lineObj.p1 = SphericalGeometry.toDiskCoords(mid);
      lineObj.p2 = SphericalGeometry.toDiskCoords(n);
      return;
    }

    final segment = HyperbolicSegment(p1Obj.point, p2Obj.point);
    final mid = segment.midpoint;
    lineObj.line = segment.line.perpendicularAt(mid);
  }

  factory PerpendicularBisectorConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return PerpendicularBisectorConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      p2Id: inputs[1],
      lineId: outputs[0],
    );
  }

  @override
  PerpendicularBisectorConstraint clone() => PerpendicularBisectorConstraint(
    id: id,
    p1Id: p1Id,
    p2Id: p2Id,
    lineId: lineId,
  );
}

/// A geodesic line or ray bisecting the angle at vertex [vertexId] between [p1Id] and [p2Id].
class AngleBisectorConstraint extends Constraint {
  AngleBisectorConstraint({
    required super.id,
    required String p1Id,
    required String vertexId,
    required String p2Id,
    required String lineId,
  }) : super(inputIds: [p1Id, vertexId, p2Id], outputIds: [lineId]);

  @override
  String get type => 'angleBisector';

  String get p1Id => inputIds[0];
  String get vertexId => inputIds[1];
  String get p2Id => inputIds[2];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final p1Obj = lookup.getPoint(p1Id);
    final vObj = lookup.getPoint(vertexId);
    final p2Obj = lookup.getPoint(p2Id);
    final lineObj = lookup.getLine(lineId);
    if (p1Obj == null || vObj == null || p2Obj == null || lineObj == null) {
      return;
    }
    if (p1Obj.point == vObj.point || p2Obj.point == vObj.point) return;

    if (lookup.geometry == GeometryKind.euclidean) {
      final v = vObj.point;
      final dx1 = p1Obj.point.x - v.x;
      final dy1 = p1Obj.point.y - v.y;
      final dx2 = p2Obj.point.x - v.x;
      final dy2 = p2Obj.point.y - v.y;
      final m1 = math.sqrt(dx1 * dx1 + dy1 * dy1);
      final m2 = math.sqrt(dx2 * dx2 + dy2 * dy2);
      if (m1 < 1e-12 || m2 < 1e-12) return;
      final u1x = dx1 / m1;
      final u1y = dy1 / m1;
      final u2x = dx2 / m2;
      final u2y = dy2 / m2;
      var bx = u1x + u2x;
      var by = u1y + u2y;
      final bm = math.sqrt(bx * bx + by * by);
      if (bm < 1e-12) {
        bx = -u1y;
        by = u1x;
      } else {
        bx /= bm;
        by /= bm;
      }
      lineObj.p1 = v;
      lineObj.p2 = HyperbolicPoint(v.x + bx, v.y + by);
      return;
    }

    if (lookup.geometry == GeometryKind.spherical) {
      final sv = SphericalGeometry.fromDiskCoords(vObj.point.x, vObj.point.y);
      final s1 = SphericalGeometry.fromDiskCoords(p1Obj.point.x, p1Obj.point.y);
      final s2 = SphericalGeometry.fromDiskCoords(p2Obj.point.x, p2Obj.point.y);
      final d1 = s1.dot(sv);
      final d2 = s2.dot(sv);
      final t1Raw = SpherePoint(
        s1.x - d1 * sv.x,
        s1.y - d1 * sv.y,
        s1.z - d1 * sv.z,
      );
      final t2Raw = SpherePoint(
        s2.x - d2 * sv.x,
        s2.y - d2 * sv.y,
        s2.z - d2 * sv.z,
      );
      if (t1Raw.norm < 1e-12 || t2Raw.norm < 1e-12) return;
      final t1 = _normSphere(t1Raw);
      final t2 = _normSphere(t2Raw);
      final sum = SpherePoint(t1.x + t2.x, t1.y + t2.y, t1.z + t2.z);
      final bisTan = sum.norm < 1e-12
          ? _normSphere(sv.cross(t1))
          : _normSphere(sum);
      lineObj.p1 = vObj.point;
      lineObj.p2 = SphericalGeometry.toDiskCoords(bisTan);
      return;
    }

    final v = vObj.point;
    final m = MobiusTransform.translationOnly(v);
    final p1Prime = m.apply(p1Obj.point);
    final p2Prime = m.apply(p2Obj.point);
    if (p1Prime.magnitudeSquared < 1e-12 || p2Prime.magnitudeSquared < 1e-12) {
      return;
    }

    final double a1 = p1Prime.arg;
    double a2 = p2Prime.arg;
    double diff = a2 - a1;
    while (diff > math.pi) {
      diff -= 2 * math.pi;
    }
    while (diff < -math.pi) {
      diff += 2 * math.pi;
    }
    final double bisectAngle = a1 + diff / 2.0;
    final bisectDirAtOrigin = HyperbolicPoint(
      math.cos(bisectAngle) * 0.5,
      math.sin(bisectAngle) * 0.5,
    );
    final bisectPtInDisk = m.inverse(bisectDirAtOrigin);

    lineObj.line = HyperbolicLine.fromPoints(v, bisectPtInDisk);
    lineObj.p1 = v;
    lineObj.p2 = bisectPtInDisk;
  }

  factory AngleBisectorConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return AngleBisectorConstraint(
      id: json['id'] as String,
      p1Id: inputs[0],
      vertexId: inputs[1],
      p2Id: inputs[2],
      lineId: outputs[0],
    );
  }

  @override
  AngleBisectorConstraint clone() => AngleBisectorConstraint(
    id: id,
    p1Id: p1Id,
    vertexId: vertexId,
    p2Id: p2Id,
    lineId: lineId,
  );
}

/// A geodesic through [pointId] asymptotic to [baseLineId] at one of its two
/// ideal endpoints ([index] = 0 or 1).
class LimitingParallelConstraint extends Constraint {
  final int index;

  LimitingParallelConstraint({
    required super.id,
    required String baseLineId,
    required String pointId,
    required String lineId,
    this.index = 0,
  }) : super(inputIds: [baseLineId, pointId], outputIds: [lineId]);

  @override
  String get type => 'limitingParallel';

  String get baseLineId => inputIds[0];
  String get pointId => inputIds[1];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final baseLineObj = lookup.getLine(baseLineId);
    final ptObj = lookup.getPoint(pointId);
    final lineObj = lookup.getLine(lineId);
    if (baseLineObj == null || ptObj == null || lineObj == null) return;
    if (baseLineObj.line == null) return;

    final ideal = index == 0
        ? baseLineObj.line!.idealPoint1
        : baseLineObj.line!.idealPoint2;
    lineObj.line = HyperbolicLine.fromPointAndIdeal(ptObj.point, ideal);
  }

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'index': index};

  factory LimitingParallelConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return LimitingParallelConstraint(
      id: json['id'] as String,
      baseLineId: inputs[0],
      pointId: inputs[1],
      lineId: outputs[0],
      index: (json['index'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  LimitingParallelConstraint clone() => LimitingParallelConstraint(
    id: id,
    baseLineId: baseLineId,
    pointId: pointId,
    lineId: lineId,
    index: index,
  );
}

/// The unique geodesic orthogonal to two ultraparallel lines [line1Id] and
/// [line2Id]. Automatically hides when the two lines intersect or are limiting
/// parallel.
class CommonPerpendicularConstraint extends Constraint {
  bool _hiddenBecauseUndefined = false;

  CommonPerpendicularConstraint({
    required super.id,
    required String line1Id,
    required String line2Id,
    required String lineId,
  }) : super(inputIds: [line1Id, line2Id], outputIds: [lineId]);

  @override
  String get type => 'commonPerpendicular';

  String get line1Id => inputIds[0];
  String get line2Id => inputIds[1];
  String get lineId => outputIds[0];

  @override
  void evaluate(ConstraintLookup lookup) {
    final l1Obj = lookup.getLine(line1Id);
    final l2Obj = lookup.getLine(line2Id);
    final outObj = lookup.getLine(lineId);
    if (l1Obj == null || l2Obj == null || outObj == null) return;
    if (l1Obj.line == null || l2Obj.line == null) return;

    final perp = HyperbolicLine.commonPerpendicular(l1Obj.line!, l2Obj.line!);
    if (perp == null) {
      if (outObj.visible) {
        outObj.visible = false;
        _hiddenBecauseUndefined = true;
      }
      return;
    }

    if (_hiddenBecauseUndefined) {
      outObj.visible = true;
      _hiddenBecauseUndefined = false;
    }
    outObj.line = perp;
  }

  factory CommonPerpendicularConstraint.fromJson(Map<String, dynamic> json) {
    final inputs = List<String>.from(json['inputIds'] as List);
    final outputs = List<String>.from(json['outputIds'] as List);
    return CommonPerpendicularConstraint(
      id: json['id'] as String,
      line1Id: inputs[0],
      line2Id: inputs[1],
      lineId: outputs[0],
    );
  }

  @override
  CommonPerpendicularConstraint clone() => CommonPerpendicularConstraint(
    id: id,
    line1Id: line1Id,
    line2Id: line2Id,
    lineId: lineId,
  );
}
