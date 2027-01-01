import 'package:flutter/foundation.dart';

import '../scene/scene_view.dart';
import '../transform.dart';
import 'tutorial_parser.dart';
import 'tutorial_step.dart';

/// Coordinates tutorial state, evaluates criteria, and drives step transitions.
class TutorialController extends ChangeNotifier {
  final SceneView scene;
  final Tutorial tutorial;
  int currentStepIndex = 0;
  bool isCompleted = false;
  late final int _savedColorIndex;
  Set<String> _stepStartObjectIds = const {};
  final Set<String> _outputObjectIds = {};
  final Set<String> _outputObjectNames = {};

  TutorialController(this.scene, this.tutorial) {
    _savedColorIndex = scene.currentColorIndex.value;
    scene.currentTool.addListener(_checkCondition);
    scene.repaintCounter.addListener(_checkCondition);
    scene.undoManager.addListener(_checkCondition);
    _applyStepStart();
  }

  TutorialStep? get currentStep => (currentStepIndex < tutorial.steps.length)
      ? tutorial.steps[currentStepIndex]
      : null;

  String? get currentHighlightId => currentStep?.highlightIdFor(scene);

  /// Visual cue (pulsing point or moving hand) to draw on the canvas, or null.
  TutorialCanvasCue? get canvasCue {
    final step = currentStep;
    if (step == null) return null;
    for (final d in step.directives) {
      if (!d.isSetupAction && !d.isSatisfied(scene)) {
        return d.canvasCueFor(scene);
      }
    }
    return null;
  }

  /// If the current step highlights a recommended point on the canvas to place
  /// or pick a point.
  HyperbolicPoint? get highlightedPoint {
    final step = currentStep;
    if (step == null) return null;
    for (final d in step.directives) {
      if (!d.isSetupAction && !d.isSatisfied(scene)) {
        return d.highlightedPointFor(scene);
      }
    }
    return null;
  }

  bool get isCurrentStepSatisfied =>
      currentStep != null && currentStep!.isSatisfied(scene);

  /// Whether the user can proceed to the next step.
  bool get isContinueEnabled {
    if (isCompleted || currentStep == null) return false;
    final isAcknowledge = currentStep!.directives.any(
      (d) => d is AcknowledgeDirective,
    );
    if (isAcknowledge) return true;
    return isCurrentStepSatisfied;
  }

  /// Whether "Do it for me" is available.
  bool get canDoItForMe =>
      tutorial.allowDoItForMe &&
      (!isContinueEnabled ||
          (currentStep?.hasPendingOptionalAction(scene) ?? false)) &&
      (currentStep?.canDoItForMe ?? false);

  /// Automatically fulfills current step criteria.
  void doItForMe() {
    if (currentStep == null) return;
    currentStep!.doItForMe(scene);
    _checkCondition();
  }

  double get progress => tutorial.steps.isEmpty
      ? 1.0
      : (currentStepIndex + 1) / tutorial.steps.length;

  void _captureStepOutputs() {
    final step = currentStep;
    if (step == null) return;
    final outputs = step.directives.whereType<OutputDirective>().toList();
    if (outputs.isEmpty) return;
    var hasImplicit = false;
    for (final d in outputs) {
      if (d.targetNames.isEmpty) {
        hasImplicit = true;
      } else {
        _outputObjectNames.addAll(d.targetNames);
      }
    }
    if (hasImplicit) {
      for (final obj in scene.data.objects) {
        if (!_stepStartObjectIds.contains(obj.id)) {
          _outputObjectIds.add(obj.id);
        }
      }
    }
  }

  /// Sets all tutorial output objects to white/default (palette index 0).
  void applyOutputColors() {
    var changed = false;
    for (final obj in scene.data.objects) {
      if (_outputObjectIds.contains(obj.id) ||
          _outputObjectNames.contains(obj.name) ||
          _outputObjectNames.contains(obj.id)) {
        if (obj.color != 0) {
          obj.color = 0;
          changed = true;
        }
      }
    }
    if (changed) {
      scene.requestRepaintScene();
    }
  }

  void _applyStepStart() {
    // Construction objects default to blue (index 2) while being built;
    // setup objects are red (index 7); outputs turn white (0) on Finish.
    scene.currentColorIndex.value = 2;
    currentStep?.onStepStart(scene);
    _stepStartObjectIds = scene.data.objects.map((o) => o.id).toSet();
    _checkCondition();
  }

  void _checkCondition() {
    if (isCompleted || currentStep == null) return;
    notifyListeners();
  }

  void nextStep() {
    if (!isContinueEnabled && !isCompleted) return;
    _captureStepOutputs();
    if (currentStepIndex < tutorial.steps.length - 1) {
      currentStepIndex++;
      _applyStepStart();
      notifyListeners();
    } else {
      applyOutputColors();
      isCompleted = true;
      notifyListeners();
    }
  }

  void previousStep() {
    if (currentStepIndex > 0) {
      currentStepIndex--;
      isCompleted = false;
      _applyStepStart();
      notifyListeners();
    }
  }

  void resetCurrentStep() {
    _applyStepStart();
    notifyListeners();
  }

  @override
  void dispose() {
    scene.currentColorIndex.value = _savedColorIndex;
    scene.currentTool.removeListener(_checkCondition);
    scene.repaintCounter.removeListener(_checkCondition);
    scene.undoManager.removeListener(_checkCondition);
    super.dispose();
  }
}
