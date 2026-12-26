import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Offset;

import '../constraints/constraints.dart';
import '../file_holder.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import '../transform.dart';
import 'macro.dart';
import 'macro_extractor.dart';
import 'tutorial_parser.dart';

/// Current phase of a live macro/tutorial recording session.
enum RecorderPhase {
  /// Phase 1: User is creating the initial input objects on the blank scene.
  inputs,

  /// Phase 2: User is performing construction, hide, rename, and color steps.
  recording,
}

/// Kind of user action captured during [RecorderPhase.recording].
enum RecordedActionKind {
  construction,
  freeObject,
  macroCall,
  hide,
  rename,
  color,
  drag,
  slider,
  unit,
  limit,
  zoom,
  moveDisk,
  resetView,
}

/// A single recorded user action within a [RecordedStep].
class RecordedAction {
  final RecordedActionKind kind;
  final int undoDepth;
  final List<String> constraintIds;
  final String? objectId;
  final String? fromName;
  String? toName;
  int? colorIndex;
  HyperbolicPoint? startPoint;
  HyperbolicPoint? targetPoint;
  double? startNumberValue;
  double? numberValue;
  NumberUnit? startUnit;
  NumberUnit? unit;
  double? startLimitMax;
  double? limitMax;
  double? zoomValue;
  HyperbolicPoint? mobiusTarget;
  final String? macroName;
  final String? macroId;
  final List<String> macroInputIds;
  final List<String> macroOutputIds;
  final List<String> macroCreatedIds;
  String summary;

  RecordedAction({
    required this.kind,
    required this.undoDepth,
    this.constraintIds = const [],
    this.objectId,
    this.fromName,
    this.toName,
    this.colorIndex,
    this.startPoint,
    this.targetPoint,
    this.startNumberValue,
    this.numberValue,
    this.startUnit,
    this.unit,
    this.startLimitMax,
    this.limitMax,
    this.zoomValue,
    this.mobiusTarget,
    this.macroName,
    this.macroId,
    this.macroInputIds = const [],
    this.macroOutputIds = const [],
    this.macroCreatedIds = const [],
    required this.summary,
  });
}

/// A numbered step containing one or more recorded user actions.
class RecordedStep {
  String title;
  final List<RecordedAction> actions = [];

  RecordedStep({required this.title});
}

/// Snapshot of a user's previous scene stashed before starting a recording.
class StashedSceneState {
  final String sceneJson;
  final FileHolder? currentFile;
  final bool wasUnsaved;

  const StashedSceneState({
    required this.sceneJson,
    required this.currentFile,
    required this.wasUnsaved,
  });
}

/// Captures an input object's exact state at the end of Phase 1 so `> setup:`
/// reproduces the initial tutorial scene even if later steps rename/recolor/hide it.
class _SetupObjectSnapshot {
  final String id;
  final String name;
  final MacroInputKind kind;
  final double? x;
  final double? y;
  final bool locked;
  final bool visible;
  final int color;
  final double? numberValue;
  final LineStyle? lineStyle;
  final String? p1Id;
  final String? p2Id;
  final String? centerId;
  final String? pointOnCircleId;
  final String? constraintId;

  const _SetupObjectSnapshot({
    required this.id,
    required this.name,
    required this.kind,
    this.x,
    this.y,
    this.locked = false,
    this.visible = true,
    this.color = 0,
    this.numberValue,
    this.lineStyle,
    this.p1Id,
    this.p2Id,
    this.centerId,
    this.pointOnCircleId,
    this.constraintId,
  });
}

/// Lightweight snapshot of the scene graph and viewport used to diff edits.
class _SceneSnapshot {
  final Set<String> objectIds;
  final Set<String> constraintIds;
  final Map<String, String> names;
  final Map<String, bool> visible;
  final Map<String, int> colors;
  final Map<String, HyperbolicPoint> pointPositions;
  final Map<String, double> numberValues;
  final Map<String, NumberUnit> numberUnits;
  final Map<String, double> numberMaxes;
  final double zoom;
  final Offset pan;
  final HyperbolicPoint mobiusA;

  _SceneSnapshot({
    required this.objectIds,
    required this.constraintIds,
    required this.names,
    required this.visible,
    required this.colors,
    required this.pointPositions,
    required this.numberValues,
    required this.numberUnits,
    required this.numberMaxes,
    required this.zoom,
    required this.pan,
    required this.mobiusA,
  });

  static bool _isDraggablePoint(
    ConstraintGraph graph,
    PointObject pt,
    Map<String, Constraint> constraintsById,
  ) {
    final cid = pt.constraintId;
    if (cid == null) return true;
    final c = constraintsById[cid];
    if (c == null) return true;
    return c is FreePointConstraint ||
        c is PointOnLineConstraint ||
        c is PointOnCircleConstraint;
  }

  factory _SceneSnapshot.capture(SceneView scene) {
    final graph = scene.data.graph;
    final constraintsById = {for (final c in graph.constraints) c.id: c};
    final pointPositions = <String, HyperbolicPoint>{};
    final numberValues = <String, double>{};
    final numberUnits = <String, NumberUnit>{};
    final numberMaxes = <String, double>{};

    for (final o in graph.objects) {
      if (o is PointObject && _isDraggablePoint(graph, o, constraintsById)) {
        pointPositions[o.id] = o.point;
      } else if (o is NumberObject) {
        numberValues[o.id] = o.value;
        numberUnits[o.id] = o.unit;
        numberMaxes[o.id] = o.max;
      }
    }

    return _SceneSnapshot(
      objectIds: {for (final o in graph.objects) o.id},
      constraintIds: {for (final c in graph.constraints) c.id},
      names: {for (final o in graph.objects) o.id: o.name},
      visible: {for (final o in graph.objects) o.id: o.visible},
      colors: {for (final o in graph.objects) o.id: o.color},
      pointPositions: pointPositions,
      numberValues: numberValues,
      numberUnits: numberUnits,
      numberMaxes: numberMaxes,
      zoom: scene.data.transform.zoom,
      pan: scene.data.transform.pan,
      mobiusA: scene.data.transform.mobius.translation,
    );
  }
}

/// Coordinates live recording of a unified macro + tutorial `.hyperbolic.md`
/// script directly from user interactions on [SceneView].
class MacroRecorderController extends ChangeNotifier {
  final SceneView scene;
  final StashedSceneState? stashedScene;

  RecorderPhase _phase = RecorderPhase.inputs;
  RecorderPhase get phase => _phase;

  final List<String> _inputObjectIds = [];
  List<String> get inputObjectIds => List.unmodifiable(_inputObjectIds);

  final List<_SetupObjectSnapshot> _setupSnapshots = [];
  final Map<String, String> _initialCreatedNames = {};

  final List<RecordedStep> steps = [];

  _SceneSnapshot? _prevSnapshot;
  int _prevUndoDepth = 0;
  bool _disposed = false;

  MacroRecorderController(this.scene, {this.stashedScene}) {
    scene.clearActiveMacro();
    scene.data.clear();
    scene.data.transform.resetAll();
    scene.undoManager.clear();
    scene.selectObject(null);
    scene.requestRepaintScene();

    scene.repaintCounter.addListener(_onSceneChanged);
    scene.undoManager.addListener(_onSceneChanged);
    scene.lastMacroInvocation.addListener(_onMacroInvocation);
  }

  /// Supported objects currently present during Phase 1 (Create Inputs).
  List<SceneObject> get currentInputObjects => scene.data.objects
      .where((o) => MacroExtractor.inputKindFor(o) != null)
      .toList();

  RecordedStep? get currentStep => steps.isEmpty ? null : steps.last;

  int get totalRecordedActions =>
      steps.fold<int>(0, (sum, s) => sum + s.actions.length);

  bool get canAdvanceStep =>
      _phase == RecorderPhase.recording &&
      currentStep != null &&
      currentStep!.actions.isNotEmpty;

  /// Transitions from Phase 1 (creating inputs) to Phase 2 (recording steps).
  void beginRecordingSteps() {
    if (_phase != RecorderPhase.inputs) return;

    final graph = scene.data.graph;
    final constraintsById = {for (final c in graph.constraints) c.id: c};

    _inputObjectIds.clear();
    _setupSnapshots.clear();
    _initialCreatedNames.clear();

    for (final obj in graph.objects) {
      final kind = MacroExtractor.inputKindFor(obj);
      if (kind == null) continue;
      _inputObjectIds.add(obj.id);
      _initialCreatedNames[obj.id] = obj.name;

      final c = obj.constraintId != null
          ? constraintsById[obj.constraintId]
          : null;

      if (obj is PointObject) {
        _setupSnapshots.add(
          _SetupObjectSnapshot(
            id: obj.id,
            name: obj.name,
            kind: kind,
            x: obj.point.x,
            y: obj.point.y,
            locked: obj.locked,
            visible: obj.visible,
            color: obj.color,
            constraintId: obj.constraintId,
          ),
        );
      } else if (obj is LineObject && c is LineThroughPointsConstraint) {
        _setupSnapshots.add(
          _SetupObjectSnapshot(
            id: obj.id,
            name: obj.name,
            kind: kind,
            visible: obj.visible,
            color: obj.color,
            lineStyle: obj.lineStyle,
            p1Id: c.p1Id,
            p2Id: c.p2Id,
            constraintId: c.id,
          ),
        );
      } else if (obj is CircleObject && c is CircleCenterPointConstraint) {
        _setupSnapshots.add(
          _SetupObjectSnapshot(
            id: obj.id,
            name: obj.name,
            kind: kind,
            visible: obj.visible,
            color: obj.color,
            centerId: c.centerId,
            pointOnCircleId: c.pointOnCircleId,
            constraintId: c.id,
          ),
        );
      } else if (obj is NumberObject) {
        _setupSnapshots.add(
          _SetupObjectSnapshot(
            id: obj.id,
            name: obj.name,
            kind: kind,
            visible: obj.visible,
            color: obj.color,
            numberValue: obj.value,
            constraintId: obj.constraintId,
          ),
        );
      }
    }

    steps.clear();
    steps.add(RecordedStep(title: 'Step 1'));
    _phase = RecorderPhase.recording;
    _prevSnapshot = _SceneSnapshot.capture(scene);
    _prevUndoDepth = scene.undoManager.undoList.length;
    notifyListeners();
  }

  /// Closes the current step and begins a new recording step.
  void nextStep() {
    if (!canAdvanceStep) return;
    steps.add(RecordedStep(title: 'Step ${steps.length + 1}'));
    notifyListeners();
  }

  void _onMacroInvocation() {
    if (_disposed || _phase != RecorderPhase.recording) return;
    final rec = scene.lastMacroInvocation.value;
    if (rec == null) return;

    final step = currentStep;
    if (step == null) return;

    final graph = scene.data.graph;
    for (final id in [...rec.createdObjectIds, ...rec.outputObjectIds]) {
      final obj = graph.getObject(id);
      if (obj != null) {
        _initialCreatedNames.putIfAbsent(obj.id, () => obj.name);
      }
    }

    final inputLabels = rec.inputObjectIds
        .map((id) => graph.getObject(id)?.name ?? id)
        .join(', ');
    final summary = inputLabels.isEmpty
        ? 'Macro "${rec.macro.name}"'
        : 'Macro "${rec.macro.name}" ($inputLabels)';

    final currentUndoDepth = scene.undoManager.undoList.length;

    step.actions.add(
      RecordedAction(
        kind: RecordedActionKind.macroCall,
        undoDepth: currentUndoDepth,
        macroName: rec.macro.name,
        macroId: rec.macro.id,
        macroInputIds: List<String>.from(rec.inputObjectIds),
        macroOutputIds: List<String>.from(rec.outputObjectIds),
        macroCreatedIds: List<String>.from(rec.createdObjectIds),
        summary: summary,
      ),
    );

    // Advance snapshot so the sub-macro's internal constraints are not recorded.
    _prevSnapshot = _SceneSnapshot.capture(scene);
    _prevUndoDepth = currentUndoDepth;
    notifyListeners();
  }

  void _onSceneChanged() {
    if (_disposed || scene.isExecutingMacro) return;
    if (_phase == RecorderPhase.inputs) {
      notifyListeners();
      return;
    }

    final graph = scene.data.graph;
    final prev = _prevSnapshot;
    if (prev == null) {
      _prevSnapshot = _SceneSnapshot.capture(scene);
      _prevUndoDepth = scene.undoManager.undoList.length;
      return;
    }

    final currentUndoDepth = scene.undoManager.undoList.length;

    // Handle Undo: drop recorded actions that were undone.
    if (currentUndoDepth < _prevUndoDepth) {
      final currentConstraintIds = {for (final c in graph.constraints) c.id};
      final currentObjectIds = {for (final o in graph.objects) o.id};
      for (final step in steps) {
        step.actions.removeWhere((a) {
          if (a.undoDepth > currentUndoDepth) return true;
          switch (a.kind) {
            case RecordedActionKind.construction:
              return a.constraintIds.every(
                (cid) => !currentConstraintIds.contains(cid),
              );
            case RecordedActionKind.macroCall:
              return a.macroCreatedIds.isNotEmpty &&
                  a.macroCreatedIds.every(
                    (oid) => !currentObjectIds.contains(oid),
                  );
            case RecordedActionKind.freeObject:
              return a.objectId != null &&
                  !currentObjectIds.contains(a.objectId);
            case RecordedActionKind.hide:
              final obj = a.objectId != null
                  ? graph.getObject(a.objectId!)
                  : null;
              return obj == null || obj.visible;
            case RecordedActionKind.rename:
              final obj = a.objectId != null
                  ? graph.getObject(a.objectId!)
                  : null;
              return obj == null || obj.name == a.fromName;
            case RecordedActionKind.color:
              final obj = a.objectId != null
                  ? graph.getObject(a.objectId!)
                  : null;
              return obj == null || obj.color != a.colorIndex;
            case RecordedActionKind.drag:
              final pt = a.objectId != null
                  ? graph.getPoint(a.objectId!)
                  : null;
              return pt == null ||
                  (a.startPoint != null &&
                      pt.point.euclideanDistance(a.startPoint!) < 1e-4);
            case RecordedActionKind.slider:
              final numObj = a.objectId != null
                  ? graph.getNumber(a.objectId!)
                  : null;
              return numObj == null ||
                  (a.startNumberValue != null &&
                      (numObj.value - a.startNumberValue!).abs() < 1e-4);
            case RecordedActionKind.unit:
              final numObj = a.objectId != null
                  ? graph.getNumber(a.objectId!)
                  : null;
              return numObj == null || numObj.unit == a.startUnit;
            case RecordedActionKind.limit:
              final numObj = a.objectId != null
                  ? graph.getNumber(a.objectId!)
                  : null;
              return numObj == null ||
                  (a.startLimitMax != null &&
                      (numObj.max - a.startLimitMax!).abs() < 1e-4);
            case RecordedActionKind.zoom:
            case RecordedActionKind.moveDisk:
            case RecordedActionKind.resetView:
              return false;
          }
        });
      }
      _prevSnapshot = _SceneSnapshot.capture(scene);
      _prevUndoDepth = currentUndoDepth;
      notifyListeners();
      return;
    }

    final step = currentStep!;
    bool changed = false;
    final editedNumId = graph.lastEditedNumberId;
    graph.lastEditedNumberId = null;

    // 1. Capture newly added constraints.
    final newConstraints = graph.constraints
        .where((c) => !prev.constraintIds.contains(c.id))
        .toList();

    // Group paired IntersectionConstraints by unordered (obj1Id, obj2Id).
    final handledNewConstraints = <String>{};
    final interGroups = <String, List<IntersectionConstraint>>{};
    String interPairKey(IntersectionConstraint c) {
      final a = c.obj1Id;
      final b = c.obj2Id;
      return a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';
    }

    for (final c in newConstraints) {
      if (c is IntersectionConstraint) {
        interGroups.putIfAbsent(interPairKey(c), () => []).add(c);
      }
    }

    for (final c in newConstraints) {
      if (handledNewConstraints.contains(c.id)) continue;

      for (final outId in c.outputIds) {
        final obj = graph.getObject(outId);
        if (obj != null) {
          _initialCreatedNames.putIfAbsent(obj.id, () => obj.name);
        }
      }

      if (c is IntersectionConstraint) {
        final group = interGroups[interPairKey(c)] ?? [c];
        for (final ic in group) {
          handledNewConstraints.add(ic.id);
        }
        final outNames = group
            .map((ic) => graph.getObject(ic.pointId)?.name ?? ic.pointId)
            .join(', ');
        step.actions.add(
          RecordedAction(
            kind: RecordedActionKind.construction,
            undoDepth: currentUndoDepth,
            constraintIds: group.map((ic) => ic.id).toList(),
            summary: 'Intersect ($outNames)',
          ),
        );
        changed = true;
        continue;
      }

      handledNewConstraints.add(c.id);

      if (c is FreePointConstraint && c.inputIds.isEmpty) {
        final pt = graph.getPoint(c.pointId);
        if (pt != null) {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.freeObject,
              undoDepth: currentUndoDepth,
              objectId: pt.id,
              startPoint: pt.point,
              summary: 'Add point ${pt.name}',
            ),
          );
          changed = true;
        }
        continue;
      }

      final outObj = c.outputIds.isNotEmpty
          ? graph.getObject(c.outputIds.first)
          : null;
      step.actions.add(
        RecordedAction(
          kind: RecordedActionKind.construction,
          undoDepth: currentUndoDepth,
          constraintIds: [c.id],
          summary: _describeConstraint(graph, c, outObj),
        ),
      );
      changed = true;
    }

    // 2. Capture standalone new objects with no constraint (e.g. free numbers),
    //    skipping companion parameter numbers created alongside point-on-line
    //    or point-on-circle constraints.
    final pointParamNumberIds = <String>{
      for (final c in graph.constraints)
        if (c is PointOnLineConstraint)
          c.paramNumberId
        else if (c is PointOnCircleConstraint)
          c.angleNumberId,
    };
    for (final obj in graph.objects) {
      if (!prev.objectIds.contains(obj.id)) {
        _initialCreatedNames.putIfAbsent(obj.id, () => obj.name);
        if (obj.constraintId == null &&
            !pointParamNumberIds.contains(obj.id) &&
            MacroExtractor.inputKindFor(obj) != null) {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.freeObject,
              undoDepth: currentUndoDepth,
              objectId: obj.id,
              summary: 'Add ${obj.name}',
            ),
          );
          changed = true;
        }
      }
    }

    // 3. Capture renames, hides, and color changes on existing objects.
    for (final obj in graph.objects) {
      if (!prev.objectIds.contains(obj.id)) continue;

      final oldName = prev.names[obj.id];
      if (oldName != null && obj.name != oldName) {
        final last = step.actions.isNotEmpty ? step.actions.last : null;
        if (last != null &&
            last.kind == RecordedActionKind.rename &&
            last.objectId == obj.id) {
          if (last.fromName == obj.name) {
            step.actions.removeLast();
          } else {
            last.toName = obj.name;
            last.summary = 'Rename ${last.fromName} → ${obj.name}';
          }
        } else {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.rename,
              undoDepth: currentUndoDepth,
              objectId: obj.id,
              fromName: oldName,
              toName: obj.name,
              summary: 'Rename $oldName → ${obj.name}',
            ),
          );
        }
        changed = true;
      }

      final oldVisible = prev.visible[obj.id];
      if (oldVisible != null && obj.visible != oldVisible) {
        if (!obj.visible) {
          final alreadyHiddenInStep = step.actions.any(
            (a) => a.kind == RecordedActionKind.hide && a.objectId == obj.id,
          );
          if (!alreadyHiddenInStep) {
            step.actions.add(
              RecordedAction(
                kind: RecordedActionKind.hide,
                undoDepth: currentUndoDepth,
                objectId: obj.id,
                summary: 'Hide ${obj.name}',
              ),
            );
            changed = true;
          }
        } else {
          final beforeLen = step.actions.length;
          step.actions.removeWhere(
            (a) => a.kind == RecordedActionKind.hide && a.objectId == obj.id,
          );
          if (step.actions.length != beforeLen) {
            changed = true;
          }
        }
      }

      final oldColor = prev.colors[obj.id];
      if (oldColor != null && obj.color != oldColor) {
        final colorName = Tutorial.colorNameForIndex(obj.color);
        final last = step.actions.isNotEmpty ? step.actions.last : null;
        if (last != null &&
            last.kind == RecordedActionKind.color &&
            last.objectId == obj.id) {
          last.colorIndex = obj.color;
          last.summary = 'Color ${obj.name} → $colorName';
        } else {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.color,
              undoDepth: currentUndoDepth,
              objectId: obj.id,
              colorIndex: obj.color,
              summary: 'Color ${obj.name} → $colorName',
            ),
          );
        }
        changed = true;
      }

      // Drags on free / on-object points (skip passive movement caused by
      // editing a constrained number slider).
      if (obj is PointObject && editedNumId == null) {
        final oldPt = prev.pointPositions[obj.id];
        if (oldPt != null && obj.point.euclideanDistance(oldPt) > 1e-4) {
          final existingIdx = step.actions.lastIndexWhere(
            (a) => a.kind == RecordedActionKind.drag && a.objectId == obj.id,
          );
          if (existingIdx >= 0) {
            final existing = step.actions.removeAt(existingIdx);
            final startPt = existing.startPoint ?? oldPt;
            if (obj.point.euclideanDistance(startPt) >= 1e-4) {
              step.actions.add(
                RecordedAction(
                  kind: RecordedActionKind.drag,
                  undoDepth: currentUndoDepth,
                  objectId: obj.id,
                  startPoint: startPt,
                  targetPoint: obj.point,
                  summary:
                      'Drag ${obj.name} to (${obj.point.x.toStringAsFixed(2)}, ${obj.point.y.toStringAsFixed(2)})',
                ),
              );
            }
          } else {
            step.actions.add(
              RecordedAction(
                kind: RecordedActionKind.drag,
                undoDepth: currentUndoDepth,
                objectId: obj.id,
                startPoint: oldPt,
                targetPoint: obj.point,
                summary:
                    'Drag ${obj.name} to (${obj.point.x.toStringAsFixed(2)}, ${obj.point.y.toStringAsFixed(2)})',
              ),
            );
          }
          changed = true;
        }
      }

      // Number slider value changes (free numbers, or constrained numbers
      // explicitly edited via setNumberValue), angle rad/deg unit changes,
      // and max limit changes.
      if (obj is NumberObject) {
        final oldVal = prev.numberValues[obj.id];
        final isTrackedValueChange =
            obj.constraintId == null || obj.id == editedNumId;
        if (isTrackedValueChange &&
            oldVal != null &&
            (obj.value - oldVal).abs() > 1e-4) {
          final last = step.actions.isNotEmpty ? step.actions.last : null;
          if (last != null &&
              last.kind == RecordedActionKind.slider &&
              last.objectId == obj.id) {
            if (last.startNumberValue != null &&
                (obj.value - last.startNumberValue!).abs() < 1e-4) {
              step.actions.removeLast();
            } else {
              last.numberValue = obj.value;
              last.summary =
                  'Set ${obj.name} = ${obj.value.toStringAsFixed(2)}';
            }
          } else {
            step.actions.add(
              RecordedAction(
                kind: RecordedActionKind.slider,
                undoDepth: currentUndoDepth,
                objectId: obj.id,
                startNumberValue: oldVal,
                numberValue: obj.value,
                summary: 'Set ${obj.name} = ${obj.value.toStringAsFixed(2)}',
              ),
            );
          }
          changed = true;
        }

        final oldUnit = prev.numberUnits[obj.id];
        if (oldUnit != null &&
            obj.unit != oldUnit &&
            (obj.unit == NumberUnit.angleDegrees ||
                obj.unit == NumberUnit.angleRadians)) {
          final unitStr = obj.unit == NumberUnit.angleDegrees ? 'deg' : 'rad';
          final last = step.actions.isNotEmpty ? step.actions.last : null;
          if (last != null &&
              last.kind == RecordedActionKind.unit &&
              last.objectId == obj.id) {
            if (last.startUnit == obj.unit) {
              step.actions.removeLast();
            } else {
              last.unit = obj.unit;
              last.summary = 'Unit ${obj.name} → $unitStr';
            }
          } else {
            step.actions.add(
              RecordedAction(
                kind: RecordedActionKind.unit,
                undoDepth: currentUndoDepth,
                objectId: obj.id,
                startUnit: oldUnit,
                unit: obj.unit,
                summary: 'Unit ${obj.name} → $unitStr',
              ),
            );
          }
          changed = true;
        }

        final oldMax = prev.numberMaxes[obj.id];
        if (oldMax != null && (obj.max - oldMax).abs() > 1e-4) {
          final last = step.actions.isNotEmpty ? step.actions.last : null;
          if (last != null &&
              last.kind == RecordedActionKind.limit &&
              last.objectId == obj.id) {
            if (last.startLimitMax != null &&
                (obj.max - last.startLimitMax!).abs() < 1e-4) {
              step.actions.removeLast();
            } else {
              last.limitMax = obj.max;
              last.summary =
                  'Limit ${obj.name} max ≥ ${obj.max.toStringAsFixed(2)}';
            }
          } else {
            step.actions.add(
              RecordedAction(
                kind: RecordedActionKind.limit,
                undoDepth: currentUndoDepth,
                objectId: obj.id,
                startLimitMax: oldMax,
                limitMax: obj.max,
                summary:
                    'Limit ${obj.name} max ≥ ${obj.max.toStringAsFixed(2)}',
              ),
            );
          }
          changed = true;
        }
      }
    }

    // 4. Capture viewport changes (reset_view, zoom, move_disk).
    final t = scene.data.transform;
    final wasIdentity =
        (prev.zoom - 1.0).abs() < 1e-3 &&
        prev.pan.distance < 1.0 &&
        prev.mobiusA.magnitude < 1e-3;
    final isIdentity =
        (t.zoom - 1.0).abs() < 1e-3 &&
        t.pan.distance < 1.0 &&
        t.mobius.translation.magnitude < 1e-3;

    if (!wasIdentity && isIdentity) {
      step.actions.add(
        RecordedAction(
          kind: RecordedActionKind.resetView,
          undoDepth: currentUndoDepth,
          summary: 'Reset view',
        ),
      );
      changed = true;
    } else {
      if ((t.zoom - prev.zoom).abs() > 0.05) {
        final last = step.actions.isNotEmpty ? step.actions.last : null;
        if (last != null && last.kind == RecordedActionKind.zoom) {
          last.zoomValue = t.zoom;
          last.summary = 'Zoom to ${t.zoom.toStringAsFixed(2)}×';
        } else {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.zoom,
              undoDepth: currentUndoDepth,
              zoomValue: t.zoom,
              summary: 'Zoom to ${t.zoom.toStringAsFixed(2)}×',
            ),
          );
        }
        changed = true;
      }
      if (t.mobius.translation.euclideanDistance(prev.mobiusA) > 0.02) {
        final last = step.actions.isNotEmpty ? step.actions.last : null;
        if (last != null && last.kind == RecordedActionKind.moveDisk) {
          last.mobiusTarget = t.mobius.translation;
          last.summary =
              'Move disk to (${t.mobius.translation.x.toStringAsFixed(2)}, ${t.mobius.translation.y.toStringAsFixed(2)})';
        } else {
          step.actions.add(
            RecordedAction(
              kind: RecordedActionKind.moveDisk,
              undoDepth: currentUndoDepth,
              mobiusTarget: t.mobius.translation,
              summary:
                  'Move disk to (${t.mobius.translation.x.toStringAsFixed(2)}, ${t.mobius.translation.y.toStringAsFixed(2)})',
            ),
          );
        }
        changed = true;
      }
    }

    _prevSnapshot = _SceneSnapshot.capture(scene);
    _prevUndoDepth = currentUndoDepth;
    if (changed) {
      notifyListeners();
    }
  }

  String _describeConstraint(
    ConstraintGraph graph,
    Constraint c,
    SceneObject? outObj,
  ) {
    final name = outObj?.name ?? c.id;
    if (c is LineThroughPointsConstraint) {
      final style = (outObj is LineObject) ? outObj.lineStyle : null;
      return switch (style) {
        LineStyle.segment => 'Segment $name',
        LineStyle.ray => 'Ray $name',
        _ => 'Line $name',
      };
    }
    if (c is CircleCenterPointConstraint ||
        c is CircleCenterRadiusConstraint ||
        c is CompassCircleConstraint) {
      return 'Circle $name';
    }
    if (c is MidpointConstraint) return 'Midpoint $name';
    if (c is PerpendicularLineConstraint) return 'Perpendicular $name';
    if (c is PerpendicularBisectorConstraint) return 'Perp. bisector $name';
    if (c is AngleBisectorConstraint) return 'Angle bisector $name';
    if (c is EquilateralPointConstraint) return 'Equilateral point $name';
    if (c is LimitingParallelConstraint) return 'Limiting parallel $name';
    if (c is CommonPerpendicularConstraint) return 'Common perp. $name';
    if (c is DistanceMeasurementConstraint) return 'Distance $name';
    if (c is AngleMeasurementConstraint) return 'Angle $name';
    if (c is SumConstraint) return 'Sum $name';
    return 'Construct $name';
  }

  /// Derived non-input objects created during Phase 2, eligible as macro outputs.
  List<SceneObject> get derivedCandidateOutputs {
    final graph = scene.data.graph;
    final inputSet = _inputObjectIds.toSet();
    return [
      for (final obj in graph.objects)
        if (!inputSet.contains(obj.id) &&
            MacroExtractor.inputKindFor(obj) != null &&
            MacroExtractor.isDerivedObject(graph, obj))
          obj,
    ];
  }

  /// Default output IDs: all currently visible derived non-input objects.
  List<String> get defaultOutputIds => [
    for (final obj in derivedCandidateOutputs)
      if (obj.visible) obj.id,
  ];

  /// Generates a unified `.hyperbolic.md` script usable as both a tutorial
  /// (using exact `> setup:` coordinates, step headings, hide/rename/color)
  /// and a macro (using `> input`, `$v = ...`, and `> output`, ignoring
  /// setup coordinates and visual-only tutorial directives).
  String generateMarkdown({
    required String title,
    String description = '',
    required List<String> outputIds,
  }) {
    final graph = scene.data.graph;
    final trimmedTitle = title.trim().isEmpty
        ? 'Custom Construction'
        : title.trim();
    final trimmedDesc = description.trim();
    final constraintsById = {for (final c in graph.constraints) c.id: c};
    final inputSet = _inputObjectIds.toSet();

    // 1. Allocate unique macro variable names for every object.
    final varNames = <String, String>{};
    final usedNames = <String>{};

    String allocVar(String objId, String fallbackBase) {
      if (varNames.containsKey(objId)) return varNames[objId]!;
      final raw =
          _initialCreatedNames[objId] ??
          graph.getObject(objId)?.name ??
          fallbackBase;
      var base = raw.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
      if (base.isEmpty || !RegExp(r'^[A-Za-z_]').hasMatch(base)) {
        base = '${fallbackBase}_$base';
      }
      var candidate = base;
      int suffix = 2;
      while (!usedNames.add(candidate)) {
        candidate = '${base}_$suffix';
        suffix++;
      }
      varNames[objId] = candidate;
      return candidate;
    }

    for (final snap in _setupSnapshots) {
      allocVar(snap.id, 'in');
    }

    // 2. Determine which Phase-1 objects are referenced by Phase-2 constructions
    //    or macro calls, and collect required macros.
    final referencedPhase1Ids = <String>{};
    final requiredMacroNames = <String>[];
    for (final step in steps) {
      for (final action in step.actions) {
        if (action.kind == RecordedActionKind.construction) {
          for (final cid in action.constraintIds) {
            final c = constraintsById[cid];
            if (c == null) continue;
            for (final inId in c.inputIds) {
              if (inputSet.contains(inId)) {
                referencedPhase1Ids.add(inId);
              }
            }
          }
        } else if (action.kind == RecordedActionKind.macroCall) {
          final mName = action.macroName;
          if (mName != null &&
              mName.isNotEmpty &&
              !requiredMacroNames.contains(mName)) {
            requiredMacroNames.add(mName);
          }
          for (final inId in action.macroInputIds) {
            if (inputSet.contains(inId)) {
              referencedPhase1Ids.add(inId);
            }
          }
        }
      }
    }

    // Separate macro inputs vs derived Phase-1 objects whose ancestors are
    // also referenced (e.g., segment AB when A and B are already inputs).
    final macroInputIds = <String>[];
    final findOrCreatePhase1 = <_SetupObjectSnapshot>[];
    final snapById = {for (final s in _setupSnapshots) s.id: s};

    bool hasReferencedPhase1Ancestor(_SetupObjectSnapshot snap) {
      if (snap.p1Id != null &&
          snap.p2Id != null &&
          (referencedPhase1Ids.contains(snap.p1Id) ||
              referencedPhase1Ids.contains(snap.p2Id))) {
        return true;
      }
      if (snap.centerId != null &&
          snap.pointOnCircleId != null &&
          (referencedPhase1Ids.contains(snap.centerId) ||
              referencedPhase1Ids.contains(snap.pointOnCircleId))) {
        return true;
      }
      return false;
    }

    for (final snap in _setupSnapshots) {
      if (!referencedPhase1Ids.contains(snap.id)) continue;
      if (hasReferencedPhase1Ancestor(snap)) {
        // Ensure its Phase-1 parents are included as macro inputs.
        if (snap.p1Id != null && !macroInputIds.contains(snap.p1Id)) {
          macroInputIds.add(snap.p1Id!);
        }
        if (snap.p2Id != null && !macroInputIds.contains(snap.p2Id)) {
          macroInputIds.add(snap.p2Id!);
        }
        if (snap.centerId != null && !macroInputIds.contains(snap.centerId)) {
          macroInputIds.add(snap.centerId!);
        }
        if (snap.pointOnCircleId != null &&
            !macroInputIds.contains(snap.pointOnCircleId)) {
          macroInputIds.add(snap.pointOnCircleId!);
        }
        findOrCreatePhase1.add(snap);
      } else if (!macroInputIds.contains(snap.id)) {
        macroInputIds.add(snap.id);
      }
    }

    // 3. Build markdown output.
    final buf = StringBuffer();
    buf.writeln('# $trimmedTitle');
    buf.writeln();
    if (trimmedDesc.isNotEmpty) {
      buf.writeln(trimmedDesc);
      buf.writeln();
    }

    int stepNum = 1;

    // Track object names as they evolve across tutorial steps (for rename/color/hide).
    final liveNames = <String, String>{
      for (final s in _setupSnapshots) s.id: s.name,
    };

    // Step 1: Setup (if any Phase-1 objects exist).
    bool emittedRequires = false;
    if (_setupSnapshots.isNotEmpty) {
      buf.writeln('## $stepNum. Setup');
      buf.writeln();
      final setupNames = _setupSnapshots.map((s) => '`${s.name}`').join(', ');
      buf.writeln('We start with $setupNames. Click Continue.');
      buf.writeln();
      if (requiredMacroNames.isNotEmpty) {
        final reqFormatted = requiredMacroNames
            .map((m) => '"${_escapeQuotes(m)}"')
            .join(', ');
        buf.writeln('> requires $reqFormatted');
        emittedRequires = true;
      }
      buf.writeln('> reset');
      final setupParts = <String>[];
      for (final s in _setupSnapshots) {
        final itemStr = _formatSetupItem(s, snapById);
        if (itemStr != null) setupParts.add(itemStr);
      }
      if (setupParts.isNotEmpty) {
        buf.writeln('> setup: ${setupParts.join(', ')}');
      }
      for (final id in macroInputIds) {
        final snap = snapById[id];
        if (snap == null) continue;
        final v = varNames[id]!;
        buf.writeln('> input \$$v: ${snap.kind.label}');
      }
      buf.writeln('> ok');
      buf.writeln();
      stepNum++;
    }

    // Emitted Phase-2 steps.
    bool emittedFindOrCreate = false;
    final nonEmptySteps = steps.where((s) => s.actions.isNotEmpty).toList();
    final emittedVarIds = <String>{...varNames.keys};

    for (int si = 0; si < nonEmptySteps.length; si++) {
      final step = nonEmptySteps[si];
      final stepDirectives = <String>[];
      final stepDescriptions = <String>[];

      // Emit requires on the first step if there was no Setup step.
      if (!emittedRequires && requiredMacroNames.isNotEmpty) {
        final reqFormatted = requiredMacroNames
            .map((m) => '"${_escapeQuotes(m)}"')
            .join(', ');
        stepDirectives.add('> requires $reqFormatted');
        emittedRequires = true;
      }

      // Emit find-or-create lines for derived Phase-1 objects before the first
      // construction step so macro execution resolves them automatically.
      if (!emittedFindOrCreate && findOrCreatePhase1.isNotEmpty) {
        for (final s in findOrCreatePhase1) {
          final v = varNames[s.id]!;
          if (s.p1Id != null && s.p2Id != null) {
            final p1 = varNames[s.p1Id!]!;
            final p2 = varNames[s.p2Id!]!;
            final cmd = switch (s.lineStyle) {
              LineStyle.segment => 'segment',
              LineStyle.ray => 'ray',
              _ => 'line',
            };
            stepDirectives.add('> \$$v ?= $cmd(p1=\$$p1, p2=\$$p2)');
          } else if (s.centerId != null && s.pointOnCircleId != null) {
            final c = varNames[s.centerId!]!;
            final p = varNames[s.pointOnCircleId!]!;
            stepDirectives.add('> \$$v ?= circle(center=\$$c, point=\$$p)');
          }
        }
        emittedFindOrCreate = true;
      }

      // Collect hides in this step to group them cleanly.
      final pendingHides = <String>[];

      void flushHides() {
        if (pendingHides.isEmpty) return;
        final formatted = pendingHides.map(_quoteIfNeeded).join(', ');
        stepDirectives.add('> hide_intermediates($formatted)');
        stepDescriptions.add('Hide ${pendingHides.join(', ')}.');
        pendingHides.clear();
      }

      // If an object is renamed in this step alongside property edits (drag,
      // slider, unit, limit, color), emit the rename first so all directives in
      // this step target the post-rename name and remain satisfied together.
      final orderedActions = <RecordedAction>[];
      final deferredRenames = <RecordedAction>[];
      final stepRenameIds = <String>{
        for (final a in step.actions)
          if (a.kind == RecordedActionKind.rename && a.objectId != null)
            a.objectId!,
      };
      if (stepRenameIds.isNotEmpty) {
        final createdInStep = <String>{};
        for (final a in step.actions) {
          if (a.kind == RecordedActionKind.construction) {
            for (final cid in a.constraintIds) {
              final c = constraintsById[cid];
              if (c != null) createdInStep.addAll(c.outputIds);
            }
          } else if (a.kind == RecordedActionKind.freeObject &&
              a.objectId != null) {
            createdInStep.add(a.objectId!);
          } else if (a.kind == RecordedActionKind.macroCall) {
            createdInStep.addAll(a.macroOutputIds);
          }
        }
        for (final a in step.actions) {
          if (a.kind == RecordedActionKind.rename &&
              a.objectId != null &&
              !createdInStep.contains(a.objectId!)) {
            deferredRenames.add(a);
          } else {
            orderedActions.add(a);
          }
        }
        orderedActions.insertAll(0, deferredRenames);
      } else {
        orderedActions.addAll(step.actions);
      }

      // Collect edges created by EquilateralPointConstraints in this step so
      // their segment directives remain in the script without cluttering prose.
      final equilateralEdges = <String>{};
      for (final a in orderedActions) {
        if (a.kind != RecordedActionKind.construction) continue;
        for (final cid in a.constraintIds) {
          final c = constraintsById[cid];
          if (c is EquilateralPointConstraint) {
            String edgeKey(String u, String v) =>
                u.compareTo(v) <= 0 ? '$u|$v' : '$v|$u';
            equilateralEdges.add(edgeKey(c.p1Id, c.p2Id));
            equilateralEdges.add(edgeKey(c.p1Id, c.pointId));
            equilateralEdges.add(edgeKey(c.p2Id, c.pointId));
          }
        }
      }

      for (final action in orderedActions) {
        if (action.kind != RecordedActionKind.hide) {
          flushHides();
        }

        switch (action.kind) {
          case RecordedActionKind.construction:
            final existing = action.constraintIds
                .map((id) => constraintsById[id])
                .whereType<Constraint>()
                .toList();
            if (existing.isEmpty) continue;

            if (existing.first is IntersectionConstraint) {
              final ics = existing.whereType<IntersectionConstraint>().toList();
              IntersectionConstraint? idx0;
              IntersectionConstraint? idx1;
              for (final ic in ics) {
                if (ic.index == 0 && idx0 == null) idx0 = ic;
                if (ic.index == 1 && idx1 == null) idx1 = ic;
              }
              final v1 = varNames[ics.first.obj1Id];
              final v2 = varNames[ics.first.obj2Id];
              if (v1 == null || v2 == null) continue;
              if (idx0 != null && idx1 != null) {
                final out0 = allocVar(idx0.pointId, 'x1');
                final out1 = allocVar(idx1.pointId, 'x2');
                emittedVarIds.add(idx0.pointId);
                emittedVarIds.add(idx1.pointId);
                liveNames.putIfAbsent(
                  idx0.pointId,
                  () =>
                      _initialCreatedNames[idx0!.pointId] ??
                      graph.getObject(idx0.pointId)?.name ??
                      out0,
                );
                liveNames.putIfAbsent(
                  idx1.pointId,
                  () =>
                      _initialCreatedNames[idx1!.pointId] ??
                      graph.getObject(idx1.pointId)?.name ??
                      out1,
                );
                stepDirectives.add(
                  '> \$$out0, \$$out1 = intersection(\$$v1, \$$v2)',
                );
              } else if (idx0 != null) {
                final out0 = allocVar(idx0.pointId, 'x1');
                emittedVarIds.add(idx0.pointId);
                liveNames.putIfAbsent(
                  idx0.pointId,
                  () =>
                      _initialCreatedNames[idx0!.pointId] ??
                      graph.getObject(idx0.pointId)?.name ??
                      out0,
                );
                stepDirectives.add('> \$$out0 = intersection(\$$v1, \$$v2)');
              } else if (idx1 != null) {
                final dummy = allocVar('__skip_${idx1.id}', 'x0');
                final out1 = allocVar(idx1.pointId, 'x2');
                emittedVarIds.add(idx1.pointId);
                liveNames.putIfAbsent(
                  idx1.pointId,
                  () =>
                      _initialCreatedNames[idx1!.pointId] ??
                      graph.getObject(idx1.pointId)?.name ??
                      out1,
                );
                stepDirectives.add(
                  '> \$$dummy, \$$out1 = intersection(\$$v1, \$$v2)',
                );
              }
              stepDescriptions.add('${action.summary}.');
            } else if (existing.first is SumConstraint) {
              final c = existing.first as SumConstraint;
              final posArgs = <String>[];
              final tutNames = <String>[];
              bool ok = true;
              for (final nid in c.numberIds) {
                final v = varNames[nid];
                if (v == null) {
                  ok = false;
                  break;
                }
                posArgs.add('\$$v');
                tutNames.add(liveNames[nid] ?? graph.getObject(nid)?.name ?? v);
              }
              if (ok && posArgs.length >= 2) {
                final out = allocVar(c.numberId, 'sum1');
                emittedVarIds.add(c.numberId);
                liveNames.putIfAbsent(
                  c.numberId,
                  () =>
                      _initialCreatedNames[c.numberId] ??
                      graph.getObject(c.numberId)?.name ??
                      out,
                );
                stepDirectives.add(
                  '> \$$out = sum(numbers="${tutNames.map(_escapeQuotes).join(',')}", '
                  '${posArgs.join(', ')})',
                );
                stepDescriptions.add('${action.summary}.');
              }
            } else {
              final c = existing.first;
              final line = MacroExtractor.emitConstraintStep(
                graph,
                c,
                varNames,
                allocVar,
              );
              if (line != null) {
                for (final outId in c.outputIds) {
                  emittedVarIds.add(outId);
                  liveNames.putIfAbsent(
                    outId,
                    () =>
                        _initialCreatedNames[outId] ??
                        graph.getObject(outId)?.name ??
                        outId,
                  );
                }
                stepDirectives.add(line);
                final isEquilateralEdge =
                    c is LineThroughPointsConstraint &&
                    graph.getLine(c.lineId)?.lineStyle == LineStyle.segment &&
                    equilateralEdges.contains(
                      c.p1Id.compareTo(c.p2Id) <= 0
                          ? '${c.p1Id}|${c.p2Id}'
                          : '${c.p2Id}|${c.p1Id}',
                    );
                if (!isEquilateralEdge) {
                  stepDescriptions.add('${action.summary}.');
                }
              }
            }
            break;

          case RecordedActionKind.macroCall:
            final mName = action.macroName;
            if (mName == null || mName.isEmpty) continue;
            final argTokens = <String>[];
            for (final inId in action.macroInputIds) {
              final v = varNames[inId];
              if (v != null) {
                argTokens.add('\$$v');
              } else {
                final fallbackName =
                    liveNames[inId] ?? graph.getObject(inId)?.name;
                if (fallbackName != null) {
                  argTokens.add(_quoteIfNeeded(fallbackName));
                }
              }
            }
            final outVars = <String>[];
            for (final outId in action.macroOutputIds) {
              final v = allocVar(outId, 'out');
              outVars.add('\$$v');
              emittedVarIds.add(outId);
              liveNames.putIfAbsent(
                outId,
                () =>
                    _initialCreatedNames[outId] ??
                    graph.getObject(outId)?.name ??
                    v,
              );
            }
            final lhs = outVars.isNotEmpty
                ? outVars.join(', ')
                : '\$${allocVar('__macro_${action.hashCode}', 'm_out')}';
            final allArgs = [
              '"${_escapeQuotes(mName)}"',
              ...argTokens,
            ].join(', ');
            stepDirectives.add('> $lhs = macro($allArgs)');
            stepDescriptions.add('${action.summary}.');
            break;

          case RecordedActionKind.freeObject:
            final objId = action.objectId;
            if (objId == null) continue;
            final obj = graph.getObject(objId);
            if (obj == null) continue;
            final initName = _initialCreatedNames[objId] ?? obj.name;
            liveNames.putIfAbsent(objId, () => initName);
            if (obj is PointObject) {
              final v = allocVar(objId, 'P');
              emittedVarIds.add(objId);
              final pt = action.startPoint ?? obj.point;
              stepDirectives.add(
                '> \$$v = point(name="${_escapeQuotes(initName)}", '
                'x=${pt.x.toStringAsFixed(4)}, '
                'y=${pt.y.toStringAsFixed(4)})',
              );
              stepDescriptions.add('Place point `$initName`.');
            } else if (obj is NumberObject) {
              final v = allocVar(objId, 'n');
              emittedVarIds.add(objId);
              stepDirectives.add('> \$$v = number(value=${obj.value})');
              stepDescriptions.add('Add number `$initName`.');
            }
            break;

          case RecordedActionKind.hide:
            final objId = action.objectId;
            if (objId == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name != null && !pendingHides.contains(name)) {
              pendingHides.add(name);
            }
            break;

          case RecordedActionKind.rename:
            final objId = action.objectId;
            final from = action.fromName;
            final to = action.toName;
            if (objId == null || from == null || to == null || from == to) {
              continue;
            }
            liveNames[objId] = to;
            stepDirectives.add(
              '> rename = ${_quoteIfNeeded(from)} -> ${_quoteIfNeeded(to)}',
            );
            stepDescriptions.add('Rename `$from` to `$to`.');
            break;

          case RecordedActionKind.color:
            final objId = action.objectId;
            final colorIdx = action.colorIndex;
            if (objId == null || colorIdx == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name == null) continue;
            final colorName = Tutorial.colorNameForIndex(colorIdx);
            stepDirectives.add(
              '> color = ${_quoteIfNeeded(name)} -> $colorName',
            );
            stepDescriptions.add('Change color of `$name` to $colorName.');
            break;

          case RecordedActionKind.drag:
            final objId = action.objectId;
            final pt = action.targetPoint;
            if (objId == null || pt == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name == null) continue;
            final xs = pt.x.toStringAsFixed(2);
            final ys = pt.y.toStringAsFixed(2);
            stepDirectives.add(
              '> drag = ${_quoteIfNeeded(name)}(x=$xs, y=$ys)',
            );
            stepDescriptions.add('Drag `$name` to ($xs, $ys).');
            break;

          case RecordedActionKind.slider:
            final objId = action.objectId;
            final val = action.numberValue;
            if (objId == null || val == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name == null) continue;
            final vs = val.toStringAsFixed(2);
            stepDirectives.add('> slider = ${_quoteIfNeeded(name)}(val=$vs)');
            stepDescriptions.add('Set `$name` to $vs.');
            break;

          case RecordedActionKind.unit:
            final objId = action.objectId;
            final u = action.unit;
            if (objId == null || u == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name == null) continue;
            final unitStr = u == NumberUnit.angleDegrees ? 'deg' : 'rad';
            stepDirectives.add('> unit = ${_quoteIfNeeded(name)} -> $unitStr');
            stepDescriptions.add('Switch `$name` to $unitStr.');
            break;

          case RecordedActionKind.limit:
            final objId = action.objectId;
            final maxVal = action.limitMax;
            if (objId == null || maxVal == null) continue;
            final name = liveNames[objId] ?? graph.getObject(objId)?.name;
            if (name == null) continue;
            final ms = maxVal.toStringAsFixed(2);
            stepDirectives.add('> limit = ${_quoteIfNeeded(name)}(max >= $ms)');
            stepDescriptions.add('Set max limit of `$name` to at least $ms.');
            break;

          case RecordedActionKind.zoom:
            final z = action.zoomValue;
            if (z == null) continue;
            final zs = z.toStringAsFixed(2);
            stepDirectives.add('> zoom(val=$zs)');
            stepDescriptions.add('Zoom view to $zs×.');
            break;

          case RecordedActionKind.moveDisk:
            final m = action.mobiusTarget;
            if (m == null) continue;
            final xs = m.x.toStringAsFixed(2);
            final ys = m.y.toStringAsFixed(2);
            stepDirectives.add('> move_disk(x=$xs, y=$ys)');
            stepDescriptions.add('Move disk to ($xs, $ys).');
            break;

          case RecordedActionKind.resetView:
            stepDirectives.add('> reset_view');
            stepDescriptions.add('Reset the view.');
            break;
        }
      }
      flushHides();

      // Append > output on the final step.
      if (si == nonEmptySteps.length - 1 && outputIds.isNotEmpty) {
        final outVars = [
          for (final id in outputIds)
            if (emittedVarIds.contains(id) && varNames.containsKey(id))
              '\$${varNames[id]}',
        ];
        if (outVars.isNotEmpty) {
          stepDirectives.add('> output ${outVars.join(', ')}');
        }
      }

      if (stepDirectives.isEmpty) continue;

      buf.writeln('## $stepNum. ${step.title}');
      buf.writeln();
      if (stepDescriptions.isNotEmpty) {
        buf.writeln(stepDescriptions.join(' '));
        buf.writeln();
      }
      for (final d in stepDirectives) {
        buf.writeln(d);
      }
      buf.writeln();
      stepNum++;
    }

    return '${buf.toString().trimRight()}\n';
  }

  String? _formatSetupItem(
    _SetupObjectSnapshot s,
    Map<String, _SetupObjectSnapshot> snapById,
  ) {
    final name = _escapeQuotes(s.name);
    final colorName = Tutorial.colorNameForIndex(s.color);
    final colorPart = s.color != 0 ? ', color="$colorName"' : '';
    final hiddenPart = !s.visible ? ', hidden=true' : '';

    switch (s.kind) {
      case MacroInputKind.point:
        final x = (s.x ?? 0.0).toStringAsFixed(2);
        final y = (s.y ?? 0.0).toStringAsFixed(2);
        final lockedPart = s.locked ? ', locked=true' : '';
        return 'point(name="$name", x=$x, y=$y$lockedPart$colorPart$hiddenPart)';
      case MacroInputKind.line:
        final p1 = s.p1Id != null ? snapById[s.p1Id!]?.name : null;
        final p2 = s.p2Id != null ? snapById[s.p2Id!]?.name : null;
        if (p1 == null || p2 == null) return null;
        final stylePart = switch (s.lineStyle) {
          LineStyle.segment => ', style="segment"',
          LineStyle.ray => ', style="ray"',
          _ => '',
        };
        return 'line(name="$name", p1="${_escapeQuotes(p1)}", '
            'p2="${_escapeQuotes(p2)}"$stylePart$colorPart$hiddenPart)';
      case MacroInputKind.circle:
        final c = s.centerId != null ? snapById[s.centerId!]?.name : null;
        final p = s.pointOnCircleId != null
            ? snapById[s.pointOnCircleId!]?.name
            : null;
        if (c == null || p == null) return null;
        return 'circle(name="$name", center="${_escapeQuotes(c)}", '
            'point="${_escapeQuotes(p)}"$colorPart$hiddenPart)';
      case MacroInputKind.number:
        final val = s.numberValue ?? 1.0;
        return 'number(name="$name", value=$val)';
    }
  }

  static String _escapeQuotes(String s) => s.replaceAll('"', r'\"');

  static String _quoteIfNeeded(String s) {
    if (RegExp(r'^[A-Za-z0-9_]+$').hasMatch(s)) return s;
    return '"${_escapeQuotes(s)}"';
  }

  @override
  void dispose() {
    _disposed = true;
    scene.repaintCounter.removeListener(_onSceneChanged);
    scene.undoManager.removeListener(_onSceneChanged);
    scene.lastMacroInvocation.removeListener(_onMacroInvocation);
    super.dispose();
  }
}
