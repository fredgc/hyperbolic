import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:hyperbolic/edit.dart';
import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/settings.dart';
import 'package:hyperbolic/transform.dart';
import 'package:hyperbolic/widgets/macro_editor_dialog.dart';

/// Runs every step of [tutorial] on [scene] using `doItForMe()` and `nextStep()`.
void replayTutorialToCompletion(SceneView scene, Tutorial tutorial) {
  final ctrl = TutorialController(scene, tutorial);
  int guard = 0;
  while (!ctrl.isCompleted && guard < 100) {
    if (!ctrl.isContinueEnabled) {
      ctrl.doItForMe();
    }
    expect(
      ctrl.isContinueEnabled,
      isTrue,
      reason:
          'Step ${ctrl.currentStepIndex + 1} (${ctrl.currentStep?.title}) '
          'should be satisfied after doItForMe().',
    );
    ctrl.nextStep();
    guard++;
  }
  expect(ctrl.isCompleted, isTrue);
  ctrl.dispose();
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

  SceneView makeScene() {
    final settings = Settings();
    final fm = FileManager(settings);
    return SceneView(fm, settings, SceneData());
  }

  group('MacroRecorderController', () {
    test('records inputs, multi-step constructions, hide, rename, and color', () {
      final scene = makeScene();
      final recorder = MacroRecorderController(scene);

      // Phase 1: Create inputs A, B, and segment AB.
      final ptA = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
        ..name = 'A'
        ..color = 7; // red
      final ptB = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0))
        ..name = 'B'
        ..color = 7;
      final segAB = scene.createLine(ptA.id, ptB.id, style: LineStyle.segment)
        ..name = 'AB'
        ..color = 2; // blue
      scene.requestRepaintScene();

      expect(recorder.phase, RecorderPhase.inputs);
      expect(recorder.currentInputObjects.length, 3);

      // Phase 2: Start recording steps.
      recorder.beginRecordingSteps();
      expect(recorder.phase, RecorderPhase.recording);

      // Step 1: Draw two circles.
      final c1 = scene.createCircle(ptA.id, ptB.id)..name = 'c1';
      final c2 = scene.createCircle(ptB.id, ptA.id)..name = 'c2';
      scene.requestRepaintScene();
      expect(recorder.currentStep!.actions.length, 2);

      // Next Step -> Step 2: Intersect circles and draw bisector.
      recorder.nextStep();
      scene.createIntersection(c1.id, c2.id);
      scene.requestRepaintScene();
      final interPts = scene.data.objects
          .whereType<PointObject>()
          .where((p) => p.id != ptA.id && p.id != ptB.id)
          .toList();
      expect(interPts.length, 2);

      final bisector = scene.createLine(interPts[0].id, interPts[1].id)
        ..name = 'l1';
      scene.requestRepaintScene();

      // Next Step -> Step 3: Rename, recolor, and hide intermediates.
      recorder.nextStep();
      scene.renameObject(bisector, 'bisector');
      scene.requestRepaintScene();

      final oldCol = bisector.color;
      scene.undoManager.add(
        Change<int>('Color bisector', oldCol, 1, (v) {
          bisector.color = v;
          scene.requestRepaintScene();
        }),
      );

      scene.setObjectVisible(c1, false);
      scene.setObjectVisible(c2, false);
      scene.requestRepaintScene();

      // Default outputs should include visible derived objects (bisector, x1, x2)
      // and exclude hidden circles (c1, c2).
      final defaultOuts = recorder.defaultOutputIds;
      expect(defaultOuts, contains(bisector.id));
      expect(defaultOuts, isNot(contains(c1.id)));
      expect(defaultOuts, isNot(contains(c2.id)));

      final md = recorder.generateMarkdown(
        title: 'Recorded Perp Bisector',
        description: 'Constructs a perpendicular bisector.',
        outputIds: [bisector.id],
      );

      // Check setup + input lines.
      expect(md, contains('# Recorded Perp Bisector'));
      expect(md, contains('> reset'));
      expect(
        md,
        contains('> setup: point(name="A", x=-0.30, y=0.00, color="red")'),
      );
      expect(md, contains('> input \$A: point'));
      expect(md, contains('> input \$B: point'));
      // Check tutorial-only rename, color, and hide directives.
      expect(md, contains('> rename = l1 -> bisector'));
      expect(md, contains('> color = bisector -> purple'));
      expect(md, contains('> hide_intermediates(c1, c2)'));
      expect(md, contains('> output \$l1'));

      // Verify it parses cleanly as a MacroDefinition (ignoring colors/renames/hides).
      final macro = MacroDefinition.fromMarkdown(md);
      expect(macro.validate(), isEmpty);
      expect(macro.inputs.map((i) => i.varName).toList(), ['A', 'B']);
      expect(macro.outputs, contains('l1'));

      // Run the recorded macro on a fresh scene with two new points.
      final freshScene = makeScene();
      final p1 = freshScene.createFreePoint(const HyperbolicPoint(-0.2, 0.1));
      final p2 = freshScene.createFreePoint(const HyperbolicPoint(0.25, -0.1));
      final result = MacroRunner.execute(freshScene, macro, [p1.id, p2.id]);
      expect(result.ok, isTrue);
      final visibleLines = freshScene.data.objects
          .whereType<LineObject>()
          .where((l) => l.visible)
          .toList();
      expect(visibleLines.length, 1);
      // Macro must NOT apply tutorial color changes (color=1 purple).
      expect(visibleLines.first.color, isNot(equals(1)));

      // Verify it parses cleanly as a Tutorial and setup: skips > input points.
      final tutorial = Tutorial.fromMarkdown(md);
      expect(tutorial.steps.length, 4); // Setup + 3 recorded steps
      expect(
        tutorial.steps.first.directives.whereType<AddPointDirective>(),
        isEmpty,
      );
      expect(
        tutorial.steps.first.directives.whereType<SetupDirective>(),
        isNotEmpty,
      );
      expect(
        tutorial.steps.last.directives.whereType<RenameDirective>(),
        isNotEmpty,
      );
      expect(
        tutorial.steps.last.directives.whereType<ColorDirective>(),
        isNotEmpty,
      );
      expect(
        tutorial.steps.last.directives.whereType<HideIntermediatesDirective>(),
        isNotEmpty,
      );

      // Verify ColorDirective Do-it-for-me works on a live tutorial scene.
      final tutScene = makeScene();
      final testLinePt1 = tutScene.createFreePoint(
        const HyperbolicPoint(-0.2, 0.0),
      );
      final testLinePt2 = tutScene.createFreePoint(
        const HyperbolicPoint(0.2, 0.0),
      );
      final testLine = tutScene.createLine(testLinePt1.id, testLinePt2.id)
        ..name = 'bisector'
        ..color = 2;
      final colorDir = tutorial.steps.last.directives
          .whereType<ColorDirective>()
          .first;
      expect(colorDir.isSatisfied(tutScene), isFalse);
      colorDir.applyDoItForMe(tutScene);
      expect(colorDir.isSatisfied(tutScene), isTrue);
      expect(testLine.color, 1);

      recorder.dispose();
    });

    test('Undo during recording pops the undone action', () {
      final scene = makeScene();
      final recorder = MacroRecorderController(scene);

      final ptA = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
        ..name = 'A';
      final ptB = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0))
        ..name = 'B';
      scene.requestRepaintScene();

      recorder.beginRecordingSteps();

      scene.createCircle(ptA.id, ptB.id);
      scene.requestRepaintScene();
      expect(recorder.currentStep!.actions.length, 1);

      scene.undoManager.undo();
      scene.requestRepaintScene();
      expect(recorder.currentStep!.actions, isEmpty);

      recorder.dispose();
    });

    test(
      'Record-and-replay round-trip: geometric construction + rename + color + hide produces identical final scene',
      () {
        final recScene = makeScene();
        final recorder = MacroRecorderController(recScene);

        // Phase 1: Inputs A, B, and segment AB.
        final ptA = recScene.createFreePoint(const HyperbolicPoint(-0.35, 0.0))
          ..name = 'A'
          ..color = 7;
        final ptB = recScene.createFreePoint(const HyperbolicPoint(0.35, 0.0))
          ..name = 'B'
          ..color = 7;
        final segAB =
            recScene.createLine(ptA.id, ptB.id, style: LineStyle.segment)
              ..name = 'AB'
              ..color = 2;
        recScene.requestRepaintScene();

        recorder.beginRecordingSteps();

        // Step 1: Circles c1, c2.
        final c1 = recScene.createCircle(ptA.id, ptB.id)..name = 'c1';
        final c2 = recScene.createCircle(ptB.id, ptA.id)..name = 'c2';
        recScene.requestRepaintScene();

        // Step 2: Intersect circles.
        recorder.nextStep();
        recScene.createIntersection(c1.id, c2.id);
        recScene.requestRepaintScene();
        final interPts = recScene.data.objects
            .whereType<PointObject>()
            .where((p) => p.id != ptA.id && p.id != ptB.id)
            .toList();
        expect(interPts.length, 2);

        // Step 3: Draw bisector, rename, recolor, and hide circles.
        recorder.nextStep();
        final bisector = recScene.createLine(interPts[0].id, interPts[1].id)
          ..name = 'l1';
        recScene.requestRepaintScene();
        recScene.renameObject(bisector, 'bisector');
        bisector.color = 1; // purple
        recScene.requestRepaintScene();
        recScene.setObjectVisible(c1, false);
        recScene.setObjectVisible(c2, false);
        recScene.requestRepaintScene();

        // Step 4: Intersect AB and bisector -> midpoint.
        recorder.nextStep();
        recScene.createIntersection(segAB.id, bisector.id);
        recScene.requestRepaintScene();

        final md = recorder.generateMarkdown(
          title: 'Midpoint Round Trip',
          outputIds: [bisector.id],
        );
        recorder.dispose();

        // Replay as a Tutorial on a fresh scene.
        final replayScene = makeScene();
        final tutorial = Tutorial.fromMarkdown(md);
        replayTutorialToCompletion(replayScene, tutorial);

        // Compare visible points (coordinates), lines (names/colors/styles),
        // and hidden circles.
        final recVisiblePts = recScene.data.objects
            .whereType<PointObject>()
            .where((p) => p.visible)
            .toList();
        final repVisiblePts = replayScene.data.objects
            .whereType<PointObject>()
            .where((p) => p.visible)
            .toList();
        expect(repVisiblePts.length, recVisiblePts.length);
        for (final rp in recVisiblePts) {
          final hasMatch = repVisiblePts.any(
            (p) => p.point.euclideanDistance(rp.point) < 1e-4,
          );
          expect(
            hasMatch,
            isTrue,
            reason:
                'Expected replayed point matching ${rp.name} at ${rp.point}',
          );
        }

        final repBisector = replayScene.data.objects
            .whereType<LineObject>()
            .firstWhere((l) => l.name == 'bisector');
        expect(repBisector.color, 1);
        expect(repBisector.visible, isTrue);

        final repHiddenCircles = replayScene.data.objects
            .whereType<CircleObject>()
            .where((c) => !c.visible)
            .toList();
        expect(repHiddenCircles.length, 2);
      },
      tags: 'stress',
    );

    test(
      'Record-and-replay round-trip: drags, free number slider, angle rad/deg unit, limit, and rename',
      () {
        final recScene = makeScene();
        final recorder = MacroRecorderController(recScene);

        // Phase 1: Points A, B, C and free number r.
        final ptA = recScene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
          ..name = 'A';
        final ptB = recScene.createFreePoint(const HyperbolicPoint(0.0, 0.0))
          ..name = 'B';
        final ptC = recScene.createFreePoint(const HyperbolicPoint(0.3, 0.2))
          ..name = 'C';
        final numR = NumberObject(id: 'num_r', name: 'r', value: 1.0);
        recScene.data.graph.addObject(numR);
        recScene.requestRepaintScene();

        recorder.beginRecordingSteps();

        // Step 1: Measure angle ABC and switch to degrees.
        final ang = recScene.createAngleMeasurement(ptA.id, ptB.id, ptC.id);
        recScene.requestRepaintScene();
        ang.unit = NumberUnit.angleDegrees;
        recScene.requestRepaintScene();

        // Step 2: Drag A, update r value and max limit, rename r -> radius.
        recorder.nextStep();
        recScene.data.graph.dragPoint(
          ptA.id,
          const HyperbolicPoint(-0.4, 0.25),
        );
        recScene.requestRepaintScene();

        recScene.data.graph.setNumberValue(numR.id, 2.5);
        recScene.requestRepaintScene();

        numR.max = 12.0;
        recScene.requestRepaintScene();

        recScene.renameObject(numR, 'radius');
        recScene.requestRepaintScene();

        final md = recorder.generateMarkdown(
          title: 'Interactive Actions Round Trip',
          outputIds: const [],
        );
        recorder.dispose();

        expect(md, contains('> unit ='));
        expect(md, contains('-> deg'));
        expect(md, contains('> drag = A(x=-0.40, y=0.25)'));
        expect(md, contains('> rename = r -> radius'));
        expect(md, contains('> slider = radius(val=2.50)'));
        expect(md, contains('> limit = radius(max >= 12.00)'));

        // Replay as a Tutorial on a fresh scene.
        final replayScene = makeScene();
        final tutorial = Tutorial.fromMarkdown(md);
        replayTutorialToCompletion(replayScene, tutorial);

        final repA = replayScene.data.objects
            .whereType<PointObject>()
            .firstWhere((p) => p.name == 'A');
        expect(
          repA.point.euclideanDistance(const HyperbolicPoint(-0.4, 0.25)),
          lessThan(1e-4),
        );

        final repRadius = replayScene.data.objects
            .whereType<NumberObject>()
            .firstWhere((n) => n.name == 'radius');
        expect(repRadius.value, closeTo(2.5, 1e-4));
        expect(repRadius.max, greaterThanOrEqualTo(12.0));

        final repAng = replayScene.data.objects
            .whereType<NumberObject>()
            .firstWhere((n) => n.name != 'radius');
        expect(repAng.unit, NumberUnit.angleDegrees);
        expect(repAng.value, closeTo(ang.value, 1e-3));
      },
      tags: 'stress',
    );

    test(
      'Record-and-replay round-trip: macro reference emits requires + macro(...) instead of inlining steps',
      () {
        final recScene = makeScene();
        final recorder = MacroRecorderController(recScene);

        final ptA = recScene.createFreePoint(const HyperbolicPoint(-0.25, 0.0))
          ..name = 'A';
        final ptB = recScene.createFreePoint(const HyperbolicPoint(0.25, 0.0))
          ..name = 'B';
        recScene.requestRepaintScene();

        recorder.beginRecordingSteps();

        // Invoke built-in Equilateral Triangle macro during recording.
        final eqMacro = recScene.settings.builtInMacros.firstWhere(
          (m) => m.name == 'Equilateral Triangle',
        );
        final execRes = MacroRunner.execute(recScene, eqMacro, [
          ptA.id,
          ptB.id,
        ]);
        expect(execRes.ok, isTrue);
        expect(execRes.outputObjectIds, isNotEmpty);
        final vertexId = execRes.outputObjectIds.first;
        final recordedVertex = recScene.data.graph.getPoint(vertexId)!;

        final md = recorder.generateMarkdown(
          title: 'Uses Equilateral',
          outputIds: [vertexId],
        );
        recorder.dispose();

        // Must reference the macro, NOT inline its internal circle/intersection steps.
        expect(md, contains('> requires "Equilateral Triangle"'));
        expect(md, contains('macro("Equilateral Triangle", \$A, \$B)'));
        expect(md, isNot(contains('circle(')));
        expect(md, isNot(contains('intersection(')));

        // Replay as a Tutorial and verify final vertex matches recorded vertex.
        final tutScene = makeScene();
        final tutorial = Tutorial.fromMarkdown(md);
        expect(tutorial.requiredMacros, contains('Equilateral Triangle'));
        replayTutorialToCompletion(tutScene, tutorial);

        final replayedPoints = tutScene.data.objects
            .whereType<PointObject>()
            .where((p) => p.visible)
            .toList();
        expect(
          replayedPoints.any(
            (p) => p.point.euclideanDistance(recordedVertex.point) < 1e-4,
          ),
          isTrue,
        );

        // Execute as a Macro on two new points and verify output is valid.
        final macroDef = MacroDefinition.fromMarkdown(md);
        expect(macroDef.validate(), isEmpty);
        expect(macroDef.requiredMacros, contains('Equilateral Triangle'));

        final macroScene = makeScene();
        final mA = macroScene.createFreePoint(
          const HyperbolicPoint(-0.25, 0.0),
        );
        final mB = macroScene.createFreePoint(const HyperbolicPoint(0.25, 0.0));
        final mRes = MacroRunner.execute(macroScene, macroDef, [mA.id, mB.id]);
        expect(mRes.ok, isTrue);
        final mVertex = macroScene.data.graph.getPoint(
          mRes.outputObjectIds.first,
        )!;
        expect(
          mVertex.point.euclideanDistance(recordedVertex.point),
          lessThan(1e-4),
        );
      },
      tags: 'stress',
    );

    testWidgets(
      'Missing required macro warns when loading in editor and errors when running as macro or tutorial',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        const scriptWithMissing = '''# Dependent Script

## 1. Setup

> requires "Nonexistent Submacro"
> reset
> setup: point(name="A", x=-0.30, y=0.00), point(name="B", x=0.30, y=0.00)
> input \$A: point
> input \$B: point
> ok

## 2. Call Submacro

> \$out = macro("Nonexistent Submacro", \$A, \$B)
> output \$out
''';

        final scene = app.manager.current.scene!;
        final depMacro = MacroDefinition.fromMarkdown(scriptWithMissing);
        final depTutorial = Tutorial.fromMarkdown(scriptWithMissing);

        // Running via MacroRunner directly returns an error.
        final pA = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
        final pB = scene.createFreePoint(const HyperbolicPoint(0.2, 0.0));
        final runRes = MacroRunner.execute(scene, depMacro, [pA.id, pB.id]);
        expect(runRes.ok, isFalse);
        expect(runRes.error, contains('Nonexistent Submacro'));

        // Starting via FileManager directly refuses to start.
        expect(app.manager.startTutorial(depTutorial), isFalse);

        // Opening in MacroEditorDialog shows a warning (allows editing).
        showDialog<bool>(
          context: tester.element(find.byType(Scaffold).first),
          builder: (ctx) => MacroEditorDialog(
            fileManager: app.manager,
            settings: app.settings,
            sceneView: scene,
            initialMacro: depMacro,
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.byKey(const ValueKey('macro-editor-warnings')),
          findsOneWidget,
        );
        expect(find.textContaining('Nonexistent Submacro'), findsWidgets);
        expect(find.byKey(const ValueKey('macro-editor-errors')), findsNothing);

        // Attempting to run as tutorial produces an error and keeps dialog open.
        await tester.tap(find.byKey(const ValueKey('macro-run-tutorial-btn')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.byKey(const ValueKey('macro-editor-errors')),
          findsOneWidget,
        );
        expect(find.byType(MacroEditorDialog), findsOneWidget);

        // Attempting to Save & Run as macro produces an error and keeps dialog open.
        await tester.tap(find.byKey(const ValueKey('macro-save-run-btn')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.byKey(const ValueKey('macro-editor-errors')),
          findsOneWidget,
        );
        expect(find.byType(MacroEditorDialog), findsOneWidget);

        // Close dialog cleanly.
        Navigator.of(tester.element(find.byType(MacroEditorDialog))).pop();
        await tester.pump(const Duration(milliseconds: 200));
      },
      tags: 'stress',
    );

    test(
      'Combines multiple and interleaved drags of the same point into one',
      () {
        final scene = makeScene();
        final recorder = MacroRecorderController(scene);

        final ptA = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
          ..name = 'A';
        final ptB = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0))
          ..name = 'B';
        scene.requestRepaintScene();

        recorder.beginRecordingSteps();

        // Interleaved drags of A and B in the same step.
        scene.data.graph.dragPoint(ptA.id, const HyperbolicPoint(-0.2, 0.1));
        scene.requestRepaintScene();
        scene.data.graph.dragPoint(ptB.id, const HyperbolicPoint(0.2, 0.2));
        scene.requestRepaintScene();
        scene.data.graph.dragPoint(ptA.id, const HyperbolicPoint(-0.4, 0.3));
        scene.requestRepaintScene();
        scene.data.graph.dragPoint(ptB.id, const HyperbolicPoint(0.4, -0.25));
        scene.requestRepaintScene();

        final drags = recorder.currentStep!.actions
            .where((a) => a.kind == RecordedActionKind.drag)
            .toList();
        expect(drags.length, 2);

        final md = recorder.generateMarkdown(
          title: 'Coalesced Drags',
          outputIds: const [],
        );
        expect(RegExp(r'> drag = A\(').allMatches(md).length, 1);
        expect(RegExp(r'> drag = B\(').allMatches(md).length, 1);
        expect(md, contains('> drag = A(x=-0.40, y=0.30)'));
        expect(md, contains('> drag = B(x=0.40, y=-0.25)'));

        // Replay as tutorial completes without getting stuck on intermediate drags.
        final replayScene = makeScene();
        replayTutorialToCompletion(replayScene, Tutorial.fromMarkdown(md));

        // Dragging A back to its original position drops its drag action.
        scene.data.graph.dragPoint(ptA.id, const HyperbolicPoint(-0.3, 0.0));
        scene.requestRepaintScene();
        final remainingDrags = recorder.currentStep!.actions
            .where((a) => a.kind == RecordedActionKind.drag)
            .toList();
        expect(remainingDrags.length, 1);
        expect(remainingDrags.first.objectId, ptB.id);

        recorder.dispose();
      },
    );
  });
}
