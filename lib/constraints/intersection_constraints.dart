import '../objects/objects.dart';
import '../transform.dart';
import 'constraint.dart';

/// Intersection of two geometric objects (Line-Line, Line-Circle, Circle-Circle).
class IntersectionConstraint extends Constraint {
  final int index;
  bool _hiddenBecauseUndefined = false;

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

  bool _onLineStyle(LineObject lineObj, HyperbolicPoint pt) {
    if (lineObj.lineStyle == LineStyle.fullLine ||
        lineObj.p1 == null ||
        lineObj.p2 == null) {
      return true;
    }
    final p1 = lineObj.p1!;
    final p2 = lineObj.p2!;
    final d12 = p1.hyperbolicDistance(p2);
    final d1p = p1.hyperbolicDistance(pt);
    final dp2 = pt.hyperbolicDistance(p2);
    if (lineObj.lineStyle == LineStyle.segment) {
      return (d1p + dp2 - d12).abs() <= 1e-3;
    }
    // LineStyle.ray: pt must lie on the ray starting at p1 through p2
    // (either between p1 and p2, or past p2 so p2 lies between p1 and pt).
    return (d1p + dp2 - d12).abs() <= 1e-3 || (d12 + dp2 - d1p).abs() <= 1e-3;
  }

  List<HyperbolicPoint> computeIntersections(ConstraintLookup lookup) {
    final obj1 = lookup.getObject(obj1Id);
    final obj2 = lookup.getObject(obj2Id);
    if (obj1 == null || obj2 == null) return const [];

    List<HyperbolicPoint> raw = const [];
    if (obj1 is LineObject && obj2 is LineObject) {
      if (obj1.line != null && obj2.line != null) {
        raw = intersectLineLine(obj1.line!, obj2.line!);
      }
    } else if (obj1 is LineObject && obj2 is CircleObject) {
      if (obj1.line != null && obj2.circle != null) {
        raw = intersectLineCircle(obj1.line!, obj2.circle!);
      }
    } else if (obj1 is CircleObject && obj2 is LineObject) {
      if (obj2.line != null && obj1.circle != null) {
        raw = intersectLineCircle(obj2.line!, obj1.circle!);
      }
    } else if (obj1 is CircleObject && obj2 is CircleObject) {
      if (obj1.circle != null && obj2.circle != null) {
        raw = intersectCircleCircle(obj1.circle!, obj2.circle!);
      }
    }
    if (raw.isEmpty) return const [];
    return raw.where((pt) {
      if (obj1 is LineObject && !_onLineStyle(obj1, pt)) return false;
      if (obj2 is LineObject && !_onLineStyle(obj2, pt)) return false;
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
    ptObj.point = intersections[index];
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
