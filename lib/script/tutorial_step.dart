import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../constraints/constraints.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import '../transform.dart';
import 'macro.dart';

/// Visual cue rendered on the Poincaré disk canvas for a tutorial step.
enum TutorialCueKind {
  /// Pulsing target ring at a point (e.g. place point, pick A then B).
  pulsePoint,

  /// Moving hand icon dragging from [point] to [targetPoint].
  dragHand,

  /// Tapping hand icon at [point].
  tapHand,

  /// Pinch/zoom hand cue on the canvas.
  zoomHand,
}

/// Canvas overlay cue describing where to draw a pulse or moving hand.
class TutorialCanvasCue {
  final TutorialCueKind kind;
  final HyperbolicPoint? point;
  final HyperbolicPoint? targetPoint;

  const TutorialCanvasCue({required this.kind, this.point, this.targetPoint});
}

/// Base class for all step directives in a tutorial.
abstract class TutorialDirective {
  String get highlightId;
  String highlightIdFor(SceneView scene) => highlightId;
  HyperbolicPoint? highlightedPointFor(SceneView scene) => null;
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    final pt = highlightedPointFor(scene);
    if (pt == null) return null;
    return TutorialCanvasCue(kind: TutorialCueKind.pulsePoint, point: pt);
  }

  bool get isSetupAction => false;
  bool get canDoItForMe => false;

  bool isSatisfied(SceneView scene);
  String statusText(SceneView scene);
  void onStepStart(SceneView scene) {}
  void applyDoItForMe(SceneView scene) {}
}

/// A directive that requires the user to click Continue on the tutorial card.
class AcknowledgeDirective extends TutorialDirective {
  @override
  String get highlightId => 'card.ok';

  @override
  bool isSatisfied(SceneView scene) => false;

  @override
  String statusText(SceneView scene) => 'Click Continue to proceed.';
}

/// A setup directive that resets the canvas to an empty state.
class ResetDirective extends TutorialDirective {
  @override
  String get highlightId => 'canvas.main';

  @override
  bool get isSetupAction => true;

  @override
  bool isSatisfied(SceneView scene) => true;

  @override
  String statusText(SceneView scene) => 'Scene reset.';

  @override
  void onStepStart(SceneView scene) {
    scene.data.clear();
    scene.data.transform.resetAll();
    scene.selectObject(null);
    scene.requestRepaintScene();
  }
}

/// Setup action model describing an object to construct.
abstract class SetupItem {
  void apply(SceneView scene);
}

class SetupPointItem extends SetupItem {
  final String name;
  final double x;
  final double y;
  final bool locked;
  final bool visible;
  final int? color;

  SetupPointItem({
    required this.name,
    required this.x,
    required this.y,
    this.locked = false,
    this.visible = true,
    this.color,
  });

  @override
  void apply(SceneView scene) {
    final id = 'pt_${name}_${DateTime.now().microsecondsSinceEpoch}';
    final pt = PointObject(
      id: id,
      name: name,
      point: HyperbolicPoint(x, y),
      locked: locked,
      visible: visible,
      color: color ?? 7,
    );
    scene.data.graph.addObject(pt);
    scene.data.graph.addConstraint(
      FreePointConstraint(id: 'c_$id', pointId: id),
    );
  }
}

class SetupLineItem extends SetupItem {
  final String name;
  final String p1Name;
  final String p2Name;
  final LineStyle style;
  final bool visible;
  final int? color;

  SetupLineItem({
    required this.name,
    required this.p1Name,
    required this.p2Name,
    this.style = LineStyle.fullLine,
    this.visible = true,
    this.color,
  });

  @override
  void apply(SceneView scene) {
    final p1 = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == p1Name || p.id == p1Name,
    );
    final p2 = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == p2Name || p.id == p2Name,
    );

    final id = 'ln_${name}_${DateTime.now().microsecondsSinceEpoch}';
    final line = LineObject(
      id: id,
      name: name,
      p1: p1.point,
      p2: p2.point,
      lineStyle: style,
      visible: visible,
      color: color ?? 2,
    );
    scene.data.graph.addObject(line);
    scene.data.graph.addConstraint(
      LineThroughPointsConstraint(
        id: 'c_$id',
        p1Id: p1.id,
        p2Id: p2.id,
        lineId: id,
      ),
    );
  }
}

class SetupCircleItem extends SetupItem {
  final String name;
  final String centerName;
  final String pointName;
  final bool visible;
  final int? color;

  SetupCircleItem({
    required this.name,
    required this.centerName,
    required this.pointName,
    this.visible = true,
    this.color,
  });

  @override
  void apply(SceneView scene) {
    final center = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == centerName || p.id == centerName,
    );
    final pt = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == pointName || p.id == pointName,
    );

    final id = 'circ_${name}_${DateTime.now().microsecondsSinceEpoch}';
    final radius = center.point.hyperbolicDistance(pt.point);
    final circle = CircleObject(
      id: id,
      name: name,
      visible: visible,
      color: color ?? 3,
      circle: HyperbolicCircle(
        hyperbolicCenter: center.point,
        hyperbolicRadius: radius,
      ),
    );
    scene.data.graph.addObject(circle);
    scene.data.graph.addConstraint(
      CircleCenterPointConstraint(
        id: 'c_$id',
        centerId: center.id,
        pointOnCircleId: pt.id,
        circleId: id,
      ),
    );
  }
}

class SetupNumberItem extends SetupItem {
  final String name;
  final double value;

  SetupNumberItem({required this.name, required this.value});

  @override
  void apply(SceneView scene) {
    final id = 'num_${name}_${DateTime.now().microsecondsSinceEpoch}';
    final numObj = NumberObject(id: id, name: name, value: value);
    scene.data.graph.addObject(numObj);
  }
}

/// Setup directive that hides specific named objects when a step starts.
class HideObjectDirective extends TutorialDirective {
  final List<String> targetNames;

  HideObjectDirective(this.targetNames);

  @override
  String get highlightId => 'canvas.main';

  @override
  bool get isSetupAction => true;

  @override
  bool isSatisfied(SceneView scene) => true;

  @override
  String statusText(SceneView scene) => 'Objects hidden.';

  @override
  void onStepStart(SceneView scene) {
    for (final obj in scene.data.objects) {
      if (targetNames.contains(obj.name) || targetNames.contains(obj.id)) {
        obj.visible = false;
      }
    }
    scene.requestRepaintScene();
  }
}

/// Setup directive executing inline scene population.
class SetupDirective extends TutorialDirective {
  final List<SetupItem> items;

  SetupDirective(this.items);

  @override
  String get highlightId => 'canvas.main';

  @override
  bool get isSetupAction => true;

  @override
  bool isSatisfied(SceneView scene) => true;

  @override
  String statusText(SceneView scene) => 'Objects configured.';

  @override
  void onStepStart(SceneView scene) {
    for (final item in items) {
      item.apply(scene);
    }
    scene.data.graph.evaluateAll();
    scene.requestRepaintScene();
  }
}

/// Directive requiring a specific tool to be selected in the toolbar.
class ToolDirective extends TutorialDirective {
  final HyperbolicTool targetTool;

  ToolDirective(this.targetTool);

  @override
  String get highlightId => 'tool.${targetTool.name}';

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) => scene.currentTool.value == targetTool;

  @override
  String statusText(SceneView scene) =>
      'Select ${targetTool.label} tool  (Current: ${scene.currentTool.value.label})';

  @override
  void applyDoItForMe(SceneView scene) {
    scene.currentTool.value = targetTool;
  }
}

/// Directive requiring the user to add a point near a specified location or
/// constrained onto a line or circle.
class AddPointDirective extends TutorialDirective {
  final HyperbolicPoint targetPoint;
  final String? targetName;
  final String? onObjectName;
  final double tolerance;

  AddPointDirective({
    required this.targetPoint,
    this.targetName,
    this.onObjectName,
    this.tolerance = 0.3,
  });

  @override
  String get highlightId => 'canvas.point';

  SceneObject? _findTargetCurve(SceneView scene) {
    if (onObjectName == null) return null;
    final lower = onObjectName!.toLowerCase();
    if (lower == 'circle') {
      return scene.data.objects.whereType<CircleObject>().lastOrNull;
    }
    if (lower == 'line') {
      return scene.data.objects.whereType<LineObject>().lastOrNull;
    }
    for (final obj in scene.data.objects) {
      if ((obj is CircleObject || obj is LineObject) &&
          (obj.name == onObjectName || obj.id == onObjectName)) {
        return obj;
      }
    }
    return null;
  }

  @override
  HyperbolicPoint? highlightedPointFor(SceneView scene) =>
      onObjectName == null ? targetPoint : null;

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    if (onObjectName != null) {
      final curve = _findTargetCurve(scene);
      if (curve != null) {
        final pt = pickClearCurveTapPoint(scene, curve);
        if (pt != null) {
          return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: pt);
        }
      }
      return null;
    }
    return super.canvasCueFor(scene);
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    if (onObjectName != null) {
      final curve = _findTargetCurve(scene);
      if (curve == null) return false;
      for (final c in scene.data.constraints) {
        if (curve is CircleObject &&
            c is PointOnCircleConstraint &&
            c.circleId == curve.id) {
          final pt = scene.data.graph.getPoint(c.pointId);
          if (pt != null && (targetName == null || pt.name == targetName)) {
            return true;
          }
        }
        if (curve is LineObject &&
            c is PointOnLineConstraint &&
            c.lineId == curve.id) {
          final pt = scene.data.graph.getPoint(c.pointId);
          if (pt != null && (targetName == null || pt.name == targetName)) {
            return true;
          }
        }
      }
      return false;
    }
    for (final pt in scene.data.objects.whereType<PointObject>()) {
      if (targetName != null) {
        if (pt.name == targetName) return true;
      } else if (pt.point.euclideanDistance(targetPoint) <= tolerance) {
        return true;
      }
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    if (onObjectName != null) {
      return 'Place a point on $onObjectName';
    }
    return 'Click canvas near (${targetPoint.x.toStringAsFixed(2)}, ${targetPoint.y.toStringAsFixed(2)})';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    if (onObjectName != null) {
      final curve = _findTargetCurve(scene);
      PointObject? pt;
      if (curve is CircleObject && curve.circle != null) {
        pt = scene.createPointOnCircle(
          curve.id,
          curve.circle!.pointAtAngle(0.0),
        );
      } else if (curve is LineObject) {
        final nearPt = (curve.p1 != null && curve.p2 != null)
            ? HyperbolicSegment(curve.p1!, curve.p2!).midpoint
            : (curve.line?.projectPoint(const HyperbolicPoint.origin()) ??
                  const HyperbolicPoint.origin());
        pt = scene.createPointOnLine(curve.id, nearPt);
      }
      if (pt != null && targetName != null) {
        pt.name = targetName!;
        scene.requestRepaintScene();
      }
      return;
    }
    final pt = scene.createFreePoint(targetPoint);
    if (targetName != null) {
      pt.name = targetName!;
      scene.requestRepaintScene();
    }
  }
}

/// Directive requiring the user to select a specific object.
class SelectDirective extends TutorialDirective {
  final String targetName;

  SelectDirective(this.targetName);

  @override
  String get highlightId => 'object.$targetName';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    final pt = _findPoint(scene, targetName);
    if (pt != null) {
      return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: pt.point);
    }
    return null;
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) =>
      scene.selected?.name == targetName || scene.selected?.id == targetName;

  @override
  String statusText(SceneView scene) =>
      'Select "$targetName"  (Current: ${scene.selected?.name ?? 'None'})';

  @override
  void applyDoItForMe(SceneView scene) {
    for (final obj in scene.data.objects) {
      if (obj.name == targetName || obj.id == targetName) {
        scene.selectObject(obj);
        break;
      }
    }
  }
}

/// Directive requiring the user to drag a point to a target coordinate.
class DragDirective extends TutorialDirective {
  final String targetName;
  final HyperbolicPoint targetPoint;
  final double tolerance;

  DragDirective({
    required this.targetName,
    required this.targetPoint,
    this.tolerance = 0.25,
  });

  @override
  String get highlightId => 'object.$targetName';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    final pt = _findPoint(scene, targetName);
    if (pt == null) return null;
    return TutorialCanvasCue(
      kind: TutorialCueKind.dragHand,
      point: pt.point,
      targetPoint: targetPoint,
    );
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    for (final pt in scene.data.objects.whereType<PointObject>()) {
      if (pt.name == targetName || pt.id == targetName) {
        return pt.point.euclideanDistance(targetPoint) <= tolerance;
      }
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    for (final pt in scene.data.objects.whereType<PointObject>()) {
      if (pt.name == targetName || pt.id == targetName) {
        final dist = pt.point.euclideanDistance(targetPoint);
        return 'Drag $targetName to (${targetPoint.x.toStringAsFixed(2)}, ${targetPoint.y.toStringAsFixed(2)}) (dist: ${dist.toStringAsFixed(2)})';
      }
    }
    return 'Drag $targetName to (${targetPoint.x.toStringAsFixed(2)}, ${targetPoint.y.toStringAsFixed(2)})';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    for (final pt in scene.data.objects.whereType<PointObject>()) {
      if (pt.name == targetName || pt.id == targetName) {
        scene.data.graph.dragPoint(pt.id, targetPoint);
        scene.requestRepaintScene();
        break;
      }
    }
  }
}

/// Directive requiring a numeric slider to be set to a target value.
class SliderDirective extends TutorialDirective {
  final String targetName;
  final double targetValue;
  final double tolerance;

  SliderDirective({
    required this.targetName,
    required this.targetValue,
    this.tolerance = 0.15,
  });

  @override
  String get highlightId => 'slider.$targetName';

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        return (numObj.value - targetValue).abs() <= tolerance;
      }
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        return 'Set $targetName = ${targetValue.toStringAsFixed(2)}  (Current: ${numObj.value.toStringAsFixed(2)})';
      }
    }
    return 'Set $targetName = ${targetValue.toStringAsFixed(2)}';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        scene.data.graph.setNumberValue(numObj.id, targetValue);
        scene.requestRepaintScene();
        break;
      }
    }
  }
}

/// Directive requiring an object named [fromName] to be renamed to [toName].
class RenameDirective extends TutorialDirective {
  final String fromName;
  final String toName;

  RenameDirective({required this.fromName, required this.toName});

  @override
  String get highlightId => 'object.$fromName';

  @override
  String highlightIdFor(SceneView scene) {
    final sel = scene.selected;
    if (sel != null && (sel.name == fromName || sel.id == fromName)) {
      return 'edit.name';
    }
    return highlightId;
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) =>
      scene.data.objects.any((o) => o.name == toName);

  @override
  String statusText(SceneView scene) => 'Rename $fromName to $toName';

  @override
  void applyDoItForMe(SceneView scene) {
    for (final obj in scene.data.objects) {
      if (obj.name == fromName || obj.id == fromName) {
        obj.name = toName;
        scene.selectObject(obj);
        scene.requestRepaintScene();
        break;
      }
    }
  }
}

/// Directive requiring an object named [targetName] to use palette [colorIndex].
class ColorDirective extends TutorialDirective {
  final String targetName;
  final int colorIndex;
  final String? colorLabel;

  ColorDirective({
    required this.targetName,
    required this.colorIndex,
    this.colorLabel,
  });

  @override
  String get highlightId => 'object.$targetName';

  @override
  String highlightIdFor(SceneView scene) {
    final sel = scene.selected;
    if (sel != null && (sel.name == targetName || sel.id == targetName)) {
      return 'Color-Chooser';
    }
    return highlightId;
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) => scene.data.objects.any(
    (o) =>
        (o.name == targetName || o.id == targetName) && o.color == colorIndex,
  );

  @override
  String statusText(SceneView scene) =>
      'Change color of $targetName to ${colorLabel ?? 'color $colorIndex'}';

  @override
  void applyDoItForMe(SceneView scene) {
    for (final obj in scene.data.objects) {
      if (obj.name == targetName || obj.id == targetName) {
        obj.color = colorIndex;
        scene.selectObject(obj);
        scene.requestRepaintScene();
        break;
      }
    }
  }
}

/// Directive requiring an angle number named [targetName] to use [targetUnit].
class UnitDirective extends TutorialDirective {
  final String targetName;
  final NumberUnit targetUnit;

  UnitDirective({required this.targetName, required this.targetUnit});

  @override
  String get highlightId => 'unit.$targetName';

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    final numObj = _findNumber(scene, targetName);
    return numObj != null && numObj.unit == targetUnit;
  }

  @override
  String statusText(SceneView scene) {
    final unitLabel = targetUnit == NumberUnit.angleDegrees
        ? 'degrees (°)'
        : 'radians (rad)';
    return 'Switch $targetName to $unitLabel';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final numObj = _findNumber(scene, targetName);
    if (numObj != null) {
      scene.setNumberUnit(numObj, targetUnit);
    }
  }
}

/// Directive requiring a number object's max limit to be at least [minMax].
class LimitDirective extends TutorialDirective {
  final String targetName;
  final double minMax;

  LimitDirective({required this.targetName, required this.minMax});

  @override
  String get highlightId => 'slider.$targetName';

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        return numObj.max >= minMax;
      }
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        return 'Set $targetName max >= ${minMax.toStringAsFixed(1)} (Current: ${numObj.max.toStringAsFixed(1)})';
      }
    }
    return 'Set $targetName max >= ${minMax.toStringAsFixed(1)}';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    for (final numObj in scene.data.objects.whereType<NumberObject>()) {
      if (numObj.name == targetName || numObj.id == targetName) {
        if (numObj.max < minMax) {
          numObj.max = minMax;
        }
        scene.selectObject(numObj);
        scene.requestRepaintScene();
        break;
      }
    }
  }
}

PointObject? _findPoint(SceneView scene, String nameOrId) {
  for (final pt in scene.data.objects.whereType<PointObject>()) {
    if (pt.name == nameOrId || pt.id == nameOrId) return pt;
  }
  return null;
}

/// Resolves a point specification that may contain `|`-separated alternatives
/// (e.g. `"x1|x2"`) into all matching points currently in [scene].
List<PointObject> _findPoints(SceneView scene, String spec) {
  final parts = spec.split('|').map((s) => s.trim()).where((s) => s.isNotEmpty);
  final seen = <String>{};
  final results = <PointObject>[];
  for (final part in parts) {
    final pt = _findPoint(scene, part);
    if (pt != null && seen.add(pt.id)) {
      results.add(pt);
    }
  }
  return results;
}

/// Picks the candidate point closest (in hyperbolic distance) to [ref].
PointObject? _pickClosestPoint(
  List<PointObject> candidates,
  HyperbolicPoint? ref,
) {
  if (candidates.isEmpty) return null;
  if (ref == null || candidates.length == 1) return candidates.first;
  PointObject best = candidates.first;
  double bestDist = best.point.hyperbolicDistance(ref);
  for (int i = 1; i < candidates.length; i++) {
    final d = candidates[i].point.hyperbolicDistance(ref);
    if (d < bestDist) {
      bestDist = d;
      best = candidates[i];
    }
  }
  return best;
}

/// Picks the candidate point in [candidates] to use as the third point of an
/// angle at [vertex], preferring one already connected to [vertex] by a line
/// or segment, and otherwise falling back to the closest point to [vertex].
PointObject _pickAnglePartner(
  SceneView scene,
  PointObject vertex,
  List<PointObject> candidates,
) {
  if (candidates.length == 1) return candidates.first;
  for (final cand in candidates) {
    final connected = scene.data.constraints
        .whereType<LineThroughPointsConstraint>()
        .any(
          (c) =>
              (c.p1Id == vertex.id && c.p2Id == cand.id) ||
              (c.p1Id == cand.id && c.p2Id == vertex.id),
        );
    if (connected) return cand;
  }
  return _pickClosestPoint(candidates, vertex.point)!;
}

String _formatPointSpec(String spec) {
  final parts = spec
      .split('|')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return parts.length <= 1 ? spec : parts.join(' or ');
}

/// Samples candidate points along [target] (line, segment, ray, or circle)
/// strictly inside the Poincaré disk.
List<HyperbolicPoint> _sampleCurveCandidates(SceneObject target) {
  const maxR = 0.90;
  final candidates = <HyperbolicPoint>[];

  if (target is CircleObject && target.circle != null) {
    final c = target.circle!;
    const samples = 24;
    for (int i = 0; i < samples; i++) {
      final angle = 2.0 * math.pi * i / samples;
      final pt = HyperbolicPoint(
        c.euclideanCenter.x + c.euclideanRadius * math.cos(angle),
        c.euclideanCenter.y + c.euclideanRadius * math.sin(angle),
      );
      if (pt.magnitude < maxR) {
        candidates.add(pt);
      }
    }
    return candidates;
  }

  if (target is LineObject && target.line != null) {
    final ln = target.line!;
    void addArcSamples(
      HyperbolicPoint start,
      HyperbolicPoint end,
      int count, {
      double tMin = 0.12,
      double tMax = 0.88,
    }) {
      if (ln.isDiameter) {
        for (int i = 0; i < count; i++) {
          final t = count == 1 ? 0.5 : tMin + (tMax - tMin) * i / (count - 1);
          final pt = HyperbolicPoint(
            start.x + (end.x - start.x) * t,
            start.y + (end.y - start.y) * t,
          );
          if (pt.magnitude < maxR) candidates.add(pt);
        }
      } else {
        final c = ln.euclideanCenter;
        final r = ln.euclideanRadius;
        final a1 = math.atan2(start.y - c.y, start.x - c.x);
        final a2 = math.atan2(end.y - c.y, end.x - c.x);
        var delta = a2 - a1;
        while (delta > math.pi) {
          delta -= 2.0 * math.pi;
        }
        while (delta < -math.pi) {
          delta += 2.0 * math.pi;
        }
        for (int i = 0; i < count; i++) {
          final t = count == 1 ? 0.5 : tMin + (tMax - tMin) * i / (count - 1);
          final a = a1 + delta * t;
          final pt = HyperbolicPoint(
            c.x + r * math.cos(a),
            c.y + r * math.sin(a),
          );
          if (pt.magnitude < maxR) candidates.add(pt);
        }
      }
    }

    if (target.lineStyle == LineStyle.segment &&
        target.p1 != null &&
        target.p2 != null) {
      addArcSamples(target.p1!, target.p2!, 15, tMin: 0.15, tMax: 0.85);
    } else if (target.lineStyle == LineStyle.ray &&
        target.p1 != null &&
        target.p2 != null) {
      // Pick the ideal endpoint in the direction of p2 from p1.
      final p1 = target.p1!;
      final p2 = target.p2!;
      final i1 = ln.idealPoint1;
      final i2 = ln.idealPoint2;
      final d1 = (p2.x - p1.x) * (i1.x - p1.x) + (p2.y - p1.y) * (i1.y - p1.y);
      final d2 = (p2.x - p1.x) * (i2.x - p1.x) + (p2.y - p1.y) * (i2.y - p1.y);
      final idealEnd = d1 >= d2 ? i1 : i2;
      addArcSamples(p1, idealEnd, 17, tMin: 0.12, tMax: 0.85);
    } else {
      addArcSamples(ln.idealPoint1, ln.idealPoint2, 19, tMin: 0.12, tMax: 0.88);
    }
  }
  return candidates;
}

double _euclideanDistanceToObject(HyperbolicPoint q, SceneObject other) {
  if (other is PointObject) {
    return q.euclideanDistance(other.point);
  }
  if (other is CircleObject && other.circle != null) {
    final c = other.circle!;
    return (q.euclideanDistance(c.euclideanCenter) - c.euclideanRadius).abs();
  }
  if (other is LineObject && other.line != null) {
    final proj = other.line!.projectPoint(q);
    return q.euclideanDistance(proj);
  }
  return double.infinity;
}

/// Picks a clear point along [target] (a line, segment, ray, or circle) for
/// the tutorial hint hand, maximizing Euclidean clearance from all other
/// visible curves and points so the hand does not hover over intersections.
HyperbolicPoint? pickClearCurveTapPoint(SceneView scene, SceneObject target) {
  final candidates = _sampleCurveCandidates(target);
  if (candidates.isEmpty) {
    if (target is LineObject) {
      if (target.p1 != null && target.p2 != null) {
        return HyperbolicSegment(target.p1!, target.p2!).midpoint;
      }
      return target.line?.projectPoint(const HyperbolicPoint.origin());
    }
    if (target is CircleObject && target.circle != null) {
      return target.circle!.pointAtAngle(0.0);
    }
    return null;
  }

  final others = scene.data.objects
      .where(
        (o) =>
            o.visible &&
            o.id != target.id &&
            (o is PointObject || o is LineObject || o is CircleObject),
      )
      .toList();

  HyperbolicPoint best = candidates.first;
  double bestScore = double.negativeInfinity;

  for (final q in candidates) {
    double minClearance = 1.0;
    for (final other in others) {
      final d = _euclideanDistanceToObject(q, other);
      if (d < minClearance) {
        minClearance = d;
      }
    }
    // Slight preference for points closer to the disk center to break ties.
    final score = minClearance - 0.05 * q.magnitude;
    if (score > bestScore) {
      bestScore = score;
      best = q;
    }
  }
  return best;
}

LineObject? _findLine(SceneView scene, String nameOrId) {
  for (final ln in scene.data.objects.whereType<LineObject>()) {
    if (ln.name == nameOrId || ln.id == nameOrId) return ln;
  }
  return null;
}

NumberObject? _findNumber(SceneView scene, String nameOrId) {
  for (final numObj in scene.data.objects.whereType<NumberObject>()) {
    if (numObj.name == nameOrId || numObj.id == nameOrId) return numObj;
  }
  return null;
}

/// Directive requiring the viewport zoom to meet a target or threshold.
class ZoomDirective extends TutorialDirective {
  final double? minZoom;
  final double? maxZoom;
  final double? targetValue;
  final double tolerance;

  ZoomDirective({
    this.minZoom,
    this.maxZoom,
    this.targetValue,
    this.tolerance = 0.25,
  });

  @override
  String get highlightId => 'canvas.main';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) => const TutorialCanvasCue(
    kind: TutorialCueKind.zoomHand,
    point: HyperbolicPoint.origin(),
  );

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    final z = scene.data.transform.zoom;
    if (minZoom != null && z < minZoom!) return false;
    if (maxZoom != null && z > maxZoom!) return false;
    if (targetValue != null && (z - targetValue!).abs() > tolerance) {
      return false;
    }
    if (minZoom == null && maxZoom == null && targetValue == null) {
      return (z - 1.0).abs() > 0.1;
    }
    return true;
  }

  @override
  String statusText(SceneView scene) {
    final z = scene.data.transform.zoom.toStringAsFixed(2);
    if (minZoom != null) {
      return 'Zoom in to at least ${minZoom!.toStringAsFixed(2)}x (Current: ${z}x)';
    }
    if (maxZoom != null) {
      return 'Zoom out to at most ${maxZoom!.toStringAsFixed(2)}x (Current: ${z}x)';
    }
    if (targetValue != null) {
      return 'Zoom to ${targetValue!.toStringAsFixed(2)}x (Current: ${z}x)';
    }
    return 'Zoom in or out on the canvas (Current: ${z}x)';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final target = targetValue ?? minZoom ?? maxZoom ?? 2.0;
    scene.data.transform.zoom = target;
    scene.requestRepaintScene();
  }
}

/// Directive requiring the user to apply a Möbius translation (Move Disk).
class MoveDiskDirective extends TutorialDirective {
  final String? targetName;
  final HyperbolicPoint? targetPoint;
  final double tolerance;

  MoveDiskDirective({this.targetName, this.targetPoint, this.tolerance = 0.15});

  @override
  String get highlightId =>
      targetName != null ? 'object.$targetName' : 'canvas.main';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    final target = _resolveTarget(scene);
    if (target != null) {
      return TutorialCanvasCue(
        kind: TutorialCueKind.dragHand,
        point: target,
        targetPoint: HyperbolicPoint.origin(),
      );
    }
    return const TutorialCanvasCue(
      kind: TutorialCueKind.dragHand,
      point: HyperbolicPoint(0.0, 0.0),
      targetPoint: HyperbolicPoint(0.35, 0.2),
    );
  }

  @override
  bool get canDoItForMe => true;

  HyperbolicPoint? _resolveTarget(SceneView scene) {
    if (targetName != null) {
      return _findPoint(scene, targetName!)?.point;
    }
    return targetPoint;
  }

  @override
  bool isSatisfied(SceneView scene) {
    final target = _resolveTarget(scene);
    if (target != null) {
      final viewPt = scene.data.transform.diskToView(target);
      return viewPt.magnitude <= tolerance;
    }
    return !scene.data.transform.mobius.isIdentity &&
        scene.data.transform.mobius.translation.magnitude > 0.05;
  }

  @override
  String statusText(SceneView scene) {
    if (targetName != null) {
      return 'Move "$targetName" near the center of the disk using Move Disk';
    }
    if (targetPoint != null) {
      return 'Translate the disk near (${targetPoint!.x.toStringAsFixed(2)}, ${targetPoint!.y.toStringAsFixed(2)})';
    }
    return 'Drag the disk using Möbius Move to translate the plane';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final target = _resolveTarget(scene) ?? const HyperbolicPoint(0.3, 0.2);
    scene.data.transform.translateDiskCenter(target);
    scene.requestRepaintScene();
  }
}

/// Directive requiring the user to pan the Euclidean viewport.
class PanDirective extends TutorialDirective {
  final double minDistance;

  PanDirective({this.minDistance = 10.0});

  @override
  String get highlightId => 'canvas.main';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) => const TutorialCanvasCue(
    kind: TutorialCueKind.dragHand,
    point: HyperbolicPoint(0.0, 0.0),
    targetPoint: HyperbolicPoint(0.25, 0.15),
  );

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) =>
      scene.data.transform.pan.distance >= minDistance;

  @override
  String statusText(SceneView scene) => 'Pan the viewport in Pan & Zoom mode';

  @override
  void applyDoItForMe(SceneView scene) {
    scene.data.transform.panBy(Offset(minDistance + 10.0, 0.0));
    scene.requestRepaintScene();
  }
}

/// Directive requiring the user to reset the Euclidean & Möbius view.
class ResetViewDirective extends TutorialDirective {
  @override
  String get highlightId => 'tool.select';

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) =>
      (scene.transform.zoom - 1.0).abs() < 0.05 &&
      scene.transform.pan.distance < 5.0 &&
      scene.transform.mobius.isIdentity;

  @override
  String statusText(SceneView scene) =>
      'Reset the view (Navigate menu → Reset View or Home key)';

  @override
  void applyDoItForMe(SceneView scene) {
    scene.transform.resetAll();
    scene.requestRepaintScene();
  }
}

/// Directive requiring intermediate objects to be hidden.
///
/// When [targetNames] is null or empty, requires all circles and non-segment
/// lines in the scene to be hidden. When [targetNames] is specified, requires
/// each named object to be hidden.
class HideIntermediatesDirective extends TutorialDirective {
  final List<String>? targetNames;

  HideIntermediatesDirective({this.targetNames});

  @override
  String get highlightId => 'button.objects';

  @override
  bool get canDoItForMe => true;

  List<SceneObject> _targets(SceneView scene) {
    if (targetNames != null && targetNames!.isNotEmpty) {
      return scene.data.objects
          .where(
            (o) => targetNames!.contains(o.name) || targetNames!.contains(o.id),
          )
          .toList();
    }
    return scene.data.objects
        .where(
          (o) =>
              o is CircleObject ||
              (o is LineObject && o.lineStyle != LineStyle.segment),
        )
        .toList();
  }

  @override
  bool isSatisfied(SceneView scene) {
    final intermediates = _targets(scene);
    if (targetNames != null && targetNames!.isNotEmpty) {
      return intermediates.length >= targetNames!.length &&
          intermediates.every((o) => !o.visible);
    }
    return intermediates.isNotEmpty && intermediates.every((o) => !o.visible);
  }

  @override
  String statusText(SceneView scene) {
    if (targetNames != null && targetNames!.isNotEmpty) {
      return 'Hide ${targetNames!.join(', ')}';
    }
    return 'Hide all intermediate circles and rays/lines';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    for (final obj in _targets(scene)) {
      if (obj.visible) {
        scene.setObjectVisible(obj, false);
      }
    }
  }
}

/// Directive requiring a line, segment, or ray to be constructed.
class AddLineDirective extends TutorialDirective {
  final LineStyle? style;
  final String? p1Name;
  final String? p2Name;
  final int minCount;

  AddLineDirective({this.style, this.p1Name, this.p2Name, this.minCount = 1});

  @override
  String get highlightId => 'canvas.main';

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    if (p1Name != null && p2Name != null) {
      final p1s = _findPoints(scene, p1Name!);
      final p2s = _findPoints(scene, p2Name!);
      if (p1s.isNotEmpty && p2s.isNotEmpty) {
        final p1 = p1s.first;
        final p2 = _pickClosestPoint(p2s, p1.point)!;
        final target = (scene.creationFirstObjId == p1.id)
            ? p2.point
            : p1.point;
        return TutorialCanvasCue(
          kind: TutorialCueKind.pulsePoint,
          point: target,
        );
      }
    }
    final pts = scene.data.objects.whereType<PointObject>().toList();
    if (scene.creationFirstObjId == null) {
      final target = pts.isNotEmpty
          ? pts[0].point
          : const HyperbolicPoint(-0.25, 0.0);
      return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: target);
    }
    final second = pts.firstWhere(
      (p) => p.id != scene.creationFirstObjId,
      orElse: () => PointObject(
        id: '',
        name: '',
        point: const HyperbolicPoint(0.25, 0.15),
      ),
    );
    return TutorialCanvasCue(
      kind: TutorialCueKind.tapHand,
      point: second.point,
    );
  }

  @override
  bool get canDoItForMe => true;

  bool _matchesEndpoints(
    SceneView scene,
    LineObject line,
    PointObject p1,
    PointObject p2,
  ) {
    for (final c
        in scene.data.constraints.whereType<LineThroughPointsConstraint>()) {
      if (c.lineId != line.id) continue;
      if (style == LineStyle.ray) {
        if (c.p1Id == p1.id && c.p2Id == p2.id) return true;
      } else {
        if ((c.p1Id == p1.id && c.p2Id == p2.id) ||
            (c.p1Id == p2.id && c.p2Id == p1.id)) {
          return true;
        }
      }
    }
    final geomLine = line.line;
    if (line.lineStyle == LineStyle.fullLine && geomLine != null) {
      return geomLine.containsPoint(p1.point, eps: 1e-3) &&
          geomLine.containsPoint(p2.point, eps: 1e-3);
    }
    return false;
  }

  @override
  bool isSatisfied(SceneView scene) {
    final lines = scene.data.objects
        .whereType<LineObject>()
        .where((l) => style == null || l.lineStyle == style)
        .toList();

    if (p1Name != null && p2Name != null) {
      final p1s = _findPoints(scene, p1Name!);
      final p2s = _findPoints(scene, p2Name!);
      if (p1s.isEmpty || p2s.isEmpty) return false;
      for (final p1 in p1s) {
        for (final p2 in p2s) {
          if (lines.any((l) => _matchesEndpoints(scene, l, p1, p2))) {
            return true;
          }
        }
      }
      return false;
    }
    return lines.length >= minCount;
  }

  String get _kindLabel {
    switch (style) {
      case LineStyle.segment:
        return 'segment';
      case LineStyle.ray:
        return 'ray';
      case LineStyle.fullLine:
      case null:
        return 'line';
    }
  }

  @override
  String statusText(SceneView scene) {
    if (p1Name != null && p2Name != null) {
      return 'Construct a $_kindLabel through ${_formatPointSpec(p1Name!)} and ${_formatPointSpec(p2Name!)}';
    }
    return 'Construct a $_kindLabel on the canvas';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final targetStyle = style ?? LineStyle.fullLine;
    if (p1Name != null && p2Name != null) {
      final p1s = _findPoints(scene, p1Name!);
      final p2s = _findPoints(scene, p2Name!);
      if (p1s.isNotEmpty && p2s.isNotEmpty) {
        final p1 = p1s.first;
        final p2 = _pickClosestPoint(p2s, p1.point)!;
        scene.createLine(p1.id, p2.id, style: targetStyle);
        return;
      }
    }
    final pts = scene.data.objects.whereType<PointObject>().toList();
    if (pts.length >= 2) {
      scene.createLine(pts[0].id, pts[1].id, style: targetStyle);
    } else {
      final p1 = pts.isNotEmpty
          ? pts.first
          : scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.3, 0.2));
      scene.createLine(p1.id, p2.id, style: targetStyle);
    }
  }
}

/// Directive requiring a hyperbolic circle to be constructed.
class AddCircleDirective extends TutorialDirective {
  final String? centerName;
  final String? pointName;
  final String? radiusName;
  final String? intersectsName;
  final int minCount;

  AddCircleDirective({
    this.centerName,
    this.pointName,
    this.radiusName,
    this.intersectsName,
    this.minCount = 1,
  });

  @override
  String get highlightId => 'canvas.main';

  HyperbolicPoint? _pointPastLine(SceneView scene, HyperbolicPoint center) {
    if (intersectsName == null) return null;
    final lineObj = _findLine(scene, intersectsName!);
    final geomLine = lineObj?.line;
    if (geomLine == null) return null;
    final foot = geomLine.projectPoint(center);
    final dx = foot.x - center.x;
    final dy = foot.y - center.y;
    var px = foot.x + dx * 0.5;
    var py = foot.y + dy * 0.5;
    final norm = math.sqrt(px * px + py * py);
    if (norm > 0.85) {
      px = px * 0.85 / norm;
      py = py * 0.85 / norm;
    }
    return HyperbolicPoint(px, py);
  }

  @override
  String highlightIdFor(SceneView scene) {
    if (centerName != null && radiusName != null) {
      final center = _findPoint(scene, centerName!);
      if (center != null && scene.creationFirstObjId == center.id) {
        final rad = _findNumber(scene, radiusName!);
        return 'object.${rad?.name ?? radiusName!}';
      }
    }
    return highlightId;
  }

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    if (centerName != null) {
      final center = _findPoint(scene, centerName!);
      if (center != null) {
        if (scene.creationFirstObjId != center.id) {
          return TutorialCanvasCue(
            kind: TutorialCueKind.pulsePoint,
            point: center.point,
          );
        }
        if (pointName != null) {
          final pt = _findPoint(scene, pointName!);
          if (pt != null) {
            return TutorialCanvasCue(
              kind: TutorialCueKind.pulsePoint,
              point: pt.point,
            );
          }
        }
        if (radiusName != null) {
          return null;
        }
        final pastPt = _pointPastLine(scene, center.point);
        if (pastPt != null) {
          return TutorialCanvasCue(
            kind: TutorialCueKind.tapHand,
            point: pastPt,
          );
        }
        return TutorialCanvasCue(
          kind: TutorialCueKind.tapHand,
          point: HyperbolicPoint(
            (center.point.x + 0.3).clamp(-0.8, 0.8),
            center.point.y,
          ),
        );
      }
    }
    if (scene.creationFirstObjId == null) {
      final pts = scene.data.objects.whereType<PointObject>().toList();
      final target = pts.isNotEmpty
          ? pts[0].point
          : const HyperbolicPoint(0.0, 0.0);
      return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: target);
    }
    return const TutorialCanvasCue(
      kind: TutorialCueKind.tapHand,
      point: HyperbolicPoint(0.3, 0.0),
    );
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    final circles = scene.data.objects.whereType<CircleObject>().toList();
    if (centerName == null) {
      return circles.length >= minCount;
    }

    final center = _findPoint(scene, centerName!);
    if (center == null) return false;

    final pt = pointName != null ? _findPoint(scene, pointName!) : null;
    final radNum = radiusName != null ? _findNumber(scene, radiusName!) : null;
    final interLine = intersectsName != null
        ? _findLine(scene, intersectsName!)
        : null;
    if (pointName != null && pt == null) return false;
    if (radiusName != null && radNum == null) return false;
    if (intersectsName != null && interLine?.line == null) return false;

    for (final c in circles) {
      final geomCircle = c.circle;
      if (geomCircle == null) continue;
      if (geomCircle.hyperbolicCenter.hyperbolicDistance(center.point) > 0.05) {
        continue;
      }
      if (pt != null) {
        final expectedR = center.point.hyperbolicDistance(pt.point);
        if ((geomCircle.hyperbolicRadius - expectedR).abs() > 0.05) continue;
      }
      if (radNum != null) {
        if ((geomCircle.hyperbolicRadius - radNum.value).abs() > 0.05) continue;
      }
      if (interLine != null) {
        if (intersectLineCircle(interLine.line!, geomCircle).length < 2) {
          continue;
        }
      }
      return true;
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    if (centerName != null && pointName != null) {
      return 'Construct a circle centered at $centerName passing through $pointName';
    }
    if (centerName != null && radiusName != null) {
      return 'Construct a circle centered at $centerName with radius $radiusName';
    }
    if (centerName != null && intersectsName != null) {
      return 'Construct a circle centered at $centerName crossing $intersectsName in two points';
    }
    if (centerName != null) {
      return 'Construct a circle centered at $centerName';
    }
    return 'Construct a circle on the canvas';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    if (centerName != null && pointName != null) {
      final center = _findPoint(scene, centerName!);
      final pt = _findPoint(scene, pointName!);
      if (center != null && pt != null) {
        scene.createCircle(center.id, pt.id);
        return;
      }
    }
    if (centerName != null && radiusName != null) {
      final center = _findPoint(scene, centerName!);
      final rad = _findNumber(scene, radiusName!);
      if (center != null && rad != null) {
        scene.createCircleWithRadius(center.id, rad.id);
        return;
      }
    }
    final pts = scene.data.objects.whereType<PointObject>().toList();
    if (centerName != null) {
      final center = _findPoint(scene, centerName!);
      if (center != null) {
        final pastPt = _pointPastLine(scene, center.point);
        if (pastPt != null) {
          final edgePt = scene.createFreePoint(pastPt);
          scene.createCircle(center.id, edgePt.id);
          return;
        }
        final other =
            pts.where((p) => p.id != center.id).firstOrNull ??
            scene.createFreePoint(const HyperbolicPoint(0.35, 0.0));
        scene.createCircle(center.id, other.id);
        return;
      }
    }
    if (pts.length >= 2) {
      scene.createCircle(pts[0].id, pts[1].id);
    } else {
      final c = pts.isNotEmpty
          ? pts.first
          : scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
      final p = scene.createFreePoint(const HyperbolicPoint(0.35, 0.0));
      scene.createCircle(c.id, p.id);
    }
  }
}

/// Measurement types supported by [AddMeasurementDirective].
enum MeasurementKind { distance, angle, coordX, coordY, sum }

/// Directive requiring a measurement (distance, angle, coordinate, or sum) to exist.
class AddMeasurementDirective extends TutorialDirective {
  final MeasurementKind kind;
  final String? p1Name;
  final String? p2Name;
  final String? vertexName;
  final List<String>? numberNames;

  AddMeasurementDirective({
    required this.kind,
    this.p1Name,
    this.p2Name,
    this.vertexName,
    this.numberNames,
  });

  @override
  String get highlightId => 'canvas.main';

  @override
  String highlightIdFor(SceneView scene) {
    if (kind == MeasurementKind.sum) {
      final targets = numberNames;
      if (targets != null && targets.isNotEmpty) {
        for (final name in targets) {
          final obj = _findNumber(scene, name);
          if (obj != null && !scene.creationSelectedIds.contains(obj.id)) {
            return 'object.${obj.name}';
          }
        }
        return 'prompt.done';
      }
      final nums = scene.data.objects.whereType<NumberObject>().toList();
      for (final obj in nums) {
        if (!scene.creationSelectedIds.contains(obj.id)) {
          return 'object.${obj.name}';
        }
      }
      if (scene.creationSelectedIds.length >= 2) {
        return 'prompt.done';
      }
    }
    return highlightId;
  }

  @override
  HyperbolicPoint? highlightedPointFor(SceneView scene) {
    switch (kind) {
      case MeasurementKind.distance:
        if (p1Name == null || p2Name == null) return null;
        final p1 = _findPoint(scene, p1Name!);
        final p2 = _findPoint(scene, p2Name!);
        if (p1 == null || p2 == null) return null;
        if (scene.creationFirstObjId == p1.id) return p2.point;
        if (scene.creationFirstObjId == p2.id) return p1.point;
        return p1.point;
      case MeasurementKind.angle:
        if (p1Name == null || vertexName == null || p2Name == null) {
          final pts = scene.data.objects.whereType<PointObject>().toList();
          if (pts.length >= 3) {
            if (scene.creationFirstObjId == null) return pts[0].point;
            if (scene.creationSecondObjId == null) return pts[1].point;
            return pts[2].point;
          }
          return null;
        }
        final p1 = _findPoint(scene, p1Name!);
        final vs = _findPoints(scene, vertexName!);
        final p2s = _findPoints(scene, p2Name!);
        if (p1 == null || vs.isEmpty || p2s.isEmpty) return null;
        final v = _pickAnglePartner(scene, p1, vs);
        final p2 = _pickAnglePartner(scene, v, p2s);
        if (scene.creationFirstObjId == null) return p1.point;
        if (scene.creationSecondObjId == null) return v.point;
        return p2.point;
      case MeasurementKind.coordX:
      case MeasurementKind.coordY:
        if (p1Name == null) return null;
        return _findPoint(scene, p1Name!)?.point;
      case MeasurementKind.sum:
        return null;
    }
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    switch (kind) {
      case MeasurementKind.distance:
        final dists = scene.data.constraints
            .whereType<DistanceMeasurementConstraint>()
            .toList();
        if (p1Name != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 == null || p2 == null) return false;
          return dists.any(
            (c) =>
                (c.p1Id == p1.id && c.p2Id == p2.id) ||
                (c.p1Id == p2.id && c.p2Id == p1.id),
          );
        }
        return dists.isNotEmpty;
      case MeasurementKind.angle:
        final angles = scene.data.constraints
            .whereType<AngleMeasurementConstraint>()
            .toList();
        if (p1Name != null && vertexName != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final vs = _findPoints(scene, vertexName!);
          final p2s = _findPoints(scene, p2Name!);
          if (p1 == null || vs.isEmpty || p2s.isEmpty) return false;
          return vs.any(
            (v) => p2s.any(
              (p2) => angles.any(
                (c) =>
                    c.vertexId == v.id &&
                    ((c.p1Id == p1.id && c.p2Id == p2.id) ||
                        (c.p1Id == p2.id && c.p2Id == p1.id)),
              ),
            ),
          );
        }
        return angles.isNotEmpty;
      case MeasurementKind.coordX:
      case MeasurementKind.coordY:
        final targetCoord = kind == MeasurementKind.coordX ? 'x' : 'y';
        final coords = scene.data.constraints
            .whereType<CoordinateMeasurementConstraint>()
            .where((c) => c.coordinate == targetCoord)
            .toList();
        if (p1Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          if (p1 == null) return false;
          return coords.any((c) => c.pointId == p1.id);
        }
        return coords.isNotEmpty;
      case MeasurementKind.sum:
        final sums = scene.data.constraints.whereType<SumConstraint>().toList();
        if (numberNames != null && numberNames!.isNotEmpty) {
          final expectedIds = <String>{};
          for (final name in numberNames!) {
            final numObj = _findNumber(scene, name);
            if (numObj == null) return false;
            expectedIds.add(numObj.id);
          }
          return sums.any((c) {
            final ids = c.numberIds.toSet();
            return ids.length == expectedIds.length &&
                ids.containsAll(expectedIds);
          });
        }
        return sums.isNotEmpty;
    }
  }

  @override
  String statusText(SceneView scene) {
    switch (kind) {
      case MeasurementKind.distance:
        if (p1Name != null && p2Name != null) {
          return 'Measure the distance between $p1Name and $p2Name';
        }
        return 'Measure a distance between two points';
      case MeasurementKind.angle:
        if (p1Name != null && vertexName != null && p2Name != null) {
          return 'Measure angle $p1Name-$vertexName-${_formatPointSpec(p2Name!)}';
        }
        return 'Measure an angle between three points';
      case MeasurementKind.coordX:
        return 'Measure the X coordinate of a point';
      case MeasurementKind.coordY:
        return 'Measure the Y coordinate of a point';
      case MeasurementKind.sum:
        if (numberNames != null && numberNames!.isNotEmpty) {
          return 'Sum numbers ${numberNames!.join(', ')}';
        }
        return 'Create a sum of two or more numbers';
    }
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final pts = scene.data.objects.whereType<PointObject>().toList();
    switch (kind) {
      case MeasurementKind.distance:
        final p1 = p1Name != null ? _findPoint(scene, p1Name!) : null;
        final p2 = p2Name != null ? _findPoint(scene, p2Name!) : null;
        if (p1 != null && p2 != null) {
          scene.createDistanceMeasurement(p1.id, p2.id);
        } else if (pts.length >= 2) {
          scene.createDistanceMeasurement(pts[0].id, pts[1].id);
        }
        break;
      case MeasurementKind.angle:
        final p1 = p1Name != null ? _findPoint(scene, p1Name!) : null;
        final vs = vertexName != null
            ? _findPoints(scene, vertexName!)
            : <PointObject>[];
        final p2s = p2Name != null
            ? _findPoints(scene, p2Name!)
            : <PointObject>[];
        if (p1 != null && vs.isNotEmpty && p2s.isNotEmpty) {
          final v = _pickAnglePartner(scene, p1, vs);
          final p2 = _pickAnglePartner(scene, v, p2s);
          scene.createAngleMeasurement(p1.id, v.id, p2.id);
        } else if (pts.length >= 3) {
          scene.createAngleMeasurement(pts[0].id, pts[1].id, pts[2].id);
        }
        break;
      case MeasurementKind.coordX:
      case MeasurementKind.coordY:
        final coord = kind == MeasurementKind.coordX ? 'x' : 'y';
        final p1 = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts.first : null);
        if (p1 != null) {
          scene.createCoordinateMeasurement(p1.id, coord);
        }
        break;
      case MeasurementKind.sum:
        final ids = <String>[];
        if (numberNames != null && numberNames!.isNotEmpty) {
          for (final name in numberNames!) {
            final numObj = _findNumber(scene, name);
            if (numObj != null) ids.add(numObj.id);
          }
        } else {
          ids.addAll(
            scene.data.objects.whereType<NumberObject>().map((n) => n.id),
          );
        }
        if (ids.length >= 2) {
          scene.creationSelectedIds.clear();
          scene.createSumMeasurement(ids);
        }
        break;
    }
  }
}

/// Geometric construction types supported by [ConstructDirective].
enum ConstructKind {
  intersection,
  midpoint,
  perpendicularBisector,
  perpendicular,
  angleBisector,
  equilateralTriangle,
  limitingParallel,
  commonPerpendicular,
}

/// Directive verifying a geometric construction either by constraint or geometry.
class ConstructDirective extends TutorialDirective {
  final ConstructKind kind;
  final String? p1Name;
  final String? p2Name;
  final String? vertexName;
  final String? lineName;
  final String? line2Name;
  final String? obj1Name;
  final String? obj2Name;
  final int minCount;
  final String? customStatusText;

  ConstructDirective({
    required this.kind,
    this.p1Name,
    this.p2Name,
    this.vertexName,
    this.lineName,
    this.line2Name,
    this.obj1Name,
    this.obj2Name,
    this.minCount = 1,
    this.customStatusText,
  });

  @override
  String get highlightId => 'canvas.main';

  HyperbolicPoint? _curveTapPoint(SceneView scene, SceneObject obj) {
    return pickClearCurveTapPoint(scene, obj);
  }

  bool _matchesCurveSpec(SceneObject obj, String? spec) {
    if (obj is! LineObject && obj is! CircleObject) return false;
    if (spec == null) return true;
    final lower = spec.toLowerCase();
    if (lower == 'circle') return obj is CircleObject;
    if (lower == 'line') return obj is LineObject;
    return obj.name == spec || obj.id == spec;
  }

  (SceneObject?, SceneObject?) _intersectionTargets(SceneView scene) {
    final curves = scene.data.objects
        .where((o) => o is LineObject || o is CircleObject)
        .toList();
    if (obj1Name?.toLowerCase() == 'circle' &&
        obj2Name?.toLowerCase() == 'circle') {
      final circles = curves.whereType<CircleObject>().toList();
      if (circles.length >= 2) {
        return (circles[circles.length - 2], circles[circles.length - 1]);
      }
    }
    SceneObject? findMatch(String? spec, {String? excludeId}) {
      for (final o in curves) {
        if (o.id == excludeId) continue;
        if (_matchesCurveSpec(o, spec)) return o;
      }
      return null;
    }

    var c1 = findMatch(obj1Name);
    var c2 = findMatch(obj2Name, excludeId: c1?.id);
    // Fallback when macro variable names (e.g. $ab, $bisector) don't match
    // auto-generated scene names: pick a visible curve pair not yet intersected.
    if (c1 == null || c2 == null) {
      final existingPairs = <String>{};
      for (final ic
          in scene.data.constraints.whereType<IntersectionConstraint>()) {
        final a = ic.obj1Id;
        final b = ic.obj2Id;
        existingPairs.add(a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a');
      }
      final visibleCurves = curves.where((o) => o.visible).toList();
      final pool = visibleCurves.length >= 2 ? visibleCurves : curves;
      if (c1 != null && c2 == null) {
        for (final cand in pool) {
          if (cand.id == c1.id) continue;
          final key = c1.id.compareTo(cand.id) <= 0
              ? '${c1.id}|${cand.id}'
              : '${cand.id}|${c1.id}';
          if (!existingPairs.contains(key)) {
            c2 = cand;
            break;
          }
        }
      } else if (c1 == null && c2 == null) {
        outer:
        for (int i = 0; i < pool.length; i++) {
          for (int j = i + 1; j < pool.length; j++) {
            final a = pool[i].id;
            final b = pool[j].id;
            final key = a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';
            if (!existingPairs.contains(key)) {
              c1 = pool[i];
              c2 = pool[j];
              break outer;
            }
          }
        }
      }
    }
    return (c1, c2);
  }

  /// Finds an intersection point lying on the angle bisector of [p1]-[v]-[p2]
  /// (distinct from [v], preferring the farthest such point) for Line-tool
  /// cues and Do-it-for-me construction.
  PointObject? _findAngleBisectorIntersectionPoint(
    SceneView scene,
    PointObject p1,
    PointObject v,
    PointObject p2,
  ) {
    final l1 = HyperbolicLine.fromPoints(v.point, p1.point);
    final l2 = HyperbolicLine.fromPoints(v.point, p2.point);
    final t1 = l1.tangentAt(v.point);
    final t2 = l2.tangentAt(v.point);

    PointObject? best;
    double bestDist = 0.05;
    for (final c
        in scene.data.constraints.whereType<IntersectionConstraint>()) {
      final pt = scene.data.graph.getPoint(c.pointId);
      if (pt == null || !pt.visible || pt.id == v.id) continue;
      final dist = v.point.hyperbolicDistance(pt.point);
      if (dist <= 0.05) continue;
      final candLine = HyperbolicLine.fromPoints(v.point, pt.point);
      final t = candLine.tangentAt(v.point);
      final d1 = t.dot(t1).abs();
      final d2 = t.dot(t2).abs();
      if ((d1 - d2).abs() < 0.08 && d1 < 0.999 && dist > bestDist) {
        best = pt;
        bestDist = dist;
      }
    }
    return best;
  }

  @override
  TutorialCanvasCue? canvasCueFor(SceneView scene) {
    switch (kind) {
      case ConstructKind.midpoint:
      case ConstructKind.perpendicularBisector:
      case ConstructKind.equilateralTriangle:
        if (p1Name != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 != null && p2 != null) {
            final target = (scene.creationFirstObjId == p1.id)
                ? p2.point
                : p1.point;
            return TutorialCanvasCue(
              kind: TutorialCueKind.pulsePoint,
              point: target,
            );
          }
        }
        return null;
      case ConstructKind.angleBisector:
        if (p1Name != null && vertexName != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final v = _findPoint(scene, vertexName!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 != null && v != null && p2 != null) {
            final tool = scene.currentTool.value;
            if (tool == HyperbolicTool.line ||
                tool == HyperbolicTool.segment ||
                tool == HyperbolicTool.ray) {
              final inter = _findAngleBisectorIntersectionPoint(
                scene,
                p1,
                v,
                p2,
              );
              if (inter != null) {
                final target = (scene.creationFirstObjId == v.id)
                    ? inter.point
                    : v.point;
                return TutorialCanvasCue(
                  kind: TutorialCueKind.pulsePoint,
                  point: target,
                );
              }
            }
            final target = scene.creationFirstObjId == null
                ? p1.point
                : (scene.creationSecondObjId == null ? v.point : p2.point);
            return TutorialCanvasCue(
              kind: TutorialCueKind.pulsePoint,
              point: target,
            );
          }
        }
        return null;
      case ConstructKind.perpendicular:
      case ConstructKind.limitingParallel:
        final base = lineName != null
            ? _findLine(scene, lineName!)
            : scene.data.objects.whereType<LineObject>().firstOrNull;
        final pt = p1Name != null
            ? _findPoint(scene, p1Name!)
            : scene.data.objects.whereType<PointObject>().firstOrNull;
        if (base != null && scene.creationFirstObjId != base.id) {
          final mid = _curveTapPoint(scene, base);
          if (mid != null) {
            return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: mid);
          }
        }
        if (pt != null) {
          return TutorialCanvasCue(
            kind: TutorialCueKind.pulsePoint,
            point: pt.point,
          );
        }
        return null;
      case ConstructKind.commonPerpendicular:
        final lines = scene.data.objects.whereType<LineObject>().toList();
        final l1 = lineName != null
            ? _findLine(scene, lineName!)
            : (lines.isNotEmpty ? lines[0] : null);
        final l2 = line2Name != null
            ? _findLine(scene, line2Name!)
            : (lines.length > 1 ? lines[1] : null);
        final targetLine = (l1 != null && scene.creationFirstObjId == l1.id)
            ? l2
            : l1;
        if (targetLine != null) {
          final mid = _curveTapPoint(scene, targetLine);
          if (mid != null) {
            return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: mid);
          }
        }
        return null;
      case ConstructKind.intersection:
        final (c1, c2) = _intersectionTargets(scene);
        if (c1 == null) return null;
        final SceneObject target;
        if (scene.creationFirstObjId == c1.id && c2 != null) {
          target = c2;
        } else {
          target = c1;
        }
        final tapPt = _curveTapPoint(scene, target);
        if (tapPt != null) {
          return TutorialCanvasCue(kind: TutorialCueKind.tapHand, point: tapPt);
        }
        return null;
    }
  }

  @override
  bool get canDoItForMe => true;

  @override
  bool isSatisfied(SceneView scene) {
    switch (kind) {
      case ConstructKind.intersection:
        final intersections = scene.data.constraints
            .whereType<IntersectionConstraint>();
        if (obj1Name == null && obj2Name == null) {
          return intersections.length >= minCount;
        }
        final curves = scene.data.objects
            .where((o) => o is LineObject || o is CircleObject)
            .toList();
        final hasObj1 =
            obj1Name == null ||
            curves.any((o) => _matchesCurveSpec(o, obj1Name));
        final hasObj2 =
            obj2Name == null ||
            curves.any((o) => _matchesCurveSpec(o, obj2Name));
        if (!hasObj1 || !hasObj2) {
          return intersections.length >= minCount;
        }
        final matching = intersections.where((c) {
          final o1 = scene.data.graph.getObject(c.obj1Id);
          final o2 = scene.data.graph.getObject(c.obj2Id);
          if (o1 == null || o2 == null) return false;
          return (_matchesCurveSpec(o1, obj1Name) &&
                  _matchesCurveSpec(o2, obj2Name)) ||
              (_matchesCurveSpec(o1, obj2Name) &&
                  _matchesCurveSpec(o2, obj1Name));
        });
        return matching.length >= minCount;
      case ConstructKind.midpoint:
        if (p1Name != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 == null || p2 == null) return false;
          final dAB = p1.point.hyperbolicDistance(p2.point);
          for (final m in scene.data.objects.whereType<PointObject>()) {
            if (m.id == p1.id || m.id == p2.id) continue;
            final dAM = p1.point.hyperbolicDistance(m.point);
            final dMB = m.point.hyperbolicDistance(p2.point);
            if ((dAM - dMB).abs() < 0.05 && (dAM + dMB - dAB).abs() < 0.05) {
              return true;
            }
          }
          return false;
        }
        return scene.data.constraints
            .whereType<MidpointConstraint>()
            .isNotEmpty;
      case ConstructKind.perpendicularBisector:
        if (p1Name != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 == null || p2 == null) return false;
          final baseLine = HyperbolicLine.fromPoints(p1.point, p2.point);
          final mid = HyperbolicSegment(p1.point, p2.point).midpoint;
          for (final ln in scene.data.objects.whereType<LineObject>()) {
            final geomLine = ln.line;
            if (geomLine == null || !geomLine.containsPoint(mid, eps: 0.05)) {
              continue;
            }
            final dot = geomLine
                .tangentAt(mid)
                .dot(baseLine.tangentAt(mid))
                .abs();
            if (dot < 0.08) return true;
          }
          return false;
        }
        return scene.data.constraints
            .whereType<PerpendicularBisectorConstraint>()
            .isNotEmpty;
      case ConstructKind.perpendicular:
        if (lineName != null && p1Name != null) {
          final base = _findLine(scene, lineName!);
          final baseGeom = base?.line;
          final pt = _findPoint(scene, p1Name!);
          if (base == null || baseGeom == null || pt == null) return false;
          final foot = baseGeom.projectPoint(pt.point);
          for (final ln in scene.data.objects.whereType<LineObject>()) {
            if (ln.id == base.id) continue;
            final geomLine = ln.line;
            if (geomLine == null) continue;
            if (!geomLine.containsPoint(pt.point, eps: 0.05)) continue;
            if (!geomLine.containsPoint(foot, eps: 0.05)) continue;
            final dot = geomLine
                .tangentAt(foot)
                .dot(baseGeom.tangentAt(foot))
                .abs();
            if (dot < 0.08) return true;
          }
          return false;
        }
        return scene.data.constraints
            .whereType<PerpendicularLineConstraint>()
            .isNotEmpty;
      case ConstructKind.angleBisector:
        if (p1Name != null && vertexName != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final v = _findPoint(scene, vertexName!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 == null || v == null || p2 == null) return false;
          final l1 = HyperbolicLine.fromPoints(v.point, p1.point);
          final l2 = HyperbolicLine.fromPoints(v.point, p2.point);
          for (final ln in scene.data.objects.whereType<LineObject>()) {
            final geomLine = ln.line;
            if (geomLine == null ||
                !geomLine.containsPoint(v.point, eps: 0.05)) {
              continue;
            }
            final t = geomLine.tangentAt(v.point);
            final t1 = l1.tangentAt(v.point);
            final t2 = l2.tangentAt(v.point);
            final d1 = t.dot(t1).abs();
            final d2 = t.dot(t2).abs();
            if ((d1 - d2).abs() < 0.08 && d1 < 0.999) return true;
          }
          return false;
        }
        return scene.data.constraints
            .whereType<AngleBisectorConstraint>()
            .isNotEmpty;
      case ConstructKind.equilateralTriangle:
        if (p1Name != null && p2Name != null) {
          final p1 = _findPoint(scene, p1Name!);
          final p2 = _findPoint(scene, p2Name!);
          if (p1 == null || p2 == null) return false;
          final eqConstraints = scene.data.constraints
              .whereType<EquilateralPointConstraint>()
              .toList();
          if (eqConstraints.isNotEmpty) {
            return eqConstraints.any((c) => c.p1Id == p1.id && c.p2Id == p2.id);
          }
          final dAB = p1.point.hyperbolicDistance(p2.point);
          for (final c in scene.data.objects.whereType<PointObject>()) {
            if (c.id == p1.id || c.id == p2.id) continue;
            final dAC = p1.point.hyperbolicDistance(c.point);
            final dBC = p2.point.hyperbolicDistance(c.point);
            if ((dAC - dAB).abs() < 0.05 && (dBC - dAB).abs() < 0.05) {
              return true;
            }
          }
          return false;
        }
        return scene.data.constraints
            .whereType<EquilateralPointConstraint>()
            .isNotEmpty;
      case ConstructKind.limitingParallel:
        final base = lineName != null
            ? _findLine(scene, lineName!)
            : scene.data.objects.whereType<LineObject>().firstOrNull;
        final baseGeom = base?.line;
        final pt = p1Name != null
            ? _findPoint(scene, p1Name!)
            : scene.data.objects.whereType<PointObject>().firstOrNull;
        if (base == null || baseGeom == null || pt == null) return false;
        for (final ln in scene.data.objects.whereType<LineObject>()) {
          if (ln.id == base.id) continue;
          final geom = ln.line;
          if (geom == null || !geom.containsPoint(pt.point, eps: 0.05)) {
            continue;
          }
          final matchesIdeal =
              geom.idealPoint1.euclideanDistance(baseGeom.idealPoint1) < 0.06 ||
              geom.idealPoint1.euclideanDistance(baseGeom.idealPoint2) < 0.06 ||
              geom.idealPoint2.euclideanDistance(baseGeom.idealPoint1) < 0.06 ||
              geom.idealPoint2.euclideanDistance(baseGeom.idealPoint2) < 0.06;
          if (matchesIdeal) return true;
        }
        return false;
      case ConstructKind.commonPerpendicular:
        final lines = scene.data.objects.whereType<LineObject>().toList();
        final l1 = lineName != null
            ? _findLine(scene, lineName!)
            : (lines.isNotEmpty ? lines[0] : null);
        final l2 = line2Name != null
            ? _findLine(scene, line2Name!)
            : (lines.length > 1 ? lines[1] : null);
        final g1 = l1?.line;
        final g2 = l2?.line;
        if (l1 == null || l2 == null || g1 == null || g2 == null) return false;
        for (final ln in lines) {
          if (ln.id == l1.id || ln.id == l2.id) continue;
          final g = ln.line;
          if (g == null) continue;
          final inters1 = intersectLineLine(g, g1);
          final inters2 = intersectLineLine(g, g2);
          if (inters1.isEmpty || inters2.isEmpty) continue;
          final inter1 = inters1.first;
          final inter2 = inters2.first;
          final dot1 = g.tangentAt(inter1).dot(g1.tangentAt(inter1)).abs();
          final dot2 = g.tangentAt(inter2).dot(g2.tangentAt(inter2)).abs();
          if (dot1 < 0.08 && dot2 < 0.08) return true;
        }
        return false;
    }
  }

  @override
  String statusText(SceneView scene) {
    if (customStatusText != null && customStatusText!.isNotEmpty) {
      return customStatusText!;
    }
    switch (kind) {
      case ConstructKind.intersection:
        return 'Construct an intersection point between two curves';
      case ConstructKind.midpoint:
        return p1Name != null && p2Name != null
            ? 'Construct the midpoint between $p1Name and $p2Name'
            : 'Construct a midpoint';
      case ConstructKind.perpendicularBisector:
        return p1Name != null && p2Name != null
            ? 'Construct the perpendicular bisector of $p1Name$p2Name'
            : 'Construct a perpendicular bisector';
      case ConstructKind.perpendicular:
        return lineName != null && p1Name != null
            ? 'Construct a line perpendicular to $lineName through $p1Name'
            : 'Construct a perpendicular line';
      case ConstructKind.angleBisector:
        return 'Construct the angle bisector';
      case ConstructKind.equilateralTriangle:
        return 'Construct an equilateral triangle';
      case ConstructKind.limitingParallel:
        return 'Construct a limiting parallel line';
      case ConstructKind.commonPerpendicular:
        return 'Construct the common perpendicular of the two lines';
    }
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final pts = scene.data.objects.whereType<PointObject>().toList();
    switch (kind) {
      case ConstructKind.intersection:
        final (c1, c2) = _intersectionTargets(scene);
        if (c1 != null && c2 != null) {
          scene.createIntersection(c1.id, c2.id);
        }
        break;
      case ConstructKind.midpoint:
        final p1 = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        final p2 = p2Name != null
            ? _findPoint(scene, p2Name!)
            : (pts.length > 1 ? pts[1] : null);
        if (p1 != null && p2 != null) {
          scene.createMidpoint(p1.id, p2.id);
        }
        break;
      case ConstructKind.perpendicularBisector:
        final p1 = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        final p2 = p2Name != null
            ? _findPoint(scene, p2Name!)
            : (pts.length > 1 ? pts[1] : null);
        if (p1 != null && p2 != null) {
          scene.createPerpendicularBisector(p1.id, p2.id);
        }
        break;
      case ConstructKind.perpendicular:
        final base = lineName != null
            ? _findLine(scene, lineName!)
            : scene.data.objects.whereType<LineObject>().firstOrNull;
        final pt = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        if (base != null && pt != null) {
          scene.createPerpendicularLine(base.id, pt.id);
        }
        break;
      case ConstructKind.angleBisector:
        final p1 = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        final v = vertexName != null
            ? _findPoint(scene, vertexName!)
            : (pts.length > 1 ? pts[1] : null);
        final p2 = p2Name != null
            ? _findPoint(scene, p2Name!)
            : (pts.length > 2 ? pts[2] : null);
        if (p1 != null && v != null && p2 != null) {
          scene.createAngleBisector(p1.id, v.id, p2.id);
        }
        break;
      case ConstructKind.equilateralTriangle:
        final p1 = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        final p2 = p2Name != null
            ? _findPoint(scene, p2Name!)
            : (pts.length > 1 ? pts[1] : null);
        if (p1 != null && p2 != null) {
          scene.createEquilateralTriangle(p1.id, p2.id);
        }
        break;
      case ConstructKind.limitingParallel:
        final base = lineName != null
            ? _findLine(scene, lineName!)
            : scene.data.objects.whereType<LineObject>().firstOrNull;
        final baseGeom = base?.line;
        final pt = p1Name != null
            ? _findPoint(scene, p1Name!)
            : (pts.isNotEmpty ? pts[0] : null);
        if (baseGeom != null && pt != null) {
          final ideal = baseGeom.idealPoint1;
          final lp = HyperbolicLine.fromPoints(pt.point, ideal);
          final qPos = lp.projectPoint(
            HyperbolicPoint(
              (pt.point.x + ideal.x) * 0.5,
              (pt.point.y + ideal.y) * 0.5,
            ),
          );
          final q = scene.createFreePoint(qPos);
          scene.createLine(pt.id, q.id);
        }
        break;
      case ConstructKind.commonPerpendicular:
        final lines = scene.data.objects.whereType<LineObject>().toList();
        final l1 = lineName != null
            ? _findLine(scene, lineName!)
            : (lines.isNotEmpty ? lines[0] : null);
        final l2 = line2Name != null
            ? _findLine(scene, line2Name!)
            : (lines.length > 1 ? lines[1] : null);
        final g1 = l1?.line;
        final g2 = l2?.line;
        if (g1 != null && g2 != null) {
          var q1 = g1.projectPoint(const HyperbolicPoint.origin());
          var q2 = g2.projectPoint(q1);
          for (int i = 0; i < 25; i++) {
            q1 = g1.projectPoint(q2);
            q2 = g2.projectPoint(q1);
          }
          final pt1 = scene.createFreePoint(q1);
          final pt2 = scene.createFreePoint(q2);
          scene.createLine(pt1.id, pt2.id);
        }
        break;
    }
  }
}

/// Directive requiring the user to invoke a loaded macro by [macroName]
/// on [inputNames].
class MacroCallDirective extends TutorialDirective {
  final String macroName;
  final List<String> inputNames;
  final List<String> outputNames;

  bool _completed = false;
  MacroInvocationRecord? _baselineInvocation;

  MacroCallDirective({
    required this.macroName,
    required this.inputNames,
    this.outputNames = const [],
  });

  @override
  String get highlightId => 'tool_group_menu_construct';

  @override
  bool get canDoItForMe => true;

  @override
  void onStepStart(SceneView scene) {
    _completed = false;
    _baselineInvocation = scene.lastMacroInvocation.value;
  }

  String? _resolveObjectId(SceneView scene, String ref) {
    for (final o in scene.data.objects) {
      if (o.name == ref || o.id == ref) return o.id;
    }
    return null;
  }

  @override
  bool isSatisfied(SceneView scene) {
    if (_completed) return true;
    final rec = scene.lastMacroInvocation.value;
    if (rec != null && !identical(rec, _baselineInvocation)) {
      final matchesMacro =
          rec.macro.id == macroName ||
          rec.macro.name.trim().toLowerCase() == macroName.trim().toLowerCase();
      if (matchesMacro) {
        if (inputNames.isEmpty) {
          _completed = true;
          return true;
        }
        if (rec.inputObjectIds.length == inputNames.length) {
          bool allMatch = true;
          for (int i = 0; i < inputNames.length; i++) {
            final expectedId = _resolveObjectId(scene, inputNames[i]);
            if (expectedId != null && rec.inputObjectIds[i] != expectedId) {
              allMatch = false;
              break;
            }
          }
          if (allMatch) {
            _completed = true;
            return true;
          }
        }
      }
    }
    return false;
  }

  @override
  String statusText(SceneView scene) {
    if (inputNames.isEmpty) {
      return 'Run macro "$macroName"';
    }
    return 'Run macro "$macroName" on ${inputNames.join(', ')}';
  }

  @override
  void applyDoItForMe(SceneView scene) {
    final available = [
      ...scene.settings.builtInMacros,
      ...scene.settings.userMacros,
    ];
    final target = MacroDefinition.findByNameOrId(macroName, available);
    if (target == null) return;

    final resolvedIds = <String>[];
    for (final name in inputNames) {
      final id = _resolveObjectId(scene, name);
      if (id == null) return;
      resolvedIds.add(id);
    }

    final res = MacroRunner.execute(scene, target, resolvedIds);
    if (res.ok) {
      for (int i = 0; i < outputNames.length; i++) {
        if (i < res.outputObjectIds.length) {
          final desired = outputNames[i].trim();
          if (desired.isEmpty) continue;
          final obj = scene.data.graph.getObject(res.outputObjectIds[i]);
          if (obj != null &&
              !scene.data.objects.any(
                (o) => o.id != obj.id && o.name == desired,
              )) {
            obj.name = desired;
          }
        }
      }
      _completed = true;
      scene.requestRepaintScene();
    }
  }
}

/// Model of a single step within a tutorial.
class TutorialStep {
  final int stepNumber;
  final String title;
  final String body;
  final List<TutorialDirective> directives;

  TutorialStep({
    required this.stepNumber,
    required this.title,
    required this.body,
    required this.directives,
  });

  bool isSatisfied(SceneView scene) {
    final interactive = directives.where((d) => !d.isSetupAction);
    if (interactive.isEmpty) return true;
    return interactive.every((d) => d.isSatisfied(scene));
  }

  String? highlightIdFor(SceneView scene) {
    for (final d in directives) {
      if (!d.isSetupAction && !d.isSatisfied(scene)) {
        return d.highlightIdFor(scene);
      }
    }
    return isSatisfied(scene) ? 'card.ok' : null;
  }

  bool get canDoItForMe =>
      directives.any((d) => !d.isSetupAction && d.canDoItForMe);

  void doItForMe(SceneView scene) {
    for (final d in directives) {
      if (!d.isSetupAction && d.canDoItForMe && !d.isSatisfied(scene)) {
        d.applyDoItForMe(scene);
      }
    }
  }

  void onStepStart(SceneView scene) {
    for (final d in directives) {
      d.onStepStart(scene);
    }
  }
}
