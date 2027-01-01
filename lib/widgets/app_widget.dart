import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../constraints/constraints.dart';
import '../edit.dart';
import '../file_manager.dart';
import '../geometry.dart';
import '../geometry_engine.dart';
import '../help.dart';
import '../keyboard_detector.dart';
import '../l10n/l10n_extension.dart';
import '../menus.dart';
import '../objects/objects.dart';
import '../scene/scene_data.dart';
import '../scene/scene_painters.dart';
import '../scene/scene_view.dart';
import '../script.dart';
import '../settings.dart';
import '../sign_in_button.dart';
import '../slider.dart';
import '../splitter.dart';
import '../transform.dart';
import '../tutorial_widget.dart';
import 'macro_editor_dialog.dart';
import 'macro_recorder_widget.dart';
import 'number_panel.dart';
import 'objects_dialog.dart';
import 'tap_to_edit.dart';

/// The main workspace scaffold containing the top menu bar, tool strip,
/// Poincaré disk canvas, responsive splitter, and numeric parameter panel.
class AppWidget extends StatefulWidget {
  final Settings settings;
  final SceneView sceneViewer;
  final FileManager fileManager;
  final MyUndoManager undoManager;
  final MyMenu fileMenu;
  final MyMenu tutorialMenu;
  final EditMenu editMenu;

  AppWidget(this.sceneViewer, this.settings, this.fileManager, {super.key})
    : undoManager = sceneViewer.undoManager,
      fileMenu = fileManager.makeMenu(),
      tutorialMenu = fileManager.makeTutorialMenu(),
      editMenu = EditMenu(sceneViewer, sceneViewer.undoManager);

  @override
  State<AppWidget> createState() => AppWidgetState();
}

class AppWidgetState extends State<AppWidget>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final MyMenu viewMenu = MyMenu('View');
  final MyMenu geometryMenu = MyMenu('Geometry');
  final MyShortcutManager shortcutManager = MyShortcutManager();
  late StreamSubscription _fileListener;
  late StreamSubscription _settingsListener;
  late final MySlider _numberSlider;
  @visibleForTesting
  MySlider get numberSlider => _numberSlider;
  late final Ticker _ticker;
  Duration? _lastTick;
  bool _resumeTickerOnForeground = false;
  NumberObject? _boundNumber;
  MacroRecorderController? _recorderController;
  Offset _tutorialCardOffset = Offset.zero;
  final Map<ToolGroup, HyperbolicTool> _groupActiveTool = {
    for (final g in ToolGroup.values) g: g.tools.first,
  };
  final Map<ToolGroup, GlobalKey<PopupMenuButtonState<Object>>> _groupMenuKeys =
      {
        for (final g in ToolGroup.values)
          g: GlobalKey<PopupMenuButtonState<Object>>(),
      };

  bool get isEditingText => isEditingTextField();

  void selectTool(HyperbolicTool tool) {
    final geometry = widget.sceneViewer.data.geometry;
    if (tool == HyperbolicTool.moveDisk && !geometry.hasMobiusMove) return;
    if (!widget.sceneViewer.isToolUnlocked(tool)) return;
    final selectedObj = widget.sceneViewer.selected;
    if ((tool == HyperbolicTool.measureCoordinateX ||
            tool == HyperbolicTool.measureCoordinateY) &&
        selectedObj is PointObject) {
      final coord = tool == HyperbolicTool.measureCoordinateY ? 'y' : 'x';
      widget.sceneViewer.createCoordinateMeasurement(selectedObj.id, coord);
      return;
    }
    if (tool == HyperbolicTool.extendLine &&
        selectedObj is LineObject &&
        selectedObj.lineStyle != LineStyle.fullLine) {
      widget.sceneViewer.extendLine(selectedObj);
      return;
    }
    final group = ToolGroup.forTool(tool);
    setState(() {
      _groupActiveTool[group] = tool;
    });
    widget.sceneViewer.clearActiveMacro();
    widget.sceneViewer.currentTool.value = tool;
    widget.sceneViewer.cancelActiveCreation();
    if (tool != HyperbolicTool.select) {
      widget.sceneViewer.selected = null;
    }
    widget.sceneViewer.updateDefaultNameForCurrentTool();
    widget.sceneViewer.requestRepaintScene();
  }

  Future<void> _openMacroEditor({MacroDefinition? initialMacro}) async {
    await showDialog<bool>(
      context: context,
      builder: (ctx) => MacroEditorDialog(
        fileManager: widget.fileManager,
        settings: widget.settings,
        sceneView: widget.sceneViewer,
        initialMacro: initialMacro,
        onStartRecording: _startRecording,
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _startRecording() async {
    if (_recorderController != null) return;
    if (widget.fileManager.activeTutorial.value != null) {
      widget.fileManager.closeTutorial(keepScene: false);
    }

    StashedSceneState? stashed;
    final hasSceneContent =
        widget.sceneViewer.data.objects.isNotEmpty ||
        widget.fileManager.unsaved.value;

    if (hasSceneContent) {
      final choice = await showStartRecordingSceneDialog(
        context,
        isUnsaved: widget.fileManager.unsaved.value,
      );
      if (!mounted) return;
      switch (choice) {
        case StartRecordingSceneAction.cancel:
          return;
        case StartRecordingSceneAction.save:
          final saved = await widget.fileManager.save();
          if (!saved || !mounted) return;
          break;
        case StartRecordingSceneAction.stash:
          stashed = StashedSceneState(
            sceneJson: jsonEncode(widget.sceneViewer.data.toJson()),
            currentFile: widget.fileManager.current.holder,
            wasUnsaved: widget.fileManager.unsaved.value,
          );
          break;
        case StartRecordingSceneAction.discard:
          break;
      }
    }

    setState(() {
      _recorderController = MacroRecorderController(
        widget.sceneViewer,
        stashedScene: stashed,
      );
    });
    widget.fileManager.unsaved.value = false;
  }

  void _restoreStashedScene(StashedSceneState? stashed) {
    final data = widget.sceneViewer.data;
    if (stashed == null) {
      data.clear();
      data.transform.resetAll();
      widget.sceneViewer.undoManager.clear();
      widget.sceneViewer.selectObject(null);
      widget.fileManager.unsaved.value = false;
      widget.sceneViewer.requestRepaintScene();
      return;
    }

    final restored = SceneData.fromJsonString(stashed.sceneJson);
    final rawJson = jsonDecode(stashed.sceneJson) as Map<String, dynamic>;
    data.clear();
    data.title = restored.title;
    data.description = restored.description;
    data.zoom = restored.zoom;
    if (rawJson.containsKey('transform')) {
      data.transform.loadFromJson(rawJson['transform'] as Map<String, dynamic>);
    } else {
      data.transform.resetAll();
      data.transform.zoom = restored.zoom;
    }
    for (final obj in restored.graph.objects) {
      data.graph.addObject(obj);
    }
    for (final c in restored.graph.constraints) {
      data.graph.addConstraint(c);
    }
    data.graph.evaluateAll();

    widget.sceneViewer.undoManager.clear();
    widget.sceneViewer.selectObject(null);
    if (stashed.currentFile != null) {
      widget.fileManager.current.holder = stashed.currentFile!;
    }
    widget.fileManager.unsaved.value = stashed.wasUnsaved;
    widget.sceneViewer.requestRepaintScene();
  }

  void _cancelRecording() {
    final controller = _recorderController;
    if (controller == null) return;
    final stashed = controller.stashedScene;
    controller.dispose();
    setState(() {
      _recorderController = null;
    });
    _restoreStashedScene(stashed);
  }

  Future<void> _finishRecording() async {
    final controller = _recorderController;
    if (controller == null) return;

    final result = await showDialog<RecordOutputPickerResult?>(
      context: context,
      builder: (ctx) => RecordOutputPickerDialog(controller: controller),
    );
    if (result == null || !mounted) return;

    final markdown = controller.generateMarkdown(
      title: result.title,
      description: result.description,
      outputIds: result.outputIds,
    );
    final generated = MacroDefinition.fromMarkdown(markdown);
    final stashed = controller.stashedScene;

    controller.dispose();
    setState(() {
      _recorderController = null;
    });
    _restoreStashedScene(stashed);

    if (!mounted) return;
    await _openMacroEditor(initialMacro: generated);
  }

  void handleEscape() {
    if (widget.sceneViewer.creationFirstPoint != null) {
      widget.sceneViewer.cancelActiveCreation();
    } else if (widget.sceneViewer.selected != null) {
      widget.sceneViewer.selected = null;
      widget.sceneViewer.requestRepaintScene();
    } else {
      selectTool(HyperbolicTool.select);
    }
  }

  void _setupShortcuts() {
    shortcutManager.clear();
    shortcutManager.add(widget.fileMenu);
    shortcutManager.add(widget.tutorialMenu);
    shortcutManager.add(widget.editMenu);
    shortcutManager.add(viewMenu);
    shortcutManager.add(ToolShortcutMapper(this));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.sceneViewer.ensureToolListener();
    _setupViewMenu();
    _setupGeometryMenu();
    _setupShortcuts();
    _numberSlider = MySlider('', -10.0, 10.0, 0.0);
    _numberSlider.allowAnimate = false;
    _numberSlider.startAnimation = _startAnimation;
    _numberSlider.onEditLimits = (isMax) {
      final numObj = _boundNumber;
      if (numObj != null && mounted) {
        showNumberLimitsDialog(
          context,
          widget.sceneViewer,
          numObj,
          focusMax: isMax,
        );
      }
    };
    _numberSlider.addListener(_onSliderChanged);
    _ticker = createTicker(_onTick);

    _fileListener = widget.fileManager.statusStream().listen((_) {
      if (mounted) setState(() {});
    });
    _settingsListener = widget.settings.statusStream().listen((_) {
      if (mounted) {
        widget.sceneViewer.updateSettings();
        _maybeShowRecentChanges();
        setState(() {});
      }
    });
    widget.sceneViewer.lastMacroError.addListener(_onMacroError);
    KeyboardDetector.init();
    KeyboardDetector.hasKeyboard.addListener(_onKeyboardChanged);
    _maybeShowRecentChanges();
  }

  void _onKeyboardChanged() {
    if (mounted) setState(() {});
  }

  void _maybeShowRecentChanges() {
    if (!widget.settings.shouldShowRecentChanges) return;
    unawaited(widget.settings.markRecentChangesShown());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.push('/changes');
      }
    });
  }

  void _onMacroError() {
    final err = widget.sceneViewer.lastMacroError.value;
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  void didUpdateWidget(AppWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.sceneViewer.ensureToolListener();
    oldWidget.editMenu.disposeMenu();
    widget.fileMenu.isExpanded = oldWidget.fileMenu.isExpanded;
    widget.tutorialMenu.isExpanded = oldWidget.tutorialMenu.isExpanded;
    widget.editMenu.isExpanded = oldWidget.editMenu.isExpanded;
    _setupViewMenu();
    _setupGeometryMenu();
    _setupShortcuts();
  }

  @override
  void reassemble() {
    super.reassemble();
    widget.sceneViewer.ensureToolListener();
    _setupViewMenu();
    _setupGeometryMenu();
    _setupShortcuts();
  }

  bool _updatingSlider = false;

  void _startAnimation() {
    if (!mounted || _ticker.isActive) return;
    _lastTick = null;
    _ticker.start();
  }

  void _stopAnimation() {
    _lastTick = null;
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == null
        ? 0.0
        : (elapsed - _lastTick!).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0.0) return;
    if (!_numberSlider.updateTime(dt) || _numberSlider.speed == 0.0) {
      _stopAnimation();
    }
  }

  void _onSliderChanged() {
    if (_updatingSlider) return;
    _updatingSlider = true;
    try {
      if (_boundNumber != null &&
          !_boundNumber!.locked &&
          (_boundNumber!.displayValue - _numberSlider.value).abs() > 1e-9) {
        final prevVal = _boundNumber!.value;
        final newVal = _boundNumber!.fromDisplayValue(_numberSlider.value);
        final graph = widget.sceneViewer.data.graph;
        final cid = _boundNumber!.constraintId;
        bool handled = false;
        if (cid != null) {
          final c = graph.constraints
              .whereType<CoordinateMeasurementConstraint>()
              .where((cn) => cn.id == cid)
              .firstOrNull;
          if (c != null) {
            final pt = graph.getPoint(c.pointId);
            if (pt != null && !pt.locked) {
              final newPt = c.coordinate == 'x'
                  ? HyperbolicPoint(newVal, pt.point.y)
                  : c.coordinate == 'y'
                  ? HyperbolicPoint(pt.point.x, newVal)
                  : pt.point;
              if (newPt.magnitudeSquared < 1.0) {
                graph.dragPoint(c.pointId, newPt);
              }
            }
            handled = true;
          }
        }
        if (!handled) {
          graph.setNumberValue(_boundNumber!.id, newVal);
        }
        if (_numberSlider.speed != 0.0 &&
            ((_boundNumber!.value - newVal).abs() > 1e-4 ||
                (_boundNumber!.value - prevVal).abs() < 1e-9)) {
          _numberSlider.setSpeed(0.0);
          _stopAnimation();
        }
        if ((_numberSlider.value - _boundNumber!.displayValue).abs() > 1e-6) {
          _numberSlider.value = _boundNumber!.displayValue;
        }
        widget.fileManager.maybeChange();
        widget.sceneViewer.requestRepaintScene();
      }
    } finally {
      _updatingSlider = false;
    }
  }

  void _syncSliderWithSelection() {
    _updatingSlider = true;
    try {
      final sel = widget.sceneViewer.selected;
      if (sel != _boundNumber || (sel is NumberObject && sel.locked)) {
        _numberSlider.setSpeed(0.0);
        _stopAnimation();
      }
      if (sel is NumberObject) {
        _boundNumber = sel;
        _numberSlider.name = sel.name;
        _numberSlider.min = sel.displayMin;
        _numberSlider.max = sel.displayMax;
        _numberSlider.value = sel.displayValue;
        _numberSlider.allowAnimate = !sel.locked;
        final stickyTargets = <double>[];
        final tutorial = widget.fileManager.activeTutorial.value;
        final step = tutorial?.currentStep;
        if (step != null) {
          for (final d in step.directives) {
            if (d is SliderDirective &&
                (d.targetName == sel.name || d.targetName == sel.id)) {
              stickyTargets.add(
                sel.unit == NumberUnit.angleDegrees
                    ? d.targetValue * 180.0 / 3.141592653589793
                    : d.targetValue,
              );
            }
          }
        }
        _numberSlider.setSticky(stickyTargets, notify: false);
      } else {
        _boundNumber = null;
        _numberSlider.name = '';
        _numberSlider.value = 0.0;
        _numberSlider.allowAnimate = false;
        _numberSlider.setSticky(const [], notify: false);
      }
    } finally {
      _updatingSlider = false;
    }
  }

  void switchGeometry(GeometryKind target) {
    final scene = widget.sceneViewer;
    final previous = scene.data.geometry;
    widget.fileManager.defaultGeometry = target;
    widget.fileManager.syncAddressBar(geometry: target);
    if (previous == target) return;

    // Convert free points via the common tangent-plane bridge at the origin.
    // Derived objects (including intersections) re-evaluate under the new
    // geometry; impossible intersections remain hidden rather than deleted.
    for (final obj in scene.data.objects.whereType<PointObject>()) {
      final cid = obj.constraintId;
      final isFree =
          cid == null ||
          scene.data.graph.constraints.any(
            (c) => c.id == cid && c is FreePointConstraint,
          );
      if (isFree) {
        if (target == GeometryKind.spherical) {
          final sp = previous == GeometryKind.spherical
              ? obj.effectiveSpherePoint
              : EuclideanGeometry.convertToSphere(obj.point, from: previous);
          obj.setSpherePoint(sp);
        } else if (previous == GeometryKind.spherical) {
          obj.point = EuclideanGeometry.convertFromSphere(
            obj.effectiveSpherePoint,
            to: target,
          );
          obj.spherePoint = null;
        } else {
          obj.point = EuclideanGeometry.convertPoint(
            obj.point,
            from: previous,
            to: target,
          );
          obj.spherePoint = null;
        }
      }
    }

    scene.data.geometry = target;

    if (!target.hasMobiusMove &&
        scene.currentTool.value == HyperbolicTool.moveDisk) {
      scene.currentTool.value = HyperbolicTool.panZoom;
    }

    scene.data.graph.evaluateAll();
    scene.transform.resetAll();
    widget.fileManager.maybeChange();
    _setupGeometryMenu();
    scene.requestRepaintScene();
    if (mounted) setState(() {});
  }

  void _setupGeometryMenu() {
    final current = widget.sceneViewer.data.geometry;
    String labelFor(GeometryKind kind) =>
        kind == current ? '${kind.displayName} (active)' : kind.displayName;
    geometryMenu.items = [
      MyMenuItem(
        labelFor(GeometryKind.euclidean),
        callback: () => switchGeometry(GeometryKind.euclidean),
      ),
      MyMenuItem(
        labelFor(GeometryKind.spherical),
        callback: () => switchGeometry(GeometryKind.spherical),
      ),
      MyMenuItem(
        labelFor(GeometryKind.hyperbolic),
        callback: () => switchGeometry(GeometryKind.hyperbolic),
      ),
    ];
  }

  void _setupViewMenu() {
    viewMenu.items = [
      MyMenuItem(
        'Reset View',
        callback: () {
          widget.sceneViewer.transform.resetView();
          widget.sceneViewer.requestRepaintScene();
        },
      ),
      MyMenuItem(
        'Reset Möbius Translation',
        callback: () {
          widget.sceneViewer.transform.resetAll();
          widget.sceneViewer.requestRepaintScene();
        },
      ),
      MyMenuItem(
        'Toggle Axes',
        callback: () {
          widget.sceneViewer.showAxes.value =
              !widget.sceneViewer.showAxes.value;
          widget.sceneViewer.requestRepaintScene();
        },
      ),
    ];
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_ticker.isActive) {
        _resumeTickerOnForeground = true;
        _stopAnimation();
      }
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } else if (state == AppLifecycleState.resumed) {
      if (_resumeTickerOnForeground) {
        _resumeTickerOnForeground = false;
        if (_numberSlider.speed != 0.0) {
          _startAnimation();
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    KeyboardDetector.hasKeyboard.removeListener(_onKeyboardChanged);
    widget.sceneViewer.lastMacroError.removeListener(_onMacroError);
    _recorderController?.dispose();
    _ticker.dispose();
    widget.editMenu.disposeMenu();
    _numberSlider.removeListener(_onSliderChanged);
    _numberSlider.dispose();
    _fileListener.cancel();
    _settingsListener.cancel();
    super.dispose();
  }

  bool _isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 840;

  @override
  Widget build(BuildContext context) {
    widget.fileManager.setContext('AppWidget', context);
    final isNarrow = _isNarrow(context);
    Widget content = PopScope(
      canPop: !widget.fileManager.unsaved.value,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final saved = await widget.fileManager.checkSave(context);
        if (saved && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(isNarrow: isNarrow),
        drawer: Builder(builder: (BuildContext c) => makeMenuDrawer(c)),
        body: Column(
          children: [
            if (isNarrow) _buildCombinedToolbar(),
            Expanded(child: _buildSplitLayout()),
          ],
        ),
      ),
    );
    return shortcutManager.build(
      context,
      FocusScope(
        autofocus: true,
        child: Focus(autofocus: true, child: content),
      ),
    );
  }

  Widget _sceneTitle() {
    final currentTitle = widget.sceneViewer.data.title.isNotEmpty
        ? widget.sceneViewer.data.title
        : widget.fileManager.current.holder.title;
    return TapToEditText('Title', currentTitle, widget.undoManager, (value) {
      if (currentTitle != value) {
        widget.undoManager.add(
          Change<String>('Title', currentTitle, value, (v) {
            setState(() {
              widget.sceneViewer.data.title = v;
              widget.fileManager.current.holder.title = v;
              widget.fileManager.unsaved.value = widget.undoManager.isUnsaved;
            });
          }),
        );
      }
    }, key: const ValueKey('title_text_view'));
  }

  PreferredSizeWidget _buildAppBar({required bool isNarrow}) {
    return AppBar(
      toolbarHeight: 40.0,
      leading: Builder(
        builder: (BuildContext context) {
          return IconButton(
            key: const ValueKey('drawer-menu-btn'),
            icon: const Icon(Icons.menu),
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          );
        },
      ),
      titleSpacing: 0.0,
      title: isNarrow ? _sceneTitle() : _buildWideTitleAndToolbar(),
      actions: [
        _wrapTutorialHighlight(
          'button.objects',
          IconButton(
            key: const ValueKey('objects_list_btn'),
            icon: const Icon(Icons.list_alt, size: 20.0),
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            constraints: const BoxConstraints(),
            tooltip: context.l10n.objectsTitle,
            onPressed: () => showObjectsListDialog(context, widget.sceneViewer),
          ),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.help_outline, size: 20.0),
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          constraints: const BoxConstraints(),
          tooltip: context.l10n.helpAndGuidesTooltip,
          onSelected: (String route) => context.push(route),
          itemBuilder: (BuildContext context) {
            final pages = HelpScreen.userHelpPages(context.l10n);
            final guidePages = pages.where((p) => !p.isLegal);
            final legalPages = pages.where((p) => p.isLegal);
            return <PopupMenuEntry<String>>[
              for (final page in guidePages)
                PopupMenuItem<String>(
                  value: page.route,
                  child: Text(
                    page.filename == 'about.html'
                        ? '${page.title} v${widget.settings.fullVersion}'
                        : page.title,
                  ),
                ),
              const PopupMenuDivider(),
              for (final page in legalPages)
                PopupMenuItem<String>(
                  value: page.route,
                  child: Text(page.title),
                ),
              if (Settings.kDebugEnabled && Settings.debugEnabled) ...[
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: '/help?page=dev/README.html',
                  child: Text(context.l10n.helpDeveloperDocs),
                ),
              ],
            ];
          },
        ),
        const SizedBox(width: 8.0),
      ],
    );
  }

  Drawer makeMenuDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Row(
              children: [
                IconButton(
                  key: const ValueKey('closeDrawerButton'),
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.menuCloseMenu,
                  onPressed: () => Scaffold.of(context).closeDrawer(),
                ),
                Expanded(
                  child: Text(
                    widget.sceneViewer.data.title.isNotEmpty
                        ? widget.sceneViewer.data.title
                        : widget.fileManager.current.holder.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(context.l10n.settingsTitle),
              onTap: () {
                Scaffold.of(context).closeDrawer();
                context.push('/settings');
              },
            ),
            LanguageMenuButton(
              buttonKey: const ValueKey('language-switcher-btn'),
              child: ListTile(
                leading: const Icon(Icons.language_rounded),
                title: Text(context.l10n.switchLanguageTooltip),
              ),
            ),
            const Divider(),
            widget.tutorialMenu.buildDrawerList(context),
            widget.fileMenu.buildDrawerList(context),
            widget.editMenu.buildDrawerList(context),
            viewMenu.buildDrawerList(context),
            () {
              final current = widget.sceneViewer.data.geometry;
              final l10n = context.l10n;
              String nameFor(GeometryKind kind) => switch (kind) {
                GeometryKind.euclidean => l10n.geometryEuclidean,
                GeometryKind.spherical => l10n.geometrySpherical,
                GeometryKind.hyperbolic => l10n.geometryHyperbolic,
              };
              String labelFor(GeometryKind kind) => kind == current
                  ? l10n.geometryActiveLabel(nameFor(kind))
                  : nameFor(kind);
              String tipFor(GeometryKind kind) => switch (kind) {
                GeometryKind.euclidean =>
                  'Euclidean - traditional geometry with all five postulates',
                GeometryKind.spherical =>
                  'Spherical - because who needs parallel lines?',
                GeometryKind.hyperbolic =>
                  'Hyperbolic - because sometimes you want lots of parallel lines',
              };
              final localizedGeometryMenu = MyMenu(l10n.geometryMenu)
                ..items = [
                  MyMenuItem(
                    labelFor(GeometryKind.euclidean),
                    tip: tipFor(GeometryKind.euclidean),
                    callback: () => switchGeometry(GeometryKind.euclidean),
                  ),
                  MyMenuItem(
                    labelFor(GeometryKind.spherical),
                    tip: tipFor(GeometryKind.spherical),
                    callback: () => switchGeometry(GeometryKind.spherical),
                  ),
                  MyMenuItem(
                    labelFor(GeometryKind.hyperbolic),
                    tip: tipFor(GeometryKind.hyperbolic),
                    callback: () => switchGeometry(GeometryKind.hyperbolic),
                  ),
                ];
              return localizedGeometryMenu.buildDrawerList(context);
            }(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(context.l10n.aboutHyperbolic),
              onTap: () {
                Scaffold.of(context).closeDrawer();
                context.push('/about');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(context.l10n.helpAndDocs),
              onTap: () {
                Scaffold.of(context).closeDrawer();
                context.push('/help?page=overview.html');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObjectNameEditor(SceneObject? obj) {
    widget.sceneViewer.ensureToolListener();
    if (obj != null) {
      return _wrapTutorialHighlight(
        'edit.name',
        TapToEditText(
          '${obj.id}_name',
          obj.name.isEmpty ? '(unnamed)' : obj.name,
          widget.undoManager,
          (newName) {
            if (obj.name != newName) {
              final oldName = obj.name;
              widget.undoManager.add(
                Change<String>('Rename $oldName', oldName, newName, (v) {
                  obj.name = v;
                  widget.fileManager.maybeChange();
                  widget.sceneViewer.requestRepaintScene();
                }),
              );
            }
          },
          key: ValueKey('${obj.id}_name'),
        ),
      );
    }
    if (widget.sceneViewer.currentTool.value.defaultNamePrefix != null) {
      return TapToEditText(
        'next_object_name',
        widget.sceneViewer.currentName.value,
        widget.undoManager,
        (newName) {
          final trimmed = newName.trim();
          if (trimmed.isNotEmpty) {
            widget.sceneViewer.currentName.value = trimmed;
          }
        },
        key: const ValueKey('next_object_name'),
      );
    }
    return TapToEditText(
      'object_name',
      '-none-',
      widget.undoManager,
      (_) {},
      key: const ValueKey('object_name'),
    );
  }

  Widget _buildObjectActionButtons(SceneObject? obj) {
    final colors = SceneView.colorList.value;
    final activeColorIndex =
        (obj != null ? obj.color : widget.sceneViewer.currentColorIndex.value) %
        colors.length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MenuAnchor(
          key: const ValueKey('Color-Chooser'),
          builder: (context, controller, child) {
            return IconButton(
              tooltip: 'Color',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
              icon: Icon(Icons.palette, color: colors[activeColorIndex]),
            );
          },
          menuChildren: [
            if (obj != null &&
                activeColorIndex !=
                    (widget.sceneViewer.currentColorIndex.value %
                        colors.length))
              MenuItemButton(
                key: const ValueKey('Color-Chooser-match'),
                leadingIcon: Icon(
                  Icons.colorize,
                  color: colors[activeColorIndex],
                ),
                onPressed: () {
                  widget.sceneViewer.currentColorIndex.value = activeColorIndex;
                  widget.sceneViewer.requestRepaintScene();
                },
                child: Text(context.l10n.useForNewObjects),
              ),
            for (int i = 0; i < colors.length; i++)
              MenuItemButton(
                key: ValueKey('Color-Chooser-$i'),
                onPressed: () {
                  if (obj != null) {
                    if (obj.color != i) {
                      final oldCol = obj.color;
                      widget.undoManager.add(
                        Change<int>('Color ${obj.name}', oldCol, i, (v) {
                          obj.color = v;
                          widget.fileManager.maybeChange();
                          widget.sceneViewer.requestRepaintScene();
                        }),
                      );
                      obj.color = i;
                      widget.fileManager.maybeChange();
                      widget.sceneViewer.requestRepaintScene();
                    }
                  }
                  widget.sceneViewer.currentColorIndex.value = i;
                  widget.sceneViewer.requestRepaintScene();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.palette, color: colors[i]),
                    if (i == activeColorIndex) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check, size: 16),
                    ],
                  ],
                ),
              ),
          ],
        ),
        if (obj is LineObject && obj.lineStyle != LineStyle.fullLine)
          IconButton(
            key: const ValueKey('extend_line_btn'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.open_in_full, size: 20.0),
            tooltip: 'Extend to Line (E)',
            onPressed: () => widget.sceneViewer.extendLine(obj),
          ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(
            obj != null && obj.locked ? Icons.lock : Icons.lock_open,
            size: 20.0,
            color: obj != null && obj.locked
                ? Theme.of(context).colorScheme.error
                : null,
          ),
          tooltip: obj != null
              ? (obj.locked
                    ? context.l10n.unlockTooltip
                    : context.l10n.lockTooltip)
              : context.l10n.lockTooltip,
          onPressed: obj != null ? widget.sceneViewer.toggleLockSelected : null,
        ),
        IconButton(
          key: const ValueKey('toolbar_hide_btn'),
          visualDensity: VisualDensity.compact,
          icon: Icon(
            obj != null && !obj.visible
                ? Icons.visibility_off
                : Icons.visibility,
            size: 20.0,
          ),
          tooltip: obj != null && !obj.visible ? 'Show' : 'Hide',
          onPressed: obj != null
              ? widget.sceneViewer.toggleVisibilitySelected
              : null,
        ),
        if (!KeyboardDetector.hasKeyboard.value) ...[
          IconButton(
            key: const ValueKey('toolbar_undo_btn'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.undo, size: 20.0),
            tooltip: 'Undo',
            onPressed: widget.undoManager.canUndo
                ? widget.undoManager.undo
                : null,
          ),
          IconButton(
            key: const ValueKey('toolbar_redo_btn'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.redo, size: 20.0),
            tooltip: 'Redo',
            onPressed: widget.undoManager.canRedo
                ? widget.undoManager.redo
                : null,
          ),
          IconButton(
            key: const ValueKey('toolbar_delete_btn'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.delete_outline, size: 20.0),
            tooltip: 'Delete',
            onPressed: obj != null ? widget.sceneViewer.deleteSelected : null,
          ),
        ],
      ],
    );
  }

  Widget _buildEditControls(SceneObject? obj) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildObjectNameEditor(obj),
        const SizedBox(width: 4.0),
        _buildObjectActionButtons(obj),
      ],
    );
  }

  Widget _wrapTutorialHighlight(
    String highlightId,
    Widget child, {
    bool foreground = false,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(8.0)),
  }) {
    return ValueListenableBuilder<TutorialController?>(
      valueListenable: widget.fileManager.activeTutorial,
      builder: (context, controller, _) {
        if (controller == null) return child;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return TutorialHighlight(
              highlightId: highlightId,
              activeHighlightId: controller.currentHighlightId,
              foreground: foreground,
              borderRadius: borderRadius,
              child: child,
            );
          },
        );
      },
    );
  }

  Widget _wrapToolGroupMenuHighlight(
    ToolGroup group,
    HyperbolicTool currentGroupTool,
    Widget child,
  ) {
    return ValueListenableBuilder<TutorialController?>(
      valueListenable: widget.fileManager.activeTutorial,
      builder: (context, controller, _) {
        if (controller == null) return child;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final activeId = controller.currentHighlightId;
            final matchesOtherTool =
                activeId != null &&
                group.tools.any(
                  (t) => t != currentGroupTool && 'tool.${t.name}' == activeId,
                );
            return TutorialHighlight(
              highlightId: matchesOtherTool
                  ? activeId
                  : 'tool_group_menu.${group.name}',
              activeHighlightId: activeId,
              child: child,
            );
          },
        );
      },
    );
  }

  List<HyperbolicTool> _visibleToolsForGroup(ToolGroup group) {
    final geometry = widget.sceneViewer.data.geometry;
    return [
      for (final tool in group.tools)
        if (tool != HyperbolicTool.moveDisk || geometry.hasMobiusMove) tool,
    ];
  }

  String _toolLabel(BuildContext context, HyperbolicTool tool) {
    final geometry = widget.sceneViewer.data.geometry;
    if (geometry == GeometryKind.spherical) {
      if (tool == HyperbolicTool.panZoom) return geometry.panZoomLabel;
      if (tool == HyperbolicTool.measureCoordinateX) {
        return geometry.coordXLabel;
      }
      if (tool == HyperbolicTool.measureCoordinateY) {
        return geometry.coordYLabel;
      }
    }
    return tool.localizedLabel(context.l10n);
  }

  Widget _buildToolGroupButton(ToolGroup group, HyperbolicTool activeTool) {
    final visibleTools = _visibleToolsForGroup(group);
    HyperbolicTool currentGroupTool =
        _groupActiveTool[group] ?? visibleTools.first;
    if (!visibleTools.contains(currentGroupTool)) {
      currentGroupTool = visibleTools.first;
    }
    if (!widget.sceneViewer.isToolUnlocked(currentGroupTool)) {
      final firstUnlocked = visibleTools
          .where(widget.sceneViewer.isToolUnlocked)
          .firstOrNull;
      if (firstUnlocked != null) {
        currentGroupTool = firstUnlocked;
      }
    }
    final activeMacro = group == ToolGroup.construct
        ? widget.sceneViewer.activeMacro
        : null;
    final isChipUnlocked =
        activeMacro != null ||
        widget.sceneViewer.isToolUnlocked(currentGroupTool);
    final isGroupActive =
        activeMacro != null ||
        (widget.sceneViewer.activeMacro == null &&
            visibleTools.contains(activeTool));
    final groupLabel = group.localizedLabel(context.l10n);
    final currentLabel = _toolLabel(context, currentGroupTool);
    final baseTooltip = activeMacro != null
        ? activeMacro.name
        : (currentGroupTool.shortcutKey != null
              ? '$currentLabel (${currentGroupTool.shortcutKey})'
              : currentLabel);

    final menuKey = _groupMenuKeys[group];

    return Container(
      decoration: BoxDecoration(
        color: isGroupActive
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
            : null,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: isGroupActive
              ? Theme.of(context).colorScheme.primary.withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _wrapTutorialHighlight(
            'tool.${currentGroupTool.name}',
            ChoiceChip(
              key: ValueKey('tool_chip_${group.name}'),
              tooltip: isChipUnlocked
                  ? baseTooltip
                  : '$baseTooltip (Complete tutorial to unlock)',
              avatar: isGroupActive
                  ? Icon(
                      activeMacro != null
                          ? Icons.auto_fix_high
                          : currentGroupTool.icon,
                      size: 16.0,
                    )
                  : null,
              label: isGroupActive
                  ? Text(
                      activeMacro != null ? activeMacro.name : currentLabel,
                      style: const TextStyle(fontSize: 12.0),
                    )
                  : Icon(
                      currentGroupTool.icon,
                      size: 16.0,
                      semanticLabel: currentLabel,
                    ),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              labelPadding: isGroupActive
                  ? const EdgeInsets.only(right: 4.0)
                  : EdgeInsets.zero,
              selected: activeMacro != null || activeTool == currentGroupTool,
              onSelected: isChipUnlocked
                  ? (selected) {
                      if (activeMacro != null ||
                          (activeTool == currentGroupTool &&
                              visibleTools.length > 1)) {
                        menuKey?.currentState?.showButtonMenu();
                      } else {
                        selectTool(currentGroupTool);
                      }
                    }
                  : null,
            ),
          ),
          if (visibleTools.length > 1)
            _wrapToolGroupMenuHighlight(
              group,
              currentGroupTool,
              KeyedSubtree(
                key: ValueKey('tool_group_menu_${group.name}'),
                child: PopupMenuButton<Object>(
                  key: menuKey,
                  icon: const Icon(Icons.arrow_drop_down, size: 16.0),
                  tooltip: context.l10n.toolGroupOptionsTooltip(groupLabel),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 18.0,
                    minHeight: 28.0,
                  ),
                  style: IconButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(18.0, 28.0),
                  ),
                  onSelected: (value) {
                    if (value == 'reset_view') {
                      widget.sceneViewer.transform.resetAll();
                      widget.sceneViewer.requestRepaintScene();
                    } else if (value == 'edit_macros') {
                      _openMacroEditor();
                    } else if (value == 'record_macro_tutorial') {
                      _startRecording();
                    } else if (value is MacroDefinition) {
                      setState(() {
                        widget.sceneViewer.selectMacro(value);
                      });
                    } else if (value is HyperbolicTool) {
                      selectTool(value);
                    }
                  },
                  itemBuilder: (context) {
                    return [
                      for (final tool in visibleTools)
                        PopupMenuItem<Object>(
                          value: tool,
                          enabled: widget.sceneViewer.isToolUnlocked(tool),
                          child: _wrapTutorialHighlight(
                            'tool.${tool.name}',
                            Row(
                              children: [
                                Icon(
                                  tool.icon,
                                  size: 18.0,
                                  color: activeTool == tool
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                                const SizedBox(width: 8.0),
                                Flexible(
                                  child: Text(
                                    tool.shortcutKey != null
                                        ? '${_toolLabel(context, tool)} (${tool.shortcutKey})'
                                        : _toolLabel(context, tool),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: activeTool == tool
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: activeTool == tool
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : null,
                                    ),
                                  ),
                                ),
                                if (!widget.sceneViewer.isToolUnlocked(
                                  tool,
                                )) ...[
                                  const SizedBox(width: 6.0),
                                  const Icon(Icons.lock_outline, size: 14.0),
                                ],
                              ],
                            ),
                          ),
                        ),
                      if (group == ToolGroup.navigate) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem<Object>(
                          value: 'reset_view',
                          child: Row(
                            children: [
                              const Icon(Icons.restart_alt, size: 18.0),
                              const SizedBox(width: 8.0),
                              Flexible(
                                child: Text(
                                  context.l10n.resetViewTooltip,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (group == ToolGroup.construct) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem<Object>(
                          value: 'edit_macros',
                          child: Row(
                            children: [
                              const Icon(Icons.edit_note, size: 18.0),
                              const SizedBox(width: 8.0),
                              Flexible(
                                child: Text(
                                  context.l10n.manageMacrosMenuItem,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem<Object>(
                          value: 'record_macro_tutorial',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.fiber_manual_record_outlined,
                                size: 18.0,
                              ),
                              const SizedBox(width: 8.0),
                              Flexible(
                                child: Text(
                                  context.l10n.recordMacroTutorialMenuItem,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.settings.activeMacros.isNotEmpty)
                          const PopupMenuDivider(),
                        for (final macro in widget.settings.activeMacros.where((
                          m,
                        ) {
                          final g = widget.sceneViewer.data.geometry;
                          if (m.id == 'builtin_limiting_parallel' &&
                              !g.supportsLimitingParallel) {
                            return false;
                          }
                          if (m.id == 'builtin_common_perpendicular' &&
                              !g.supportsCommonPerpendicular) {
                            return false;
                          }
                          return true;
                        }))
                          PopupMenuItem<Object>(
                            value: macro,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_fix_high,
                                  size: 18.0,
                                  color:
                                      widget.sceneViewer.activeMacro?.id ==
                                          macro.id
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                                const SizedBox(width: 8.0),
                                Flexible(
                                  child: Text(
                                    macro.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight:
                                          widget.sceneViewer.activeMacro?.id ==
                                              macro.id
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color:
                                          widget.sceneViewer.activeMacro?.id ==
                                              macro.id
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ];
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolGroupsRow(HyperbolicTool activeTool) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final group in ToolGroup.canvasGroups) ...[
          _buildToolGroupButton(group, activeTool),
          const SizedBox(width: 4.0),
        ],
        const SizedBox(width: 4.0),
        const SizedBox(
          height: 24.0,
          child: VerticalDivider(width: 1.0, thickness: 1.0),
        ),
      ],
    );
  }

  Widget _buildWideTitleAndToolbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedBuilder(
          animation: Listenable.merge([
            widget.sceneViewer.repaintCounter,
            widget.sceneViewer.currentTool,
            widget.sceneViewer.currentColorIndex,
            widget.sceneViewer.currentName,
          ]),
          builder: (context, _) {
            final activeTool = widget.sceneViewer.currentTool.value;
            final activeGroup = ToolGroup.forTool(activeTool);
            _groupActiveTool[activeGroup] = activeTool;
            final obj = widget.sceneViewer.selected;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _SharedToolbarRow(
                viewportWidth: constraints.maxWidth,
                children: [
                  _sceneTitle(),
                  _buildToolGroupsRow(activeTool),
                  _buildObjectNameEditor(obj),
                  _buildObjectActionButtons(obj),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildToolbarStrip() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.sceneViewer.repaintCounter,
        widget.sceneViewer.currentTool,
        widget.sceneViewer.currentColorIndex,
        widget.sceneViewer.currentName,
      ]),
      builder: (context, _) {
        final activeTool = widget.sceneViewer.currentTool.value;
        final activeGroup = ToolGroup.forTool(activeTool);
        _groupActiveTool[activeGroup] = activeTool;
        final obj = widget.sceneViewer.selected;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildToolGroupsRow(activeTool),
              const SizedBox(width: 8.0),
              _buildEditControls(obj),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCombinedToolbar() {
    return Container(
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.3),
          ),
        ),
      ),
      child: _buildToolbarStrip(),
    );
  }

  Widget _buildSplitLayout() {
    final media = MediaQuery.of(context);
    final isLandscape = media.size.width > media.size.height;

    return SplitterWidget(
      direction: isLandscape ? Axis.horizontal : Axis.vertical,
      top: (context) => _buildCanvasWithSlider(),
      bottom: (context) => NumberPanel(scene: widget.sceneViewer),
      setter: (size) {},
      initialSize: isLandscape ? 300.0 : 200.0,
      background: Theme.of(context).colorScheme.surface,
      outline: Theme.of(context).dividerColor.withOpacity(0.4),
    );
  }

  Widget _buildCanvasWithSlider() {
    return Column(
      children: [
        Expanded(child: _buildCanvas()),
        _buildBottomSlider(),
      ],
    );
  }

  Widget _buildBottomSlider() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.sceneViewer.repaintCounter,
        widget.sceneViewer.currentTool,
      ]),
      builder: (context, _) {
        _syncSliderWithSelection();
        final isEnabled = _boundNumber != null && !_boundNumber!.locked;
        final prompt =
            widget.sceneViewer.localizedPrompt(context.l10n) ??
            widget.sceneViewer.currentPrompt;
        final activeTool = widget.sceneViewer.currentTool.value;

        final sliderContainer = Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surfaceVariant.withOpacity(0.35),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor.withOpacity(0.3),
              ),
            ),
          ),
          child: Opacity(
            opacity: isEnabled ? 1.0 : 0.45,
            child: IgnorePointer(
              ignoring: !isEnabled || prompt != null,
              child: _boundNumber != null
                  ? _wrapTutorialHighlight(
                      'slider.${_boundNumber!.name}',
                      MySlider.buildTable(
                        context,
                        [_numberSlider],
                        highlightId:
                            widget
                                    .fileManager
                                    .activeTutorial
                                    .value
                                    ?.currentHighlightId ==
                                'slider.${_boundNumber!.name}'
                            ? 'slider.${_boundNumber!.name}'
                            : null,
                      ),
                    )
                  : MySlider.buildTable(context, [_numberSlider]),
            ),
          ),
        );

        if (prompt == null) {
          return sliderContainer;
        }

        return Stack(
          children: [
            Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: sliderContainer,
            ),
            Positioned.fill(
              child: Container(
                key: const ValueKey('constructor_prompt_banner'),
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                    ),
                  ),
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Icon(
                      activeTool.icon,
                      size: 18.0,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      activeTool.localizedLabel(context.l10n),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      ' — ',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        prompt,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSecondaryContainer,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (activeTool == HyperbolicTool.sumNumbers &&
                        widget.sceneViewer.creationSelectedIds.length >= 2)
                      _wrapTutorialHighlight(
                        'prompt.done',
                        Padding(
                          padding: const EdgeInsets.only(right: 4.0),
                          child: FilledButton.icon(
                            key: const ValueKey('constructor_done_button'),
                            onPressed: widget.sceneViewer.finishSumCreation,
                            icon: const Icon(Icons.check, size: 16.0),
                            label: Text(
                              context.l10n.done,
                              style: const TextStyle(fontSize: 12.0),
                            ),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (widget.sceneViewer.creationFirstObjId != null ||
                        widget.sceneViewer.creationSelectedIds.isNotEmpty)
                      TextButton.icon(
                        onPressed: widget.sceneViewer.cancelActiveCreation,
                        icon: const Icon(Icons.cancel_outlined, size: 16.0),
                        label: Text(
                          context.l10n.cancel,
                          style: const TextStyle(fontSize: 12.0),
                        ),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCanvas() {
    return ValueListenableBuilder<TutorialController?>(
      valueListenable: widget.fileManager.activeTutorial,
      builder: (context, controller, _) {
        Widget canvasWidget = AnimatedBuilder(
          animation: widget.sceneViewer.repaintCounter,
          builder: (context, child) {
            final objects = widget.sceneViewer.data.objects;
            final pointCount = objects
                .whereType<PointObject>()
                .where((o) => o.visible)
                .length;
            final lineCount = objects
                .whereType<LineObject>()
                .where((o) => o.visible)
                .length;
            final circleCount = objects
                .whereType<CircleObject>()
                .where((o) => o.visible)
                .length;
            final l10n = context.l10n;
            return Semantics(
              label: l10n.poincareCanvasLabel,
              value: l10n.poincareCanvasValue(
                pointCount,
                lineCount,
                circleCount,
              ),
              image: true,
              child: MouseRegion(
                onExit: (_) => widget.sceneViewer.onPointerLeave(),
                child: Listener(
                  key: const ValueKey('poincare_canvas'),
                  onPointerDown: widget.sceneViewer.onPointerDown,
                  onPointerMove: widget.sceneViewer.onPointerMove,
                  onPointerUp: widget.sceneViewer.onPointerUp,
                  onPointerCancel: widget.sceneViewer.onPointerCancel,
                  onPointerSignal: widget.sceneViewer.onPointerSignal,
                  onPointerPanZoomStart:
                      widget.sceneViewer.onPointerPanZoomStart,
                  onPointerPanZoomUpdate:
                      widget.sceneViewer.onPointerPanZoomUpdate,
                  onPointerPanZoomEnd: widget.sceneViewer.onPointerPanZoomEnd,
                  child: CustomPaint(
                    key: const ValueKey('disk_painter'),
                    painter: DiskPainter(
                      widget.sceneViewer,
                      repaint: widget.sceneViewer.repaintCounter,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            );
          },
        );

        if (controller != null) {
          canvasWidget = TutorialCanvasOverlay(
            scene: widget.sceneViewer,
            controller: controller,
            child: canvasWidget,
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxCardWidth = (constraints.maxWidth - 32).clamp(
              180.0,
              360.0,
            );
            final maxCardHeight = math.max(180.0, constraints.maxHeight - 32);
            return Stack(
              children: [
                Positioned.fill(child: canvasWidget),
                if (controller == null &&
                    widget.settings.shouldShowTutorialHint &&
                    widget.sceneViewer.data.objects.isEmpty &&
                    widget.fileManager.builtInTutorials.isNotEmpty)
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: FilledButton.tonalIcon(
                        key: const ValueKey('start-tutorial-hint-btn'),
                        icon: const Icon(Icons.school_outlined, size: 18),
                        label: const Text('Start Tutorial 1'),
                        onPressed: () {
                          widget.fileManager.loadFile(
                            widget.fileManager.builtInTutorials.first,
                          );
                        },
                      ),
                    ),
                  ),
                if (controller != null)
                  Positioned(
                    top: (16 + _tutorialCardOffset.dy).clamp(
                      0.0,
                      math.max(0.0, constraints.maxHeight - 60),
                    ),
                    right: (16 - _tutorialCardOffset.dx).clamp(
                      0.0,
                      math.max(0.0, constraints.maxWidth - 60),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxCardWidth,
                        maxHeight: maxCardHeight,
                      ),
                      child: TutorialCard(
                        controller: controller,
                        onDragDelta: (delta) {
                          setState(() {
                            _tutorialCardOffset += delta;
                          });
                        },
                        onClose: () {
                          _tutorialCardOffset = Offset.zero;
                          widget.fileManager.closeTutorial(keepScene: false);
                        },
                        onFinish: () {
                          _tutorialCardOffset = Offset.zero;
                          widget.fileManager.finishTutorial();
                        },
                      ),
                    ),
                  )
                else if (_recorderController != null)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxCardWidth,
                        maxHeight: maxCardHeight,
                      ),
                      child: MacroRecorderCard(
                        controller: _recorderController!,
                        onCancel: _cancelRecording,
                        onFinish: _finishRecording,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ToolIntent extends Intent {
  final HyperbolicTool tool;
  const _ToolIntent(this.tool);
}

class _EscapeIntent extends Intent {
  const _EscapeIntent();
}

class _LockIntent extends Intent {
  const _LockIntent();
}

class _DeleteIntent extends Intent {
  const _DeleteIntent();
}

class _ResetViewIntent extends Intent {
  const _ResetViewIntent();
}

class _NonEditingCallbackAction<T extends Intent> extends CallbackAction<T> {
  final AppWidgetState appState;
  _NonEditingCallbackAction(this.appState, {required super.onInvoke});

  @override
  bool isEnabled(T intent) => !appState.isEditingText;
}

class ToolShortcutMapper implements ShortcutMapper {
  final AppWidgetState appState;
  ToolShortcutMapper(this.appState);

  @override
  void register(
    Map<Type, Action<Intent>> actionMap,
    Map<ShortcutActivator, Intent> shortcutMap,
  ) {
    actionMap[_ToolIntent] = _NonEditingCallbackAction<_ToolIntent>(
      appState,
      onInvoke: (intent) {
        appState.selectTool(intent.tool);
        return null;
      },
    );
    actionMap[_EscapeIntent] = _NonEditingCallbackAction<_EscapeIntent>(
      appState,
      onInvoke: (intent) {
        appState.handleEscape();
        return null;
      },
    );
    actionMap[_LockIntent] = _NonEditingCallbackAction<_LockIntent>(
      appState,
      onInvoke: (intent) {
        appState.widget.sceneViewer.toggleLockSelected();
        return null;
      },
    );
    actionMap[_DeleteIntent] = _NonEditingCallbackAction<_DeleteIntent>(
      appState,
      onInvoke: (intent) {
        appState.widget.sceneViewer.deleteSelected();
        return null;
      },
    );
    actionMap[_ResetViewIntent] = _NonEditingCallbackAction<_ResetViewIntent>(
      appState,
      onInvoke: (intent) {
        appState.widget.sceneViewer.transform.resetAll();
        appState.widget.sceneViewer.requestRepaintScene();
        return null;
      },
    );

    // Escape -> select tool / deselect / cancel creation
    shortcutMap[const SingleActivator(LogicalKeyboardKey.escape)] =
        const _EscapeIntent();

    // Tools
    final toolKeys = <LogicalKeyboardKey, HyperbolicTool>{
      LogicalKeyboardKey.keyL: HyperbolicTool.line,
      LogicalKeyboardKey.keyS: HyperbolicTool.segment,
      LogicalKeyboardKey.keyP: HyperbolicTool.point,
      LogicalKeyboardKey.keyC: HyperbolicTool.circle,
      LogicalKeyboardKey.keyR: HyperbolicTool.ray,
      LogicalKeyboardKey.keyE: HyperbolicTool.extendLine,
      LogicalKeyboardKey.keyM: HyperbolicTool.midpoint,
      LogicalKeyboardKey.keyI: HyperbolicTool.intersection,
      LogicalKeyboardKey.keyD: HyperbolicTool.measureDistance,
      LogicalKeyboardKey.keyA: HyperbolicTool.measureAngle,
      LogicalKeyboardKey.keyH: HyperbolicTool.moveDisk,
      LogicalKeyboardKey.keyZ: HyperbolicTool.panZoom,
    };

    for (final entry in toolKeys.entries) {
      shortcutMap[SingleActivator(entry.key)] = _ToolIntent(entry.value);
    }

    // Lock toggle: K
    shortcutMap[const SingleActivator(LogicalKeyboardKey.keyK)] =
        const _LockIntent();

    // Reset view: Home
    shortcutMap[const SingleActivator(LogicalKeyboardKey.home)] =
        const _ResetViewIntent();

    // Delete keys
    shortcutMap[const SingleActivator(LogicalKeyboardKey.delete)] =
        const _DeleteIntent();
    shortcutMap[const SingleActivator(LogicalKeyboardKey.backspace)] =
        const _DeleteIntent();
  }
}

/// Lays out `[title, tools, objName, objActions]` in a single row where
/// `title` (left-aligned) and `objName` (in the right-aligned toolbar) share
/// the remaining width up to their natural text widths.
class _SharedToolbarRow extends MultiChildRenderObjectWidget {
  final double viewportWidth;

  const _SharedToolbarRow({
    required this.viewportWidth,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderSharedToolbarRow(viewportWidth: viewportWidth);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSharedToolbarRow renderObject,
  ) {
    renderObject.viewportWidth = viewportWidth;
  }
}

class _SharedToolbarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSharedToolbarRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SharedToolbarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SharedToolbarParentData> {
  double _viewportWidth;

  _RenderSharedToolbarRow({required double viewportWidth})
    : _viewportWidth = viewportWidth;

  double get viewportWidth => _viewportWidth;
  set viewportWidth(double value) {
    if (_viewportWidth != value) {
      _viewportWidth = value;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SharedToolbarParentData) {
      child.parentData = _SharedToolbarParentData();
    }
  }

  @override
  void performLayout() {
    assert(childCount == 4);
    final title = firstChild!;
    final tools = childAfter(title)!;
    final objName = childAfter(tools)!;
    final objActions = childAfter(objName)!;

    const double titleGap = 12.0;
    const double toolsGap = 8.0;
    const double actionsGap = 4.0;
    const double totalGaps = titleGap + toolsGap + actionsGap;

    final double maxHeight = constraints.maxHeight;
    final BoxConstraints loose = BoxConstraints(maxHeight: maxHeight);

    tools.layout(loose, parentUsesSize: true);
    objActions.layout(loose, parentUsesSize: true);

    final double fixedWidth =
        tools.size.width + objActions.size.width + totalGaps;
    final double wTitle = title.getMaxIntrinsicWidth(maxHeight);
    final double wObjName = objName.getMaxIntrinsicWidth(maxHeight);

    double avail = _viewportWidth - fixedWidth;
    if (avail < 96.0) {
      avail = math.max(avail, math.min(wTitle + wObjName, 96.0));
    }

    final double titleWidth;
    final double objNameWidth;
    if (wTitle + wObjName <= avail) {
      titleWidth = wTitle;
      objNameWidth = wObjName;
    } else if (wTitle < avail / 2.0) {
      titleWidth = wTitle;
      objNameWidth = avail - wTitle;
    } else if (wObjName < avail / 2.0) {
      objNameWidth = wObjName;
      titleWidth = avail - wObjName;
    } else {
      titleWidth = avail / 2.0;
      objNameWidth = avail / 2.0;
    }

    title.layout(
      BoxConstraints(maxWidth: titleWidth, maxHeight: maxHeight),
      parentUsesSize: true,
    );
    objName.layout(
      BoxConstraints(maxWidth: objNameWidth, maxHeight: maxHeight),
      parentUsesSize: true,
    );

    final double height = math.min(
      maxHeight,
      [
        title.size.height,
        tools.size.height,
        objName.size.height,
        objActions.size.height,
      ].reduce(math.max),
    );
    final double contentWidth =
        title.size.width + fixedWidth + objName.size.width;
    final double width = math.max(_viewportWidth, contentWidth);
    size = constraints.constrain(Size(width, height));

    void place(RenderBox child, double x) {
      final pd = child.parentData as _SharedToolbarParentData;
      pd.offset = Offset(x, (size.height - child.size.height) / 2.0);
    }

    place(title, 0.0);
    final double xActions = size.width - objActions.size.width;
    final double xObjName = xActions - actionsGap - objName.size.width;
    final double xTools = xObjName - toolsGap - tools.size.width;
    place(tools, xTools);
    place(objName, xObjName);
    place(objActions, xActions);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
