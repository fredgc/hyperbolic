import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/settings.dart';

SceneView _makeScene() {
  final settings = Settings();
  final fm = FileManager(settings);
  return SceneView(fm, settings, SceneData());
}

/// Returns all English tutorial markdown files in sorted order, skipping
/// translated `*_xx.md` copies.
List<File> _englishTutorialFiles() {
  final dir = Directory('assets/tutorials');
  final langSuffix = RegExp(r'_(de|es|fr|ja|lt|pt|zh)\.md$');
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.md') && !langSuffix.hasMatch(f.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return files;
}

/// Runs every step of [tutorial] on [scene] using `doItForMe()` and `nextStep()`.
void _replayTutorial(
  SceneView scene,
  Tutorial tutorial, {
  String label = '',
  String script = '',
}) {
  final ctrl = TutorialController(scene, tutorial);
  int guard = 0;
  while (!ctrl.isCompleted && guard < 200) {
    if (!ctrl.isContinueEnabled) {
      ctrl.doItForMe();
    }
    expect(
      ctrl.isContinueEnabled,
      isTrue,
      reason:
          '[$label] Step ${ctrl.currentStepIndex + 1} '
          '("${ctrl.currentStep?.title}") should be satisfied after '
          'doItForMe().\nDirectives: '
          '${ctrl.currentStep?.directives.map((d) => d.runtimeType).toList()}'
          '\nObjects: ${scene.data.objects.map((o) => '${o.name}:${o.runtimeType}').toList()}'
          '\nScript:\n$script',
    );
    ctrl.nextStep();
    guard++;
  }
  expect(ctrl.isCompleted, isTrue, reason: '[$label] Tutorial did not finish.');
  ctrl.dispose();
}

/// Compares the final scene state of [actual] against [expected] across all
/// geometric objects, visibility, names, colors, coordinates, number values,
/// units, and max limits.
void _expectScenesMatch(
  SceneView expected,
  SceneView actual, {
  required String label,
  double posTol = 2e-2,
  double numTol = 2e-2,
}) {
  final expPts = expected.data.objects.whereType<PointObject>().toList();
  final actPts = actual.data.objects.whereType<PointObject>().toList();
  expect(
    actPts.length,
    expPts.length,
    reason:
        '[$label] Point count mismatch. '
        'Expected: ${expPts.map((p) => p.name).toList()}, '
        'Actual: ${actPts.map((p) => p.name).toList()}',
  );
  for (final ep in expPts) {
    final matches = actPts.where((ap) => ap.name == ep.name).toList();
    expect(
      matches,
      isNotEmpty,
      reason:
          '[$label] Missing point "${ep.name}". '
          'Actual points: ${actPts.map((p) => p.name).toList()}',
    );
    final ap = matches.first;
    expect(
      ap.visible,
      ep.visible,
      reason: '[$label] Point "${ep.name}" visibility mismatch.',
    );
    expect(
      ap.color,
      ep.color,
      reason: '[$label] Point "${ep.name}" color mismatch.',
    );
    expect(
      ap.point.euclideanDistance(ep.point),
      lessThan(posTol),
      reason:
          '[$label] Point "${ep.name}" position mismatch: '
          'expected ${ep.point}, got ${ap.point}.',
    );
  }

  final expLines = expected.data.objects.whereType<LineObject>().toList();
  final actLines = actual.data.objects.whereType<LineObject>().toList();
  expect(
    actLines.length,
    expLines.length,
    reason:
        '[$label] Line count mismatch. '
        'Expected: ${expLines.map((l) => l.name).toList()}, '
        'Actual: ${actLines.map((l) => l.name).toList()}',
  );
  final unmatchedActLines = List<LineObject>.from(actLines);
  for (final el in expLines) {
    final matches = unmatchedActLines
        .where((al) => al.name == el.name)
        .toList();
    expect(
      matches,
      isNotEmpty,
      reason:
          '[$label] Missing line "${el.name}". '
          'Actual lines: ${actLines.map((l) => l.name).toList()}',
    );
    final al = matches.firstWhere(
      (candidate) =>
          candidate.lineStyle == el.lineStyle &&
          candidate.visible == el.visible &&
          candidate.color == el.color,
      orElse: () => matches.first,
    );
    unmatchedActLines.remove(al);
    expect(
      al.lineStyle,
      el.lineStyle,
      reason: '[$label] Line "${el.name}" style mismatch.',
    );
    expect(
      al.visible,
      el.visible,
      reason: '[$label] Line "${el.name}" visibility mismatch.',
    );
    expect(
      al.color,
      el.color,
      reason: '[$label] Line "${el.name}" color mismatch.',
    );
  }

  final expCircles = expected.data.objects.whereType<CircleObject>().toList();
  final actCircles = actual.data.objects.whereType<CircleObject>().toList();
  expect(
    actCircles.length,
    expCircles.length,
    reason:
        '[$label] Circle count mismatch. '
        'Expected: ${expCircles.map((c) => c.name).toList()}, '
        'Actual: ${actCircles.map((c) => c.name).toList()}',
  );
  for (final ec in expCircles) {
    final matches = actCircles.where((ac) => ac.name == ec.name).toList();
    expect(
      matches,
      isNotEmpty,
      reason:
          '[$label] Missing circle "${ec.name}". '
          'Actual circles: ${actCircles.map((c) => c.name).toList()}',
    );
    final ac = matches.first;
    expect(
      ac.visible,
      ec.visible,
      reason: '[$label] Circle "${ec.name}" visibility mismatch.',
    );
    expect(
      ac.color,
      ec.color,
      reason: '[$label] Circle "${ec.name}" color mismatch.',
    );
  }

  final expNums = expected.data.objects.whereType<NumberObject>().toList();
  final actNums = actual.data.objects.whereType<NumberObject>().toList();
  expect(
    actNums.length,
    expNums.length,
    reason:
        '[$label] Number count mismatch. '
        'Expected: ${expNums.map((n) => n.name).toList()}, '
        'Actual: ${actNums.map((n) => n.name).toList()}',
  );
  for (final en in expNums) {
    final matches = actNums.where((an) => an.name == en.name).toList();
    expect(
      matches,
      isNotEmpty,
      reason:
          '[$label] Missing number "${en.name}". '
          'Actual numbers: ${actNums.map((n) => n.name).toList()}',
    );
    final an = matches.first;
    expect(
      an.visible,
      en.visible,
      reason: '[$label] Number "${en.name}" visibility mismatch.',
    );
    expect(
      an.color,
      en.color,
      reason: '[$label] Number "${en.name}" color mismatch.',
    );
    expect(
      an.unit,
      en.unit,
      reason: '[$label] Number "${en.name}" unit mismatch.',
    );
    expect(
      (an.value - en.value).abs(),
      lessThan(numTol),
      reason:
          '[$label] Number "${en.name}" value mismatch: '
          'expected ${en.value}, got ${an.value}.',
    );
    expect(
      an.max,
      greaterThanOrEqualTo(en.max - 1e-4),
      reason:
          '[$label] Number "${en.name}" max limit mismatch: '
          'expected >= ${en.max}, got ${an.max}.',
    );
  }
}

/// True if [step] only sets up the initial blank/setup scene.
bool _isSetupOnlyStep(TutorialStep step) {
  return step.directives.every(
    (d) =>
        d is ResetDirective || d is SetupDirective || d is AcknowledgeDirective,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Hyperbolic Drawing Tool',
      packageName: 'org.gchouse.hyperbolic',
      version: '1.0.0',
      buildNumber: '4',
      buildSignature: 'signature',
    );
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  final files = _englishTutorialFiles();

  test('Finds English tutorial files', () {
    expect(files.length, greaterThanOrEqualTo(17));
  });

  for (final file in files) {
    final baseName = file.uri.pathSegments.last;

    test('Record & replay tutorial: $baseName', () {
      final raw = file.readAsStringSync();
      final origTutorial = Tutorial.fromMarkdown(raw);

      final recScene = _makeScene();
      final recorder = MacroRecorderController(recScene);
      final origCtrl = TutorialController(recScene, origTutorial);

      // Phase 1: execute initial setup-only step(s) so starting objects are inputs.
      while (!origCtrl.isCompleted &&
          origCtrl.currentStep != null &&
          _isSetupOnlyStep(origCtrl.currentStep!)) {
        if (!origCtrl.isContinueEnabled) {
          origCtrl.doItForMe();
        }
        origCtrl.nextStep();
      }
      recScene.requestRepaintScene();

      // Snapshot the Phase-1 setup scene so we can replay the macro on the exact
      // same starting inputs.
      final phase1Json = jsonEncode(recScene.data.toJson());
      final phase1InputNames = <String>[
        for (final obj in recScene.data.objects)
          if (MacroExtractor.inputKindFor(obj) != null) obj.name,
      ];

      // Phase 2: record every remaining step of the tutorial.
      recorder.beginRecordingSteps();
      bool startedAnyStep = false;
      int guard = 0;
      while (!origCtrl.isCompleted && guard < 200) {
        if (startedAnyStep && recorder.canAdvanceStep) {
          recorder.nextStep();
        }
        if (!origCtrl.isContinueEnabled) {
          origCtrl.doItForMe();
        }
        recScene.requestRepaintScene();
        startedAnyStep = true;
        origCtrl.nextStep();
        guard++;
      }
      origCtrl.dispose();

      final md = recorder.generateMarkdown(
        title: origTutorial.title,
        outputIds: recorder.defaultOutputIds,
      );
      recorder.dispose();

      // 1) Replay as a Tutorial and compare full final scene state.
      final tutScene = _makeScene();
      final recTutorial = Tutorial.fromMarkdown(md);
      _replayTutorial(tutScene, recTutorial, label: baseName, script: md);
      _expectScenesMatch(recScene, tutScene, label: '$baseName [tutorial]');

      // 2) Replay as a Macro (when macro steps exist) and verify outputs match.
      final macroDef = MacroDefinition.fromMarkdown(md);
      if (macroDef.steps.isNotEmpty) {
        final errors = macroDef.validate();
        expect(
          errors,
          isEmpty,
          reason:
              '[$baseName] Macro validation errors:\n${errors.join('\n')}\n\nScript:\n$md',
        );

        final macroScene = _makeScene();
        final restored = SceneData.fromJsonString(phase1Json);
        for (final obj in restored.graph.objects) {
          macroScene.data.graph.addObject(obj);
        }
        for (final c in restored.graph.constraints) {
          macroScene.data.graph.addConstraint(c);
        }
        macroScene.data.graph.evaluateAll();

        // Map declared macro input variable names to the matching Phase-1 objects.
        final macroInputIds = <String>[];
        bool allInputsMatched = true;
        for (final inp in macroDef.inputs) {
          final byName = macroScene.data.objects
              .where((o) => o.name == inp.varName && inp.kind.matches(o))
              .firstOrNull;
          if (byName != null) {
            macroInputIds.add(byName.id);
          } else {
            allInputsMatched = false;
            break;
          }
        }

        if (allInputsMatched) {
          final res = MacroRunner.execute(macroScene, macroDef, macroInputIds);
          expect(
            res.ok,
            isTrue,
            reason:
                '[$baseName] Macro execution failed: ${res.error}\n'
                'Phase-1 inputs: $phase1InputNames\n'
                'Declared inputs: ${macroDef.inputs.map((i) => '${i.varName}:${i.kind.label}').toList()}\n\n'
                'Script:\n$md',
          );

          // If the tutorial dragged a Phase-1 input or edited a measurement
          // slider, macro execution uses the un-dragged Phase-1 input positions
          // while tutorial replay matches the full final recorded scene.
          final hasPhase1DragOrSlider = recTutorial.steps.any(
            (s) => s.directives.any(
              (d) =>
                  (d is DragDirective &&
                      phase1InputNames.contains(d.targetName)) ||
                  d is SliderDirective,
            ),
          );

          if (!hasPhase1DragOrSlider) {
            // Every macro output object should match a corresponding recorded object.
            for (final outId in res.outputObjectIds) {
              final actObj = macroScene.data.graph.getObject(outId);
              expect(actObj, isNotNull);
              if (actObj is PointObject) {
                final recPts = recScene.data.objects
                    .whereType<PointObject>()
                    .where((p) => p.visible);
                expect(
                  recPts.any(
                    (rp) => rp.point.euclideanDistance(actObj.point) < 2e-2,
                  ),
                  isTrue,
                  reason:
                      '[$baseName] Macro output point "${actObj.name}" at '
                      '${actObj.point} did not match any visible recorded point.',
                );
              } else if (actObj is NumberObject) {
                final recNums = recScene.data.objects
                    .whereType<NumberObject>()
                    .where((n) => n.visible);
                expect(
                  recNums.any((rn) => (rn.value - actObj.value).abs() < 2e-2),
                  isTrue,
                  reason:
                      '[$baseName] Macro output number "${actObj.name}" '
                      '(${actObj.value}) did not match any visible recorded number.',
                );
              }
            }
          }
        }
      }
    });
  }
}
