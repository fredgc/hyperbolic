import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../color.dart';
import '../constraints/constraints.dart';
import '../edit.dart';
import '../file_manager.dart';
import '../geometry.dart';
import '../geometry_engine.dart';
import '../l10n/l10n_extension.dart';
import '../name.dart';
import '../objects/objects.dart';
import '../script/macro.dart';
import '../settings.dart';
import '../transform.dart';
import 'scene_data.dart';

/// Available interactive tools in the hyperbolic drawing workspace.
enum HyperbolicTool {
  select('Select', Icons.near_me, 'Esc'),
  moveDisk('Möbius Move', Icons.open_with, 'H'),
  panZoom('Pan & Zoom', Icons.zoom_in, 'Z'),
  point('Point', Icons.lens, 'P'),
  pointOnLine('Point on Object', Icons.control_point),
  midpoint('Midpoint', Icons.adjust, 'M'),
  intersection('Intersection', Icons.close, 'I'),
  line('Line', Icons.linear_scale, 'L'),
  segment('Segment', Icons.horizontal_rule, 'S'),
  ray('Ray', Icons.trending_flat, 'R'),
  extendLine('Extend to Line', Icons.open_in_full, 'E'),
  perpendicular('Perpendicular', Icons.square_foot),
  perpendicularBisector('Perp. Bisector', Icons.vertical_align_center),
  angleBisector('Angle Bisector', Icons.call_split),
  circle('Circle', Icons.radio_button_unchecked, 'C'),
  circleRadius('Circle (Radius)', Icons.circle_outlined),
  compass('Compass', Icons.donut_large),
  equilateralTriangle('Equilateral △', Icons.change_history),
  freeNumber('Free Number', Icons.add),
  measureDistance('Distance', Icons.straighten, 'D'),
  measureAngle('Angle', Icons.architecture, 'A'),
  measureCoordinateX('X Coordinate', Icons.swap_horiz),
  measureCoordinateY('Y Coordinate', Icons.swap_vert),
  sumNumbers('Sum Numbers', Icons.functions),
  reorderNumbers('Reorder Numbers', Icons.drag_handle);

  final String label;
  final IconData icon;
  final String? shortcutKey;

  const HyperbolicTool(this.label, this.icon, [this.shortcutKey]);

  String get tooltip => shortcutKey != null ? '$label ($shortcutKey)' : label;

  /// Default initial name prefix when creating a new object with this tool,
  /// or `null` for navigation/selection tools that do not create objects.
  String? get defaultNamePrefix {
    switch (this) {
      case HyperbolicTool.select:
      case HyperbolicTool.moveDisk:
      case HyperbolicTool.panZoom:
      case HyperbolicTool.extendLine:
      case HyperbolicTool.reorderNumbers:
        return null;
      case HyperbolicTool.point:
      case HyperbolicTool.pointOnLine:
      case HyperbolicTool.equilateralTriangle:
        return 'p1';
      case HyperbolicTool.midpoint:
        return 'm1';
      case HyperbolicTool.intersection:
      case HyperbolicTool.measureCoordinateX:
        return 'x1';
      case HyperbolicTool.measureCoordinateY:
        return 'y1';
      case HyperbolicTool.line:
      case HyperbolicTool.perpendicular:
      case HyperbolicTool.perpendicularBisector:
        return 'L1';
      case HyperbolicTool.segment:
        return 's1';
      case HyperbolicTool.ray:
      case HyperbolicTool.angleBisector:
        return 'r1';
      case HyperbolicTool.circle:
      case HyperbolicTool.circleRadius:
      case HyperbolicTool.compass:
        return 'C1';
      case HyperbolicTool.measureDistance:
        return 'd1';
      case HyperbolicTool.measureAngle:
        return 'α 1';
      case HyperbolicTool.freeNumber:
        return 'r1';
      case HyperbolicTool.sumNumbers:
        return 'sum1';
    }
  }
}

/// Maps locked construction tools to the tutorial asset path(s) that unlock
/// them.
const Map<HyperbolicTool, List<String>> toolUnlockTutorials = {
  HyperbolicTool.midpoint: ['assets/tutorials/04_midpoint.md'],
  HyperbolicTool.perpendicularBisector: ['assets/tutorials/04_midpoint.md'],
  HyperbolicTool.angleBisector: ['assets/tutorials/06_angle_bisector.md'],
  HyperbolicTool.perpendicular: [
    'assets/tutorials/07_perpendicular_on_line.md',
    'assets/tutorials/08_drop_perpendicular.md',
  ],
  HyperbolicTool.equilateralTriangle: [
    'assets/tutorials/09_equilateral_triangle.md',
  ],
  HyperbolicTool.compass: ['assets/tutorials/10_compass_transfer.md'],
};

/// Functional grouping of constructor tools for toolbar organization.
enum ToolGroup {
  navigate('Navigate', Icons.open_with, [
    HyperbolicTool.select,
    HyperbolicTool.moveDisk,
    HyperbolicTool.panZoom,
  ]),
  points('Points', Icons.lens, [
    HyperbolicTool.point,
    HyperbolicTool.pointOnLine,
    HyperbolicTool.midpoint,
    HyperbolicTool.intersection,
  ]),
  lines('Lines', Icons.linear_scale, [
    HyperbolicTool.line,
    HyperbolicTool.segment,
    HyperbolicTool.ray,
    HyperbolicTool.extendLine,
  ]),
  circles('Circles', Icons.radio_button_unchecked, [
    HyperbolicTool.circle,
    HyperbolicTool.circleRadius,
  ]),
  measure('Measure', Icons.straighten, [
    HyperbolicTool.freeNumber,
    HyperbolicTool.measureDistance,
    HyperbolicTool.measureAngle,
    HyperbolicTool.measureCoordinateX,
    HyperbolicTool.measureCoordinateY,
    HyperbolicTool.sumNumbers,
    HyperbolicTool.reorderNumbers,
  ]),
  construct('Construct', Icons.change_history, [
    HyperbolicTool.equilateralTriangle,
    HyperbolicTool.perpendicularBisector,
    HyperbolicTool.angleBisector,
    HyperbolicTool.perpendicular,
    HyperbolicTool.compass,
  ]);

  static const List<ToolGroup> canvasGroups = [
    navigate,
    points,
    lines,
    circles,
    construct,
  ];

  final String label;
  final IconData icon;
  final List<HyperbolicTool> tools;

  const ToolGroup(this.label, this.icon, this.tools);

  static ToolGroup forTool(HyperbolicTool tool) {
    for (final g in values) {
      if (g.tools.contains(tool)) return g;
    }
    return navigate;
  }
}

extension HyperbolicToolLocalization on HyperbolicTool {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case HyperbolicTool.select:
        return l10n.toolSelect;
      case HyperbolicTool.moveDisk:
        return l10n.toolMoveDisk;
      case HyperbolicTool.panZoom:
        return l10n.toolPanZoom;
      case HyperbolicTool.point:
        return l10n.toolPoint;
      case HyperbolicTool.pointOnLine:
        return 'Point on Object';
      case HyperbolicTool.midpoint:
        return l10n.toolMidpoint;
      case HyperbolicTool.intersection:
        return l10n.toolIntersection;
      case HyperbolicTool.line:
        return l10n.toolLine;
      case HyperbolicTool.segment:
        return l10n.toolSegment;
      case HyperbolicTool.ray:
        return l10n.toolRay;
      case HyperbolicTool.extendLine:
        return 'Extend to Line';
      case HyperbolicTool.perpendicular:
        return l10n.toolPerpendicular;
      case HyperbolicTool.perpendicularBisector:
        return l10n.toolPerpendicularBisector;
      case HyperbolicTool.angleBisector:
        return l10n.toolAngleBisector;
      case HyperbolicTool.circle:
        return l10n.toolCircle;
      case HyperbolicTool.circleRadius:
        return l10n.toolCircleRadius;
      case HyperbolicTool.compass:
        return l10n.toolCompass;
      case HyperbolicTool.equilateralTriangle:
        return l10n.toolEquilateralTriangle;
      case HyperbolicTool.freeNumber:
        return l10n.toolFreeNumber;
      case HyperbolicTool.measureDistance:
        return l10n.toolMeasureDistance;
      case HyperbolicTool.measureAngle:
        return l10n.toolMeasureAngle;
      case HyperbolicTool.measureCoordinateX:
        return l10n.toolMeasureCoordX;
      case HyperbolicTool.measureCoordinateY:
        return l10n.toolMeasureCoordY;
      case HyperbolicTool.sumNumbers:
        return l10n.toolSumNumbers;
      case HyperbolicTool.reorderNumbers:
        return l10n.toolReorderNumbers;
    }
  }
}

extension ToolGroupLocalization on ToolGroup {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case ToolGroup.navigate:
        return l10n.toolGroupNavigate;
      case ToolGroup.points:
        return l10n.toolGroupPoints;
      case ToolGroup.lines:
        return l10n.toolGroupLines;
      case ToolGroup.circles:
        return l10n.toolGroupCircles;
      case ToolGroup.measure:
        return l10n.toolGroupMeasure;
      case ToolGroup.construct:
        return l10n.toolGroupConstruct;
    }
  }
}

/// Interactive controller managing canvas tools, gestures, selections,
/// undo/redo history, and coordinate transformations.
class SceneView {
  final FileManager fileManager;
  final Settings settings;
  SceneData data;
  MyUndoManager undoManager = MyUndoManager();

  ValueNotifier<HyperbolicTool> currentTool = ValueNotifier<HyperbolicTool>(
    HyperbolicTool.select,
  );
  ValueNotifier<String> currentName = ValueNotifier<String>('');
  ValueNotifier<int> repaintCounter = ValueNotifier<int>(0);
  ValueNotifier<bool> showAxes = ValueNotifier<bool>(true);

  static final List<Color> colorListDark = [
    Colors.black,
    Colors.purple.shade900,
    Colors.blue.shade900,
    Colors.teal.shade900,
    Colors.cyan.shade900,
    Colors.green.shade900,
    Colors.orange.shade900,
    Colors.red.shade900,
    Colors.brown.shade900,
  ];

  static final List<Color> colorListLight = [
    Colors.white,
    Colors.purple.shade300,
    Colors.blue.shade300,
    Colors.teal.shade300,
    Colors.cyan.shade300,
    Colors.green.shade300,
    Colors.orange.shade300,
    Colors.red.shade300,
    Colors.brown.shade300,
  ];

  static SavableColorArray colorList = SavableColorArray(
    'color_list',
    'Object Colors',
    colorListLight,
    (scheme) => (scheme.brightness == Brightness.light)
        ? List.from(colorListDark)
        : List.from(colorListLight),
  );

  ValueNotifier<int> currentColorIndex = ValueNotifier<int>(2);
  Color get currentColor => colorForIndex(currentColorIndex.value);

  /// Resolves a palette [index] to a theme-aware [Color] from [colorList].
  static Color colorForIndex(int index) {
    final palette = colorList.value;
    if (palette.isEmpty) return Colors.black;
    return palette[index % palette.length];
  }

  SceneObject? _selected;
  SceneObject? get selected => _selected;
  set selected(SceneObject? value) {
    if (_selected != value) {
      _selected = value;
      undoManager.rebuildMenu();
    }
  }

  SceneObject? hoveredObject;
  Map<String, dynamic>? _copiedObjectJson;
  List<Map<String, dynamic>> _copiedConstraintJsons = [];
  bool get canPaste => _copiedObjectJson != null;

  // Creation workflow state
  HyperbolicPoint? creationFirstPoint;
  String? creationFirstObjId;
  String? creationSecondObjId;
  final List<String> creationSelectedIds = [];
  HyperbolicPoint? hoverPoint;

  // Gesture state
  final Map<int, Offset> _activePointers = {};
  double _lastPanZoomScale = 1.0;
  Offset? _lastSelectClickPos;
  Offset? _selectDownPos;
  bool _selectDidDrag = false;
  bool _selectJustSelected = false;
  HyperbolicPoint? _dragStartDiskPos;
  HyperbolicPoint? _dragStartViewPos;
  MobiusTransform? _dragStartMobius;
  SceneObject? _draggingObject;
  SceneObject? _draggingLabelObject;
  Offset? _labelDragStartPos;
  Offset? _labelDragStartOffset;
  Offset? _labelDragGrabOffset;
  double? _labelDragStartLabelPos;
  bool _labelDragPinnedPos = false;
  final Map<String, Rect> labelRects = {};
  final Map<String, double> lastAutoLabelPos = {};
  bool _isDraggingDisk = false;
  bool _draggingSphereBackHalf = false;
  bool _draggingSphereCrossedHorizon = false;

  final NameGuess nameGuess = NameGuess();
  HyperbolicTool? _nameTool;
  static int _idCounter = 0;

  static String nextObjectId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${++_idCounter}';

  SceneView(this.fileManager, this.settings, this.data) {
    undoManager.onUnsavedChanged = (isUnsaved) {
      fileManager.unsaved.value = isUnsaved;
    };
    ensureToolListener();
  }

  void ensureToolListener() {
    currentTool.removeListener(updateDefaultNameForCurrentTool);
    currentTool.addListener(updateDefaultNameForCurrentTool);
    if (_nameTool != currentTool.value) {
      updateDefaultNameForCurrentTool();
    }
  }

  void updateDefaultNameForCurrentTool() {
    _nameTool = currentTool.value;
    final prefix = currentTool.value.defaultNamePrefix;
    if (prefix != null) {
      currentName.value = NameGuess.nextAvailableName(
        prefix,
        data.objects.map((o) => o.name),
      );
    } else if (selected == null) {
      currentName.value = '';
    }
  }

  String _nextNameForCreation(
    String defaultPrefix, {
    required bool isActiveToolTarget,
  }) {
    if (isActiveToolTarget && _nameTool != currentTool.value) {
      updateDefaultNameForCurrentTool();
    }
    if (isActiveToolTarget &&
        _nameTool == currentTool.value &&
        currentName.value.trim().isEmpty) {
      return '';
    }
    final seed = (isActiveToolTarget && currentName.value.trim().isNotEmpty)
        ? currentName.value.trim()
        : defaultPrefix;
    return NameGuess.nextAvailableName(seed, data.objects.map((o) => o.name));
  }

  void _afterCreation(String createdName, {required bool isActiveToolTarget}) {
    _nameTool = currentTool.value;
    if (isActiveToolTarget) {
      currentName.value = createdName.isEmpty
          ? ''
          : NameGuess.nextAvailableName(
              createdName,
              data.objects.map((o) => o.name),
            );
    } else if (currentTool.value.defaultNamePrefix != null) {
      if (currentName.value.trim().isEmpty) {
        currentName.value = '';
      } else {
        currentName.value = NameGuess.nextAvailableName(
          currentName.value.trim(),
          data.objects.map((o) => o.name),
        );
      }
    }
  }

  CoordinateTransform get transform => data.transform;

  void requestRepaintScene() {
    if (_selected != null && data.graph.getObject(_selected!.id) == null) {
      _selected = null;
      undoManager.rebuildMenu();
    }
    repaintCounter.value++;
  }

  void cancelActiveCreation() {
    creationFirstPoint = null;
    creationFirstObjId = null;
    creationSecondObjId = null;
    creationSelectedIds.clear();
    macroInputIds.clear();
    requestRepaintScene();
  }

  /// Currently active user-defined construction macro, or null when using a
  /// built-in [HyperbolicTool].
  MacroDefinition? activeMacro;
  final List<String> macroInputIds = [];

  /// Fires after a top-level [MacroRunner.execute] call completes successfully.
  final ValueNotifier<MacroInvocationRecord?> lastMacroInvocation =
      ValueNotifier(null);

  /// True while a top-level [MacroRunner.execute] call is mutating the scene.
  bool isExecutingMacro = false;

  /// Holds the most recent macro execution error message (e.g. missing required
  /// macro), or `null` when the last macro call succeeded.
  final ValueNotifier<String?> lastMacroError = ValueNotifier(null);

  void selectMacro(MacroDefinition macro) {
    activeMacro = macro;
    macroInputIds.clear();
    creationFirstPoint = null;
    creationFirstObjId = null;
    creationSecondObjId = null;
    creationSelectedIds.clear();
    // If macro requires zero inputs, execute immediately.
    if (macro.inputs.isEmpty) {
      MacroRunner.execute(this, macro, const []);
    }
    requestRepaintScene();
  }

  void clearActiveMacro() {
    if (activeMacro != null || macroInputIds.isNotEmpty) {
      activeMacro = null;
      macroInputIds.clear();
      requestRepaintScene();
    }
  }

  String? get _activeMacroPrompt {
    final macro = activeMacro;
    if (macro == null) return null;
    if (macroInputIds.length >= macro.inputs.length) return macro.name;
    final inp = macro.inputs[macroInputIds.length];
    final label = inp.label ?? '${inp.kind.label} ${inp.varName}';
    return '${macro.name}: Select $label (${macroInputIds.length + 1}/${macro.inputs.length})';
  }

  void _handleMacroToolClick(SceneObject? hitObj, HyperbolicPoint diskPt) {
    final macro = activeMacro;
    if (macro == null) return;
    if (macroInputIds.length >= macro.inputs.length) {
      macroInputIds.clear();
    }
    final expected = macro.inputs[macroInputIds.length];
    String? pickedId;
    if (hitObj != null && expected.kind.matches(hitObj)) {
      pickedId = hitObj.id;
    } else if (expected.kind == MacroInputKind.point &&
        (data.geometry != GeometryKind.hyperbolic ||
            diskPt.magnitudeSquared < 1.0)) {
      pickedId = createFreePoint(diskPt).id;
    }
    if (pickedId == null) return;

    macroInputIds.add(pickedId);
    creationFirstObjId = macroInputIds.first;
    if (macroInputIds.length >= macro.inputs.length) {
      final inputs = List<String>.from(macroInputIds);
      macroInputIds.clear();
      creationFirstObjId = null;
      MacroRunner.execute(this, macro, inputs);
    } else {
      requestRepaintScene();
    }
  }

  void selectObject(SceneObject? obj) {
    if (activeMacro != null &&
        obj is NumberObject &&
        macroInputIds.length < activeMacro!.inputs.length &&
        activeMacro!.inputs[macroInputIds.length].kind ==
            MacroInputKind.number) {
      macroInputIds.add(obj.id);
      if (macroInputIds.length >= activeMacro!.inputs.length) {
        final inputs = List<String>.from(macroInputIds);
        macroInputIds.clear();
        creationFirstObjId = null;
        MacroRunner.execute(this, activeMacro!, inputs);
      } else {
        requestRepaintScene();
      }
      return;
    }
    if (currentTool.value == HyperbolicTool.sumNumbers && obj is NumberObject) {
      if (creationSelectedIds.contains(obj.id)) {
        creationSelectedIds.remove(obj.id);
      } else {
        creationSelectedIds.add(obj.id);
      }
      requestRepaintScene();
      return;
    }
    selected = obj;
    if (currentTool.value == HyperbolicTool.circleRadius &&
        creationFirstObjId != null &&
        obj is NumberObject) {
      createCircleWithRadius(creationFirstObjId!, obj.id);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  bool isToolUnlocked(HyperbolicTool tool) {
    if (settings.showAllTools.value) return true;
    final required = toolUnlockTutorials[tool];
    if (required == null) return true;
    return required.any(settings.isTutorialCompleted);
  }

  /// Dynamic contextual instruction prompt for the active constructor tool.
  String? get currentPrompt {
    if (activeMacro != null) return _activeMacroPrompt;
    switch (currentTool.value) {
      case HyperbolicTool.point:
        return 'Click anywhere inside the Poincaré disk to place a point.';
      case HyperbolicTool.pointOnLine:
        return 'Click a line, segment, ray, or circle to place a point on it';
      case HyperbolicTool.line:
        return creationFirstObjId == null
            ? 'Select first point (or click canvas to place one)'
            : 'Select second point (or click canvas to place one)';
      case HyperbolicTool.segment:
        return creationFirstObjId == null
            ? 'Select first endpoint'
            : 'Select second endpoint';
      case HyperbolicTool.ray:
        return creationFirstObjId == null
            ? 'Select start point'
            : 'Select direction point';
      case HyperbolicTool.extendLine:
        return 'Select a segment or ray to extend to a full line';
      case HyperbolicTool.midpoint:
        return creationFirstObjId == null
            ? 'Select first point or click a segment'
            : 'Select second point';
      case HyperbolicTool.perpendicular:
        return creationFirstObjId == null
            ? 'Select base line'
            : 'Select point on or off the line (or click canvas)';
      case HyperbolicTool.perpendicularBisector:
        return creationFirstObjId == null
            ? 'Select first point or click a segment'
            : 'Select second point';
      case HyperbolicTool.angleBisector:
        if (creationFirstObjId == null) {
          return 'Select first point on ray 1';
        } else if (creationSecondObjId == null) {
          return 'Select angle vertex point';
        } else {
          return 'Select point on ray 2';
        }
      case HyperbolicTool.circle:
        return creationFirstObjId == null
            ? 'Select center point (or click canvas)'
            : 'Select point on circumference (or click canvas)';
      case HyperbolicTool.circleRadius:
        return creationFirstObjId == null
            ? 'Select center point (or click canvas)'
            : 'Select a radius Number object in the panel';
      case HyperbolicTool.compass:
        if (creationFirstObjId == null) {
          return 'Select first point of radius segment';
        } else if (creationSecondObjId == null) {
          return 'Select second point of radius segment';
        } else {
          return 'Select center point for the compass circle';
        }
      case HyperbolicTool.equilateralTriangle:
        return creationFirstObjId == null
            ? 'Select first base vertex point (or click canvas)'
            : 'Select second base vertex point (or click canvas)';
      case HyperbolicTool.intersection:
        return creationFirstObjId == null
            ? 'Select first line or circle'
            : 'Select second line or circle';
      case HyperbolicTool.measureDistance:
        return creationFirstObjId == null
            ? 'Select first point'
            : 'Select second point';
      case HyperbolicTool.measureAngle:
        if (creationFirstObjId == null) {
          return 'Select first point on first leg';
        } else if (creationSecondObjId == null) {
          return 'Select vertex point';
        } else {
          return 'Select point on second leg';
        }
      case HyperbolicTool.measureCoordinateX:
        return 'Select a point to create an x-coordinate number';
      case HyperbolicTool.measureCoordinateY:
        return 'Select a point to create a y-coordinate number';
      case HyperbolicTool.freeNumber:
        return 'Click + at the bottom of the Parameters list to add a free number';
      case HyperbolicTool.reorderNumbers:
        return 'Drag the handle on any number in the Parameters panel to reorder';
      case HyperbolicTool.sumNumbers:
        if (creationSelectedIds.isEmpty) {
          return 'Select numbers in the Parameters panel to sum';
        } else if (creationSelectedIds.length == 1) {
          return 'Select at least one more number to sum (1 selected)';
        } else {
          return 'Select more numbers or click Done (${creationSelectedIds.length} selected)';
        }
      default:
        return null;
    }
  }

  String? localizedPrompt(AppLocalizations l10n) {
    if (activeMacro != null) return _activeMacroPrompt;
    switch (currentTool.value) {
      case HyperbolicTool.point:
        return l10n.promptPoint;
      case HyperbolicTool.pointOnLine:
        return 'Click a line, segment, ray, or circle to place a point on it';
      case HyperbolicTool.line:
        return creationFirstObjId == null
            ? l10n.promptLineFirst
            : l10n.promptLineSecond;
      case HyperbolicTool.segment:
        return creationFirstObjId == null
            ? l10n.promptSegmentFirst
            : l10n.promptSegmentSecond;
      case HyperbolicTool.ray:
        return creationFirstObjId == null
            ? l10n.promptRayFirst
            : l10n.promptRaySecond;
      case HyperbolicTool.extendLine:
        return 'Select a segment or ray to extend to a full line';
      case HyperbolicTool.midpoint:
        return creationFirstObjId == null
            ? l10n.promptMidpointFirst
            : l10n.promptMidpointSecond;
      case HyperbolicTool.perpendicular:
        return creationFirstObjId == null
            ? l10n.promptPerpendicularFirst
            : l10n.promptPerpendicularSecond;
      case HyperbolicTool.perpendicularBisector:
        return creationFirstObjId == null
            ? l10n.promptPerpBisectorFirst
            : l10n.promptPerpBisectorSecond;
      case HyperbolicTool.angleBisector:
        if (creationFirstObjId == null) {
          return l10n.promptAngleBisectorFirst;
        } else if (creationSecondObjId == null) {
          return l10n.promptAngleBisectorVertex;
        } else {
          return l10n.promptAngleBisectorSecond;
        }
      case HyperbolicTool.circle:
        return creationFirstObjId == null
            ? l10n.promptCircleCenter
            : l10n.promptCircleCircumference;
      case HyperbolicTool.circleRadius:
        return creationFirstObjId == null
            ? l10n.promptCircleCenter
            : l10n.promptCircleRadiusNumber;
      case HyperbolicTool.compass:
        if (creationFirstObjId == null) {
          return l10n.promptCompassFirst;
        } else if (creationSecondObjId == null) {
          return l10n.promptCompassSecond;
        } else {
          return l10n.promptCompassCenter;
        }
      case HyperbolicTool.equilateralTriangle:
        return creationFirstObjId == null
            ? l10n.promptEquilateralFirst
            : l10n.promptEquilateralSecond;
      case HyperbolicTool.intersection:
        return creationFirstObjId == null
            ? l10n.promptIntersectionFirst
            : l10n.promptIntersectionSecond;
      case HyperbolicTool.measureDistance:
        return creationFirstObjId == null
            ? l10n.promptMeasureDistFirst
            : l10n.promptMeasureDistSecond;
      case HyperbolicTool.measureAngle:
        if (creationFirstObjId == null) {
          return l10n.promptMeasureAngleFirst;
        } else if (creationSecondObjId == null) {
          return l10n.promptMeasureAngleVertex;
        } else {
          return l10n.promptMeasureAngleSecond;
        }
      case HyperbolicTool.measureCoordinateX:
        return l10n.promptMeasureCoordX;
      case HyperbolicTool.measureCoordinateY:
        return l10n.promptMeasureCoordY;
      case HyperbolicTool.freeNumber:
        return l10n.promptFreeNumber;
      case HyperbolicTool.reorderNumbers:
        return l10n.promptReorderNumbers;
      case HyperbolicTool.sumNumbers:
        if (creationSelectedIds.isEmpty) {
          return l10n.promptSumNumbers;
        } else if (creationSelectedIds.length == 1) {
          return l10n.promptSumNumbersOne;
        } else {
          return l10n.promptSumNumbersReady(creationSelectedIds.length);
        }
      default:
        return null;
    }
  }

  void onPointerLeave() {
    hoveredObject = null;
    hoverPoint = null;
    requestRepaintScene();
  }

  // --- Gesture Handling ---

  /// Projects a screen position onto [obj] (a [LineObject] or [CircleObject])
  /// using the active geometry and returns its curve parameter (`labelPos`)
  /// together with the corresponding screen anchor point.
  ({double param, Offset anchor})? projectScreenPointToCurve(
    SceneObject obj,
    Offset screenPos,
  ) {
    final geometry = data.geometry;
    if (obj is LineObject) {
      if (obj.p1 == null || obj.p2 == null) return null;
      if (geometry == GeometryKind.euclidean) {
        final s1 = transform.viewToScreen(obj.p1!);
        final s2 = transform.viewToScreen(obj.p2!);
        final d = s2 - s1;
        final lenSq = d.dx * d.dx + d.dy * d.dy;
        if (lenSq < 1e-12) return null;
        final t =
            ((screenPos.dx - s1.dx) * d.dx + (screenPos.dy - s1.dy) * d.dy) /
            lenSq;
        return (param: t, anchor: s1 + d * t);
      }
      if (geometry == GeometryKind.spherical) {
        final s1 = SphericalGeometry.fromDiskCoords(obj.p1!.x, obj.p1!.y);
        final s2 = SphericalGeometry.fromDiskCoords(obj.p2!.x, obj.p2!.y);
        final pts = SphericalGeometry.sampleGeodesic(
          s1,
          s2,
          style: obj.lineStyle,
        );
        if (pts.isEmpty) return null;
        int bestIdx = 0;
        double bestDist = double.infinity;
        Offset bestAnchor = Offset.zero;
        for (int i = 0; i < pts.length; i++) {
          final sp = transform.rotateSphere(pts[i]);
          final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
          final pos = transform.viewToScreen(HyperbolicPoint(x, y));
          final d = (pos - screenPos).distance + (z < 0.0 ? 50.0 : 0.0);
          if (d < bestDist) {
            bestDist = d;
            bestIdx = i;
            bestAnchor = pos;
          }
        }
        final t = pts.length > 1 ? bestIdx / (pts.length - 1) : 0.0;
        return (param: t, anchor: bestAnchor);
      }
      final p1v = transform.diskToView(obj.p1!);
      final p2v = transform.diskToView(obj.p2!);
      if (p1v == p2v) return null;
      final viewLine = HyperbolicLine.fromPoints(p1v, p2v);
      final pv = transform.screenToView(screenPos);
      if (viewLine.isDiameter) {
        final d = p2v - p1v;
        final lenSq = d.x * d.x + d.y * d.y;
        if (lenSq < 1e-12) return null;
        final t = ((pv.x - p1v.x) * d.x + (pv.y - p1v.y) * d.y) / lenSq;
        final onLine = p1v + d.scale(t);
        if (onLine.magnitudeSquared >= 0.995) {
          final clamped = onLine.normalized().scale(0.99);
          final tc =
              ((clamped.x - p1v.x) * d.x + (clamped.y - p1v.y) * d.y) / lenSq;
          return (param: tc, anchor: transform.viewToScreen(clamped));
        }
        return (param: t, anchor: transform.viewToScreen(onLine));
      }
      final c = viewLine.euclideanCenter;
      final r = viewLine.euclideanRadius;
      final a1 = math.atan2(p1v.y - c.y, p1v.x - c.x);
      final a2 = math.atan2(p2v.y - c.y, p2v.x - c.x);
      double delta = a2 - a1;
      while (delta <= -math.pi) {
        delta += 2 * math.pi;
      }
      while (delta > math.pi) {
        delta -= 2 * math.pi;
      }
      if (delta.abs() < 1e-12) return null;
      final ang = math.atan2(pv.y - c.y, pv.x - c.x);
      double diff = ang - a1;
      while (diff <= -math.pi) {
        diff += 2 * math.pi;
      }
      while (diff > math.pi) {
        diff -= 2 * math.pi;
      }
      final t = diff / delta;
      final onArc = HyperbolicPoint(
        c.x + r * math.cos(a1 + delta * t),
        c.y + r * math.sin(a1 + delta * t),
      );
      return (param: t, anchor: transform.viewToScreen(onArc));
    }

    if (obj is CircleObject) {
      if (obj.circle == null) return null;
      final circle = obj.circle!;
      if (geometry == GeometryKind.euclidean) {
        final centerScreen = transform.viewToScreen(circle.hyperbolicCenter);
        final radiusScreen =
            (circle.hyperbolicRadius / 2.0) * transform.screenRadius;
        if (radiusScreen <= 0.0) return null;
        final a = math.atan2(
          screenPos.dy - centerScreen.dy,
          screenPos.dx - centerScreen.dx,
        );
        return (
          param: a,
          anchor: Offset(
            centerScreen.dx + radiusScreen * math.cos(a),
            centerScreen.dy + radiusScreen * math.sin(a),
          ),
        );
      }
      if (geometry == GeometryKind.spherical) {
        final center = SphericalGeometry.fromDiskCoords(
          circle.hyperbolicCenter.x,
          circle.hyperbolicCenter.y,
        );
        final pts = SphericalGeometry.sampleCircle(
          center,
          circle.hyperbolicRadius,
        );
        if (pts.isEmpty) return null;
        int bestIdx = 0;
        double bestDist = double.infinity;
        Offset bestAnchor = Offset.zero;
        for (int i = 0; i < pts.length; i++) {
          final sp = transform.rotateSphere(pts[i]);
          final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
          final pos = transform.viewToScreen(HyperbolicPoint(x, y));
          final d = (pos - screenPos).distance + (z < 0.0 ? 50.0 : 0.0);
          if (d < bestDist) {
            bestDist = d;
            bestIdx = i;
            bestAnchor = pos;
          }
        }
        final a = pts.length > 1
            ? (2 * math.pi * bestIdx) / (pts.length - 1)
            : 0.0;
        return (param: a, anchor: bestAnchor);
      }
      final centerView = transform.diskToView(circle.hyperbolicCenter);
      final double rho = circle.hyperbolicRadius;
      final double t = tanh(rho / 2.0);
      final double pSq = centerView.magnitudeSquared;
      final double denom = 1.0 - pSq * t * t;
      if (denom.abs() < 1e-12) return null;
      final centerEuclidView = centerView.scale((1.0 - t * t) / denom);
      final radiusEuclidView = ((1.0 - pSq) * t) / denom;
      final centerScreen = transform.viewToScreen(centerEuclidView);
      final radiusScreen = radiusEuclidView * transform.screenRadius;
      if (radiusScreen <= 0.0) return null;
      final a = math.atan2(
        screenPos.dy - centerScreen.dy,
        screenPos.dx - centerScreen.dx,
      );
      return (
        param: a,
        anchor: Offset(
          centerScreen.dx + radiusScreen * math.cos(a),
          centerScreen.dy + radiusScreen * math.sin(a),
        ),
      );
    }
    return null;
  }

  /// Converts a screen pointer position into model coordinates for the active
  /// geometry (accounting for 3D rotation and orthographic projection on the
  /// sphere, and allowing arbitrary plane coordinates in Euclidean mode).
  HyperbolicPoint _pointerToModelPoint(
    Offset localPos, {
    bool backHalf = false,
  }) {
    if (data.geometry == GeometryKind.spherical) {
      final viewPt = transform.screenToView(localPos);
      final spView = SphericalGeometry.unprojectOrthographic(
        viewPt.x,
        viewPt.y,
        backHalf: backHalf,
      );
      return SphericalGeometry.toDiskCoords(transform.unrotateSphere(spView));
    }
    if (data.geometry == GeometryKind.euclidean) {
      return transform.screenToView(localPos);
    }
    return transform.screenToDisk(localPos);
  }

  void onPointerDown(PointerDownEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    final diskPt = _pointerToModelPoint(event.localPosition);
    final ptRadius = _pointHitRadius(event);
    hoverPoint = diskPt;
    hoveredObject = _hitTestForCurrentTool(
      event.localPosition,
      pointRadius: ptRadius,
    );

    if (event.buttons == kSecondaryMouseButton ||
        currentTool.value == HyperbolicTool.panZoom) {
      // Pan / pinch-zoom Euclidean view
      return;
    }

    if (_activePointers.length > 1) {
      return;
    }

    if (currentTool.value == HyperbolicTool.moveDisk) {
      _isDraggingDisk = true;
      _dragStartDiskPos = diskPt;
      _dragStartViewPos = transform.screenToView(event.localPosition);
      _dragStartMobius = transform.mobius;
      return;
    }

    final hitObj = _hitTestForCurrentTool(
      event.localPosition,
      pointRadius: ptRadius,
    );

    if (activeMacro != null) {
      _handleMacroToolClick(hitObj, diskPt);
      return;
    }

    switch (currentTool.value) {
      case HyperbolicTool.select:
        final sel = selected;
        if (sel != null && sel.visible && sel.name.isNotEmpty) {
          final selRect = labelRects[sel.id];
          if (selRect != null &&
              selRect.inflate(6.0).contains(event.localPosition)) {
            _draggingLabelObject = sel;
            _labelDragStartPos = event.localPosition;
            _labelDragStartOffset = sel.labelOffset ?? Offset.zero;
            _labelDragGrabOffset = selRect.topLeft - event.localPosition;
            _labelDragStartLabelPos = sel.labelPos;
            _labelDragPinnedPos = false;
            if ((sel is LineObject || sel is CircleObject) &&
                sel.labelPos == null &&
                lastAutoLabelPos.containsKey(sel.id)) {
              sel.labelPos = lastAutoLabelPos[sel.id];
              _labelDragPinnedPos = true;
            }
            _selectDownPos = event.localPosition;
            _selectDidDrag = false;
            _selectJustSelected = false;
            requestRepaintScene();
            break;
          }
        }
        final hits = hitTestAll(event.localPosition, pointRadius: ptRadius);
        final pointHits = hits.whereType<PointObject>().toList();
        _selectDownPos = event.localPosition;
        _selectDidDrag = false;
        _selectJustSelected = false;

        if (selected is PointObject && pointHits.contains(selected)) {
          final pt = selected as PointObject;
          if (!pt.locked) {
            _draggingObject = pt;
            _dragStartDiskPos = pt.point;
            if (data.geometry == GeometryKind.spherical) {
              final sp = transform.rotateSphere(pt.effectiveSpherePoint);
              _draggingSphereBackHalf = sp.z < 0.0;
              _draggingSphereCrossedHorizon = false;
            }
          }
        } else if (pointHits.isNotEmpty) {
          final pt = pointHits.first;
          selected = pt;
          _selectJustSelected = true;
          if (!pt.locked) {
            _draggingObject = pt;
            _dragStartDiskPos = pt.point;
            if (data.geometry == GeometryKind.spherical) {
              final sp = transform.rotateSphere(pt.effectiveSpherePoint);
              _draggingSphereBackHalf = sp.z < 0.0;
              _draggingSphereCrossedHorizon = false;
            }
          }
        } else if (hits.isEmpty) {
          selected = null;
          _lastSelectClickPos = null;
        } else {
          final sameSpot =
              _lastSelectClickPos != null &&
              (_lastSelectClickPos! - event.localPosition).distance <= 6.0;
          if (!sameSpot || selected == null || !hits.contains(selected!)) {
            selected = hits.first;
            _selectJustSelected = true;
          }
        }
        requestRepaintScene();
        break;

      case HyperbolicTool.point:
        if (data.geometry != GeometryKind.hyperbolic ||
            diskPt.magnitudeSquared < 1.0) {
          createFreePoint(diskPt);
        }
        break;

      case HyperbolicTool.pointOnLine:
        final allowPt =
            data.geometry != GeometryKind.hyperbolic ||
            diskPt.magnitudeSquared < 1.0;
        if (hitObj is LineObject && allowPt) {
          createPointOnLine(hitObj.id, diskPt);
        } else if (hitObj is CircleObject && allowPt) {
          createPointOnCircle(hitObj.id, diskPt);
        }
        break;

      case HyperbolicTool.midpoint:
        _handleMidpointToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.line:
      case HyperbolicTool.segment:
      case HyperbolicTool.ray:
        _handleLineToolClick(
          hitObj,
          diskPt,
          style: currentTool.value == HyperbolicTool.segment
              ? LineStyle.segment
              : currentTool.value == HyperbolicTool.ray
              ? LineStyle.ray
              : LineStyle.fullLine,
        );
        break;

      case HyperbolicTool.extendLine:
        if (hitObj is LineObject && hitObj.lineStyle != LineStyle.fullLine) {
          extendLine(hitObj);
        }
        break;

      case HyperbolicTool.perpendicular:
        _handlePerpendicularToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.perpendicularBisector:
        _handlePerpendicularBisectorToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.angleBisector:
        _handleAngleBisectorToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.circle:
        _handleCircleToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.circleRadius:
        _handleCircleRadiusToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.compass:
        _handleCompassToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.equilateralTriangle:
        _handleEquilateralTriangleToolClick(hitObj, diskPt);
        break;

      case HyperbolicTool.intersection:
        _handleIntersectionToolClick(hitObj);
        break;

      case HyperbolicTool.measureDistance:
        _handleDistanceMeasurementClick(hitObj, diskPt);
        break;

      case HyperbolicTool.measureAngle:
        _handleAngleMeasurementClick(hitObj, diskPt);
        break;

      case HyperbolicTool.measureCoordinateX:
        _handleCoordinateMeasurementClick(hitObj, diskPt, 'x');
        break;

      case HyperbolicTool.measureCoordinateY:
        _handleCoordinateMeasurementClick(hitObj, diskPt, 'y');
        break;

      default:
        break;
    }
  }

  void onPointerMove(PointerMoveEvent event) {
    final currentPos = event.localPosition;
    final prevPos = _activePointers[event.pointer];
    _activePointers[event.pointer] = currentPos;
    final delta = currentPos - (prevPos ?? currentPos);

    final diskPt = _pointerToModelPoint(currentPos);
    hoverPoint = diskPt;
    hoveredObject = _hitTestForCurrentTool(
      currentPos,
      pointRadius: _pointHitRadius(event),
    );

    if (currentTool.value == HyperbolicTool.panZoom &&
        _activePointers.length >= 2) {
      _handlePinchZoom(event.pointer, prevPos, currentPos);
      return;
    }

    if (event.buttons == kSecondaryMouseButton ||
        (event.buttons == kPrimaryButton &&
            currentTool.value == HyperbolicTool.panZoom)) {
      if (data.geometry == GeometryKind.spherical) {
        transform.rotateSphereBy(delta);
      } else {
        transform.panBy(delta);
      }
      requestRepaintScene();
      return;
    }

    if (event.buttons == kPrimaryButton) {
      if (_isDraggingDisk &&
          _dragStartViewPos != null &&
          _dragStartMobius != null) {
        // Drag hyperbolic disk smoothly via Mobius translation
        final currentViewPos = transform.screenToView(currentPos);
        if (_dragStartViewPos!.magnitudeSquared < 0.99 &&
            currentViewPos.magnitudeSquared < 0.99) {
          final m1 = MobiusTransform.translationOnly(_dragStartViewPos!);
          final m2 = MobiusTransform.translationOnly(
            HyperbolicPoint(-currentViewPos.x, -currentViewPos.y),
          );
          final mDelta = m2.compose(m1);
          transform.mobius = mDelta.compose(_dragStartMobius!);
          requestRepaintScene();
        }
        return;
      }

      if (_draggingLabelObject != null &&
          _labelDragStartPos != null &&
          _labelDragStartOffset != null) {
        if (_selectDownPos != null &&
            (currentPos - _selectDownPos!).distance > 3.0) {
          _selectDidDrag = true;
        }
        final lblObj = _draggingLabelObject!;
        if (lblObj is LineObject || lblObj is CircleObject) {
          final grab = _labelDragGrabOffset ?? Offset.zero;
          final desiredTopLeft = currentPos + grab;
          final proj = projectScreenPointToCurve(lblObj, currentPos);
          if (proj != null) {
            lblObj.labelPos = proj.param;
            lblObj.labelOffset =
                desiredTopLeft - (proj.anchor + const Offset(6.0, -6.0));
          } else {
            lblObj.labelOffset =
                _labelDragStartOffset! + (currentPos - _labelDragStartPos!);
          }
        } else {
          lblObj.labelOffset =
              _labelDragStartOffset! + (currentPos - _labelDragStartPos!);
        }
        requestRepaintScene();
        return;
      }

      if (_draggingObject is PointObject) {
        final ptObj = _draggingObject as PointObject;
        if (_selectDownPos != null &&
            (currentPos - _selectDownPos!).distance > 3.0) {
          _selectDidDrag = true;
        }
        if (data.geometry == GeometryKind.spherical) {
          final viewPt = transform.screenToView(currentPos);
          final rSq = viewPt.magnitudeSquared;
          if (rSq >= 0.99) {
            _draggingSphereCrossedHorizon = true;
          } else if (_draggingSphereCrossedHorizon) {
            _draggingSphereBackHalf = !_draggingSphereBackHalf;
            _draggingSphereCrossedHorizon = false;
          }
          final spView = SphericalGeometry.unprojectOrthographic(
            viewPt.x,
            viewPt.y,
            backHalf: _draggingSphereBackHalf,
          );
          final spModel = transform.unrotateSphere(spView);
          _lastSelectClickPos = null;
          data.graph.dragPoint(
            ptObj.id,
            SphericalGeometry.toDiskCoords(spModel),
            sphereTarget: spModel,
          );
          requestRepaintScene();
        } else if (data.geometry == GeometryKind.euclidean ||
            diskPt.magnitudeSquared < 1.0) {
          _lastSelectClickPos = null;
          data.graph.dragPoint(ptObj.id, diskPt);
          requestRepaintScene();
        }
        return;
      }
    }

    requestRepaintScene();
  }

  void onPointerUp(PointerUpEvent event) {
    _activePointers.remove(event.pointer);
    final ptRadius = _pointHitRadius(event);
    hoveredObject = _hitTestForCurrentTool(
      event.localPosition,
      pointRadius: ptRadius,
    );

    if (currentTool.value == HyperbolicTool.select &&
        !_selectDidDrag &&
        _selectDownPos != null) {
      final hits = hitTestAll(event.localPosition, pointRadius: ptRadius);
      if (hits.isNotEmpty) {
        final sameSpot =
            _lastSelectClickPos != null &&
            (_lastSelectClickPos! - event.localPosition).distance <= 6.0;
        if (sameSpot && !_selectJustSelected && selected != null) {
          final idx = hits.indexOf(selected!);
          selected = idx >= 0 ? hits[(idx + 1) % hits.length] : hits.first;
        }
        _lastSelectClickPos = event.localPosition;
      }
    }

    if (_isDraggingDisk && _dragStartMobius != null) {
      final startM = _dragStartMobius!;
      final endM = transform.mobius;
      if (startM.translation != endM.translation ||
          startM.rotation != endM.rotation) {
        undoManager.add(
          UndoCallback(
            'Möbius Translation',
            undoCallback: () {
              transform.mobius = startM;
              requestRepaintScene();
            },
            redoCallback: () {
              transform.mobius = endM;
              requestRepaintScene();
            },
          ),
        );
        fileManager.maybeChange();
      }
    }

    if (_draggingLabelObject != null && _labelDragStartOffset != null) {
      final lblObj = _draggingLabelObject!;
      final startOffset = _labelDragStartOffset!;
      final endOffset = lblObj.labelOffset ?? Offset.zero;
      final startLabelPos = _labelDragStartLabelPos;
      final endLabelPos = lblObj.labelPos;

      if (startOffset != endOffset || startLabelPos != endLabelPos) {
        undoManager.add(
          UndoCallback(
            'Move Label ${lblObj.name}',
            undoCallback: () {
              lblObj.labelOffset = startOffset == Offset.zero
                  ? null
                  : startOffset;
              lblObj.labelPos = startLabelPos;
              requestRepaintScene();
            },
            redoCallback: () {
              lblObj.labelOffset = endOffset == Offset.zero ? null : endOffset;
              lblObj.labelPos = endLabelPos;
              requestRepaintScene();
            },
          ),
        );
        fileManager.maybeChange();
      } else if (_labelDragPinnedPos) {
        lblObj.labelPos = startLabelPos;
      }
    }

    if (_draggingObject is PointObject && _dragStartDiskPos != null) {
      final ptObj = _draggingObject as PointObject;
      final startPos = _dragStartDiskPos!;
      final endPos = ptObj.point;

      if (startPos != endPos) {
        undoManager.add(
          UndoCallback(
            'Move ${ptObj.name}',
            undoCallback: () {
              data.graph.dragPoint(ptObj.id, startPos);
              requestRepaintScene();
            },
            redoCallback: () {
              data.graph.dragPoint(ptObj.id, endPos);
              requestRepaintScene();
            },
          ),
        );
        fileManager.maybeChange();
      }
    }

    _draggingObject = null;
    _draggingLabelObject = null;
    _labelDragStartPos = null;
    _labelDragStartOffset = null;
    _labelDragGrabOffset = null;
    _labelDragStartLabelPos = null;
    _labelDragPinnedPos = false;
    _dragStartDiskPos = null;
    _dragStartViewPos = null;
    _dragStartMobius = null;
    _isDraggingDisk = false;
    _selectDownPos = null;
    _selectDidDrag = false;
    _selectJustSelected = false;
    requestRepaintScene();
  }

  void onPointerCancel(PointerCancelEvent event) {
    _activePointers.remove(event.pointer);
    _draggingObject = null;
    _draggingLabelObject = null;
    _labelDragStartPos = null;
    _labelDragStartOffset = null;
    _labelDragGrabOffset = null;
    _labelDragStartLabelPos = null;
    _labelDragPinnedPos = false;
    _dragStartDiskPos = null;
    _dragStartViewPos = null;
    _dragStartMobius = null;
    _isDraggingDisk = false;
    _selectDownPos = null;
    _selectDidDrag = false;
    _selectJustSelected = false;
    requestRepaintScene();
  }

  void _handlePinchZoom(int movedPointer, Offset? prevPos, Offset currentPos) {
    if (prevPos == null) return;
    final keys = _activePointers.keys.take(2).toList();
    if (keys.length < 2 || !keys.contains(movedPointer)) return;

    final otherPointer = keys[0] == movedPointer ? keys[1] : keys[0];
    final otherPos = _activePointers[otherPointer]!;

    final prevMid = (prevPos + otherPos) / 2.0;
    final currMid = (currentPos + otherPos) / 2.0;
    final prevDist = (prevPos - otherPos).distance;
    final currDist = (currentPos - otherPos).distance;

    if (prevDist > 1.0 && currDist > 1.0) {
      final scale = currDist / prevDist;
      transform.zoomAt(prevMid, scale);
    }
    transform.panBy(currMid - prevMid);
    requestRepaintScene();
  }

  void onPointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      final double dy = event.scrollDelta.dy;
      if (dy != 0) {
        final zoomFactor = math.exp(-dy / 300.0).clamp(0.8, 1.25);
        transform.zoomAt(event.localPosition, zoomFactor);
        requestRepaintScene();
      }
    }
  }

  void onPointerPanZoomStart(PointerPanZoomStartEvent event) {
    _lastPanZoomScale = 1.0;
  }

  void onPointerPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    if (event.scale != _lastPanZoomScale && _lastPanZoomScale > 0) {
      final scaleDelta = event.scale / _lastPanZoomScale;
      transform.zoomAt(event.localPosition, scaleDelta);
      _lastPanZoomScale = event.scale;
    }
    transform.panBy(event.panDelta);
    requestRepaintScene();
  }

  void onPointerPanZoomEnd(PointerPanZoomEndEvent event) {
    _lastPanZoomScale = 1.0;
  }

  // --- Tool Click Workflows ---

  void _handleLineToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt, {
    required LineStyle style,
  }) {
    if (style == LineStyle.fullLine &&
        creationFirstPoint == null &&
        hitObj is LineObject &&
        hitObj.lineStyle != LineStyle.fullLine) {
      extendLine(hitObj);
      return;
    }

    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstPoint == null) {
      creationFirstPoint = pt.point;
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createLine(creationFirstObjId!, pt.id, style: style);
      }
      creationFirstPoint = null;
      creationFirstObjId = null;
    }
    requestRepaintScene();
  }

  void _handleCircleToolClick(SceneObject? hitObj, HyperbolicPoint diskPt) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstPoint == null) {
      creationFirstPoint = pt.point;
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createCircle(creationFirstObjId!, pt.id);
      }
      creationFirstPoint = null;
      creationFirstObjId = null;
    }
    requestRepaintScene();
  }

  void _handleIntersectionToolClick(SceneObject? hitObj) {
    if (hitObj == null || (hitObj is! LineObject && hitObj is! CircleObject)) {
      return;
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = hitObj.id;
    } else {
      if (creationFirstObjId != hitObj.id) {
        createIntersection(creationFirstObjId!, hitObj.id);
      }
      creationFirstObjId = null;
    }
    requestRepaintScene();
  }

  void _handleDistanceMeasurementClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createDistanceMeasurement(creationFirstObjId!, pt.id);
      }
      creationFirstObjId = null;
    }
    requestRepaintScene();
  }

  void _handleAngleMeasurementClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else if (creationSecondObjId == null) {
      creationSecondObjId = pt.id;
    } else {
      createAngleMeasurement(creationFirstObjId!, creationSecondObjId!, pt.id);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handleCoordinateMeasurementClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
    String coordinate,
  ) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }
    createCoordinateMeasurement(pt.id, coordinate);
    cancelActiveCreation();
  }

  void _handleMidpointToolClick(SceneObject? hitObj, HyperbolicPoint diskPt) {
    if (hitObj is LineObject && hitObj.lineStyle == LineStyle.segment) {
      final cid = hitObj.constraintId;
      if (cid != null) {
        final c = data.graph.constraints
            .whereType<LineThroughPointsConstraint>()
            .cast<LineThroughPointsConstraint?>()
            .firstWhere((cn) => cn?.lineId == hitObj.id, orElse: () => null);
        if (c != null) {
          createMidpoint(c.p1Id, c.p2Id);
          cancelActiveCreation();
          return;
        }
      }
    }

    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createMidpoint(creationFirstObjId!, pt.id);
      }
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handlePerpendicularToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    if (creationFirstObjId == null) {
      if (hitObj is LineObject) {
        creationFirstObjId = hitObj.id;
      }
    } else {
      PointObject pt;
      if (hitObj is PointObject) {
        pt = hitObj;
      } else {
        if (data.geometry == GeometryKind.hyperbolic &&
            diskPt.magnitudeSquared >= 1.0)
          return;
        pt = createFreePoint(diskPt);
      }
      createPerpendicularLine(creationFirstObjId!, pt.id);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handlePerpendicularBisectorToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    if (hitObj is LineObject && hitObj.lineStyle == LineStyle.segment) {
      final cid = hitObj.constraintId;
      if (cid != null) {
        final c = data.graph.constraints
            .whereType<LineThroughPointsConstraint>()
            .cast<LineThroughPointsConstraint?>()
            .firstWhere((cn) => cn?.lineId == hitObj.id, orElse: () => null);
        if (c != null) {
          createPerpendicularBisector(c.p1Id, c.p2Id);
          cancelActiveCreation();
          return;
        }
      }
    }

    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createPerpendicularBisector(creationFirstObjId!, pt.id);
      }
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handleAngleBisectorToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else if (creationSecondObjId == null) {
      creationSecondObjId = pt.id;
    } else {
      createAngleBisector(creationFirstObjId!, creationSecondObjId!, pt.id);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handleCircleRadiusToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    if (creationFirstObjId == null) {
      PointObject pt;
      if (hitObj is PointObject) {
        pt = hitObj;
      } else {
        if (data.geometry == GeometryKind.hyperbolic &&
            diskPt.magnitudeSquared >= 1.0)
          return;
        pt = createFreePoint(diskPt);
      }
      creationFirstObjId = pt.id;
    } else if (hitObj is NumberObject) {
      createCircleWithRadius(creationFirstObjId!, hitObj.id);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handleCompassToolClick(SceneObject? hitObj, HyperbolicPoint diskPt) {
    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else if (creationSecondObjId == null) {
      creationSecondObjId = pt.id;
    } else {
      createCompassCircle(pt.id, creationFirstObjId!, creationSecondObjId!);
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  void _handleEquilateralTriangleToolClick(
    SceneObject? hitObj,
    HyperbolicPoint diskPt,
  ) {
    if (hitObj is LineObject && hitObj.lineStyle == LineStyle.segment) {
      final cid = hitObj.constraintId;
      if (cid != null) {
        final c = data.graph.constraints
            .whereType<LineThroughPointsConstraint>()
            .cast<LineThroughPointsConstraint?>()
            .firstWhere((cn) => cn?.lineId == hitObj.id, orElse: () => null);
        if (c != null) {
          createEquilateralTriangle(c.p1Id, c.p2Id);
          cancelActiveCreation();
          return;
        }
      }
    }

    PointObject pt;
    if (hitObj is PointObject) {
      pt = hitObj;
    } else {
      if (data.geometry == GeometryKind.hyperbolic &&
          diskPt.magnitudeSquared >= 1.0)
        return;
      pt = createFreePoint(diskPt);
    }

    if (creationFirstObjId == null) {
      creationFirstObjId = pt.id;
    } else {
      if (creationFirstObjId != pt.id) {
        createEquilateralTriangle(creationFirstObjId!, pt.id);
      }
      cancelActiveCreation();
    }
    requestRepaintScene();
  }

  // --- Object Creation Actions ---

  PointObject createFreePoint(HyperbolicPoint pos) {
    final id = nextObjectId('pt');
    final isTarget = currentTool.value == HyperbolicTool.point;
    final name = _nextNameForCreation('p1', isActiveToolTarget: isTarget);
    final pt = PointObject(
      id: id,
      name: name,
      point: pos,
      color: currentColorIndex.value,
    );
    final c = FreePointConstraint(id: 'c_$id', pointId: id);

    data.graph.addObject(pt);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Point $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(pt);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return pt;
  }

  LineObject createLine(
    String p1Id,
    String p2Id, {
    LineStyle style = LineStyle.fullLine,
  }) {
    final id = nextObjectId('line');
    final expectedTool = style == LineStyle.segment
        ? HyperbolicTool.segment
        : style == LineStyle.ray
        ? HyperbolicTool.ray
        : HyperbolicTool.line;
    final isTarget = currentTool.value == expectedTool;
    final toolPrefix = style == LineStyle.segment
        ? 's1'
        : style == LineStyle.ray
        ? 'r1'
        : 'L1';
    final p1 = data.graph.getPoint(p1Id);
    final p2 = data.graph.getPoint(p2Id);
    final hasEndpointNames =
        p1 != null && p2 != null && p1.name.length == 1 && p2.name.length == 1;
    final endpointPrefix = hasEndpointNames ? '${p1.name}${p2.name}' : null;

    if (isTarget && _nameTool != currentTool.value) {
      updateDefaultNameForCurrentTool();
    }
    final existingNames = data.objects.map((o) => o.name);
    final autoDefault = NameGuess.nextAvailableName(toolPrefix, existingNames);
    final isBlank =
        isTarget &&
        _nameTool == currentTool.value &&
        currentName.value.trim().isEmpty;
    final useEndpointName =
        endpointPrefix != null &&
        !isBlank &&
        (!isTarget || currentName.value.trim() == autoDefault);

    final String name;
    if (isBlank) {
      name = '';
    } else if (useEndpointName) {
      name = NameGuess.nextAvailableName(endpointPrefix, existingNames);
    } else {
      name = _nextNameForCreation(toolPrefix, isActiveToolTarget: isTarget);
    }

    final line = LineObject(
      id: id,
      name: name,
      lineStyle: style,
      color: currentColorIndex.value,
    );
    final c = LineThroughPointsConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      p2Id: p2Id,
      lineId: id,
    );

    data.graph.addObject(line);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    if (useEndpointName && isTarget) {
      _nameTool = currentTool.value;
      currentName.value = NameGuess.nextAvailableName(
        toolPrefix,
        data.objects.map((o) => o.name),
      );
    } else {
      _afterCreation(name, isActiveToolTarget: isTarget);
    }

    undoManager.add(
      UndoCallback(
        'Add Line $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(line);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          if (useEndpointName && isTarget) {
            _nameTool = currentTool.value;
            currentName.value = NameGuess.nextAvailableName(
              toolPrefix,
              data.objects.map((o) => o.name),
            );
          } else {
            _afterCreation(name, isActiveToolTarget: isTarget);
          }
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return line;
  }

  PointObject createPointOnLine(String lineId, HyperbolicPoint nearPoint) {
    final lineObj = data.graph.getLine(lineId);
    double paramVal = 0.0;
    double minVal = -10.0;
    double maxVal = 10.0;
    if (lineObj != null &&
        data.geometry == GeometryKind.euclidean &&
        lineObj.p1 != null &&
        lineObj.p2 != null) {
      final p1 = lineObj.p1!;
      final p2 = lineObj.p2!;
      final dx = p2.x - p1.x;
      final dy = p2.y - p1.y;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len > 1e-12) {
        final proj =
            ((nearPoint.x - p1.x) * dx + (nearPoint.y - p1.y) * dy) / len;
        if (lineObj.lineStyle == LineStyle.segment) {
          paramVal = (proj / len).clamp(0.0, 1.0);
          minVal = 0.0;
          maxVal = 1.0;
        } else {
          paramVal = (2.0 * proj).clamp(minVal, maxVal);
        }
      }
    } else if (lineObj != null &&
        data.geometry == GeometryKind.spherical &&
        lineObj.p1 != null &&
        lineObj.p2 != null) {
      final s1 = SphericalGeometry.fromDiskCoords(lineObj.p1!.x, lineObj.p1!.y);
      final s2 = SphericalGeometry.fromDiskCoords(lineObj.p2!.x, lineObj.p2!.y);
      final sp = SphericalGeometry.fromDiskCoords(nearPoint.x, nearPoint.y);
      final n = s1.greatCircleNormal(s2);
      if (n != null) {
        final d = n.dot(sp);
        final projRaw = SpherePoint(
          sp.x - d * n.x,
          sp.y - d * n.y,
          sp.z - d * n.z,
        );
        if (projRaw.norm > 1e-12) {
          final proj = SpherePoint.normalized(projRaw.x, projRaw.y, projRaw.z);
          final tan = n.cross(s1);
          final tanNorm = tan.norm;
          if (tanNorm > 1e-12) {
            final u = SpherePoint.normalized(
              tan.x / tanNorm,
              tan.y / tanNorm,
              tan.z / tanNorm,
            );
            final angle = math.atan2(proj.dot(u), proj.dot(s1));
            if (lineObj.lineStyle == LineStyle.segment) {
              final segLen = s1.arcLength(s2);
              paramVal = segLen > 1e-9 ? (angle / segLen).clamp(0.0, 1.0) : 0.5;
              minVal = 0.0;
              maxVal = 1.0;
            } else {
              paramVal = angle;
              minVal = -math.pi;
              maxVal = math.pi;
            }
          }
        }
      }
    } else if (lineObj != null && lineObj.line != null) {
      final line = lineObj.line!;
      final proj = line.projectPoint(nearPoint);
      if (lineObj.lineStyle == LineStyle.segment &&
          lineObj.p1 != null &&
          lineObj.p2 != null) {
        final d12 = lineObj.p1!.hyperbolicDistance(lineObj.p2!);
        paramVal = d12 > 1e-9
            ? (lineObj.p1!.hyperbolicDistance(proj) / d12).clamp(0.0, 1.0)
            : 0.5;
        minVal = 0.0;
        maxVal = 1.0;
      } else {
        HyperbolicPoint pRef;
        if (line.isDiameter) {
          pRef = const HyperbolicPoint.origin();
        } else {
          final double d = line.euclideanCenter.magnitude;
          final double rClosest = d - line.euclideanRadius;
          pRef = line.euclideanCenter.normalized().scale(rClosest);
        }
        final mobius = MobiusTransform.translationOnly(pRef);
        final normal = line.normalAt(pRef);
        final tangent = mobius
            .apply(pRef + HyperbolicPoint(-normal.y, normal.x).scale(0.01))
            .normalized();
        final w = mobius.apply(proj);
        final rho = radiusToHyperbolicDistance(
          w.magnitude.clamp(0.0, 0.999999),
        );
        final sign = w.dot(tangent) >= 0 ? 1.0 : -1.0;
        paramVal = (sign * rho).clamp(minVal, maxVal);
      }
    }

    final ptId = nextObjectId('pt');
    final numId = nextObjectId('param');
    final isTarget = currentTool.value == HyperbolicTool.pointOnLine;
    final ptName = _nextNameForCreation('p1', isActiveToolTarget: isTarget);
    final numName = NameGuess.nextAvailableName(
      't1',
      data.objects.map((o) => o.name),
    );
    final paramNum = NumberObject(
      id: numId,
      name: numName,
      value: paramVal,
      min: minVal,
      max: maxVal,
      visible: false,
    );
    final pt = PointObject(
      id: ptId,
      name: ptName,
      color: currentColorIndex.value,
    );
    final c = PointOnLineConstraint(
      id: 'c_$ptId',
      lineId: lineId,
      paramNumberId: numId,
      pointId: ptId,
    );

    data.graph.addObject(paramNum);
    data.graph.addObject(pt);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(ptName, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Point on Line $ptName',
        undoCallback: () {
          data.graph.removeObject(ptId);
          data.graph.removeObject(numId);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(paramNum);
          data.graph.addObject(pt);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(ptName, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return pt;
  }

  PointObject createPointOnCircle(String circleId, HyperbolicPoint nearPoint) {
    final circleObj = data.graph.getCircle(circleId);
    double angleVal = 0.0;
    if (circleObj != null && circleObj.circle != null) {
      final c = circleObj.circle!.hyperbolicCenter;
      if (data.geometry == GeometryKind.euclidean) {
        angleVal = math.atan2(nearPoint.y - c.y, nearPoint.x - c.x);
      } else if (data.geometry == GeometryKind.spherical) {
        final sc = SphericalGeometry.fromDiskCoords(c.x, c.y);
        final sp = SphericalGeometry.fromDiskCoords(nearPoint.x, nearPoint.y);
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
        final pd = sp.dot(sc);
        final tan = SpherePoint(
          sp.x - pd * sc.x,
          sp.y - pd * sc.y,
          sp.z - pd * sc.z,
        );
        if (tan.norm > 1e-12) {
          angleVal = math.atan2(tan.dot(e2), tan.dot(e1));
        }
      } else {
        final mobius = MobiusTransform.translationOnly(c);
        final w = mobius.apply(nearPoint);
        angleVal = math.atan2(w.y, w.x);
      }
    }

    final ptId = nextObjectId('pt');
    final numId = nextObjectId('param');
    final isTarget = currentTool.value == HyperbolicTool.pointOnLine;
    final ptName = _nextNameForCreation('p1', isActiveToolTarget: isTarget);
    final numName = NameGuess.nextAvailableName(
      't1',
      data.objects.map((o) => o.name),
    );
    final paramNum = NumberObject(
      id: numId,
      name: numName,
      value: angleVal,
      min: -1000.0,
      max: 1000.0,
      unit: NumberUnit.angleRadians,
      visible: false,
    );
    final pt = PointObject(
      id: ptId,
      name: ptName,
      color: currentColorIndex.value,
    );
    final c = PointOnCircleConstraint(
      id: 'c_$ptId',
      circleId: circleId,
      angleNumberId: numId,
      pointId: ptId,
    );

    data.graph.addObject(paramNum);
    data.graph.addObject(pt);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(ptName, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Point on Circle $ptName',
        undoCallback: () {
          data.graph.removeObject(ptId);
          data.graph.removeObject(numId);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(paramNum);
          data.graph.addObject(pt);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(ptName, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return pt;
  }

  CircleObject createCircle(String centerId, String pointOnCircleId) {
    final id = nextObjectId('circ');
    final isTarget = currentTool.value == HyperbolicTool.circle;
    final name = _nextNameForCreation('C1', isActiveToolTarget: isTarget);
    final circle = CircleObject(
      id: id,
      name: name,
      color: currentColorIndex.value,
    );
    final c = CircleCenterPointConstraint(
      id: 'c_$id',
      centerId: centerId,
      pointOnCircleId: pointOnCircleId,
      circleId: id,
    );

    data.graph.addObject(circle);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Circle $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(circle);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return circle;
  }

  PointObject? createIntersection(String obj1Id, String obj2Id) {
    final obj1 = data.graph.getObject(obj1Id);
    final obj2 = data.graph.getObject(obj2Id);
    final hasCircle = obj1 is CircleObject || obj2 is CircleObject;
    final isTarget = currentTool.value == HyperbolicTool.intersection;

    final existing = data.graph.constraints
        .whereType<IntersectionConstraint>()
        .where(
          (c) =>
              (c.obj1Id == obj1Id && c.obj2Id == obj2Id) ||
              (c.obj1Id == obj2Id && c.obj2Id == obj1Id),
        )
        .toList();

    final probe = IntersectionConstraint(
      id: '_probe',
      obj1Id: obj1Id,
      obj2Id: obj2Id,
      pointId: '_probe_pt',
      index: 0,
    );
    final initialHits = probe.computeIntersections(data.graph);
    if (initialHits.isEmpty) {
      return null;
    }

    if (hasCircle) {
      if (existing.isEmpty) {
        final id1 = nextObjectId('inter');
        final name1 = _nextNameForCreation('x1', isActiveToolTarget: isTarget);
        final pt1 = PointObject(
          id: id1,
          name: name1,
          color: currentColorIndex.value,
        );
        final c1 = IntersectionConstraint(
          id: 'c_$id1',
          obj1Id: obj1Id,
          obj2Id: obj2Id,
          pointId: id1,
          index: 0,
        );

        if (initialHits.length < 2) {
          data.graph.addObject(pt1);
          data.graph.addConstraint(c1);
          data.graph.evaluateAll();
          _afterCreation(name1, isActiveToolTarget: isTarget);

          undoManager.add(
            UndoCallback(
              'Add Intersection $name1',
              undoCallback: () {
                data.graph.removeObject(id1);
                updateDefaultNameForCurrentTool();
                requestRepaintScene();
              },
              redoCallback: () {
                data.graph.addObject(pt1);
                data.graph.addConstraint(c1);
                data.graph.evaluateAll();
                _afterCreation(name1, isActiveToolTarget: isTarget);
                requestRepaintScene();
              },
            ),
          );

          fileManager.maybeChange();
          requestRepaintScene();
          return pt1;
        }

        final id2 = nextObjectId('inter');
        final name2 = NameGuess.nextAvailableName(name1, [
          ...data.objects.map((o) => o.name),
          name1,
        ]);
        final pt2 = PointObject(
          id: id2,
          name: name2,
          color: currentColorIndex.value,
        );
        final c2 = IntersectionConstraint(
          id: 'c_$id2',
          obj1Id: obj1Id,
          obj2Id: obj2Id,
          pointId: id2,
          index: 1,
        );

        data.graph.addObject(pt1);
        data.graph.addConstraint(c1);
        data.graph.addObject(pt2);
        data.graph.addConstraint(c2);
        data.graph.evaluateAll();
        _afterCreation(name2, isActiveToolTarget: isTarget);

        undoManager.add(
          UndoCallback(
            'Add Intersections $name1, $name2',
            undoCallback: () {
              data.graph.removeObject(id2);
              data.graph.removeObject(id1);
              updateDefaultNameForCurrentTool();
              requestRepaintScene();
            },
            redoCallback: () {
              data.graph.addObject(pt1);
              data.graph.addConstraint(c1);
              data.graph.addObject(pt2);
              data.graph.addConstraint(c2);
              data.graph.evaluateAll();
              _afterCreation(name2, isActiveToolTarget: isTarget);
              requestRepaintScene();
            },
          ),
        );

        fileManager.maybeChange();
        requestRepaintScene();
        return pt1;
      } else if (existing.length == 1) {
        final first = existing.first;
        final nextIndex = first.index == 0 ? 1 : 0;
        if (nextIndex >= initialHits.length) {
          return null;
        }
        final id = nextObjectId('inter');
        final name = _nextNameForCreation('x1', isActiveToolTarget: isTarget);
        final pt = PointObject(
          id: id,
          name: name,
          color: currentColorIndex.value,
        );
        final c = IntersectionConstraint(
          id: 'c_$id',
          obj1Id: first.obj1Id,
          obj2Id: first.obj2Id,
          pointId: id,
          index: nextIndex,
        );

        data.graph.addObject(pt);
        data.graph.addConstraint(c);
        data.graph.evaluateAll();
        _afterCreation(name, isActiveToolTarget: isTarget);

        undoManager.add(
          UndoCallback(
            'Add Intersection $name',
            undoCallback: () {
              data.graph.removeObject(id);
              updateDefaultNameForCurrentTool();
              requestRepaintScene();
            },
            redoCallback: () {
              data.graph.addObject(pt);
              data.graph.addConstraint(c);
              data.graph.evaluateAll();
              _afterCreation(name, isActiveToolTarget: isTarget);
              requestRepaintScene();
            },
          ),
        );

        fileManager.maybeChange();
        requestRepaintScene();
        return pt;
      } else {
        return null;
      }
    }

    if (existing.isNotEmpty) {
      return null;
    }

    final id = nextObjectId('inter');
    final name = _nextNameForCreation('x1', isActiveToolTarget: isTarget);
    final pt = PointObject(id: id, name: name, color: currentColorIndex.value);
    final c = IntersectionConstraint(
      id: 'c_$id',
      obj1Id: obj1Id,
      obj2Id: obj2Id,
      pointId: id,
    );

    data.graph.addObject(pt);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Intersection $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(pt);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return pt;
  }

  NumberObject createDistanceMeasurement(String p1Id, String p2Id) {
    final id = nextObjectId('dist');
    final isTarget = currentTool.value == HyperbolicTool.measureDistance;
    final p1Name = data.graph.getPoint(p1Id)?.name ?? '';
    final p2Name = data.graph.getPoint(p2Id)?.name ?? '';
    final baseName = (p1Name.isNotEmpty && p2Name.isNotEmpty)
        ? '$p1Name-$p2Name'
        : 'd1';
    final name = NameGuess.nextAvailableName(
      baseName,
      data.objects.map((o) => o.name),
    );
    final numObj = NumberObject(
      id: id,
      name: name,
      unit: NumberUnit.distance,
      min: 0.0,
      max: 10.0,
    );
    final c = DistanceMeasurementConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      p2Id: p2Id,
      numberId: id,
    );

    data.graph.addObject(numObj);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Measure Distance $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(numObj);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return numObj;
  }

  PointObject createMidpoint(String p1Id, String p2Id) {
    final id = nextObjectId('pt');
    final isTarget = currentTool.value == HyperbolicTool.midpoint;
    final name = _nextNameForCreation('m1', isActiveToolTarget: isTarget);
    final pt = PointObject(id: id, name: name, color: currentColorIndex.value);
    final c = MidpointConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      p2Id: p2Id,
      pointId: id,
    );

    data.graph.addObject(pt);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Midpoint $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(pt);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = pt;
    }
    requestRepaintScene();
    return pt;
  }

  LineObject createPerpendicularLine(String baseLineId, String pointId) {
    final id = nextObjectId('line');
    final isTarget = currentTool.value == HyperbolicTool.perpendicular;
    final name = _nextNameForCreation('L1', isActiveToolTarget: isTarget);
    final line = LineObject(
      id: id,
      name: name,
      lineStyle: LineStyle.fullLine,
      color: currentColorIndex.value,
    );
    final c = PerpendicularLineConstraint(
      id: 'c_$id',
      baseLineId: baseLineId,
      pointId: pointId,
      lineId: id,
    );

    data.graph.addObject(line);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Perpendicular $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(line);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = line;
    }
    requestRepaintScene();
    return line;
  }

  LineObject createPerpendicularBisector(String p1Id, String p2Id) {
    final id = nextObjectId('line');
    final isTarget = currentTool.value == HyperbolicTool.perpendicularBisector;
    final name = _nextNameForCreation('L1', isActiveToolTarget: isTarget);
    final line = LineObject(
      id: id,
      name: name,
      lineStyle: LineStyle.fullLine,
      color: currentColorIndex.value,
    );
    final c = PerpendicularBisectorConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      p2Id: p2Id,
      lineId: id,
    );

    data.graph.addObject(line);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Perp. Bisector $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(line);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = line;
    }
    requestRepaintScene();
    return line;
  }

  LineObject createAngleBisector(String p1Id, String vertexId, String p2Id) {
    final id = nextObjectId('line');
    final isTarget = currentTool.value == HyperbolicTool.angleBisector;
    final name = _nextNameForCreation('r1', isActiveToolTarget: isTarget);
    final line = LineObject(
      id: id,
      name: name,
      lineStyle: LineStyle.ray,
      color: currentColorIndex.value,
    );
    final c = AngleBisectorConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      vertexId: vertexId,
      p2Id: p2Id,
      lineId: id,
    );

    data.graph.addObject(line);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Angle Bisector $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(line);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = line;
    }
    requestRepaintScene();
    return line;
  }

  CircleObject createCircleWithRadius(String centerId, String radiusNumberId) {
    final id = nextObjectId('circ');
    final isTarget = currentTool.value == HyperbolicTool.circleRadius;
    final name = _nextNameForCreation('C1', isActiveToolTarget: isTarget);
    final circle = CircleObject(
      id: id,
      name: name,
      color: currentColorIndex.value,
    );
    final c = CircleCenterRadiusConstraint(
      id: 'c_$id',
      centerId: centerId,
      radiusNumberId: radiusNumberId,
      circleId: id,
    );

    data.graph.addObject(circle);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Circle $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(circle);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = circle;
    }
    requestRepaintScene();
    return circle;
  }

  CircleObject createCompassCircle(String centerId, String p1Id, String p2Id) {
    final id = nextObjectId('circ');
    final isTarget = currentTool.value == HyperbolicTool.compass;
    final name = _nextNameForCreation('C1', isActiveToolTarget: isTarget);
    final circle = CircleObject(
      id: id,
      name: name,
      color: currentColorIndex.value,
    );
    final c = CompassCircleConstraint(
      id: 'c_$id',
      centerId: centerId,
      p1Id: p1Id,
      p2Id: p2Id,
      circleId: id,
    );

    data.graph.addObject(circle);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Compass Circle $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(circle);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = circle;
    }
    requestRepaintScene();
    return circle;
  }

  PointObject createEquilateralTriangle(String p1Id, String p2Id) {
    final p1 = data.graph.getPoint(p1Id);
    final p2 = data.graph.getPoint(p2Id);
    if (p1 == null || p2 == null) return p1 ?? PointObject(id: '', name: '');

    final now = '${DateTime.now().microsecondsSinceEpoch}_${++_idCounter}';
    final idC = 'pt_${now}_c';
    final isTarget = currentTool.value == HyperbolicTool.equilateralTriangle;
    final nameC = _nextNameForCreation('p1', isActiveToolTarget: isTarget);
    final ptC = PointObject(
      id: idC,
      name: nameC,
      color: currentColorIndex.value,
    );
    final cC = EquilateralPointConstraint(
      id: 'c_$idC',
      p1Id: p1Id,
      p2Id: p2Id,
      pointId: idC,
    );

    // Check if a base segment between p1 and p2 already exists
    final bool hasBaseSegment = data.graph.constraints
        .whereType<LineThroughPointsConstraint>()
        .any((c) {
          final isEndpoints =
              (c.p1Id == p1Id && c.p2Id == p2Id) ||
              (c.p1Id == p2Id && c.p2Id == p1Id);
          if (!isEndpoints) return false;
          final lineObj = data.graph.getLine(c.lineId);
          return lineObj != null && lineObj.lineStyle == LineStyle.segment;
        });

    LineObject? segAB;
    LineThroughPointsConstraint? cAB;

    if (!hasBaseSegment) {
      final idAB = 'line_${now}_ab';
      segAB = LineObject(
        id: idAB,
        name: '',
        lineStyle: LineStyle.segment,
        color: currentColorIndex.value,
      );
      cAB = LineThroughPointsConstraint(
        id: 'c_$idAB',
        p1Id: p1Id,
        p2Id: p2Id,
        lineId: idAB,
      );
    }

    final idAC = 'line_${now}_ac';
    final segAC = LineObject(
      id: idAC,
      name: '',
      lineStyle: LineStyle.segment,
      color: currentColorIndex.value,
    );
    final cAC = LineThroughPointsConstraint(
      id: 'c_$idAC',
      p1Id: p1Id,
      p2Id: idC,
      lineId: idAC,
    );

    final idBC = 'line_${now}_bc';
    final segBC = LineObject(
      id: idBC,
      name: '',
      lineStyle: LineStyle.segment,
      color: currentColorIndex.value,
    );
    final cBC = LineThroughPointsConstraint(
      id: 'c_$idBC',
      p1Id: p2Id,
      p2Id: idC,
      lineId: idBC,
    );

    data.graph.addObject(ptC);
    data.graph.addConstraint(cC);
    if (segAB != null && cAB != null) {
      data.graph.addObject(segAB);
      data.graph.addConstraint(cAB);
    }
    data.graph.addObject(segAC);
    data.graph.addConstraint(cAC);
    data.graph.addObject(segBC);
    data.graph.addConstraint(cBC);
    data.graph.evaluateAll();
    _afterCreation(nameC, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Add Equilateral Triangle $nameC',
        undoCallback: () {
          data.graph.removeObject(idBC);
          data.graph.removeObject(idAC);
          if (segAB != null) {
            data.graph.removeObject(segAB.id);
          }
          data.graph.removeObject(idC);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(ptC);
          data.graph.addConstraint(cC);
          if (segAB != null && cAB != null) {
            data.graph.addObject(segAB);
            data.graph.addConstraint(cAB);
          }
          data.graph.addObject(segAC);
          data.graph.addConstraint(cAC);
          data.graph.addObject(segBC);
          data.graph.addConstraint(cBC);
          data.graph.evaluateAll();
          _afterCreation(nameC, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = ptC;
    }
    requestRepaintScene();
    return ptC;
  }

  NumberObject createAngleMeasurement(String p1Id, String vId, String p2Id) {
    final id = nextObjectId('ang');
    final isTarget = currentTool.value == HyperbolicTool.measureAngle;
    final name = _nextNameForCreation('α 1', isActiveToolTarget: isTarget);
    final numObj = NumberObject(
      id: id,
      name: name,
      unit: NumberUnit.angleRadians,
      min: 0.0,
      max: math.pi,
    );
    final c = AngleMeasurementConstraint(
      id: 'c_$id',
      p1Id: p1Id,
      vertexId: vId,
      p2Id: p2Id,
      numberId: id,
    );

    data.graph.addObject(numObj);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Measure Angle $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(numObj);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
    return numObj;
  }

  NumberObject createCoordinateMeasurement(String pointId, String coordinate) {
    final id = nextObjectId('coord');
    final expectedTool = coordinate == 'y'
        ? HyperbolicTool.measureCoordinateY
        : HyperbolicTool.measureCoordinateX;
    final isTarget = currentTool.value == expectedTool;
    final prefix = coordinate == 'y' ? 'y1' : 'x1';
    final name = _nextNameForCreation(prefix, isActiveToolTarget: isTarget);
    final numObj = NumberObject(
      id: id,
      name: name,
      unit: NumberUnit.coordinate,
      min: -1.0,
      max: 1.0,
      color: currentColorIndex.value,
    );
    final c = CoordinateMeasurementConstraint(
      id: 'c_$id',
      pointId: pointId,
      numberId: id,
      coordinate: coordinate,
    );

    data.graph.addObject(numObj);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Measure ${coordinate.toUpperCase()} $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(numObj);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    if (!isTarget) {
      selected = numObj;
    }
    requestRepaintScene();
    return numObj;
  }

  void reorderNumber(int oldIndex, int newIndex) {
    final numbers = data.objects.whereType<NumberObject>().toList();
    if (oldIndex < 0 || oldIndex >= numbers.length) return;
    int targetIndex = newIndex;
    if (targetIndex > oldIndex) targetIndex -= 1;
    if (targetIndex < 0 ||
        targetIndex >= numbers.length ||
        targetIndex == oldIndex) {
      return;
    }
    final beforeOrder = numbers.map((n) => n.id).toList();
    final afterOrder = List<String>.from(beforeOrder);
    final movedId = afterOrder.removeAt(oldIndex);
    afterOrder.insert(targetIndex, movedId);

    data.graph.setNumberOrder(afterOrder);
    undoManager.add(
      UndoCallback(
        'Reorder Numbers',
        undoCallback: () {
          data.graph.setNumberOrder(beforeOrder);
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.setNumberOrder(afterOrder);
          requestRepaintScene();
        },
      ),
    );
    fileManager.maybeChange();
    requestRepaintScene();
  }

  NumberObject? finishSumCreation() {
    if (creationSelectedIds.length < 2) return null;
    final ids = List<String>.from(creationSelectedIds);
    creationSelectedIds.clear();
    return createSumMeasurement(ids);
  }

  NumberObject createSumMeasurement(List<String> numberIds) {
    final id = nextObjectId('sum');
    final isTarget = currentTool.value == HyperbolicTool.sumNumbers;
    final name = _nextNameForCreation('sum1', isActiveToolTarget: isTarget);
    final inputs = numberIds
        .map((inId) => data.graph.getNumber(inId))
        .whereType<NumberObject>()
        .toList();
    final NumberUnit unit;
    if (inputs.isNotEmpty && inputs.every((n) => n.isAngle)) {
      unit = inputs.any((n) => n.unit == NumberUnit.angleDegrees)
          ? NumberUnit.angleDegrees
          : NumberUnit.angleRadians;
    } else if (inputs.isNotEmpty &&
        inputs.every((n) => n.unit == inputs.first.unit)) {
      unit = inputs.first.unit;
    } else {
      unit = NumberUnit.scalar;
    }
    final double sumMin = inputs.fold(0.0, (s, n) => s + n.min);
    final double sumMaxRaw = inputs.fold(0.0, (s, n) => s + n.max);
    final double sumMax = sumMaxRaw > sumMin ? sumMaxRaw : sumMin + 10.0;

    final numObj = NumberObject(
      id: id,
      name: name,
      unit: unit,
      min: sumMin,
      max: sumMax,
    );
    final c = SumConstraint(id: 'c_$id', numberIds: numberIds, numberId: id);

    data.graph.addObject(numObj);
    data.graph.addConstraint(c);
    data.graph.evaluateAll();
    _afterCreation(name, isActiveToolTarget: isTarget);

    undoManager.add(
      UndoCallback(
        'Sum Numbers $name',
        undoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.addObject(numObj);
          data.graph.addConstraint(c);
          data.graph.evaluateAll();
          _afterCreation(name, isActiveToolTarget: isTarget);
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    selected = numObj;
    requestRepaintScene();
    return numObj;
  }

  bool get canExtendSelected =>
      selected is LineObject &&
      (selected as LineObject).lineStyle != LineStyle.fullLine;

  void extendSelectedLine() {
    final sel = selected;
    if (sel is LineObject && sel.lineStyle != LineStyle.fullLine) {
      extendLine(sel);
    }
  }

  void extendLine(LineObject lineObj) {
    if (lineObj.lineStyle == LineStyle.fullLine) return;
    final oldStyle = lineObj.lineStyle;
    undoManager.add(
      Change<LineStyle>(
        'Extend ${lineObj.name} to Line',
        oldStyle,
        LineStyle.fullLine,
        (style) {
          lineObj.lineStyle = style;
          fileManager.maybeChange();
          requestRepaintScene();
        },
      ),
    );
  }

  void setObjectLocked(SceneObject obj, bool locked) {
    if (obj.locked == locked) return;
    final prev = obj.locked;
    obj.locked = locked;

    undoManager.add(
      UndoCallback(
        '${locked ? "Lock" : "Unlock"} ${obj.name}',
        undoCallback: () {
          obj.locked = prev;
          requestRepaintScene();
        },
        redoCallback: () {
          obj.locked = locked;
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
  }

  void toggleLockSelected() {
    if (selected == null) return;
    setObjectLocked(selected!, !selected!.locked);
  }

  void setObjectVisible(SceneObject obj, bool visible) {
    if (obj.visible == visible) return;
    final prev = obj.visible;
    obj.visible = visible;
    if (!visible && selected == obj) {
      selected = null;
    }

    undoManager.add(
      UndoCallback(
        '${visible ? "Show" : "Hide"} ${obj.name}',
        undoCallback: () {
          obj.visible = prev;
          requestRepaintScene();
        },
        redoCallback: () {
          obj.visible = visible;
          if (!visible && selected == obj) {
            selected = null;
          }
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
  }

  /// Changes the display [unit] of [numObj] (for example switching an angle
  /// between radians and degrees) with undo/redo support.
  void setNumberUnit(NumberObject numObj, NumberUnit unit) {
    if (numObj.unit == unit) return;
    final prev = numObj.unit;
    numObj.unit = unit;
    undoManager.add(
      UndoCallback(
        'Unit ${numObj.name} (${unit.jsonKey})',
        undoCallback: () {
          numObj.unit = prev;
          requestRepaintScene();
        },
        redoCallback: () {
          numObj.unit = unit;
          requestRepaintScene();
        },
      ),
    );
    fileManager.maybeChange();
    requestRepaintScene();
  }

  void toggleVisibilitySelected() {
    if (selected == null) return;
    setObjectVisible(selected!, !selected!.visible);
  }

  void renameObject(SceneObject obj, String newName) {
    if (obj.name == newName) return;
    final oldName = obj.name;
    obj.name = newName;
    undoManager.add(
      Change<String>('Rename $oldName', oldName, newName, (v) {
        obj.name = v;
        fileManager.maybeChange();
        requestRepaintScene();
      }),
    );
    fileManager.maybeChange();
    requestRepaintScene();
  }

  void deleteSelected() {
    if (selected == null) return;
    final obj = selected!;
    final id = obj.id;
    final removedConstraints = data.graph.constraints
        .where((c) => c.inputIds.contains(id) || c.outputIds.contains(id))
        .toList();

    selected = null;

    undoManager.add(
      UndoCallback(
        'Delete ${obj.name}',
        undoCallback: () {
          data.graph.addObject(obj);
          for (final c in removedConstraints) {
            data.graph.addConstraint(c);
          }
          data.graph.evaluateAll();
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
        redoCallback: () {
          data.graph.removeObject(id);
          updateDefaultNameForCurrentTool();
          requestRepaintScene();
        },
      ),
    );

    fileManager.maybeChange();
    requestRepaintScene();
  }

  // --- Hit Testing ---

  double _pointHitRadius(PointerEvent event) =>
      event.kind == PointerDeviceKind.touch
      ? settings.hitDistance.value
      : settings.hitDistance.value * (9.0 / 14.0);

  /// Returns the most relevant object at [screenPos] for the active tool.
  ///
  /// For tools that accept a point (or fall back to creating one), any
  /// [PointObject] within hit tolerance takes precedence over overlapping lines
  /// or circles so clicking an endpoint selects the point rather than
  /// creating a duplicate.
  SceneObject? _hitTestForCurrentTool(Offset screenPos, {double? pointRadius}) {
    final hits = hitTestAll(screenPos, pointRadius: pointRadius);
    if (hits.isEmpty) return null;

    if (activeMacro != null &&
        macroInputIds.length < activeMacro!.inputs.length) {
      final expected = activeMacro!.inputs[macroInputIds.length];
      return hits.where(expected.kind.matches).firstOrNull;
    }

    switch (currentTool.value) {
      case HyperbolicTool.select:
      case HyperbolicTool.panZoom:
      case HyperbolicTool.moveDisk:
        return hits.first;
      case HyperbolicTool.point:
        return null;
      case HyperbolicTool.extendLine:
        return hits.whereType<LineObject>().firstOrNull;
      case HyperbolicTool.pointOnLine:
        return hits
            .where((o) => o is LineObject || o is CircleObject)
            .firstOrNull;
      case HyperbolicTool.intersection:
        return hits
            .where((o) => o is LineObject || o is CircleObject)
            .firstOrNull;
      case HyperbolicTool.perpendicular:
        if (creationFirstObjId == null) {
          return hits.whereType<LineObject>().firstOrNull;
        }
        return hits.whereType<PointObject>().firstOrNull;
      case HyperbolicTool.circleRadius:
        if (creationFirstObjId == null) {
          return hits.whereType<PointObject>().firstOrNull;
        }
        return hits.whereType<NumberObject>().firstOrNull;
      case HyperbolicTool.line:
      case HyperbolicTool.segment:
      case HyperbolicTool.ray:
      case HyperbolicTool.midpoint:
      case HyperbolicTool.perpendicularBisector:
        return hits.whereType<PointObject>().firstOrNull ?? hits.first;
      case HyperbolicTool.angleBisector:
      case HyperbolicTool.circle:
      case HyperbolicTool.compass:
      case HyperbolicTool.equilateralTriangle:
      case HyperbolicTool.measureDistance:
      case HyperbolicTool.measureAngle:
      case HyperbolicTool.measureCoordinateX:
      case HyperbolicTool.measureCoordinateY:
        return hits.whereType<PointObject>().firstOrNull;
      case HyperbolicTool.freeNumber:
      case HyperbolicTool.sumNumbers:
      case HyperbolicTool.reorderNumbers:
        return null;
    }
  }

  SceneObject? hitTest(Offset screenPos, {double? pointRadius}) {
    final hits = hitTestAll(screenPos, pointRadius: pointRadius);
    return hits.isEmpty ? null : hits.first;
  }

  /// Returns all visible objects within hit tolerance of [screenPos], sorted
  /// from closest to farthest in screen space.
  ///
  /// When a hit [PointObject] lies on a hit [LineObject] or [CircleObject]
  /// (such as a segment endpoint), the point ranks ahead of that curve.
  List<SceneObject> hitTestAll(Offset screenPos, {double? pointRadius}) {
    final hitRadius = pointRadius ?? settings.hitDistance.value;
    final candidates =
        <({SceneObject obj, double dist, int priority, int tier})>[];
    final pointCandidates = <PointObject>[];
    final diskPt = transform.screenToDisk(screenPos);

    // 1. Points:
    for (final pt in data.objects.whereType<PointObject>().toList().reversed) {
      if (!pt.visible) continue;
      final Offset ptScreen;
      int priority = 0;
      if (data.geometry == GeometryKind.spherical) {
        final sp = transform.rotateSphere(pt.effectiveSpherePoint);
        final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
        ptScreen = transform.viewToScreen(HyperbolicPoint(x, y));
        priority = z >= 0.0 ? 0 : 1;
      } else {
        ptScreen = transform.diskToScreen(pt.point);
      }
      final dist = (ptScreen - screenPos).distance;
      if (dist <= hitRadius) {
        pointCandidates.add(pt);
        candidates.add((obj: pt, dist: dist, priority: priority, tier: 0));
      }
    }

    double distToSegment(Offset p, Offset a, Offset b) {
      final abx = b.dx - a.dx;
      final aby = b.dy - a.dy;
      final lenSq = abx * abx + aby * aby;
      if (lenSq < 1e-12) return (p - a).distance;
      final t = (((p.dx - a.dx) * abx + (p.dy - a.dy) * aby) / lenSq).clamp(
        0.0,
        1.0,
      );
      return (p - Offset(a.dx + t * abx, a.dy + t * aby)).distance;
    }

    if (data.geometry == GeometryKind.euclidean) {
      for (final line
          in data.objects.whereType<LineObject>().toList().reversed) {
        if (!line.visible || line.p1 == null || line.p2 == null) continue;
        final s1 = transform.viewToScreen(line.p1!);
        final s2 = transform.viewToScreen(line.p2!);
        final dx = s2.dx - s1.dx;
        final dy = s2.dy - s1.dy;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len < 1e-9) continue;
        final far = math.max(transform.size.width, transform.size.height) * 2.0;
        final Offset a = line.lineStyle == LineStyle.fullLine
            ? Offset(s1.dx - dx / len * far, s1.dy - dy / len * far)
            : s1;
        final Offset b = line.lineStyle == LineStyle.segment
            ? s2
            : Offset(s1.dx + dx / len * far, s1.dy + dy / len * far);
        final dist = distToSegment(screenPos, a, b);
        if (dist <= hitRadius) {
          candidates.add((obj: line, dist: dist, priority: 1, tier: 0));
        }
      }
      for (final circ
          in data.objects.whereType<CircleObject>().toList().reversed) {
        if (!circ.visible || circ.circle == null) continue;
        final center = transform.viewToScreen(circ.circle!.hyperbolicCenter);
        final radius =
            (circ.circle!.hyperbolicRadius / 2.0) * transform.screenRadius;
        final dist = ((screenPos - center).distance - radius).abs();
        if (dist <= hitRadius) {
          candidates.add((obj: circ, dist: dist, priority: 2, tier: 0));
        }
      }
    } else if (data.geometry == GeometryKind.spherical) {
      for (final line
          in data.objects.whereType<LineObject>().toList().reversed) {
        if (!line.visible || line.p1 == null || line.p2 == null) continue;
        final s1 = SphericalGeometry.fromDiskCoords(line.p1!.x, line.p1!.y);
        final s2 = SphericalGeometry.fromDiskCoords(line.p2!.x, line.p2!.y);
        final pts = SphericalGeometry.sampleGeodesic(
          s1,
          s2,
          style: line.lineStyle,
          segments: 64,
        );
        double bestDist = double.infinity;
        bool bestFront = false;
        for (int i = 0; i < pts.length - 1; i++) {
          final (x1, y1, z1) = SphericalGeometry.projectOrthographic(
            transform.rotateSphere(pts[i]),
          );
          final (x2, y2, z2) = SphericalGeometry.projectOrthographic(
            transform.rotateSphere(pts[i + 1]),
          );
          final d = distToSegment(
            screenPos,
            transform.viewToScreen(HyperbolicPoint(x1, y1)),
            transform.viewToScreen(HyperbolicPoint(x2, y2)),
          );
          if (d < bestDist) {
            bestDist = d;
            bestFront = (z1 + z2) * 0.5 >= 0.0;
          }
        }
        if (bestDist <= hitRadius) {
          candidates.add((
            obj: line,
            dist: bestDist,
            priority: bestFront ? 1 : 3,
            tier: 0,
          ));
        }
      }
      for (final circ
          in data.objects.whereType<CircleObject>().toList().reversed) {
        if (!circ.visible || circ.circle == null) continue;
        final c = SphericalGeometry.fromDiskCoords(
          circ.circle!.hyperbolicCenter.x,
          circ.circle!.hyperbolicCenter.y,
        );
        final pts = SphericalGeometry.sampleCircle(
          c,
          circ.circle!.hyperbolicRadius,
          segments: 64,
        );
        double bestDist = double.infinity;
        bool bestFront = false;
        for (int i = 0; i < pts.length - 1; i++) {
          final (x1, y1, z1) = SphericalGeometry.projectOrthographic(
            transform.rotateSphere(pts[i]),
          );
          final (x2, y2, z2) = SphericalGeometry.projectOrthographic(
            transform.rotateSphere(pts[i + 1]),
          );
          final d = distToSegment(
            screenPos,
            transform.viewToScreen(HyperbolicPoint(x1, y1)),
            transform.viewToScreen(HyperbolicPoint(x2, y2)),
          );
          if (d < bestDist) {
            bestDist = d;
            bestFront = (z1 + z2) * 0.5 >= 0.0;
          }
        }
        if (bestDist <= hitRadius) {
          candidates.add((
            obj: circ,
            dist: bestDist,
            priority: bestFront ? 2 : 4,
            tier: 0,
          ));
        }
      }
    } else if (diskPt.magnitudeSquared < 1.0) {
      // 2. Lines:
      for (final line
          in data.objects.whereType<LineObject>().toList().reversed) {
        if (!line.visible || line.line == null) continue;
        var proj = line.line!.projectPoint(diskPt);
        if (line.lineStyle == LineStyle.segment &&
            line.p1 != null &&
            line.p2 != null) {
          final d12 = line.p1!.hyperbolicDistance(line.p2!);
          final d1p = line.p1!.hyperbolicDistance(proj);
          final dp2 = proj.hyperbolicDistance(line.p2!);
          if ((d1p + dp2 - d12).abs() >= 1e-3) {
            final s1 = transform.diskToScreen(line.p1!);
            final s2 = transform.diskToScreen(line.p2!);
            proj = (s1 - screenPos).distance <= (s2 - screenPos).distance
                ? line.p1!
                : line.p2!;
          }
        } else if (line.lineStyle == LineStyle.ray &&
            line.p1 != null &&
            line.p2 != null) {
          final d12 = line.p1!.hyperbolicDistance(line.p2!);
          final d1p = line.p1!.hyperbolicDistance(proj);
          final dp2 = proj.hyperbolicDistance(line.p2!);
          if (d1p > d12 + 1e-3 && dp2 >= d1p) {
            proj = line.p1!;
          }
        }
        final dist = (transform.diskToScreen(proj) - screenPos).distance;
        if (dist > hitRadius) continue;

        final hasHitPointOnLine = pointCandidates.any(
          (pt) =>
              line.line!.containsPoint(pt.point, eps: 1e-4) ||
              (line.p1 != null && (pt.point - line.p1!).magnitude < 1e-4) ||
              (line.p2 != null && (pt.point - line.p2!).magnitude < 1e-4),
        );
        candidates.add((
          obj: line,
          dist: dist,
          priority: 1,
          tier: hasHitPointOnLine ? 1 : 0,
        ));
      }

      // 3. Circles:
      for (final circ
          in data.objects.whereType<CircleObject>().toList().reversed) {
        if (!circ.visible || circ.circle == null) continue;
        final dir = diskPt - circ.circle!.euclideanCenter;
        final proj = dir.magnitudeSquared > 1e-18
            ? circ.circle!.euclideanCenter +
                  dir.normalized().scale(circ.circle!.euclideanRadius)
            : diskPt;
        final dist = (transform.diskToScreen(proj) - screenPos).distance;
        if (dist > hitRadius) continue;

        final hasHitPointOnCircle = pointCandidates.any(
          (pt) =>
              (circ.circle!.hyperbolicCenter.hyperbolicDistance(pt.point) -
                      circ.circle!.hyperbolicRadius)
                  .abs() <
              1e-4,
        );
        candidates.add((
          obj: circ,
          dist: dist,
          priority: 2,
          tier: hasHitPointOnCircle ? 1 : 0,
        ));
      }
    }

    candidates.sort((a, b) {
      final tierCmp = a.tier.compareTo(b.tier);
      if (tierCmp != 0) return tierCmp;
      final cmp = a.dist.compareTo(b.dist);
      if (cmp != 0) return cmp;
      return a.priority.compareTo(b.priority);
    });
    return candidates.map((c) => c.obj).toList();
  }

  // --- Edit Actions ---
  void cut() {
    copy();
    deleteSelected();
  }

  void copy() {
    if (selected == null) return;
    final obj = selected!;
    _copiedObjectJson = obj.toJson();
    _copiedConstraintJsons = data.graph.constraints
        .where((c) => c.outputIds.contains(obj.id))
        .map((c) => c.toJson())
        .toList();
    final encoder = const JsonEncoder.withIndent('  ');
    final text = encoder.convert(_copiedObjectJson);
    Clipboard.setData(ClipboardData(text: text));
    undoManager.rebuildMenu();
  }

  void paste() {
    if (_copiedObjectJson == null) return;
    final parsed = parseSceneObject(_copiedObjectJson!);

    // If the original object was deleted (e.g. via Cut) and its defining
    // constraints' inputs still exist in the graph, restore it in place.
    if (data.graph.getObject(parsed.id) == null &&
        _copiedConstraintJsons.isNotEmpty) {
      final restoredConstraints = _copiedConstraintJsons
          .map(parseConstraint)
          .whereType<Constraint>()
          .toList();
      final inputsExist = restoredConstraints.every(
        (c) => c.inputIds.every((id) => data.graph.getObject(id) != null),
      );
      if (inputsExist) {
        data.graph.addObject(parsed);
        for (final c in restoredConstraints) {
          data.graph.addConstraint(c);
        }
        data.graph.evaluateAll();
        selected = parsed;
        undoManager.add(
          UndoCallback(
            'Paste ${parsed.name}',
            undoCallback: () {
              data.graph.removeObject(parsed.id);
              requestRepaintScene();
            },
            redoCallback: () {
              data.graph.addObject(parsed);
              for (final c in restoredConstraints) {
                data.graph.addConstraint(c);
              }
              data.graph.evaluateAll();
              selected = parsed;
              requestRepaintScene();
            },
          ),
        );
        fileManager.maybeChange();
        requestRepaintScene();
        return;
      }
    }

    if (parsed is PointObject) {
      HyperbolicPoint pos = parsed.point;
      final collision = data.objects.whereType<PointObject>().any(
        (p) => p.point.euclideanDistance(pos) < 1e-4,
      );
      if (collision) {
        var candidate = HyperbolicPoint(pos.x + 0.08, pos.y + 0.08);
        if (candidate.magnitudeSquared >= 0.95) {
          candidate = HyperbolicPoint(pos.x - 0.08, pos.y - 0.08);
        }
        if (candidate.magnitudeSquared < 0.98) {
          pos = candidate;
        }
      }
      final id = nextObjectId('pt');
      final name = NameGuess.nextAvailableName(
        parsed.name.isNotEmpty ? parsed.name : 'p1',
        data.objects.map((o) => o.name),
      );
      final pt = PointObject(
        id: id,
        name: name,
        point: pos,
        color: parsed.color,
      );
      final c = FreePointConstraint(id: 'c_$id', pointId: id);
      data.graph.addObject(pt);
      data.graph.addConstraint(c);
      data.graph.evaluateAll();
      selected = pt;
      undoManager.add(
        UndoCallback(
          'Paste Point $name',
          undoCallback: () {
            data.graph.removeObject(id);
            updateDefaultNameForCurrentTool();
            requestRepaintScene();
          },
          redoCallback: () {
            data.graph.addObject(pt);
            data.graph.addConstraint(c);
            data.graph.evaluateAll();
            selected = pt;
            updateDefaultNameForCurrentTool();
            requestRepaintScene();
          },
        ),
      );
      fileManager.maybeChange();
      requestRepaintScene();
    } else if (parsed is NumberObject) {
      final id = nextObjectId('num');
      final name = NameGuess.nextAvailableName(
        parsed.name.isNotEmpty ? parsed.name : 'r1',
        data.objects.map((o) => o.name),
      );
      final numObj = NumberObject(
        id: id,
        name: name,
        value: parsed.value,
        min: parsed.min,
        max: parsed.max,
        unit: parsed.unit,
        color: parsed.color,
      );
      data.graph.addObject(numObj);
      selected = numObj;
      undoManager.add(
        UndoCallback(
          'Paste Parameter $name',
          undoCallback: () {
            data.graph.removeObject(id);
            requestRepaintScene();
          },
          redoCallback: () {
            data.graph.addObject(numObj);
            selected = numObj;
            requestRepaintScene();
          },
        ),
      );
      fileManager.maybeChange();
      requestRepaintScene();
    }
  }

  void delete() => deleteSelected();

  Map<String, dynamic> toJson() => data.toJson();

  void updateSettings() {
    requestRepaintScene();
  }

  static void initSettings(Settings settings) {
    settings.add(settings.showAllTools);
    settings.add(settings.showGrid);
    settings.add(settings.hitDistance);
    settings.add(colorList);
  }

  static void initDebugSettings(Settings settings) {}

  void dispose() {
    currentTool.removeListener(updateDefaultNameForCurrentTool);
    currentName.dispose();
    data.dispose();
  }
}
