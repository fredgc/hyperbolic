import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'package:hyperbolic/help.dart';
import 'package:hyperbolic/l10n/app_localizations_en.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/transform.dart';
import 'package:hyperbolic/tutorial_widget.dart';
import 'package:hyperbolic/widgets/macro_editor_dialog.dart';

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

  group('MacroDefinition parsing and validation', () {
    test('Parses defaultTemplate into inputs, steps, and outputs', () {
      final macro = MacroDefinition.fromMarkdown(
        MacroDefinition.defaultTemplate,
      );
      expect(macro.name, equals('Custom Perp. Bisector'));
      expect(macro.inputs.length, equals(2));
      expect(macro.inputs[0].varName, equals('A'));
      expect(macro.inputs[0].kind, equals(MacroInputKind.point));
      expect(macro.inputs[1].varName, equals('B'));
      expect(macro.inputs[1].kind, equals(MacroInputKind.point));
      expect(macro.steps.length, equals(4));
      expect(macro.outputs, equals({'bisector'}));
      expect(macro.validate(), isEmpty);

      final roundTripped = MacroDefinition.fromJson(macro.toJson());
      expect(roundTripped.id, equals(macro.id));
      expect(roundTripped.name, equals(macro.name));
      expect(roundTripped.steps.length, equals(macro.steps.length));
    });

    test('Detects undefined variables, unknown commands, and bad outputs', () {
      const badScript = '''
# Broken Macro

> input \$A: point
> \$c1 = bogus_cmd(center=\$A, point=\$MISSING)
> output \$nope
''';
      final macro = MacroDefinition.fromMarkdown(badScript);
      final errors = macro.validate();
      expect(errors.any((e) => e.contains('unknown command')), isTrue);
      expect(errors.any((e) => e.contains('\$MISSING')), isTrue);
      expect(errors.any((e) => e.contains('\$nope')), isTrue);
    });

    test('Parses find-or-create syntaxes (?=, prefix, wrapper)', () {
      const script = '''
# Find Or Create Syntax

> input \$A: point
> input \$B: point
> \$l1 ?= line(p1=\$A, p2=\$B)
> \$c1 = find_or_create circle(center=\$A, point=\$B)
> \$c2 = find_or_create(circle(center=\$B, point=\$A))
> \$x1, \$x2 ?= intersection(\$c1, \$c2)
> output \$l1
''';
      final macro = MacroDefinition.fromMarkdown(script);
      expect(macro.validate(), isEmpty);
      expect(macro.steps.length, equals(4));
      for (final step in macro.steps) {
        expect(step.findOrCreate, isTrue);
      }
      expect(macro.steps[0].command, equals('line'));
      expect(macro.steps[1].command, equals('circle'));
      expect(macro.steps[2].command, equals('circle'));
      expect(macro.steps[3].command, equals('intersection'));
      expect(macro.steps[3].outputs, equals(['x1', 'x2']));
    });
  });

  group('MacroRunner execution', () {
    test(
      'Executes multi-step macro, hides intermediates, stays reactive, and undoes in one step',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        final ptA = scene.createFreePoint(const HyperbolicPoint(-0.35, 0.0));
        final ptB = scene.createFreePoint(const HyperbolicPoint(0.35, 0.0));

        final macro = MacroDefinition.fromMarkdown(
          MacroDefinition.defaultTemplate,
        );
        final res = MacroRunner.execute(scene, macro, [ptA.id, ptB.id]);

        expect(res.ok, isTrue, reason: res.error);
        expect(res.createdObjectIds.length, equals(5));
        expect(res.outputObjectIds.length, equals(1));

        // Only the output bisector line is visible; 2 circles + 2 intersections are hidden.
        final createdObjs = res.createdObjectIds
            .map((id) => scene.data.graph.getObject(id)!)
            .toList();
        final visibleCreated = createdObjs.where((o) => o.visible).toList();
        final hiddenCreated = createdObjs.where((o) => !o.visible).toList();
        expect(visibleCreated.length, equals(1));
        expect(hiddenCreated.length, equals(4));
        expect(visibleCreated.first, isA<LineObject>());

        final bisector = visibleCreated.first as LineObject;
        expect(
          bisector.line!.containsPoint(
            const HyperbolicPoint.origin(),
            eps: 1e-4,
          ),
          isTrue,
        );
        expect(
          bisector.line!.containsPoint(
            const HyperbolicPoint(0.0, 0.4),
            eps: 1e-4,
          ),
          isTrue,
        );

        // Reactivity: moving ptA updates the bisector through hidden intermediates.
        ptA.point = const HyperbolicPoint(0.0, 0.35);
        scene.data.graph.evaluateAll();
        // Midpoint of (0, 0.35) and (0.35, 0) lies on y = x.
        expect(
          bisector.line!.containsPoint(
            const HyperbolicPoint.origin(),
            eps: 1e-4,
          ),
          isTrue,
        );
        expect(
          bisector.line!.containsPoint(
            const HyperbolicPoint(0.2, 0.2),
            eps: 1e-3,
          ),
          isTrue,
        );

        // Single undo removes all 5 macro-created objects at once.
        final countBeforeUndo = scene.data.objects.length;
        scene.undoManager.undo();
        expect(scene.data.objects.length, equals(countBeforeUndo - 5));

        // Redo restores all 5 objects.
        scene.undoManager.redo();
        expect(scene.data.objects.length, equals(countBeforeUndo));

        // Running the same macro a second time works without ID/name collisions.
        final ptC = scene.createFreePoint(const HyperbolicPoint(-0.2, -0.3));
        final ptD = scene.createFreePoint(const HyperbolicPoint(0.2, -0.3));
        final res2 = MacroRunner.execute(scene, macro, [ptC.id, ptD.id]);
        expect(res2.ok, isTrue, reason: res2.error);
        expect(res2.outputObjectIds.length, equals(1));
      },
    );

    test('Macro script also runs in single-step Tutorial Mode', () async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      final scene = SceneView(app.manager, app.settings, SceneData());
      app.manager.current.scene = scene;

      final tutorial = Tutorial.fromMarkdown(MacroDefinition.defaultTemplate);
      expect(tutorial.title, equals('Custom Perp. Bisector'));
      expect(tutorial.steps.length, equals(4));

      final controller = TutorialController(scene, tutorial);
      for (int i = 0; i < tutorial.steps.length; i++) {
        if (!controller.isContinueEnabled) {
          controller.doItForMe();
        }
        expect(
          controller.isContinueEnabled,
          isTrue,
          reason: 'Step ${i + 1} (${controller.currentStep?.title}) failed',
        );
        controller.nextStep();
      }
      expect(controller.isCompleted, isTrue);
      controller.dispose();
    });

    test(
      'Find-or-create reuses existing line AB or creates it when absent (Midpoint macro)',
      () async {
        const midpointMacroSource = '''
# Midpoint via Bisector

Constructs the midpoint of A and B, reusing line AB if it already exists.

## 1. Pick Inputs

> input \$A: point
> input \$B: point

## 2. Ensure Line AB

> \$ab ?= line(p1=\$A, p2=\$B)

## 3. Intersect Circles and Bisect

> \$c1 = find_or_create circle(center=\$A, point=\$B)
> \$c2 = find_or_create(circle(center=\$B, point=\$A))
> \$x1, \$x2 ?= intersection(\$c1, \$c2)
> \$bisector = line(p1=\$x1, p2=\$x2)
> \$mid = intersection(\$ab, \$bisector)
> output \$mid
''';
        final macro = MacroDefinition.fromMarkdown(midpointMacroSource);
        expect(macro.validate(), isEmpty);

        // Case 1: No line AB exists yet -> creates AB (hidden) + 6 other objects.
        final app1 = MyApp.fullApp();
        app1.manager.driveAccess.isTesting = true;
        await app1.initialize();
        final scene1 = SceneView(app1.manager, app1.settings, SceneData());
        app1.manager.current.scene = scene1;

        final a1 = scene1.createFreePoint(const HyperbolicPoint(-0.35, 0.0));
        final b1 = scene1.createFreePoint(const HyperbolicPoint(0.35, 0.0));

        final res1 = MacroRunner.execute(scene1, macro, [a1.id, b1.id]);
        expect(res1.ok, isTrue, reason: res1.error);
        expect(res1.reusedObjectIds, isEmpty);
        // ab, c1, c2, x1, x2, bisector, mid = 7 created objects
        expect(res1.createdObjectIds.length, equals(7));
        expect(res1.outputObjectIds.length, equals(1));

        final mid1 =
            scene1.data.graph.getObject(res1.outputObjectIds.first)
                as PointObject;
        expect(mid1.visible, isTrue);
        expect(mid1.point.x, closeTo(0.0, 1e-4));
        expect(mid1.point.y, closeTo(0.0, 1e-4));

        // Case 2: Line AB already exists (with reversed endpoints B, A) -> reused!
        final app2 = MyApp.fullApp();
        app2.manager.driveAccess.isTesting = true;
        await app2.initialize();
        final scene2 = SceneView(app2.manager, app2.settings, SceneData());
        app2.manager.current.scene = scene2;

        final a2 = scene2.createFreePoint(const HyperbolicPoint(-0.35, 0.0));
        final b2 = scene2.createFreePoint(const HyperbolicPoint(0.35, 0.0));
        final existingLine = scene2.createLine(b2.id, a2.id);
        expect(existingLine.visible, isTrue);

        final res2 = MacroRunner.execute(scene2, macro, [a2.id, b2.id]);
        expect(res2.ok, isTrue, reason: res2.error);
        expect(res2.reusedObjectIds, equals([existingLine.id]));
        // Only c1, c2, x1, x2, bisector, mid = 6 created objects (AB was reused)
        expect(res2.createdObjectIds.length, equals(6));
        expect(res2.createdObjectIds.contains(existingLine.id), isFalse);
        // Existing line stays visible (not hidden as intermediate).
        expect(existingLine.visible, isTrue);

        final mid2 =
            scene2.data.graph.getObject(res2.outputObjectIds.first)
                as PointObject;
        expect(mid2.point.x, closeTo(0.0, 1e-4));
        expect(mid2.point.y, closeTo(0.0, 1e-4));

        // Reactivity: dragging a2 updates mid2 through reused existingLine.
        a2.point = const HyperbolicPoint(0.0, 0.35);
        scene2.data.graph.evaluateAll();
        final expectedMid = HyperbolicSegment(a2.point, b2.point).midpoint;
        expect(mid2.point.x, closeTo(expectedMid.x, 1e-4));
        expect(mid2.point.y, closeTo(expectedMid.y, 1e-4));

        // Undo removes only the 6 newly created objects; existingLine survives!
        scene2.undoManager.undo();
        expect(scene2.data.graph.getObject(existingLine.id), isNotNull);
        expect(existingLine.visible, isTrue);
        expect(scene2.data.graph.getObject(mid2.id), isNull);

        // Redo restores the 6 created objects.
        scene2.undoManager.redo();
        expect(scene2.data.graph.getObject(mid2.id), isNotNull);

        // Tutorial mode also runs the find_or_create macro cleanly.
        final tutorial = Tutorial.fromMarkdown(midpointMacroSource);
        final scene3 = SceneView(app2.manager, app2.settings, SceneData());
        final ctrl = TutorialController(scene3, tutorial);
        for (int i = 0; i < tutorial.steps.length; i++) {
          if (!ctrl.isContinueEnabled) {
            ctrl.doItForMe();
          }
          expect(
            ctrl.isContinueEnabled,
            isTrue,
            reason: 'Step ${i + 1} (${ctrl.currentStep?.title}) failed',
          );
          ctrl.nextStep();
        }
        expect(ctrl.isCompleted, isTrue);
        ctrl.dispose();
      },
    );

    test(
      'Find-or-create with style=any reuses segment AB and unhides hidden outputs on demand',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        final a = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0));
        final b = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
        final seg = scene.createLine(a.id, b.id, style: LineStyle.segment);

        const anyStyleMacro = '''
# Ensure Line Any Style

> input \$A: point
> input \$B: point
> \$ab ?= line(p1=\$A, p2=\$B, style=any)
> output \$ab
''';
        final macro = MacroDefinition.fromMarkdown(anyStyleMacro);

        // Reuses visible segment without creating anything.
        final res = MacroRunner.execute(scene, macro, [a.id, b.id]);
        expect(res.ok, isTrue, reason: res.error);
        expect(res.createdObjectIds, isEmpty);
        expect(res.reusedObjectIds, equals([seg.id]));
        expect(res.outputObjectIds, equals([seg.id]));
        expect(seg.visible, isTrue);

        // If the reused output was hidden, macro unhides it and undo re-hides it.
        seg.visible = false;
        final res2 = MacroRunner.execute(scene, macro, [a.id, b.id]);
        expect(res2.ok, isTrue);
        expect(res2.reusedObjectIds, equals([seg.id]));
        expect(seg.visible, isTrue);

        scene.undoManager.undo();
        expect(seg.visible, isFalse);

        scene.undoManager.redo();
        expect(seg.visible, isTrue);
      },
    );
  });

  group('Macro UI and Construct menu integration', () {
    testWidgets(
      'Construct menu opens MacroEditorDialog, registers custom tool, and runs as tutorial',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        // Open Construct group dropdown menu
        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Manage Macros...'), findsOneWidget);
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();

        expect(find.byType(MacroEditorDialog), findsOneWidget);

        // Save & Run Tool registers the macro in settings and activates it
        await tester.tap(find.byKey(const ValueKey('macro-save-run-btn')));
        await tester.pumpAndSettle();

        expect(find.byType(MacroEditorDialog), findsNothing);
        expect(app.settings.userMacros.length, equals(1));
        expect(
          app.manager.current.scene!.activeMacro?.name,
          equals('Custom Perp. Bisector'),
        );
        expect(find.text('Custom Perp. Bisector'), findsWidgets);

        // Reopen editor and launch as Tutorial
        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('macro-run-tutorial-btn')));
        await tester.pumpAndSettle();

        expect(find.byType(TutorialCard), findsOneWidget);
        expect(find.text('Pick Inputs'), findsOneWidget);
      },
    );

    test('All built-in macros validate cleanly', () {
      expect(MacroDefinition.builtInMacros, isNotEmpty);
      for (final m in MacroDefinition.builtInMacros) {
        expect(m.isBuiltIn, isTrue);
        expect(m.validate(), isEmpty, reason: 'Built-in ${m.name} invalid');
      }
    });

    testWidgets(
      'Macro manager lists built-in macros, toggles active state, and saves/loads via Local Data chooser',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        // Open Construct group menu -> Manage Macros...
        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();

        expect(find.byType(MacroEditorDialog), findsOneWidget);
        expect(find.text('Built-in'), findsWidgets);
        expect(find.text('Circumcircle'), findsOneWidget);

        // Toggle Circumcircle inactive and verify settings.activeMacros updates
        expect(app.settings.isMacroActive('builtin_circumcircle'), isTrue);
        await tester.tap(
          find.byKey(const ValueKey('macro-active-builtin_circumcircle')),
        );
        await tester.pumpAndSettle();
        expect(app.settings.isMacroActive('builtin_circumcircle'), isFalse);

        // Toggle back active
        await tester.tap(
          find.byKey(const ValueKey('macro-active-builtin_circumcircle')),
        );
        await tester.pumpAndSettle();
        expect(app.settings.isMacroActive('builtin_circumcircle'), isTrue);

        // Save As... -> Local Data -> New Local Script
        await tester.tap(find.byKey(const ValueKey('macro-save-as-btn')));
        await tester.pumpAndSettle();

        expect(find.text('Save Script'), findsOneWidget);
        expect(find.text('Recent'), findsOneWidget);
        expect(find.text('Local Data'), findsOneWidget);

        await tester.tap(find.text('Local Data'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('new-local-macro')));
        await tester.pumpAndSettle();

        expect(app.settings.userMacros.length, equals(1));
        final savedId = app.settings.userMacros.first.id;
        final savedLocalId = app.settings.userMacros.first.localFileId;
        expect(savedLocalId, isNotNull);
        expect(app.manager.recentMacros.toList(), isNotEmpty);

        // Remove from active list, then reload via Load... -> Local Data
        await tester.tap(find.byKey(ValueKey('macro-remove-$savedId')));
        await tester.pumpAndSettle();
        expect(app.settings.userMacros, isEmpty);

        await tester.tap(find.byKey(const ValueKey('macro-editor-load-btn')));
        await tester.pumpAndSettle();

        expect(find.text('Load Script'), findsOneWidget);
        expect(find.widgetWithText(Tab, 'Recent'), findsOneWidget);
        expect(find.widgetWithText(Tab, 'Built-in'), findsOneWidget);
        await tester.tap(find.widgetWithText(Tab, 'Local Data'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(ValueKey('open-local-macro-$savedLocalId')),
        );
        await tester.pumpAndSettle();

        expect(app.settings.userMacros.length, equals(1));
        expect(
          app.settings.userMacros.first.name,
          equals('Custom Perp. Bisector'),
        );
      },
    );

    testWidgets(
      'Can load built-in tutorial, modify, save locally, share as URL, and run as tutorial',
      (tester) async {
        String? clipboardText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                clipboardText = (call.arguments as Map)['text'] as String?;
                return null;
              }
              if (call.method == 'Clipboard.getData') {
                return <String, dynamic>{'text': clipboardText};
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();

        // Load a built-in tutorial from the Built-in tab.
        await tester.tap(find.byKey(const ValueKey('macro-editor-load-btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(Tab, 'Built-in'));
        await tester.pumpAndSettle();

        final firstTutorial = app.manager.builtInTutorials.first;
        await tester.tap(
          find.byKey(
            ValueKey('open-builtin-tutorial-${firstTutorial.tutorialId}'),
          ),
        );
        await tester.pumpAndSettle();

        // Modify the tutorial markdown and save to Local Data.
        const editedTutorial = '''# Custom Edited Tutorial

## 1. Welcome

Read this custom step.

> ok
''';
        await tester.enterText(
          find.byKey(const ValueKey('macro-script-field')),
          editedTutorial,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('macro-save-as-btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Local Data'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('new-local-macro')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining(
            'Saved "Custom Edited Tutorial" to local storage.',
          ),
          findsOneWidget,
        );

        // Share Link copies a ?script= URL to clipboard.
        await tester.tap(find.byKey(const ValueKey('macro-share-url-btn')));
        await tester.pumpAndSettle();
        expect(clipboardText, isNotNull);
        expect(clipboardText!, contains('/scene?script='));
        expect(
          Uri.parse(clipboardText!).queryParameters['script'],
          equals(editedTutorial),
        );

        // Run as Tutorial launches the edited tutorial without macro-step errors.
        await tester.tap(find.byKey(const ValueKey('macro-run-tutorial-btn')));
        await tester.pumpAndSettle();
        expect(find.byType(MacroEditorDialog), findsNothing);
        expect(find.byType(TutorialCard), findsOneWidget);
        expect(
          app.manager.activeTutorial.value?.tutorial.title,
          equals('Custom Edited Tutorial'),
        );
      },
    );

    test(
      'MacroExtractor extracts perpendicular bisector from constraint graph and round-trips via MacroRunner',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        final ptA = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
          ..name = 'A';
        final ptB = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0))
          ..name = 'B';
        final c1 = scene.createCircle(ptA.id, ptB.id);
        final c2 = scene.createCircle(ptB.id, ptA.id);
        scene.createIntersection(c1.id, c2.id);
        final inters = scene.data.objects
            .whereType<PointObject>()
            .where((p) => p.id != ptA.id && p.id != ptB.id)
            .toList();
        expect(inters.length, equals(2));
        final bisector = scene.createLine(inters[0].id, inters[1].id);
        c1.visible = false;
        c2.visible = false;
        inters[0].visible = false;
        inters[1].visible = false;

        final suggested = MacroExtractor.suggestInputsAndOutputs(
          scene.data.graph,
        );
        expect(suggested.inputIds, equals([ptA.id, ptB.id]));
        expect(suggested.outputIds, equals([bisector.id]));

        final result = MacroExtractor.extract(
          graph: scene.data.graph,
          name: 'Extracted Bisector',
          description: 'Extracted from scene.',
          inputIds: suggested.inputIds,
          outputIds: suggested.outputIds,
        );
        expect(result.ok, isTrue, reason: result.errors.join('\n'));
        final extracted = result.macro!;
        expect(extracted.inputs.length, equals(2));
        expect(extracted.steps.length, equals(4));
        expect(extracted.outputs.length, equals(1));

        // Execute the extracted macro on two brand new points.
        final ptC = scene.createFreePoint(const HyperbolicPoint(0.0, -0.35));
        final ptD = scene.createFreePoint(const HyperbolicPoint(0.0, 0.35));
        final runRes = MacroRunner.execute(scene, extracted, [ptC.id, ptD.id]);
        expect(runRes.ok, isTrue, reason: runRes.error);
        expect(runRes.outputObjectIds.length, equals(1));
        final outLine =
            scene.data.graph.getObject(runRes.outputObjectIds.first)
                as LineObject;
        expect(outLine.visible, isTrue);
        expect(
          outLine.line!.containsPoint(
            const HyperbolicPoint.origin(),
            eps: 1e-4,
          ),
          isTrue,
        );
        expect(
          outLine.line!.containsPoint(
            const HyperbolicPoint(0.4, 0.0),
            eps: 1e-4,
          ),
          isTrue,
        );

        // Missing free input reports a clear error.
        final badRes = MacroExtractor.extract(
          graph: scene.data.graph,
          name: 'Missing Input',
          inputIds: [ptA.id],
          outputIds: [bisector.id],
        );
        expect(badRes.ok, isFalse);
        expect(badRes.errors.any((e) => e.contains('B')), isTrue);
      },
    );

    testWidgets(
      'Construct menu Record Macro / Tutorial stashes scene, records steps, restores scene, and opens MacroEditorDialog',
      (tester) async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();

        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        final scene = app.manager.current.scene!;
        // Create an existing object so the Stash/Save/Discard/Cancel prompt shows.
        scene.createFreePoint(const HyperbolicPoint(0.1, 0.2)).name = 'Orig';
        scene.requestRepaintScene();
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Record Macro / Tutorial...'), findsOneWidget);
        await tester.tap(find.text('Record Macro / Tutorial...'));
        await tester.pumpAndSettle();

        // Stash the original scene.
        expect(
          find.byKey(const ValueKey('recorder-scene-prompt')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('recorder-scene-stash')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('macro-recorder-card')),
          findsOneWidget,
        );
        expect(scene.data.objects, isEmpty);

        // Phase 1: Create input objects.
        final ptA = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
          ..name = 'A';
        final ptB = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0))
          ..name = 'B';
        scene.requestRepaintScene();
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('recorder-start-steps-btn')),
        );
        await tester.pumpAndSettle();

        // Phase 2: Perform a construction step.
        scene.createMidpoint(ptA.id, ptB.id);
        scene.requestRepaintScene();
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('recorder-finish-btn')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('recorder-output-picker')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey('recorder-output-title')),
          'Recorded Midpoint',
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('recorder-output-confirm-btn')),
        );
        await tester.pumpAndSettle();

        // Stashed scene should be restored and MacroEditorDialog opened.
        expect(scene.data.objects.any((o) => o.name == 'Orig'), isTrue);
        expect(find.byType(MacroEditorDialog), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('macro-save-run-btn')));
        await tester.pumpAndSettle();

        expect(
          app.settings.userMacros.any((m) => m.name == 'Recorded Midpoint'),
          isTrue,
        );
        expect(
          app.manager.current.scene?.activeMacro?.name,
          equals('Recorded Midpoint'),
        );
      },
    );

    test(
      'Built-in Incircle, Limiting Parallel, Common Perpendicular, and Saccheri Quadrilateral macros execute accurately',
      () async {
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        final scene = SceneView(app.manager, app.settings, SceneData());
        app.manager.current.scene = scene;

        MacroDefinition findBuiltIn(String id) =>
            MacroDefinition.builtInMacros.firstWhere((m) => m.id == id);

        // 1. Incircle
        final a = scene.createFreePoint(const HyperbolicPoint(-0.4, -0.2));
        final b = scene.createFreePoint(const HyperbolicPoint(0.4, -0.2));
        final c = scene.createFreePoint(const HyperbolicPoint(0.05, 0.45));
        final incircleRes = MacroRunner.execute(
          scene,
          findBuiltIn('builtin_incircle'),
          [a.id, b.id, c.id],
        );
        expect(incircleRes.ok, isTrue, reason: incircleRes.error);
        final incenter = incircleRes.outputObjectIds
            .map((id) => scene.data.graph.getObject(id))
            .whereType<PointObject>()
            .first
            .point;
        final incircle = incircleRes.outputObjectIds
            .map((id) => scene.data.graph.getObject(id))
            .whereType<CircleObject>()
            .first
            .circle!;
        final sideAB = HyperbolicLine.fromPoints(a.point, b.point);
        final sideBC = HyperbolicLine.fromPoints(b.point, c.point);
        final sideCA = HyperbolicLine.fromPoints(c.point, a.point);
        final dAB = incenter.hyperbolicDistance(sideAB.projectPoint(incenter));
        final dBC = incenter.hyperbolicDistance(sideBC.projectPoint(incenter));
        final dCA = incenter.hyperbolicDistance(sideCA.projectPoint(incenter));
        expect(dAB, closeTo(incircle.hyperbolicRadius, 1e-4));
        expect(dBC, closeTo(incircle.hyperbolicRadius, 1e-4));
        expect(dCA, closeTo(incircle.hyperbolicRadius, 1e-4));

        // 2. Limiting Parallel
        final lBase = scene.createLine(a.id, b.id);
        final lpRes = MacroRunner.execute(
          scene,
          findBuiltIn('builtin_limiting_parallel'),
          [lBase.id, c.id],
        );
        expect(lpRes.ok, isTrue, reason: lpRes.error);
        expect(lpRes.outputObjectIds.length, equals(2));
        final lpLines = lpRes.outputObjectIds
            .map((id) => (scene.data.graph.getObject(id) as LineObject).line!)
            .toList();
        for (final lp in lpLines) {
          expect(lp.containsPoint(c.point, eps: 1e-4), isTrue);
          expect(intersectLineLine(lp, lBase.line!), isEmpty);
          final sharesIdeal =
              lp.idealPoint1.euclideanDistance(lBase.line!.idealPoint1) <
                  1e-4 ||
              lp.idealPoint2.euclideanDistance(lBase.line!.idealPoint1) <
                  1e-4 ||
              lp.idealPoint1.euclideanDistance(lBase.line!.idealPoint2) <
                  1e-4 ||
              lp.idealPoint2.euclideanDistance(lBase.line!.idealPoint2) < 1e-4;
          expect(sharesIdeal, isTrue);
        }

        // 3. Common Perpendicular of two ultraparallel lines
        final u1 = scene.createFreePoint(const HyperbolicPoint(-0.5, 0.5));
        final u2 = scene.createFreePoint(const HyperbolicPoint(0.5, 0.5));
        final lTop = scene.createLine(u1.id, u2.id);
        final u3 = scene.createFreePoint(const HyperbolicPoint(-0.5, -0.5));
        final u4 = scene.createFreePoint(const HyperbolicPoint(0.5, -0.5));
        final lBot = scene.createLine(u3.id, u4.id);
        final cpRes = MacroRunner.execute(
          scene,
          findBuiltIn('builtin_common_perpendicular'),
          [lTop.id, lBot.id],
        );
        expect(cpRes.ok, isTrue, reason: cpRes.error);
        final cpObj =
            scene.data.graph.getObject(cpRes.outputObjectIds.first)
                as LineObject;
        expect(cpObj.visible, isTrue);
        final cpLine = cpObj.line!;
        final footTop = intersectLineLine(cpLine, lTop.line!).first;
        final footBot = intersectLineLine(cpLine, lBot.line!).first;
        expect(
          cpLine.tangentAt(footTop).dot(lTop.line!.tangentAt(footTop)).abs(),
          lessThan(1e-4),
        );
        expect(
          cpLine.tangentAt(footBot).dot(lBot.line!.tangentAt(footBot)).abs(),
          lessThan(1e-4),
        );

        // 4. Saccheri Quadrilateral
        final sa = scene.createFreePoint(const HyperbolicPoint(-0.3, -0.1));
        final sb = scene.createFreePoint(const HyperbolicPoint(0.3, -0.1));
        final sh = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.25));
        final sacRes = MacroRunner.execute(
          scene,
          findBuiltIn('builtin_saccheri_quadrilateral'),
          [sa.id, sb.id, sh.id],
        );
        expect(sacRes.ok, isTrue, reason: sacRes.error);
        final summitPts = sacRes.outputObjectIds
            .map((id) => scene.data.graph.getObject(id))
            .whereType<PointObject>()
            .toList();
        expect(summitPts.length, equals(2));
        final ptD = summitPts[0].point;
        final ptC = summitPts[1].point;
        final expectedH = sa.point.hyperbolicDistance(sh.point);
        expect(sa.point.hyperbolicDistance(ptD), closeTo(expectedH, 1e-4));
        expect(sb.point.hyperbolicDistance(ptC), closeTo(expectedH, 1e-4));
        expect(
          angleBetween(ptD, sa.point, sb.point),
          closeTo(math.pi / 2, 1e-4),
        );
        expect(
          angleBetween(ptC, sb.point, sa.point),
          closeTo(math.pi / 2, 1e-4),
        );
        final summitAngleD = angleBetween(sa.point, ptD, ptC);
        final summitAngleC = angleBetween(sb.point, ptC, ptD);
        expect(summitAngleD, closeTo(summitAngleC, 1e-4));
        expect(summitAngleD, lessThan(math.pi / 2));
      },
    );
  });

  group('Help documentation and MacroEditorDialog help button', () {
    test(
      'All user help pages exist, are in pubspec.yaml, and legal pages are last',
      () {
        final pages = HelpScreen.userHelpPages(AppLocalizationsEn());
        final pubspec = File('pubspec.yaml').readAsStringSync();

        for (final page in pages) {
          expect(
            File('assets/${page.filename}').existsSync(),
            isTrue,
            reason: 'Missing compiled help asset assets/${page.filename}',
          );
          expect(
            pubspec.contains('assets/${page.filename}'),
            isTrue,
            reason: 'pubspec.yaml missing assets/${page.filename}',
          );
        }

        // Terms and Privacy must be the last two pages.
        expect(pages[pages.length - 2].filename, 'terms.html');
        expect(pages[pages.length - 1].filename, 'privacy.html');
        expect(pages.where((p) => p.isLegal).length, 2);
      },
    );

    test(
      'Every supported macro command is documented in doc/macro_functions.md',
      () {
        final doc = File('doc/macro_functions.md').readAsStringSync();
        for (final cmd in MacroDefinition.supportedCommands) {
          expect(
            doc.contains('`$cmd`'),
            isTrue,
            reason: 'doc/macro_functions.md is missing command `$cmd`',
          );
        }
      },
    );

    testWidgets(
      'MacroEditorDialog shows Macro Help button and opens macro help',
      (tester) async {
        WebViewPlatform.instance = _FakeWebViewPlatform();
        final app = MyApp.fullApp();
        app.manager.driveAccess.isTesting = true;
        await app.initialize();
        await tester.pumpWidget(app.build());
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();

        expect(find.byType(MacroEditorDialog), findsOneWidget);

        final helpBtn = find.byKey(const ValueKey('macro-help-btn'));
        expect(helpBtn, findsOneWidget);

        await tester.tap(helpBtn);
        await tester.pumpAndSettle();

        expect(find.byType(HelpScreen), findsOneWidget);
        final helpWidget = tester.widget<HelpScreen>(find.byType(HelpScreen));
        expect(helpWidget.initialPage, 'macros.html');
      },
    );
  });
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _FakePlatformWebViewController(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _FakePlatformNavigationDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakePlatformWebViewWidget(params);
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}

  @override
  Future<void> runJavaScript(String javaScript) async {}
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnProgress(ProgressCallback onProgress) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {}
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
