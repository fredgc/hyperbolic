import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/constraints/constraints.dart';
import 'package:hyperbolic/file_holder.dart';
import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/settings.dart';
import 'package:hyperbolic/transform.dart';
import 'package:hyperbolic/tutorial_widget.dart';
import 'package:hyperbolic/tutorials.g.dart';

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
    rootBundle.clear();
  });

  group('Tutorial parser and model unit tests', () {
    test('Parses debug_test.md into structured Tutorial and Steps', () {
      final file = File('assets/dev/tutorials/debug_test.md');
      expect(file.existsSync(), isTrue);

      final content = file.readAsStringSync();
      final tutorial = Tutorial.fromMarkdown(content);

      expect(tutorial.title, equals('Debug Tutorial Feature Test'));
      expect(tutorial.steps.length, equals(8));

      // Step 1: Setup & Inline Objects
      final s1 = tutorial.steps[0];
      expect(s1.title, equals('Setup & Inline Objects'));
      expect(s1.directives.any((d) => d is ResetDirective), isTrue);
      expect(s1.directives.any((d) => d is SetupDirective), isTrue);
      expect(s1.directives.any((d) => d is AcknowledgeDirective), isTrue);

      // Step 2: Switch to Point Tool
      final s2 = tutorial.steps[1];
      expect(s2.title, equals('Switch to Point Tool'));
      expect(s2.directives.first, isA<ToolDirective>());
      expect(
        (s2.directives.first as ToolDirective).targetTool,
        equals(HyperbolicTool.point),
      );

      // Step 3: Add a Point
      final s3 = tutorial.steps[2];
      expect(s3.directives.first, isA<AddPointDirective>());

      // Step 4: Select an Object
      final s4 = tutorial.steps[3];
      expect(s4.directives.first, isA<SelectDirective>());
      expect((s4.directives.first as SelectDirective).targetName, equals('A'));

      // Step 5: Drag an Object
      final s5 = tutorial.steps[4];
      expect(s5.directives.first, isA<DragDirective>());
      expect((s5.directives.first as DragDirective).targetName, equals('A'));

      // Step 6: Adjust a Number Slider
      final s6 = tutorial.steps[5];
      expect(s6.directives.first, isA<SliderDirective>());
      expect((s6.directives.first as SliderDirective).targetName, equals('N1'));
      expect((s6.directives.first as SliderDirective).targetValue, equals(2.5));

      // Step 7: Hyperbolic Translation
      final s7 = tutorial.steps[6];
      expect(s7.directives.first, isA<ToolDirective>());
      expect(
        (s7.directives.first as ToolDirective).targetTool,
        equals(HyperbolicTool.moveDisk),
      );
    });

    test('getBuiltInTutorials returns dev tutorials when debug enabled', () {
      final list = getBuiltInTutorials(includeDev: true);
      expect(list.any((t) => t.title == 'Debug Tutorial Feature Test'), isTrue);
    });
  });

  group('TutorialController execution and criteria tests', () {
    test(
      'Steps through Debug Tutorial and verifies criteria satisfaction',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;
        final file = File('assets/dev/tutorials/debug_test.md');
        final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());

        final controller = TutorialController(scene, tutorial);

        // --- Step 1: Setup & Reset ---
        expect(controller.currentStepIndex, equals(0));
        expect(controller.currentStep?.title, equals('Setup & Inline Objects'));
        // Setup directive ran during step start:
        expect(scene.data.objects.whereType<PointObject>().length, equals(2));
        expect(scene.data.objects.whereType<LineObject>().length, equals(1));
        expect(scene.data.objects.whereType<NumberObject>().length, equals(1));
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 2: Switch to Point Tool ---
        expect(controller.currentStepIndex, equals(1));
        expect(controller.currentStep?.title, equals('Switch to Point Tool'));
        expect(controller.currentHighlightId, equals('tool.point'));
        expect(controller.isContinueEnabled, isFalse);

        // Switch tool manually
        scene.currentTool.value = HyperbolicTool.point;
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 3: Add Point C ---
        expect(controller.currentStepIndex, equals(2));
        expect(controller.currentHighlightId, equals('canvas.point'));
        expect(controller.highlightedPoint, isNotNull);
        expect(controller.isContinueEnabled, isFalse);

        // Use "Do it for me"
        expect(controller.canDoItForMe, isTrue);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        expect(scene.data.objects.whereType<PointObject>().length, equals(3));

        controller.nextStep();

        // --- Step 4: Select Object A ---
        expect(controller.currentStepIndex, equals(3));
        expect(controller.currentHighlightId, equals('object.A'));
        expect(controller.isContinueEnabled, isFalse);

        // Select A
        final ptA = scene.data.objects.firstWhere((o) => o.name == 'A');
        scene.selectObject(ptA);
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 5: Drag Object A ---
        expect(controller.currentStepIndex, equals(4));
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 6: Adjust Slider N1 ---
        expect(controller.currentStepIndex, equals(5));
        expect(controller.currentHighlightId, equals('slider.N1'));
        expect(controller.isContinueEnabled, isFalse);

        final n1 = scene.data.objects.whereType<NumberObject>().firstWhere(
          (n) => n.name == 'N1',
        );
        n1.value = 2.5;
        scene.requestRepaintScene();
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 7: Hyperbolic Translation tool ---
        expect(controller.currentStepIndex, equals(6));
        expect(controller.currentHighlightId, equals('tool.moveDisk'));
        controller.doItForMe();
        expect(scene.currentTool.value, equals(HyperbolicTool.moveDisk));
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();

        // --- Step 8: Complete ---
        expect(controller.currentStepIndex, equals(7));
        expect(controller.isContinueEnabled, isTrue);

        controller.nextStep();
        expect(controller.isCompleted, isTrue);

        controller.dispose();
      },
    );

    testWidgets(
      'Progressive tool unlocking locks construction tools until tutorial completion or showAllTools',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        final scene = app.manager.current.scene!;
        expect(scene.isToolUnlocked(HyperbolicTool.point), isTrue);
        expect(scene.isToolUnlocked(HyperbolicTool.midpoint), isFalse);
        expect(
          scene.isToolUnlocked(HyperbolicTool.equilateralTriangle),
          isFalse,
        );

        // Construct chip is disabled while all its tools are locked.
        final constructChip = tester.widget<ChoiceChip>(
          find.byKey(const ValueKey('tool_chip_construct')),
        );
        expect(constructChip.onSelected, isNull);

        // Finishing the midpoint tutorial unlocks Midpoint.
        app.manager.current.holder = AssetHolder(
          'assets/tutorials/04_midpoint.md',
          kind: FileKind.tutorial,
        );
        app.manager.startTutorial(
          Tutorial.fromMarkdown('# Midpoint\n\n## 1. Done\n\n> ok\n'),
        );
        app.manager.finishTutorial();
        await tester.pumpAndSettle();

        expect(scene.isToolUnlocked(HyperbolicTool.midpoint), isTrue);
        expect(
          scene.isToolUnlocked(HyperbolicTool.equilateralTriangle),
          isFalse,
        );

        // Enabling showAllTools unlocks all remaining construction tools.
        app.settings.showAllTools.value = true;
        app.settings.notify();
        await tester.pumpAndSettle();

        expect(
          scene.isToolUnlocked(HyperbolicTool.equilateralTriangle),
          isTrue,
        );
        final constructChipAfter = tester.widget<ChoiceChip>(
          find.byKey(const ValueKey('tool_chip_construct')),
        );
        expect(constructChipAfter.onSelected, isNotNull);
      },
    );

    test(
      'Extended directives (zoom, move_disk, pan, add, construct) parse and satisfy',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        const md = '''
# Extended Directive Test

## 1. Setup & Line
> reset
> setup: point(name="A", x=-0.3, y=0.0), point(name="B", x=0.3, y=0.0)
> add = line(p1="A", p2="B")

## 2. Circle & Distance
> add = circle(center="A", point="B")
> add = distance(p1="A", p2="B")

## 3. Midpoint & Perpendicular Bisector
> construct = midpoint(p1="A", p2="B")
> construct = perpendicular_bisector(p1="A", p2="B")

## 4. Move Disk & Zoom & Pan
> move_disk(target="A", tol=0.1)
> zoom >= 2.0
> pan(min=15.0)
''';

        final tutorial = Tutorial.fromMarkdown(md);
        expect(tutorial.steps.length, equals(4));

        final controller = TutorialController(scene, tutorial);

        // Step 1: Setup & Line
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        controller.nextStep();

        // Step 2: Circle & Distance
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        controller.nextStep();

        // Step 3: Midpoint & Perpendicular Bisector
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        controller.nextStep();

        // Step 4: Move Disk & Zoom & Pan
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        expect(scene.data.transform.zoom, greaterThanOrEqualTo(2.0));
        expect(scene.data.transform.pan.distance, greaterThanOrEqualTo(15.0));
        expect(
          scene.data.transform
              .diskToView(const HyperbolicPoint(-0.3, 0.0))
              .magnitude,
          lessThanOrEqualTo(0.1),
        );

        controller.dispose();
      },
    );

    test(
      'All built-in tutorials parse and complete end-to-end with doItForMe',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        expect(kBuiltInTutorials.length, greaterThanOrEqualTo(10));

        for (final asset in kBuiltInTutorials) {
          final file = File(asset.assetPath);
          expect(
            file.existsSync(),
            isTrue,
            reason: '${asset.assetPath} missing',
          );
          final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
          expect(
            tutorial.steps,
            isNotEmpty,
            reason: '${asset.assetPath} has no steps',
          );

          final scene = SceneView(app.manager, app.settings, SceneData());
          app.manager.current.scene = scene;
          final controller = TutorialController(scene, tutorial);

          for (int i = 0; i < tutorial.steps.length; i++) {
            if (!controller.isContinueEnabled) {
              controller.doItForMe();
            }
            expect(
              controller.isContinueEnabled,
              isTrue,
              reason:
                  '${asset.assetPath} step ${i + 1} (${controller.currentStep?.title}) not satisfied after doItForMe',
            );
            controller.nextStep();
          }

          expect(
            controller.isCompleted,
            isTrue,
            reason: '${asset.assetPath} did not complete',
          );
          controller.dispose();
        }
      },
    );

    test(
      'Every step in all built-in tutorials has a UI highlight or canvas cue',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        for (final asset in kBuiltInTutorials) {
          final file = File(asset.assetPath);
          final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
          final scene = SceneView(app.manager, app.settings, SceneData());
          app.manager.current.scene = scene;
          final controller = TutorialController(scene, tutorial);

          for (int i = 0; i < tutorial.steps.length; i++) {
            final step = controller.currentStep!;
            final highlightId = controller.currentHighlightId;
            final cue = controller.canvasCue;
            final hasUiHighlight =
                highlightId != null && highlightId != 'canvas.main';
            expect(
              hasUiHighlight || cue != null,
              isTrue,
              reason:
                  '${asset.assetPath} step ${i + 1} (${step.title}) has neither a specific UI highlight nor a canvasCue (highlightId=$highlightId)',
            );

            if (!controller.isContinueEnabled) {
              controller.doItForMe();
            }
            controller.nextStep();
          }
          controller.dispose();
        }
      },
    );

    test(
      'Tutorial 4 intersection step cues first circle then second circle',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final file = File('assets/tutorials/04_midpoint.md');
        final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;
        final controller = TutorialController(scene, tutorial);

        // Step 1: Setup Segment AB
        controller.nextStep();
        // Step 2: Draw Intermediate Circles
        controller.doItForMe();
        controller.nextStep();

        // Step 3: Intersect the Two Circles
        expect(
          controller.currentStep?.title,
          equals('Intersect the Two Circles'),
        );
        final circles = scene.data.objects.whereType<CircleObject>().toList();
        final lineAB = scene.data.objects.whereType<LineObject>().first;
        expect(circles.length, equals(2));

        // Select intersection tool so canvasCue evaluates the construct directive.
        scene.currentTool.value = HyperbolicTool.intersection;

        final cue1 = controller.canvasCue;
        expect(cue1, isNotNull);
        expect(cue1!.kind, equals(TutorialCueKind.tapHand));
        expect(
          (cue1.point!.euclideanDistance(circles[0].circle!.euclideanCenter) -
                  circles[0].circle!.euclideanRadius)
              .abs(),
          lessThan(1e-6),
        );
        expect(lineAB.line!.containsPoint(cue1.point!, eps: 1e-3), isFalse);

        // After selecting the first circle, cue moves to the second circle.
        scene.creationFirstObjId = circles[0].id;
        final cue2 = controller.canvasCue;
        expect(cue2, isNotNull);
        expect(cue2!.kind, equals(TutorialCueKind.tapHand));
        expect(
          (cue2.point!.euclideanDistance(circles[1].circle!.euclideanCenter) -
                  circles[1].circle!.euclideanRadius)
              .abs(),
          lessThan(1e-6),
        );
        expect(cue2.point!.euclideanDistance(cue1.point!), greaterThan(0.1));

        // Intersecting the line with a circle does not satisfy the step.
        scene.creationFirstObjId = null;
        scene.createIntersection(lineAB.id, circles[0].id);
        expect(controller.isContinueEnabled, isFalse);
        scene.undoManager.undo();

        // Intersecting the two circles satisfies the step and creates x1, x2.
        scene.createIntersection(circles[0].id, circles[1].id);
        expect(controller.isContinueEnabled, isTrue);

        // Step 4: Draw and Rename the Perpendicular Bisector (line between x1 and x2)
        controller.nextStep();
        expect(
          controller.currentStep?.title,
          equals('Draw and Rename the Perpendicular Bisector'),
        );
        scene.currentTool.value = HyperbolicTool.line;

        final x1 = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'x1',
        );
        final x2 = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'x2',
        );

        final lineCue1 = controller.canvasCue;
        expect(lineCue1, isNotNull);
        expect(lineCue1!.kind, equals(TutorialCueKind.pulsePoint));
        expect(lineCue1.point!.euclideanDistance(x1.point), lessThan(1e-6));

        scene.creationFirstObjId = x1.id;
        final lineCue2 = controller.canvasCue;
        expect(lineCue2, isNotNull);
        expect(lineCue2!.kind, equals(TutorialCueKind.pulsePoint));
        expect(lineCue2.point!.euclideanDistance(x2.point), lessThan(1e-6));

        scene.creationFirstObjId = null;
        scene.createLine(x1.id, x2.id, style: LineStyle.fullLine);
        expect(controller.isContinueEnabled, isTrue);

        // Step 5: Mark the Midpoint via intersection of AB and bisector line
        controller.nextStep();
        expect(controller.currentStep?.title, equals('Mark the Midpoint'));
        expect(controller.isContinueEnabled, isFalse);
        final step5Text = controller.currentStep!.directives
            .whereType<ConstructDirective>()
            .first
            .statusText(scene);
        expect(
          step5Text,
          contains(
            'Find the intersection between the line from A to B and the line from x1 to x2',
          ),
        );
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);

        controller.dispose();
      },
    );

    testWidgets(
      'TutorialCard interactions: Continue, Back, Reset, Do it for me, Minimize, Finish, Close',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        const md = '''
# Interactive Card Test

## 1. Welcome
Welcome to the card test.
> reset
> setup: point(name="A", x=-0.2, y=0.0)
> ok

## 2. Place Point B
Select point tool and place B.
> tool = point
> add = point(name="B", x=0.3, y=0.2)

## 3. Done
All done.
> ok
''';

        app.manager.startTutorial(Tutorial.fromMarkdown(md));
        await tester.pumpAndSettle();

        // Step 1: Welcome
        expect(find.byType(TutorialCard), findsOneWidget);
        expect(find.text('Welcome'), findsOneWidget);
        expect(find.text('Back'), findsNothing);

        final nextBtn1 = tester.widget<ElevatedButton>(
          find.byKey(const ValueKey('tutorial-next-btn')),
        );
        expect(nextBtn1.onPressed, isNotNull);

        // Advance to Step 2
        await tester.tap(find.byKey(const ValueKey('tutorial-next-btn')));
        await tester.pumpAndSettle();

        expect(find.text('Place Point B'), findsOneWidget);
        expect(find.text('Back'), findsOneWidget);
        final nextBtn2Disabled = tester.widget<ElevatedButton>(
          find.byKey(const ValueKey('tutorial-next-btn')),
        );
        expect(nextBtn2Disabled.onPressed, isNull);
        expect(
          find.byKey(const ValueKey('tutorial-do-it-for-me-btn')),
          findsOneWidget,
        );

        // Minimize and restore
        await tester.tap(
          find.descendant(
            of: find.byType(TutorialCard),
            matching: find.byIcon(Icons.remove),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Place Point B'), findsNothing);
        expect(find.byIcon(Icons.open_in_full), findsOneWidget);

        await tester.tap(find.byIcon(Icons.open_in_full));
        await tester.pumpAndSettle();
        expect(find.text('Place Point B'), findsOneWidget);

        // Back button goes back to Step 1
        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();
        expect(find.text('Welcome'), findsOneWidget);

        // Forward to Step 2 again
        await tester.tap(find.byKey(const ValueKey('tutorial-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('Place Point B'), findsOneWidget);

        // Select point tool -> canvas cue overlay renders pulsePoint for B
        app.manager.current.scene!.currentTool.value = HyperbolicTool.point;
        await tester.pumpAndSettle();
        expect(find.byType(TutorialCanvasOverlay), findsOneWidget);
        expect(app.manager.activeTutorial.value!.canvasCue, isNotNull);

        // Tap "Do it for me" -> satisfies directive and enables Continue
        await tester.tap(
          find.byKey(const ValueKey('tutorial-do-it-for-me-btn')),
        );
        await tester.pumpAndSettle();

        final nextBtn2Enabled = tester.widget<ElevatedButton>(
          find.byKey(const ValueKey('tutorial-next-btn')),
        );
        expect(nextBtn2Enabled.onPressed, isNotNull);
        expect(
          find.descendant(
            of: find.byType(TutorialCard),
            matching: find.byIcon(Icons.check_circle),
          ),
          findsWidgets,
        );

        // Tap Reset step button (does not crash, keeps card mounted)
        await tester.tap(
          find.descendant(
            of: find.byType(TutorialCard),
            matching: find.byIcon(Icons.refresh),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TutorialCard), findsOneWidget);

        // Advance to Step 3 (final step)
        await tester.tap(find.byKey(const ValueKey('tutorial-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('Done'), findsOneWidget);

        // Tap Finish (keep scene) -> skips completion dialog & closes card
        expect(find.text('Finish (keep scene)'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('tutorial-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('Tutorial Completed!'), findsNothing);
        expect(find.byType(TutorialCard), findsNothing);

        // Start again and verify Close button dismisses the card
        app.manager.startTutorial(Tutorial.fromMarkdown(md));
        await tester.pumpAndSettle();
        expect(find.byType(TutorialCard), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(TutorialCard),
            matching: find.byIcon(Icons.close),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TutorialCard), findsNothing);
      },
    );

    testWidgets(
      'Pulsing TutorialHighlight preserves TapToEditText focus and input across pulse cycles',
      (tester) async {
        TutorialHighlight.forceAnimationInTests = true;
        addTearDown(() => TutorialHighlight.forceAnimationInTests = null);

        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final file = File('assets/tutorials/02_distance_and_boundary.md');
        final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
        app.manager.startTutorial(tutorial);
        await tester.pump();

        final controller = app.manager.activeTutorial.value!;
        // Step 1 -> Step 2 (Measure distance d1) -> Step 3 (Rename d1 to R)
        controller.nextStep();
        controller.doItForMe();
        controller.nextStep();
        await tester.pump();

        final scene = app.manager.current.scene!;
        final d1 = scene.data.objects.whereType<NumberObject>().firstWhere(
          (n) => n.name == 'A-B',
        );
        scene.selectObject(d1);
        await tester.pump();

        expect(controller.currentHighlightId, equals('edit.name'));

        // Tap the highlighted object name editor to enter edit mode.
        final editorFinder = find.byKey(ValueKey('${d1.id}_name'));
        expect(editorFinder, findsOneWidget);
        await tester.tap(editorFinder);
        await tester.pump();
        await tester.pump();

        final textFieldFinder = find.descendant(
          of: editorFinder,
          matching: find.byType(TextField),
        );
        expect(textFieldFinder, findsOneWidget);
        expect(
          tester.widget<TextField>(textFieldFinder).focusNode?.hasFocus,
          isTrue,
        );

        await tester.enterText(textFieldFinder, 'R');
        await tester.pump();

        // Advance through more than a full 2-second pulse cycle (0 -> 1 -> 0 -> 1)
        // so pulse crosses 0.01 multiple times.
        for (int i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            textFieldFinder,
            findsOneWidget,
            reason: 'TextField lost editing state at tick $i',
          );
          final tf = tester.widget<TextField>(textFieldFinder);
          expect(
            tf.focusNode?.hasFocus,
            isTrue,
            reason: 'TextField lost focus at tick $i',
          );
          expect(
            tf.controller?.text,
            equals('R'),
            reason: 'TextField lost text at tick $i',
          );
        }

        // Submit the rename and verify the tutorial step is satisfied.
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(d1.name, equals('R'));
        expect(controller.isContinueEnabled, isTrue);

        // Close tutorial so the repeating animation controller stops before test teardown.
        app.manager.closeTutorial(keepScene: false);
        await tester.pump();
      },
    );

    test(
      'Angle Bisector tutorial step 4 creates both equal-radius circles and step 5 intersects them',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        final md = File(
          'assets/tutorials/06_angle_bisector.md',
        ).readAsStringSync();
        final tutorial = Tutorial.fromMarkdown(md);
        final controller = TutorialController(scene, tutorial);

        // Step 1 (Setup) -> Step 2 (Auxiliary circle)
        controller.nextStep();
        controller.doItForMe();
        expect(scene.data.objects.whereType<CircleObject>().length, equals(1));

        // Step 3 (Intersect circle with both rays -> x1 and x2)
        controller.nextStep();
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        expect(
          scene.data.objects.whereType<PointObject>().any(
            (p) => p.name == 'x1',
          ),
          isTrue,
        );
        expect(
          scene.data.objects.whereType<PointObject>().any(
            (p) => p.name == 'x2',
          ),
          isTrue,
        );

        // Step 4 (Two equal-radius circles centered at x1 and x2)
        controller.nextStep();
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        expect(scene.data.objects.whereType<CircleObject>().length, equals(3));

        // Step 5 (Intersect the two new circles)
        controller.nextStep();
        expect(controller.isContinueEnabled, isFalse);
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);
        final interConstraints = scene.data.constraints
            .whereType<IntersectionConstraint>()
            .toList();
        expect(interConstraints.length, greaterThanOrEqualTo(4));

        // Step 6 (Draw the Angle Bisector with Line tool: cues A and x3/x4, not P)
        controller.nextStep();
        expect(controller.isContinueEnabled, isFalse);
        scene.currentTool.value = HyperbolicTool.line;
        final ptA = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'A',
        );
        final ptP = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'P',
        );

        final cueFirst = controller.canvasCue;
        expect(cueFirst, isNotNull);
        expect(cueFirst!.kind, equals(TutorialCueKind.pulsePoint));
        expect(cueFirst.point!.euclideanDistance(ptA.point), lessThan(1e-6));

        scene.creationFirstObjId = ptA.id;
        final cueSecond = controller.canvasCue;
        expect(cueSecond, isNotNull);
        expect(cueSecond!.kind, equals(TutorialCueKind.pulsePoint));
        // Second cue must be an intersection point on the bisector, NOT P or A.
        expect(
          cueSecond.point!.euclideanDistance(ptP.point),
          greaterThan(0.05),
        );
        expect(
          cueSecond.point!.euclideanDistance(ptA.point),
          greaterThan(0.05),
        );

        scene.creationFirstObjId = null;
        controller.doItForMe();
        expect(controller.isContinueEnabled, isTrue);

        controller.dispose();
      },
    );

    test(
      'Tutorials can hide objects in setup (hidden=true) and via hide directive',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        // Tutorial 7 hides point A in setup while keeping P and L visible.
        final md7 = File(
          'assets/tutorials/07_perpendicular_on_line.md',
        ).readAsStringSync();
        final ctrl7 = TutorialController(scene, Tutorial.fromMarkdown(md7));
        final ptA = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'A',
        );
        final ptP = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'P',
        );
        final lnL = scene.data.objects.whereType<LineObject>().firstWhere(
          (l) => l.name == 'L',
        );
        expect(ptA.visible, isFalse);
        expect(ptP.visible, isTrue);
        expect(lnL.visible, isTrue);
        ctrl7.dispose();

        // Standalone hide = ... directive hides named objects on step start.
        const hideMd = '''
# Hide Directive Test

## 1. Setup
> reset
> setup: point(name="X", x=0.0, y=0.0), point(name="Y", x=0.3, y=0.0)
> ok

## 2. Hide X
> hide = X
> ok
''';
        final ctrlHide = TutorialController(
          scene,
          Tutorial.fromMarkdown(hideMd),
        );
        final ptX = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'X',
        );
        final ptY = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'Y',
        );
        expect(ptX.visible, isTrue);
        expect(ptY.visible, isTrue);
        ctrlHide.nextStep();
        expect(ptX.visible, isFalse);
        expect(ptY.visible, isTrue);
        ctrlHide.dispose();
      },
    );

    test('Route /tutorial/:id resolves and loads tutorial by number', () async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();
      await app.manager.statusStream().firstWhere(
        (s) => s == LoadingStatus.loaded,
      );

      final holder7 = app.manager.findTutorial('7');
      expect(holder7, isNotNull);
      expect(holder7!.path, equals('/tutorial/7'));
      expect(app.manager.findTutorial('07')?.path, equals('/tutorial/7'));

      app.manager.checkNavigation({'tutorial': '7'});
      await app.manager.statusStream().firstWhere(
        (s) =>
            s == LoadingStatus.loaded &&
            app.manager.activeTutorial.value != null,
      );
      expect(
        app.manager.activeTutorial.value!.tutorial.title,
        contains('Perpendicular Through a Point on a Line'),
      );
      app.manager.closeTutorial(keepScene: false);
    });

    testWidgets(
      'Starting a tutorial while a tool is active cancels the tool and shows save/discard dialog',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        final scene = app.manager.current.scene!;
        final pt = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
        expect(app.manager.unsaved.value, isTrue);

        // Activate Circle tool and start a 2-click creation.
        scene.currentTool.value = HyperbolicTool.circle;
        scene.creationFirstObjId = pt.id;
        scene.requestRepaintScene();
        await tester.pumpAndSettle();

        // Open drawer, expand Tutorials, and tap Tutorial 1.
        await tester.tap(find.byKey(const ValueKey('drawer-menu-btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tutorials'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('1. Introduction: Using the Geometry Tool'));
        await tester.pumpAndSettle();

        // Active tool and in-progress creation are cancelled immediately,
        // and the Save/Discard dialog is shown.
        expect(scene.currentTool.value, equals(HyperbolicTool.select));
        expect(scene.creationFirstObjId, isNull);
        expect(find.byKey(const ValueKey('check-discard')), findsOneWidget);

        // Tapping Discard launches the tutorial.
        await tester.tap(find.byKey(const ValueKey('check-discard')));
        await tester.pumpAndSettle();
        expect(app.manager.activeTutorial.value, isNotNull);
        expect(
          app.manager.activeTutorial.value!.tutorial.title,
          contains('Introduction'),
        );

        app.manager.closeTutorial(keepScene: false);
        await tester.pump();
      },
    );

    testWidgets(
      'Starting Tutorial 6 from menu immediately renders TutorialCard and setup objects',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        // Start from empty drawing, open drawer, expand Tutorials, tap Tutorial 6.
        await tester.tap(find.byKey(const ValueKey('drawer-menu-btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tutorials'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('6. Angle Bisector'));
        await tester.pumpAndSettle();

        // TutorialCard and setup objects (A, P, Q, AP, AQ) must render
        // immediately without needing to reopen the drawer.
        expect(find.byType(TutorialCard), findsOneWidget);
        expect(find.text('Setup Two Rays Sharing Point A'), findsOneWidget);
        final scene = app.manager.current.scene!;
        expect(
          scene.data.objects.whereType<PointObject>().length,
          greaterThanOrEqualTo(3),
        );
        expect(
          scene.data.objects.whereType<LineObject>().length,
          greaterThanOrEqualTo(2),
        );

        app.manager.closeTutorial(keepScene: false);
        await tester.pump();
      },
    );

    test(
      'Tutorial 9 intersects circles, constructs segments A-x1 and B-x1, and hides circles',
      () {
        final raw = File(
          'assets/tutorials/09_equilateral_triangle.md',
        ).readAsStringSync();
        final tutorial = Tutorial.fromMarkdown(raw);
        expect(tutorial.steps.length, equals(6));

        // Step 3 must intersect the two circles, not use equilateral_triangle.
        final step3 = tutorial.steps[2];
        expect(
          step3.directives.whereType<ConstructDirective>().any(
            (d) => d.kind == ConstructKind.intersection,
          ),
          isTrue,
        );
        expect(
          step3.directives.whereType<ConstructDirective>().any(
            (d) => d.kind == ConstructKind.equilateralTriangle,
          ),
          isFalse,
        );

        // Step 4 must construct segments A-x1 and B-x1.
        final step4Lines = tutorial.steps[3].directives
            .whereType<AddLineDirective>()
            .toList();
        expect(step4Lines.length, equals(2));
        expect(step4Lines[0].style, equals(LineStyle.segment));
        expect(step4Lines[0].p1Name, equals('A'));
        expect(step4Lines[0].p2Name, equals('x1'));
        expect(step4Lines[1].style, equals(LineStyle.segment));
        expect(step4Lines[1].p1Name, equals('B'));
        expect(step4Lines[1].p2Name, equals('x1'));

        // Step 5 must require hiding the intermediate circles.
        expect(
          tutorial.steps[4].directives.whereType<HideIntermediatesDirective>(),
          isNotEmpty,
        );

        // Execute end-to-end with doItForMe and verify both circles end hidden.
        final app = MyApp.fullApp();
        final scene = SceneView(app.manager, app.settings, SceneData());
        final ctrl = TutorialController(scene, tutorial);
        for (int i = 0; i < tutorial.steps.length; i++) {
          ctrl.doItForMe();
          if (i < tutorial.steps.length - 1) {
            expect(
              ctrl.isContinueEnabled,
              isTrue,
              reason: 'Tutorial 9 step ${i + 1} should complete',
            );
            ctrl.nextStep();
          }
        }
        final circles = scene.data.objects.whereType<CircleObject>().toList();
        expect(circles.length, equals(2));
        expect(circles.every((c) => !c.visible), isTrue);
        final segments = scene.data.objects
            .whereType<LineObject>()
            .where((l) => l.lineStyle == LineStyle.segment)
            .toList();
        expect(segments.length, equals(3));
        expect(segments.every((s) => s.visible), isTrue);
        ctrl.dispose();
        scene.dispose();
      },
    );

    test(
      'Every built-in tutorial only uses tools unlocked by prior tutorials',
      () {
        final app = MyApp.fullApp();
        app.settings.showAllTools.value = false;
        app.settings.completedTutorials.clear();
        final scene = SceneView(app.manager, app.settings, SceneData());

        for (final asset in kBuiltInTutorials) {
          final file = File(asset.assetPath);
          if (!file.existsSync()) continue;
          final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());

          for (final step in tutorial.steps) {
            final toolDirectives = step.directives
                .whereType<ToolDirective>()
                .toList();
            for (final td in toolDirectives) {
              expect(
                scene.isToolUnlocked(td.targetTool),
                isTrue,
                reason:
                    '${asset.assetPath} step ${step.stepNumber} selects '
                    'locked tool ${td.targetTool.name}',
              );
            }
            for (final cd in step.directives.whereType<ConstructDirective>()) {
              final HyperbolicTool? matchingTool = switch (cd.kind) {
                ConstructKind.midpoint => HyperbolicTool.midpoint,
                ConstructKind.perpendicularBisector =>
                  HyperbolicTool.perpendicularBisector,
                ConstructKind.perpendicular => HyperbolicTool.perpendicular,
                ConstructKind.angleBisector => HyperbolicTool.angleBisector,
                ConstructKind.equilateralTriangle =>
                  HyperbolicTool.equilateralTriangle,
                _ => null,
              };
              if (matchingTool != null && !scene.isToolUnlocked(matchingTool)) {
                // Only allowed if the step explicitly directs a basic unlocked
                // tool (e.g. Line tool in Tutorial 6 to draw the angle bisector).
                expect(
                  toolDirectives.any((t) => scene.isToolUnlocked(t.targetTool)),
                  isTrue,
                  reason:
                      '${asset.assetPath} step ${step.stepNumber} requires '
                      'construct=${cd.kind.name} before ${matchingTool.name} '
                      'is unlocked',
                );
              }
            }
          }

          app.settings.completedTutorials.add(asset.assetPath);
        }

        scene.dispose();
      },
    );

    testWidgets(
      'Opening Help or updating Settings during a tutorial does not prompt Save/Discard or reload',
      (tester) async {
        final settings = Settings();
        final manager = FileManager(settings);
        manager.driveAccess.isTesting = true;
        final app = MyApp(settings, manager, '/tutorial/7');
        await app.initialize();
        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        expect(manager.activeTutorial.value, isNotNull);
        expect(
          app.router.routerDelegate.currentConfiguration.uri.path,
          equals('/tutorial/7'),
        );
        final initialTutorialController = manager.activeTutorial.value;
        final initialScene = manager.current.scene!;

        // Make an edit so unsaved becomes true.
        initialScene.createFreePoint(const HyperbolicPoint(0.2, 0.2));
        expect(manager.unsaved.value, isTrue);

        // Push Settings route and pop back; no Save/Discard dialog should
        // appear and the tutorial should remain intact.
        app.router.push('/settings');
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-discard')), findsNothing);
        app.router.pop();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-discard')), findsNothing);
        expect(
          identical(manager.activeTutorial.value, initialTutorialController),
          isTrue,
        );

        // Trigger a settings notification (such as saving/toggling a macro).
        settings.notify();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-discard')), findsNothing);
        expect(
          identical(manager.activeTutorial.value, initialTutorialController),
          isTrue,
        );

        // Finishing the tutorial returns the route to /scene without prompting
        // Save/Discard or reloading the tutorial.
        manager.finishTutorial();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-discard')), findsNothing);
        expect(manager.activeTutorial.value, isNull);
        expect(manager.unsaved.value, isTrue);
        expect(
          app.router.routerDelegate.currentConfiguration.uri.path,
          equals('/scene'),
        );

        // Subsequent settings updates on /scene also do not reload the tutorial
        // or show Save/Discard.
        settings.notify();
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-discard')), findsNothing);
        expect(manager.activeTutorial.value, isNull);
      },
    );

    testWidgets(
      'Quitting a deep-linked tutorial resets route to /scene without reloading',
      (tester) async {
        final settings = Settings();
        final manager = FileManager(settings);
        manager.driveAccess.isTesting = true;
        final app = MyApp(settings, manager, '/tutorial/3');
        await app.initialize();
        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        expect(manager.activeTutorial.value, isNotNull);
        expect(
          app.router.routerDelegate.currentConfiguration.uri.path,
          equals('/tutorial/3'),
        );

        manager.closeTutorial(keepScene: false);
        await tester.pumpAndSettle();
        expect(manager.activeTutorial.value, isNull);
        expect(
          app.router.routerDelegate.currentConfiguration.uri.path,
          equals('/scene'),
        );

        settings.notify();
        await tester.pumpAndSettle();
        expect(manager.activeTutorial.value, isNull);
      },
    );

    test(
      'Tutorial 10 step 3 cues center P then highlights radius d1 instead of canvas tap',
      () {
        final app = MyApp.fullApp();
        app.settings.showAllTools.value = true;
        final scene = SceneView(app.manager, app.settings, SceneData());
        final raw = File(
          'assets/tutorials/10_compass_transfer.md',
        ).readAsStringSync();
        final tutorial = Tutorial.fromMarkdown(raw);
        final ctrl = TutorialController(scene, tutorial);

        // Step 1 -> Step 2 (measure distance d1) -> Step 3 (circle at P, radius d1).
        ctrl.nextStep();
        ctrl.doItForMe();
        ctrl.nextStep();

        // Select Circle (Radius) tool so the AddCircleDirective is active.
        scene.currentTool.value = HyperbolicTool.circleRadius;
        final p = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'P',
        );

        // Before picking P: canvas cue pulses P.
        expect(ctrl.canvasCue, isNotNull);
        expect(ctrl.canvasCue!.kind, equals(TutorialCueKind.pulsePoint));
        expect(
          ctrl.canvasCue!.point!.hyperbolicDistance(p.point),
          lessThan(1e-6),
        );

        // After picking P: no canvas tap hand to the right of P; highlight d1.
        scene.creationFirstObjId = p.id;
        expect(ctrl.canvasCue, isNull);
        expect(ctrl.currentHighlightId, equals('object.A-B'));

        // Complete step 3 (circle c1), move to step 4 (point on c1).
        ctrl.doItForMe();
        expect(ctrl.isCurrentStepSatisfied, isTrue);
        ctrl.nextStep();

        // Step 4: select Point on Object tool; canvas cue taps circle c1.
        scene.currentTool.value = HyperbolicTool.pointOnLine;
        expect(ctrl.canvasCue, isNotNull);
        expect(ctrl.canvasCue!.kind, equals(TutorialCueKind.tapHand));
        ctrl.doItForMe();
        expect(ctrl.isCurrentStepSatisfied, isTrue);

        final p1 = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'p1',
        );
        final a = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'A',
        );
        final b = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'B',
        );
        final targetDist = a.point.hyperbolicDistance(b.point);
        expect(p.point.hyperbolicDistance(p1.point), closeTo(targetDist, 1e-4));

        // Dragging p1 keeps it constrained to circle c1 (distance from P preserved).
        scene.data.graph.dragPoint(
          p1.id,
          HyperbolicPoint(p.point.x, p.point.y + 0.4),
        );
        expect(p.point.hyperbolicDistance(p1.point), closeTo(targetDist, 1e-3));

        // Step 5: create segment P -> p1.
        ctrl.nextStep();
        ctrl.doItForMe();
        expect(ctrl.isCurrentStepSatisfied, isTrue);
        final copiedSegs = scene.data.objects
            .whereType<LineObject>()
            .where((l) => l.lineStyle == LineStyle.segment)
            .toList();
        expect(copiedSegs.length, equals(2));

        ctrl.dispose();
        scene.dispose();
      },
    );

    test(
      'Built-in tutorials are numbered sequentially 1 through N without gaps',
      () {
        final tutorials = kBuiltInTutorials;
        expect(tutorials.length, equals(17));
        for (int i = 0; i < tutorials.length; i++) {
          final expectedNum = i + 1;
          final expectedPrefix = expectedNum.toString().padLeft(2, '0');
          expect(
            tutorials[i].assetPath.startsWith(
              'assets/tutorials/${expectedPrefix}_',
            ),
            isTrue,
            reason:
                'Tutorial ${i + 1} has unexpected path ${tutorials[i].assetPath}',
          );
          expect(
            tutorials[i].title.startsWith('$expectedNum. '),
            isTrue,
            reason:
                'Tutorial ${i + 1} has unexpected title "${tutorials[i].title}"',
          );
        }
      },
    );

    test(
      'Tutorial 14 accepts connecting p1 to x2 when x2 is on the same side as p1',
      () {
        final app = MyApp.fullApp();
        app.settings.showAllTools.value = true;
        final scene = SceneView(app.manager, app.settings, SceneData());
        final md = File(
          'assets/tutorials/14_saccheri_quadrilateral.md',
        ).readAsStringSync();
        final tutorial = Tutorial.fromMarkdown(md);
        final ctrl = TutorialController(scene, tutorial);

        // Step 1 (Setup) -> Step 6 (Intersection) via doItForMe
        ctrl.nextStep(); // Step 2: perpendiculars
        ctrl.doItForMe();
        ctrl.nextStep(); // Step 3: point on l1
        ctrl.doItForMe();
        ctrl.nextStep(); // Step 4: distance
        ctrl.doItForMe();
        ctrl.nextStep(); // Step 5: circle
        ctrl.doItForMe();
        ctrl.nextStep(); // Step 6: intersection (x1, x2)
        ctrl.doItForMe();
        ctrl.nextStep(); // Step 7: segment p1 -> x1|x2

        final p1 = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'p1',
        );
        final x2 = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'x2',
        );
        final a = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'A',
        );

        // Connecting p1 to x2 satisfies Step 7!
        scene.currentTool.value = HyperbolicTool.segment;
        scene.createLine(p1.id, x2.id, style: LineStyle.segment);
        expect(ctrl.isCurrentStepSatisfied, isTrue);

        // Step 8: measuring both summit angles and switching to degrees satisfies Step 8!
        ctrl.nextStep();
        final b = scene.data.objects.whereType<PointObject>().firstWhere(
          (o) => o.name == 'B',
        );
        scene.currentTool.value = HyperbolicTool.measureAngle;
        final ang1 = scene.createAngleMeasurement(a.id, p1.id, x2.id);
        final ang2 = scene.createAngleMeasurement(p1.id, x2.id, b.id);
        scene.setNumberUnit(ang1, NumberUnit.angleDegrees);
        scene.setNumberUnit(ang2, NumberUnit.angleDegrees);
        expect(ctrl.isCurrentStepSatisfied, isTrue);

        ctrl.dispose();
        scene.dispose();
      },
    );

    test(
      'pickClearCurveTapPoint avoids intersections between two crossing curves',
      () {
        final app = MyApp.fullApp();
        app.settings.showAllTools.value = true;
        final scene = SceneView(app.manager, app.settings, SceneData());
        final a = scene.createFreePoint(const HyperbolicPoint(-0.4, 0.0));
        final b = scene.createFreePoint(const HyperbolicPoint(0.4, 0.0));
        final c = scene.createFreePoint(const HyperbolicPoint(0.0, -0.4));
        final d = scene.createFreePoint(const HyperbolicPoint(0.0, 0.4));
        final horiz = scene.createLine(a.id, b.id);
        final vert = scene.createLine(c.id, d.id);

        // The two diameters intersect at (0, 0), which is also their midpoint.
        final tapHoriz = pickClearCurveTapPoint(scene, horiz);
        final tapVert = pickClearCurveTapPoint(scene, vert);
        expect(tapHoriz, isNotNull);
        expect(tapVert, isNotNull);
        // Neither tap point should sit near the intersection at the origin!
        expect(tapHoriz!.magnitude, greaterThan(0.15));
        expect(tapVert!.magnitude, greaterThan(0.15));
        // Each tap point should still lie on its respective curve.
        expect(horiz.line!.containsPoint(tapHoriz, eps: 1e-3), isTrue);
        expect(vert.line!.containsPoint(tapVert, eps: 1e-3), isTrue);

        scene.dispose();
      },
    );

    test('Tutorial 5 constructs a point on line AB via a second line', () async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      final file = File('assets/tutorials/05_point_on_line_and_hide.md');
      final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
      expect(tutorial.steps.length, equals(5));

      final scene = SceneView(app.manager, app.settings, SceneData());
      app.manager.current.scene = scene;
      final ctrl = TutorialController(scene, tutorial);

      // Step 1: Setup Line AB (A, B, AB).
      expect(scene.data.objects.whereType<PointObject>().length, equals(2));
      expect(scene.data.objects.whereType<LineObject>().length, equals(1));
      expect(
        scene.data.objects.whereType<LineObject>().first.name,
        equals('AB'),
      );
      expect(ctrl.isContinueEnabled, isTrue);
      ctrl.nextStep();

      // Step 2: Place two points p1 and p2 on opposite sides of AB.
      expect(ctrl.isContinueEnabled, isFalse);
      scene.currentTool.value = HyperbolicTool.point;
      final p1 = scene.createFreePoint(const HyperbolicPoint(0.0, 0.35));
      expect(p1.name, equals('p1'));
      expect(ctrl.isContinueEnabled, isFalse);
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.0, -0.35));
      expect(p2.name, equals('p2'));
      expect(ctrl.isContinueEnabled, isTrue);
      ctrl.nextStep();

      // Step 3: Draw the second line l1 through p1 and p2.
      expect(ctrl.isContinueEnabled, isFalse);
      scene.currentTool.value = HyperbolicTool.line;
      final l1 = scene.createLine(p1.id, p2.id, style: LineStyle.fullLine);
      expect(l1.name, equals('L1'));
      expect(ctrl.isContinueEnabled, isTrue);
      ctrl.nextStep();

      // Step 4: Intersect AB and l1 to create x1 on AB.
      expect(ctrl.isContinueEnabled, isFalse);
      final ab = scene.data.objects.whereType<LineObject>().firstWhere(
        (l) => l.name == 'AB',
      );
      scene.currentTool.value = HyperbolicTool.intersection;
      scene.createIntersection(ab.id, l1.id);
      expect(ctrl.isContinueEnabled, isTrue);
      final x1 = scene.data.objects.whereType<PointObject>().firstWhere(
        (p) => p.name == 'x1',
      );
      expect(ab.line!.containsPoint(x1.point, eps: 1e-3), isTrue);

      // Step 5: Complete.
      ctrl.nextStep();
      expect(ctrl.isContinueEnabled, isTrue);
      ctrl.nextStep();
      expect(ctrl.isCompleted, isTrue);

      ctrl.dispose();
      scene.dispose();
    });

    test(
      'Tutorial 8 step 2 rejects a circle too small to cross L and accepts one crossing L',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final file = File('assets/tutorials/08_drop_perpendicular.md');
        final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;
        final ctrl = TutorialController(scene, tutorial);

        // Step 1: Setup Line L and External Point P -> Step 2: Circle crossing L
        ctrl.nextStep();
        scene.currentTool.value = HyperbolicTool.circle;
        final ptP = scene.data.objects.whereType<PointObject>().firstWhere(
          (p) => p.name == 'P',
        );

        // A small circle above L does not satisfy Step 2.
        final tooClose = scene.createFreePoint(
          const HyperbolicPoint(0.0, 0.25),
        );
        scene.createCircle(ptP.id, tooClose.id);
        expect(ctrl.isContinueEnabled, isFalse);

        // A circle reaching past L crosses L in two points and satisfies Step 2.
        final pastL = scene.createFreePoint(const HyperbolicPoint(0.0, -0.15));
        scene.createCircle(ptP.id, pastL.id);
        expect(ctrl.isContinueEnabled, isTrue);

        ctrl.dispose();
        scene.dispose();
      },
    );

    test(
      'Angle numbers can toggle between radians and degrees and sums inherit degrees',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final scene = SceneView(app.manager, app.settings, SceneData());
        final a = scene.createFreePoint(const HyperbolicPoint(0.4, 0.0));
        final v = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
        final b = scene.createFreePoint(const HyperbolicPoint(0.0, 0.4));
        final ang = scene.createAngleMeasurement(a.id, v.id, b.id);

        // Right angle: pi/2 radians = 90 degrees.
        expect(ang.unit, equals(NumberUnit.angleRadians));
        expect(ang.displayValue, closeTo(1.5708, 1e-3));

        scene.setNumberUnit(ang, NumberUnit.angleDegrees);
        expect(ang.unit, equals(NumberUnit.angleDegrees));
        expect(ang.displayValue, closeTo(90.0, 1e-2));

        // Undo restores radians; redo restores degrees.
        scene.undoManager.undo();
        expect(ang.unit, equals(NumberUnit.angleRadians));
        scene.undoManager.redo();
        expect(ang.unit, equals(NumberUnit.angleDegrees));

        // Summing angle measurements inherits degrees when an input is in degrees.
        final sum = scene.createSumMeasurement([ang.id, ang.id]);
        expect(sum.unit, equals(NumberUnit.angleDegrees));
        expect(sum.displayValue, closeTo(180.0, 1e-2));

        scene.dispose();
      },
    );

    test(
      'Tutorial 13 constructs common perpendicular of asymmetric ultraparallels',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final file = File('assets/tutorials/13_ultraparallel_perpendicular.md');
        final tutorial = Tutorial.fromMarkdown(file.readAsStringSync());
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;
        final ctrl = TutorialController(scene, tutorial);

        for (int i = 0; i < tutorial.steps.length; i++) {
          if (!ctrl.isContinueEnabled) {
            ctrl.doItForMe();
          }
          expect(
            ctrl.isContinueEnabled,
            isTrue,
            reason:
                'Step ${i + 1} (${ctrl.currentStep?.title}) failed. Points: ${scene.data.objects.whereType<PointObject>().map((p) => "${p.name}=(${p.point.x.toStringAsFixed(2)},${p.point.y.toStringAsFixed(2)})").join(", ")}',
          );
          ctrl.nextStep();
        }
        expect(ctrl.isCompleted, isTrue);
        ctrl.dispose();
        scene.dispose();
      },
    );

    testWidgets(
      'TutorialCard instructions stay within canvas height, scroll, and reset scroll on step change',
      (tester) async {
        tester.view.physicalSize = const Size(800, 500);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        final longParagraphs = List.generate(
          20,
          (i) => 'Instruction paragraph ${i + 1} with extra details.',
        ).join('\n\n');
        final md =
            '''
# Scrollable Instructions Test

## 1. Long Step
$longParagraphs
> ok

## 2. Second Long Step
$longParagraphs
> ok
''';

        app.manager.startTutorial(Tutorial.fromMarkdown(md));
        await tester.pumpAndSettle();

        // Card must fit within the canvas bounds (not clipped off bottom).
        final canvasRect = tester.getRect(
          find.byKey(const ValueKey('poincare_canvas')),
        );
        final cardRect = tester.getRect(find.byType(TutorialCard));
        expect(cardRect.bottom, lessThanOrEqualTo(canvasRect.bottom));
        expect(cardRect.left, greaterThanOrEqualTo(canvasRect.left));

        // Continue button must remain visible inside the canvas.
        final nextBtnRect = tester.getRect(
          find.byKey(const ValueKey('tutorial-next-btn')),
        );
        expect(nextBtnRect.bottom, lessThanOrEqualTo(canvasRect.bottom));

        // Instructions scroll view must overflow and scroll down.
        final scrollFinder = find.byKey(
          const ValueKey('tutorial-instructions-scroll'),
        );
        expect(scrollFinder, findsOneWidget);
        final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
        final scrollController = scrollView.controller!;
        expect(scrollController.position.maxScrollExtent, greaterThan(0));
        expect(scrollController.offset, equals(0.0));

        await tester.drag(scrollFinder, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(scrollController.offset, greaterThan(0));

        // Advancing to the next step resets the scroll position to top.
        await tester.tap(find.byKey(const ValueKey('tutorial-next-btn')));
        await tester.pumpAndSettle();
        expect(find.text('Second Long Step'), findsOneWidget);
        expect(scrollController.offset, equals(0.0));
      },
    );

    testWidgets(
      'Tutorial hover descriptions have no literal newlines and do not overflow',
      (tester) async {
        final tutorials = getBuiltInTutorials(includeDev: false);
        expect(tutorials, isNotEmpty);

        for (final t in tutorials) {
          for (final g in GeometryKind.values) {
            final tip = t.descriptionForGeometry(g);
            expect(
              tip,
              isNotEmpty,
              reason: '${t.assetPath} ($g) has empty hover description',
            );
            expect(
              tip.contains(r'\n'),
              isFalse,
              reason: '${t.assetPath} ($g) tooltip contains literal \\n: $tip',
            );
            expect(
              tip.contains('\n'),
              isFalse,
              reason: '${t.assetPath} ($g) tooltip contains raw newline: $tip',
            );
            expect(
              tip.contains(':::'),
              isFalse,
              reason: '${t.assetPath} ($g) tooltip contains ::: fence: $tip',
            );
          }
        }

        // Verify Tooltip displays cleanly without overflow on a narrow screen.
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final sampleTip = tutorials.first.descriptionForGeometry(
          GeometryKind.hyperbolic,
        );
        final tooltipKey = GlobalKey<TooltipState>();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: Tooltip(
                  key: tooltipKey,
                  message: sampleTip,
                  child: const Text('1. Introduction'),
                ),
              ),
            ),
          ),
        );
        tooltipKey.currentState!.ensureTooltipVisible();
        await tester.pumpAndSettle();
        expect(find.text(sampleTip), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
