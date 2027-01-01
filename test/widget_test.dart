import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/constraints/constraints.dart';
import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/l10n/app_localizations.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_painters.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/settings.dart';
import 'package:hyperbolic/slider.dart';
import 'package:hyperbolic/splitter.dart';
import 'package:hyperbolic/transform.dart';
import 'package:hyperbolic/tutorial_widget.dart';
import 'package:hyperbolic/widgets/app_widget.dart';
import 'package:hyperbolic/widgets/json_syntax_dialog.dart';
import 'package:hyperbolic/widgets/number_panel.dart';
import 'package:hyperbolic/widgets/tap_to_edit.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Hyperbolic Drawing Tool',
      packageName: 'org.gchouse.hyperbolic',
      version: '1.0.0',
      buildNumber: '3',
      buildSignature: 'signature',
    );
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('App loads smoke test', (WidgetTester tester) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    expect(find.byType(AppWidget), findsOneWidget);
    expect(find.byType(SplitterWidget), findsOneWidget);
    expect(find.byType(NumberPanel), findsOneWidget);
  });

  testWidgets('App starts directly in dark mode when saved in preferences', (
    WidgetTester tester,
  ) async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await prefs.setInt('theme_mode', ThemeMode.dark.index);

    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    expect(app.settings.theme.themeMode, equals(ThemeMode.dark));
    expect(app.settings.theme.scheme.brightness, equals(Brightness.dark));

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.brightness, equals(Brightness.dark));
  });

  testWidgets('Toolbar tool switching works and only active tool expands label', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    expect(scene.currentTool.value, equals(HyperbolicTool.select));
    expect(find.widgetWithText(ChoiceChip, 'Select'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Point'), findsNothing);

    // Tap 'Points' collapsed tool chip -> activates 'Point' and expands label
    final pointChip = find.byKey(const ValueKey('tool_chip_points'));
    await tester.ensureVisible(pointChip);
    await tester.tap(pointChip);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.point));
    expect(find.widgetWithText(ChoiceChip, 'Point'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Select'), findsNothing);

    // Tap 'Lines' collapsed tool chip -> activates 'Line' and expands label
    final lineChip = find.byKey(const ValueKey('tool_chip_lines'));
    await tester.ensureVisible(lineChip);
    await tester.tap(lineChip);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.line));
    expect(find.widgetWithText(ChoiceChip, 'Line'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Point'), findsNothing);

    // Tap 'Circles' collapsed tool chip -> activates 'Circle' and expands label
    final circleChip = find.byKey(const ValueKey('tool_chip_circles'));
    await tester.ensureVisible(circleChip);
    await tester.tap(circleChip);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.circle));
    expect(find.widgetWithText(ChoiceChip, 'Circle'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Line'), findsNothing);
  });

  testWidgets('Adding point via canvas click', (WidgetTester tester) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;

    // Switch to Point tool
    final pointChip = find.byKey(const ValueKey('tool_chip_points'));
    await tester.ensureVisible(pointChip);
    await tester.tap(pointChip);
    await tester.pumpAndSettle();

    // Click near center of canvas
    final canvasFinder = find.byKey(const ValueKey('poincare_canvas'));
    await tester.tap(canvasFinder);
    await tester.pumpAndSettle();

    // Verify a PointObject was added to the scene
    expect(scene.data.objects.whereType<PointObject>().length, equals(1));
  });

  testWidgets(
    'Number panel can add free number parameter and open constructor menu',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      expect(scene.data.objects.whereType<NumberObject>().isEmpty, isTrue);

      // Activate Free Number tool and tap '+' button at bottom of NumberPanel
      await tester.tap(find.byTooltip('Free Number'));
      await tester.pumpAndSettle();
      expect(scene.currentTool.value, equals(HyperbolicTool.freeNumber));

      final addNumBtn = find.byKey(const ValueKey('add_free_number_button'));
      expect(addNumBtn, findsOneWidget);
      await tester.tap(addNumBtn);
      await tester.pumpAndSettle();

      expect(scene.data.objects.whereType<NumberObject>().length, equals(1));
      expect(scene.selected, isA<NumberObject>());

      // Open the Number Constructor menu in NumberPanel and select 'Distance (D)'
      final numMenuBtn = find.byKey(const ValueKey('number_constructor_menu'));
      expect(numMenuBtn, findsOneWidget);
      await tester.tap(numMenuBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Distance (D)'));
      await tester.pumpAndSettle();
      expect(scene.currentTool.value, equals(HyperbolicTool.measureDistance));
    },
  );

  testWidgets('JsonSyntaxEditorDialog displays and validates', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (c) => JsonSyntaxEditorDialog(
                    fileManager: app.manager,
                    initialJson: '{ "invalid": json syntax }',
                  ),
                );
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Edit JSON Syntax'), findsOneWidget);
  });

  testWidgets('Theme changes in settings update main view theme and colors', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final appWidgetFinder = find.byType(AppWidget);
    expect(appWidgetFinder, findsOneWidget);

    final BuildContext initialContext = tester.element(appWidgetFinder);
    expect(Theme.of(initialContext).brightness, equals(Brightness.light));

    // Switch theme mode to dark in settings and notify
    app.settings.theme.themeMode = ThemeMode.dark;
    app.settings.resetColorsAndNotify();
    await tester.pumpAndSettle();

    final BuildContext darkContext = tester.element(appWidgetFinder);
    expect(Theme.of(darkContext).brightness, equals(Brightness.dark));

    // Switch theme seed color to teal and notify
    app.settings.theme.themeColor.value = Colors.teal;
    app.settings.resetColorsAndNotify();
    await tester.pumpAndSettle();

    final BuildContext tealContext = tester.element(appWidgetFinder);
    expect(
      Theme.of(tealContext).colorScheme.primary,
      equals(app.settings.theme.scheme.primary),
    );
  });

  testWidgets('Keyboard shortcuts switch tools and trigger actions', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    expect(scene.currentTool.value, equals(HyperbolicTool.select));

    // Press 'L' -> Line
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.line));

    // Press 'S' -> Segment
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.segment));

    // Press 'P' -> Point
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.point));

    // Press 'C' -> Circle
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.circle));

    // Press 'Escape' -> Select
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.select));

    // Create a point by tapping canvas
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('poincare_canvas')));
    await tester.pumpAndSettle();

    final pt = scene.data.objects.whereType<PointObject>().first;
    scene.selected = pt;
    expect(pt.locked, isFalse);

    // Press 'K' -> toggle lock
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.pumpAndSettle();
    expect(pt.locked, isTrue);

    // Press 'Backspace' -> delete
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(scene.data.objects.whereType<PointObject>().isEmpty, isTrue);
  });

  test('Object labels start counting at 1 (p1, l1, c1, etc.)', () {
    final settings = Settings();
    final fileManager = FileManager(settings);
    final scene = SceneView(fileManager, settings, SceneData());
    final p1 = scene.createFreePoint(const HyperbolicPoint(0.1, 0.1));
    final p2 = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
    final p3 = scene.createFreePoint(const HyperbolicPoint(0.1, -0.1));
    expect(p1.name, equals('p1'));
    expect(p2.name, equals('p2'));
    expect(p3.name, equals('p3'));

    final l1 = scene.createLine(p1.id, p2.id);
    final l2 = scene.createLine(p2.id, p3.id);
    expect(l1.name, equals('L1'));
    expect(l2.name, equals('L2'));

    final s1 = scene.createLine(p1.id, p3.id, style: LineStyle.segment);
    expect(s1.name, equals('s1'));

    final r1 = scene.createLine(p1.id, p2.id, style: LineStyle.ray);
    expect(r1.name, equals('r1'));

    final c1 = scene.createCircle(p1.id, p2.id);
    expect(c1.name, equals('C1'));

    final x1 = scene.createIntersection(l1.id, l2.id)!;
    expect(x1.name, equals('x1'));

    final m1 = scene.createMidpoint(p1.id, p2.id);
    expect(m1.name, equals('m1'));

    final d1 = scene.createDistanceMeasurement(p1.id, p2.id);
    expect(d1.name, equals('p1-p2'));

    final ang1 = scene.createAngleMeasurement(p1.id, p2.id, p3.id);
    expect(ang1.name, equals('α 1'));
    final ang2 = scene.createAngleMeasurement(p1.id, p2.id, p3.id);
    expect(ang2.name, equals('α 2'));
    final ang3 = scene.createAngleMeasurement(p1.id, p2.id, p3.id);
    expect(ang3.name, equals('α 3'));
  });

  test(
    'Intersecting a circle with a line or circle generates two intersection points',
    () {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());

      final p1 = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.2, 0.0));
      final l1 = scene.createLine(p1.id, p2.id);
      final c1 = scene.createCircle(p1.id, p2.id);
      final c2 = scene.createCircle(p2.id, p1.id);

      // Circle-Line intersection generates two distinct points x1 and x2
      scene.createIntersection(c1.id, l1.id);
      final ptsAfterLine = scene.data.objects.whereType<PointObject>().toList();
      expect(ptsAfterLine.length, equals(4)); // p1, p2, x1, x2
      final x1 = ptsAfterLine[2];
      final x2 = ptsAfterLine[3];
      expect(x1.name, equals('x1'));
      expect(x2.name, equals('x2'));
      expect(x1.point.euclideanDistance(x2.point), greaterThan(0.1));

      // Circle-Circle intersection generates two distinct points x3 and x4
      scene.createIntersection(c1.id, c2.id);
      final ptsAfterCircle = scene.data.objects
          .whereType<PointObject>()
          .toList();
      expect(ptsAfterCircle.length, equals(6)); // p1, p2, x1, x2, x3, x4
      final x3 = ptsAfterCircle[4];
      final x4 = ptsAfterCircle[5];
      expect(x3.name, equals('x3'));
      expect(x4.name, equals('x4'));
      expect(x3.point.euclideanDistance(x4.point), greaterThan(0.1));

      // Deleting one point (x4) and intersecting again generates the second point
      final x4Pos = x4.point;
      scene.selected = x4;
      scene.deleteSelected();
      expect(scene.data.objects.whereType<PointObject>().length, equals(5));

      final x4Restored = scene.createIntersection(c2.id, c1.id)!;
      expect(scene.data.objects.whereType<PointObject>().length, equals(6));
      expect(x4Restored.point.euclideanDistance(x4Pos), lessThan(1e-9));
    },
  );

  testWidgets('Combined toolbar preserves canvas size on select and deselect', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final state = tester.state<AppWidgetState>(find.byType(AppWidget));
    final scene = state.widget.sceneViewer;

    // Edit bar controls always present without "Name: " label
    expect(find.text('Name: '), findsNothing);
    expect(find.byKey(const ValueKey('object_name')), findsOneWidget);
    expect(find.byKey(const ValueKey('Color-Chooser')), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    // Measure canvas size before any selection
    final canvasFinder = find.byKey(const ValueKey('poincare_canvas'));
    expect(canvasFinder, findsOneWidget);
    final sizeBefore = tester.getSize(canvasFinder);

    // Add a point and select it
    final pt = scene.createFreePoint(const HyperbolicPoint(0.1, 0.2));
    scene.selected = pt;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();

    // Canvas size must not jump and inline coordinates must not be displayed
    final sizeAfterSelect = tester.getSize(canvasFinder);
    expect(sizeAfterSelect, equals(sizeBefore));
    expect(find.textContaining('x: 0.100'), findsNothing);

    // Name is populated
    expect(find.text(pt.name), findsWidgets);

    // Deselect
    scene.selected = null;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();

    final sizeAfterDeselect = tester.getSize(canvasFinder);
    expect(sizeAfterDeselect, equals(sizeBefore));

    // Switching to a tool with instructions covers the bottom slider without changing canvas size
    state.selectTool(HyperbolicTool.intersection);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('constructor_prompt_banner')),
      findsOneWidget,
    );
    expect(tester.getSize(canvasFinder), equals(sizeBefore));

    state.selectTool(HyperbolicTool.select);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('constructor_prompt_banner')),
      findsNothing,
    );
    expect(tester.getSize(canvasFinder), equals(sizeBefore));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
    'Color dropdown, Reset View in Select menu, and coordinate measurements work',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
      final scene = appState.widget.sceneViewer;

      // Create a point and select it
      final pt = scene.createFreePoint(const HyperbolicPoint(0.25, -0.35));
      scene.selected = pt;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Open Color-Chooser dropdown and select color 4
      final colorChooserBtn = find.descendant(
        of: find.byKey(const ValueKey('Color-Chooser')),
        matching: find.byType(IconButton),
      );
      await tester.ensureVisible(colorChooserBtn);
      await tester.tap(colorChooserBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('Color-Chooser-4')));
      await tester.pumpAndSettle();
      expect(pt.color, equals(4));

      // Pan the view and then reset it from the Select (navigate) dropdown menu
      scene.transform.panBy(const Offset(50, 30));
      expect(scene.transform.pan, isNot(equals(Offset.zero)));

      final navigateMenuBtn = find.byKey(
        const ValueKey('tool_group_menu_navigate'),
      );
      await tester.ensureVisible(navigateMenuBtn);
      await tester.tap(navigateMenuBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset View'));
      await tester.pumpAndSettle();
      expect(scene.transform.pan, equals(Offset.zero));

      // Create X and Y coordinate NumberObjects for the selected point
      scene.selected = pt;
      appState.selectTool(HyperbolicTool.measureCoordinateX);
      await tester.pumpAndSettle();

      scene.selected = pt;
      appState.selectTool(HyperbolicTool.measureCoordinateY);
      await tester.pumpAndSettle();

      final numbers = scene.data.objects.whereType<NumberObject>().toList();
      expect(numbers.length, equals(2));
      expect(numbers[0].name, equals('x1'));
      expect(numbers[0].value, closeTo(0.25, 1e-6));
      expect(numbers[1].name, equals('y1'));
      expect(numbers[1].value, closeTo(-0.35, 1e-6));
    },
  );

  testWidgets(
    'Editing object name does not trigger tool or delete keyboard shortcuts',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;

      // Activate Free Number tool and add a free number parameter ('r1')
      await tester.tap(find.byTooltip('Free Number'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add_free_number_button')));
      await tester.pumpAndSettle();
      scene.currentTool.value = HyperbolicTool.select;
      await tester.pumpAndSettle();

      final numbers = scene.data.objects.whereType<NumberObject>().toList();
      expect(numbers.length, equals(1));
      final numObj = numbers.first;
      expect(numObj.name, equals('r1'));
      expect(scene.selected, equals(numObj));

      // Tap the TapToEditText widget in the toolbar to rename 'r1'
      final nameEditor = find.byKey(ValueKey('${numObj.id}_name'));
      expect(nameEditor, findsOneWidget);
      await tester.ensureVisible(nameEditor);
      await tester.tap(nameEditor);
      await tester.pumpAndSettle();

      final textFieldFinder = find.descendant(
        of: nameEditor,
        matching: find.byType(TextField),
      );
      expect(textFieldFinder, findsOneWidget);
      final activeField = tester.widget<TextField>(textFieldFinder);
      expect(activeField.decoration?.border, isA<UnderlineInputBorder>());

      final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
      expect(appState.isEditingText, isTrue);

      // Press Backspace to delete one character ('r1' -> 'r')
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();

      // Number object must still exist and remain selected!
      expect(scene.data.objects.whereType<NumberObject>().length, equals(1));
      expect(scene.selected, equals(numObj));
      final textField = tester.widget<TextField>(textFieldFinder);
      expect(textField.controller!.text, equals('r'));

      // Press shortcut keys ('L', 'P', 'K', 'Delete') while editing text
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();

      // None of the shortcuts should have fired
      expect(scene.currentTool.value, equals(HyperbolicTool.select));
      expect(numObj.locked, isFalse);
      expect(scene.data.objects.whereType<NumberObject>().length, equals(1));
      expect(scene.selected, equals(numObj));

      // Enter new name and submit
      await tester.enterText(textFieldFinder, 'radius1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(numObj.name, equals('radius1'));
      expect(appState.isEditingText, isFalse);

      // After finishing text editing, shortcuts should work again
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.pumpAndSettle();
      expect(scene.currentTool.value, equals(HyperbolicTool.line));
    },
  );

  testWidgets(
    'Name field pre-fills based on active creation tool and increments on creation',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
      final scene = appState.widget.sceneViewer;

      // In Select mode with nothing selected, next_object_name is not shown
      expect(find.byKey(const ValueKey('next_object_name')), findsNothing);

      // Switch to Point tool -> pre-fills 'p1'
      appState.selectTool(HyperbolicTool.point);
      await tester.pumpAndSettle();
      expect(scene.currentName.value, equals('p1'));
      expect(find.byKey(const ValueKey('next_object_name')), findsOneWidget);
      expect(find.text('p1'), findsOneWidget);

      // Click canvas to add a point -> point is named 'p1', field advances to 'p2'
      await tester.tap(find.byKey(const ValueKey('poincare_canvas')));
      await tester.pumpAndSettle();
      final pts = scene.data.objects.whereType<PointObject>().toList();
      expect(pts.length, equals(1));
      expect(pts.first.name, equals('p1'));
      expect(scene.currentName.value, equals('p2'));
      expect(find.text('p2'), findsWidgets);

      // Customize the pre-filled name before adding the next point
      scene.currentName.value = 'A1';
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('poincare_canvas')));
      await tester.pumpAndSettle();
      final ptsAfter = scene.data.objects.whereType<PointObject>().toList();
      expect(ptsAfter.length, equals(2));
      expect(ptsAfter.last.name, equals('A1'));
      expect(scene.currentName.value, equals('A2'));

      // Switch to Line, Segment, Circle, Intersection tools and verify pre-filled names
      appState.selectTool(HyperbolicTool.line);
      await tester.pumpAndSettle();
      expect(scene.currentName.value, equals('L1'));

      appState.selectTool(HyperbolicTool.segment);
      await tester.pumpAndSettle();
      expect(scene.currentName.value, equals('s1'));

      appState.selectTool(HyperbolicTool.circle);
      await tester.pumpAndSettle();
      expect(scene.currentName.value, equals('C1'));

      appState.selectTool(HyperbolicTool.intersection);
      await tester.pumpAndSettle();
      expect(scene.currentName.value, equals('x1'));
    },
  );

  testWidgets(
    'Drawing title is editable via TapToEditText with underline and undo/redo',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final titleEditor = find.byKey(const ValueKey('title_text_view'));
      expect(titleEditor, findsOneWidget);
      expect(find.text('Untitled Drawing'), findsOneWidget);

      await tester.tap(titleEditor);
      await tester.pumpAndSettle();

      final textFieldFinder = find.descendant(
        of: titleEditor,
        matching: find.byType(TextField),
      );
      expect(textFieldFinder, findsOneWidget);
      final textField = tester.widget<TextField>(textFieldFinder);
      expect(textField.decoration?.border, isA<UnderlineInputBorder>());

      await tester.enterText(textFieldFinder, 'My Hyperbolic Scene');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      expect(scene.data.title, equals('My Hyperbolic Scene'));
      expect(app.manager.current.holder.title, equals('My Hyperbolic Scene'));
      expect(find.text('My Hyperbolic Scene'), findsOneWidget);

      // Undo via Ctrl+Z
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(scene.data.title, equals('Untitled Drawing'));
      expect(app.manager.current.holder.title, equals('Untitled Drawing'));

      // Redo via Ctrl+Y
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(scene.data.title, equals('My Hyperbolic Scene'));
      expect(app.manager.current.holder.title, equals('My Hyperbolic Scene'));
    },
  );

  testWidgets(
    'Drawer menu order places Tutorials above File (Tutorials, File, Edit, View)',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('drawer-menu-btn')));
      await tester.pumpAndSettle();

      final fileY = tester.getTopLeft(find.text('File')).dy;
      final tutorialsY = tester.getTopLeft(find.text('Tutorials')).dy;
      final editY = tester.getTopLeft(find.text('Edit')).dy;
      final viewY = tester.getTopLeft(find.text('View')).dy;

      expect(tutorialsY, lessThan(fileY));
      expect(fileY, lessThan(editY));
      expect(editY, lessThan(viewY));
    },
  );

  testWidgets(
    'Ctrl+<key> shortcuts work for Undo, Redo, Copy, Paste, Cut, New, Open',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
      var scene = app.manager.current.scene!;

      // Add a point and select it
      appState.selectTool(HyperbolicTool.point);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('poincare_canvas')));
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<PointObject>().length, equals(1));

      // Undo via Ctrl+Z
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<PointObject>().length, equals(0));
      expect(app.manager.unsaved.value, isFalse);

      // Redo via Ctrl+Y
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<PointObject>().length, equals(1));
      expect(app.manager.unsaved.value, isTrue);

      final p1 = scene.data.objects.whereType<PointObject>().first;
      scene.selected = p1;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Copy via Ctrl+C and Paste via Ctrl+V
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(scene.canPaste, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<PointObject>().length, equals(2));

      // Cut selected (p2) via Ctrl+X
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyX);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<PointObject>().length, equals(1));

      // Clear unsaved and press Ctrl+N for New scene
      app.manager.clearUnsaved();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      scene = app.manager.current.scene!;
      expect(scene.data.objects.isEmpty, isTrue);

      // Press Ctrl+O to open the file chooser dialog
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(
        find.byType(FileChooser).evaluate().isNotEmpty ||
            find.text('Choose a File').evaluate().isNotEmpty,
        isTrue,
      );
    },
  );

  testWidgets('Extend segment or ray to a full line with undo and redo', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
    final scene = app.manager.current.scene!;

    final p1 = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
    final p2 = scene.createFreePoint(const HyperbolicPoint(0.2, 0.1));
    final p3 = scene.createFreePoint(const HyperbolicPoint(0.0, -0.2));

    final seg = scene.createLine(p1.id, p2.id, style: LineStyle.segment);
    final ray = scene.createLine(p1.id, p3.id, style: LineStyle.ray);
    expect(seg.lineStyle, equals(LineStyle.segment));
    expect(ray.lineStyle, equals(LineStyle.ray));

    // Select the segment -> extend button appears in toolbar
    scene.selected = seg;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();

    final extendBtn = find.byKey(const ValueKey('extend_line_btn'));
    expect(extendBtn, findsOneWidget);
    await tester.ensureVisible(extendBtn);
    await tester.pumpAndSettle();

    await tester.tap(extendBtn);
    await tester.pumpAndSettle();
    expect(seg.lineStyle, equals(LineStyle.fullLine));
    expect(find.byKey(const ValueKey('extend_line_btn')), findsNothing);

    // Undo restores segment style
    scene.undoManager.undo();
    await tester.pumpAndSettle();
    expect(seg.lineStyle, equals(LineStyle.segment));

    // Redo re-extends segment to full line
    scene.undoManager.redo();
    await tester.pumpAndSettle();
    expect(seg.lineStyle, equals(LineStyle.fullLine));

    // Select the ray and press 'E' shortcut to extend it to a full line
    scene.selected = ray;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();
    expect(appState.widget.sceneViewer.canExtendSelected, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.pumpAndSettle();
    expect(ray.lineStyle, equals(LineStyle.fullLine));
  });

  testWidgets(
    'Dragging bound distance slider to zero with stickAtZero does not recurse',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      final p0 = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
      final p1 = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
      final p2 = scene.createEquilateralTriangle(p0.id, p1.id);
      final p3 = scene.createEquilateralTriangle(p0.id, p2.id);
      final p4 = scene.createEquilateralTriangle(p0.id, p3.id);
      final p5 = scene.createEquilateralTriangle(p0.id, p4.id);
      final dist = scene.createDistanceMeasurement(p1.id, p5.id);
      dist.min = 0.0;
      dist.max = 10.0;

      scene.selected = dist;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      final sliderPaint = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SliderPainter,
      );
      expect(sliderPaint, findsOneWidget);

      // Drag slider all the way to the left (0.0) so stickAtZero engages even
      // if the constrained distance cannot reach 0.0.
      final box = tester.getRect(sliderPaint);
      await tester.dragFrom(box.center, Offset(-box.width, 0.0));
      await tester.pumpAndSettle();

      expect(dist.value.isFinite, isTrue);
    },
  );

  testWidgets(
    'Clicking same spot cycles from closest to second closest object',
    (WidgetTester tester) async {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());
      scene.transform.size = const Size(400, 400);

      final p1 = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.2, 0.0));
      final line = scene.createLine(p1.id, p2.id);

      // Place a third point slightly off the origin so the line is closest at
      // (0, 0) and p3 is second closest (within 14px).
      final originScreen = scene.transform.diskToScreen(
        const HyperbolicPoint(0.0, 0.0),
      );
      final p3Screen = originScreen + const Offset(0, 6);
      final p3 = scene.createFreePoint(scene.transform.screenToDisk(p3Screen));

      // First click at origin -> point p3 (6px away) is near that spot.
      scene.onPointerDown(PointerDownEvent(position: originScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: originScreen));
      expect(scene.selected, equals(p3));

      // Second click at same spot -> cycles to overlapping line.
      scene.onPointerDown(PointerDownEvent(position: originScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: originScreen));
      expect(scene.selected, equals(line));

      // Third click at same spot -> cycles back to p3.
      scene.onPointerDown(PointerDownEvent(position: originScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: originScreen));
      expect(scene.selected, equals(p3));

      // Click at p1 -> resets to closest at new spot (p1).
      final p1Screen = scene.transform.diskToScreen(p1.point);
      scene.onPointerDown(PointerDownEvent(position: p1Screen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: p1Screen));
      expect(scene.selected, equals(p1));
    },
  );

  testWidgets(
    'Settings and language buttons are removed from toolbar and language is below Settings in drawer',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      // Toolbar (AppBar) should not contain settings or language buttons.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.settings),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byKey(const ValueKey('language-switcher-btn')),
        ),
        findsNothing,
      );

      // Open hamburger drawer.
      final menuBtn = find.byIcon(Icons.menu);
      await tester.tap(menuBtn);
      await tester.pumpAndSettle();

      final settingsTile = find.descendant(
        of: find.byType(Drawer),
        matching: find.widgetWithIcon(ListTile, Icons.settings),
      );
      final languageTile = find.descendant(
        of: find.byType(Drawer),
        matching: find.widgetWithIcon(ListTile, Icons.language_rounded),
      );
      expect(settingsTile, findsOneWidget);
      expect(languageTile, findsOneWidget);
      expect(
        tester.getTopLeft(languageTile).dy,
        greaterThan(tester.getTopLeft(settingsTile).dy),
      );
    },
  );

  testWidgets(
    'Slider speed buttons animate bound number and stop at endpoint or solver limit',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      final freeNum = NumberObject(
        id: 'n_anim',
        name: 't',
        value: 0.9,
        min: 0.0,
        max: 1.0,
      );
      scene.data.graph.addObject(freeNum);
      scene.selected = freeNum;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Tap increase speed -> animates to max (1.0) and stops.
      final incBtn = find.byIcon(Icons.arrow_right);
      expect(incBtn, findsOneWidget);
      await tester.tap(incBtn);
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      expect(freeNum.value, closeTo(1.0, 1e-6));

      // Now test stopping when solver blocks further change:
      // p0 locked at origin, p1 free at (0.3, 0), p2..p5 equilateral chain,
      // distance(p1, p5) cannot reach 0.0.
      final p0 = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
      p0.locked = true;
      final p1 = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
      final p2 = scene.createEquilateralTriangle(p0.id, p1.id);
      final p3 = scene.createEquilateralTriangle(p0.id, p2.id);
      final p4 = scene.createEquilateralTriangle(p0.id, p3.id);
      final p5 = scene.createEquilateralTriangle(p0.id, p4.id);
      final dist = scene.createDistanceMeasurement(p1.id, p5.id);
      dist.min = 0.0;
      dist.max = 2.0;

      scene.selected = dist;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Tap decrease speed several times -> animates down until solver blocks.
      final decBtn = find.byIcon(Icons.arrow_left);
      for (int i = 0; i < 5; i++) {
        await tester.tap(decBtn);
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      // Should have stopped cleanly without hitting 0.0 or throwing.
      expect(dist.value, greaterThan(0.0));
      expect(dist.value.isFinite, isTrue);
    },
  );

  testWidgets('Pinch to zoom and pan works in panZoom mode', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    scene.currentTool.value = HyperbolicTool.panZoom;
    await tester.pumpAndSettle();

    final canvas = find.byKey(const ValueKey('poincare_canvas'));
    final center = tester.getCenter(canvas);
    final localCenter = center - tester.getTopLeft(canvas);
    final p1Start = center + const Offset(-50, 0);
    final p2Start = center + const Offset(50, 0);

    final viewBefore = scene.transform.screenToView(localCenter);

    // Two-finger pinch out (distance 100 -> 200, scale = 2.0)
    final g1 = await tester.startGesture(
      p1Start,
      kind: PointerDeviceKind.touch,
    );
    final g2 = await tester.startGesture(
      p2Start,
      kind: PointerDeviceKind.touch,
    );

    await g1.moveBy(const Offset(-50, 0));
    await g2.moveBy(const Offset(50, 0));
    await tester.pump();

    expect(scene.transform.zoom, closeTo(2.0, 1e-6));
    final viewAfterPinchOut = scene.transform.screenToView(localCenter);
    expect(viewAfterPinchOut.x, closeTo(viewBefore.x, 1e-6));
    expect(viewAfterPinchOut.y, closeTo(viewBefore.y, 1e-6));

    // Two-finger pinch in (distance 200 -> 100, scale = 0.5)
    await g1.moveBy(const Offset(50, 0));
    await g2.moveBy(const Offset(-50, 0));
    await tester.pump();

    expect(scene.transform.zoom, closeTo(1.0, 1e-6));

    // Lift finger 2 and drag finger 1: should pan smoothly without jump
    final panBefore = scene.transform.pan;
    await g2.up();
    await g1.moveBy(const Offset(30, -20));
    await tester.pump();

    expect(scene.transform.pan.dx, closeTo(panBefore.dx + 30, 1e-6));
    expect(scene.transform.pan.dy, closeTo(panBefore.dy - 20, 1e-6));

    await g1.up();
    await tester.pumpAndSettle();
  });

  testWidgets('Trackpad panZoomUpdate applies incremental scale delta', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    final canvas = find.byKey(const ValueKey('poincare_canvas'));
    final center = tester.getCenter(canvas);

    scene.onPointerPanZoomStart(PointerPanZoomStartEvent(position: center));
    scene.onPointerPanZoomUpdate(
      PointerPanZoomUpdateEvent(
        position: center,
        scale: 1.5,
        panDelta: Offset.zero,
      ),
    );
    expect(scene.transform.zoom, closeTo(1.5, 1e-6));

    // Second update with cumulative scale 3.0 should result in total zoom 3.0
    scene.onPointerPanZoomUpdate(
      PointerPanZoomUpdateEvent(
        position: center,
        scale: 3.0,
        panDelta: Offset.zero,
      ),
    );
    expect(scene.transform.zoom, closeTo(3.0, 1e-6));

    scene.onPointerPanZoomEnd(PointerPanZoomEndEvent(position: center));
  });

  testWidgets('Title and selected object name expand and share toolbar width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    const longTitle = 'A Very Long Hyperbolic Geometry Drawing Title';
    scene.data.title = longTitle;

    final pt = scene.createFreePoint(const HyperbolicPoint(0.1, 0.2));
    pt.name = 'P1';
    scene.selected = pt;
    scene.requestRepaintScene();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    // 1. Long title + short object name: title expands beyond old 180px cap.
    final titleFinder = find.byKey(const ValueKey('title_text_view'));
    final objNameFinder = find.byKey(ValueKey('${pt.id}_name'));
    final titleSize1 = tester.getSize(titleFinder);
    final objSize1 = tester.getSize(objNameFinder);
    expect(titleSize1.width, greaterThan(180.0));
    expect(objSize1.width, lessThan(60.0));

    // 2. Short title + long object name: title stops at text width,
    //    object name expands to take remaining space.
    scene.data.title = 'Hi';
    pt.name =
        'An_Extremely_Long_Selected_Object_Name_That_Needs_More_Space_To_Display';
    scene.requestRepaintScene();
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final titleSize2 = tester.getSize(titleFinder);
    final objSize2 = tester.getSize(objNameFinder);
    expect(titleSize2.width, lessThan(60.0));
    expect(objSize2.width, greaterThan(180.0));

    // 3. Both long: they share the remaining toolbar width equally.
    scene.data.title =
        'A_Very_Long_Drawing_Title_That_Exceeds_Half_Available_Toolbar_Width_Easily';
    pt.name =
        'A_Very_Long_Object_Name_That_Also_Exceeds_Half_Available_Toolbar_Width_Easily';
    scene.requestRepaintScene();
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final titleSize3 = tester.getSize(titleFinder);
    final objSize3 = tester.getSize(objNameFinder);
    expect(titleSize3.width, closeTo(objSize3.width, 1.0));
  });

  testWidgets(
    'Point-taking tools select endpoint near segment instead of creating duplicate point',
    (WidgetTester tester) async {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());
      scene.transform.size = const Size(400, 400);

      final a = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
      final b = scene.createFreePoint(const HyperbolicPoint(0.55, 0.0));
      final c = scene.createFreePoint(const HyperbolicPoint(0.25, 0.45));
      scene.createLine(a.id, b.id, style: LineStyle.segment);
      scene.createLine(b.id, c.id, style: LineStyle.segment);
      scene.createLine(c.id, a.id, style: LineStyle.segment);

      scene.currentTool.value = HyperbolicTool.measureAngle;

      // Click 5px along AB from A (closer to segment AB than to A's center,
      // but still within A's 14px hit radius).
      final aScreen =
          scene.transform.diskToScreen(a.point) + const Offset(5, 0);
      final bScreen =
          scene.transform.diskToScreen(b.point) + const Offset(-5, 0);
      final cScreen =
          scene.transform.diskToScreen(c.point) + const Offset(0, 5);

      scene.onPointerDown(PointerDownEvent(position: aScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: aScreen));
      scene.onPointerDown(PointerDownEvent(position: bScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: bScreen));
      scene.onPointerDown(PointerDownEvent(position: cScreen, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: cScreen));

      // No duplicate points should have been created.
      expect(scene.data.objects.whereType<PointObject>().length, equals(3));
      // Angle measurement should have been created using A, B, C.
      final angles = scene.data.objects.whereType<NumberObject>().toList();
      expect(angles.length, equals(1));
    },
  );

  testWidgets(
    'Selecting near segment endpoint selects point before segment and ignores extension past endpoint',
    (WidgetTester tester) async {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());
      scene.transform.size = const Size(400, 400);

      final p1 = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.2, 0.0));
      final seg = scene.createLine(p1.id, p2.id, style: LineStyle.segment);

      // Click 5px along seg from p1: should select p1 first, then seg on 2nd click.
      final nearP1 =
          scene.transform.diskToScreen(p1.point) + const Offset(5, 0);
      scene.onPointerDown(PointerDownEvent(position: nearP1, buttons: 1));
      expect(scene.selected, equals(p1));
      scene.onPointerUp(PointerUpEvent(position: nearP1));

      scene.onPointerDown(PointerDownEvent(position: nearP1, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: nearP1));
      expect(scene.selected, equals(seg));

      // Click middle of seg: selects seg directly.
      final mid = scene.transform.diskToScreen(const HyperbolicPoint(0.0, 0.0));
      scene.onPointerDown(PointerDownEvent(position: mid, buttons: 1));
      expect(scene.selected, equals(seg));
      scene.onPointerUp(PointerUpEvent(position: mid));

      // Click 30px past p2 along the line extension: should select nothing.
      final pastP2 =
          scene.transform.diskToScreen(p2.point) + const Offset(30, 0);
      scene.onPointerDown(PointerDownEvent(position: pastP2, buttons: 1));
      expect(scene.selected, isNull);
      scene.onPointerUp(PointerUpEvent(position: pastP2));
    },
  );

  testWidgets('Second click on active tool group chip opens group menu', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    expect(scene.currentTool.value, equals(HyperbolicTool.select));

    // First click on Lines chip activates Line tool without opening menu.
    final linesChip = find.byKey(const ValueKey('tool_chip_lines'));
    await tester.ensureVisible(linesChip);
    await tester.tap(linesChip);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.line));
    expect(find.text('Segment (S)'), findsNothing);

    // Second click on Lines chip opens the Lines menu.
    await tester.tap(linesChip);
    await tester.pumpAndSettle();
    expect(find.text('Segment (S)'), findsOneWidget);

    // Pick Segment from the menu.
    await tester.tap(find.text('Segment (S)'));
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.segment));

    // First click on Navigate chip switches back to Select; second opens menu.
    final navChip = find.byKey(const ValueKey('tool_chip_navigate'));
    await tester.ensureVisible(navChip);
    await tester.tap(navChip);
    await tester.pumpAndSettle();
    expect(scene.currentTool.value, equals(HyperbolicTool.select));
    expect(find.text('Pan & Zoom (Z)'), findsNothing);

    await tester.tap(navChip);
    await tester.pumpAndSettle();
    expect(find.text('Pan & Zoom (Z)'), findsOneWidget);
  });

  testWidgets('Touch tap uses wider hit radius for existing points', (
    WidgetTester tester,
  ) async {
    final settings = Settings();
    final fileManager = FileManager(settings);
    final scene = SceneView(fileManager, settings, SceneData());
    scene.transform.size = const Size(400, 400);

    final a = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
    final b = scene.createFreePoint(const HyperbolicPoint(0.4, 0.0));
    scene.currentTool.value = HyperbolicTool.measureDistance;

    // 12px off-center: beyond 9px mouse radius, within 14px touch radius.
    final aTouch = scene.transform.diskToScreen(a.point) + const Offset(12, 0);
    final bTouch = scene.transform.diskToScreen(b.point) + const Offset(0, 12);

    scene.onPointerDown(
      PointerDownEvent(
        position: aTouch,
        kind: PointerDeviceKind.touch,
        buttons: 1,
      ),
    );
    scene.onPointerUp(
      PointerUpEvent(position: aTouch, kind: PointerDeviceKind.touch),
    );

    scene.onPointerDown(
      PointerDownEvent(
        position: bTouch,
        kind: PointerDeviceKind.touch,
        buttons: 1,
      ),
    );
    scene.onPointerUp(
      PointerUpEvent(position: bTouch, kind: PointerDeviceKind.touch),
    );

    expect(scene.data.objects.whereType<PointObject>().length, equals(2));
    expect(scene.data.objects.whereType<NumberObject>().length, equals(1));
  });

  testWidgets('Tutorial 2 highlights measure menu and Distance item', (
    WidgetTester tester,
  ) async {
    TutorialHighlight.forceAnimationInTests = true;
    addTearDown(() => TutorialHighlight.forceAnimationInTests = null);

    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final md = File(
      'assets/tutorials/02_distance_and_boundary.md',
    ).readAsStringSync();
    app.manager.startTutorial(Tutorial.fromMarkdown(md));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Advance from Step 1 (ok) to Step 2 (tool = measureDistance).
    final controller = app.manager.activeTutorial.value!;
    controller.nextStep();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(controller.currentHighlightId, equals('tool.measureDistance'));

    // The measure menu button in NumberPanel should have an active highlight.
    final menuBtn = find.byKey(const ValueKey('number_constructor_menu'));
    expect(menuBtn, findsOneWidget);
    final menuHighlight = tester.widget<TutorialHighlight>(
      find
          .ancestor(of: menuBtn, matching: find.byType(TutorialHighlight))
          .first,
    );
    expect(menuHighlight.highlightId, equals('tool.measureDistance'));
    expect(menuHighlight.activeHighlightId, equals('tool.measureDistance'));

    // Opening the menu should also highlight the Distance (D) item inside.
    await tester.ensureVisible(menuBtn);
    await tester.tap(menuBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final distItem = find.text('Distance (D)');
    expect(distItem, findsOneWidget);
    final itemHighlight = tester.widget<TutorialHighlight>(
      find
          .ancestor(of: distItem, matching: find.byType(TutorialHighlight))
          .first,
    );
    expect(itemHighlight.highlightId, equals('tool.measureDistance'));
    expect(itemHighlight.activeHighlightId, equals('tool.measureDistance'));
  });

  testWidgets(
    'Tutorial 1 step 8 highlights navigate menu and Möbius Move item',
    (WidgetTester tester) async {
      TutorialHighlight.forceAnimationInTests = true;
      addTearDown(() => TutorialHighlight.forceAnimationInTests = null);

      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final md = File('assets/tutorials/01_introduction.md').readAsStringSync();
      app.manager.startTutorial(Tutorial.fromMarkdown(md));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Advance from Step 1 to Step 8 (tool = moveDisk).
      final controller = app.manager.activeTutorial.value!;
      for (int i = 0; i < 7; i++) {
        if (!controller.isContinueEnabled) {
          controller.doItForMe();
        }
        controller.nextStep();
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.currentHighlightId, equals('tool.moveDisk'));

      // The navigate dropdown menu button should have an active highlight.
      final menuBtn = find.byKey(const ValueKey('tool_group_menu_navigate'));
      expect(menuBtn, findsOneWidget);
      final menuHighlight = tester.widget<TutorialHighlight>(
        find
            .ancestor(of: menuBtn, matching: find.byType(TutorialHighlight))
            .first,
      );
      expect(menuHighlight.highlightId, equals('tool.moveDisk'));
      expect(menuHighlight.activeHighlightId, equals('tool.moveDisk'));

      // Opening the menu should also highlight the Möbius Move (H) item.
      await tester.ensureVisible(menuBtn);
      await tester.tap(menuBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final moveDiskItem = find.text('Möbius Move (H)');
      expect(moveDiskItem, findsOneWidget);
      final itemHighlight = tester.widget<TutorialHighlight>(
        find
            .ancestor(
              of: moveDiskItem,
              matching: find.byType(TutorialHighlight),
            )
            .first,
      );
      expect(itemHighlight.highlightId, equals('tool.moveDisk'));
      expect(itemHighlight.activeHighlightId, equals('tool.moveDisk'));
    },
  );

  testWidgets('Tutorial SliderDirective makes target value sticky on slider', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    app.manager.startTutorial(
      Tutorial.fromMarkdown(
        '# Sticky Test\n\n## 1. Slide R\n\n'
        '> setup: number(name="R", value=1.0)\n'
        '> slider = R(val=2.0, tol=0.2)\n',
      ),
    );
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    final rNum = scene.data.objects.whereType<NumberObject>().firstWhere(
      (n) => n.name == 'R',
    );
    scene.selected = rNum;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();

    final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
    expect(appState.numberSlider.sticky, equals([2.0]));

    // Setting slider near 2.0 snaps to 2.0 and updates R.
    appState.numberSlider.value = 2.04;
    await tester.pumpAndSettle();
    expect(rNum.value, closeTo(2.0, 1e-6));

    // Finishing tutorial clears sticky targets.
    app.manager.finishTutorial();
    await tester.pumpAndSettle();
    expect(appState.numberSlider.sticky, isEmpty);
  });

  testWidgets('Editing number limits via slider double-tap with undo/redo', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    final numObj = NumberObject(
      id: 'n_limits',
      name: 'k',
      value: 1.0,
      min: 0.0,
      max: 10.0,
    );
    scene.data.graph.addObject(numObj);
    scene.selected = numObj;
    scene.requestRepaintScene();
    await tester.pumpAndSettle();

    // Double-tap the right end of the slider track to open Limits dialog.
    final track = find.byKey(const ValueKey('canvas-k'));
    expect(track, findsOneWidget);
    final rightEnd = tester.getTopRight(track) + const Offset(-10, 10);
    await tester.tapAt(rightEnd);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(rightEnd);
    await tester.pumpAndSettle();

    expect(find.text('Limits: k'), findsOneWidget);

    // Invalid (min >= max) shows validation error and stays open.
    await tester.enterText(
      find.byKey(const ValueKey('number_limit_min_field')),
      '12',
    );
    await tester.tap(find.byKey(const ValueKey('number_limit_save_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Limits: k'), findsOneWidget);

    // Valid limits update numObj and slider, with undo/redo.
    await tester.enterText(
      find.byKey(const ValueKey('number_limit_min_field')),
      '-5',
    );
    await tester.enterText(
      find.byKey(const ValueKey('number_limit_max_field')),
      '20',
    );
    await tester.tap(find.byKey(const ValueKey('number_limit_save_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Limits: k'), findsNothing);
    expect(numObj.min, equals(-5.0));
    expect(numObj.max, equals(20.0));
    final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
    expect(appState.numberSlider.min, equals(-5.0));
    expect(appState.numberSlider.max, equals(20.0));

    scene.undoManager.undo();
    await tester.pumpAndSettle();
    expect(numObj.min, equals(0.0));
    expect(numObj.max, equals(10.0));

    scene.undoManager.redo();
    await tester.pumpAndSettle();
    expect(numObj.min, equals(-5.0));
    expect(numObj.max, equals(20.0));
  });

  testWidgets(
    'NumberPanel shows bottom + button only when Free Number tool is active and drag handles when Reorder Numbers is active',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      final numberPanel = find.byType(NumberPanel);

      // Default (Select tool): bottom + button is hidden.
      expect(
        find.byKey(const ValueKey('add_free_number_button')),
        findsNothing,
      );

      // Activate Free Number tool: bottom + button appears and adds numbers.
      scene.currentTool.value = HyperbolicTool.freeNumber;
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('add_free_number_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('add_free_number_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add_free_number_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add_free_number_button')));
      await tester.pumpAndSettle();

      final initialNames = scene.data.objects
          .whereType<NumberObject>()
          .map((n) => n.name)
          .toList();
      expect(initialNames, equals(['r1', 'r2', 'r3']));

      // Activate Distance tool: bottom + button is hidden, Distance label shown.
      scene.currentTool.value = HyperbolicTool.measureDistance;
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('add_free_number_button')),
        findsNothing,
      );
      expect(
        find.descendant(of: numberPanel, matching: find.text('Distance')),
        findsOneWidget,
      );

      // Activate Reorder Numbers tool via menu: drag handles appear on each item.
      await tester.tap(find.byKey(const ValueKey('number_constructor_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reorder Numbers'));
      await tester.pumpAndSettle();

      expect(scene.currentTool.value, equals(HyperbolicTool.reorderNumbers));
      expect(
        find.descendant(
          of: numberPanel,
          matching: find.byType(ReorderableDragStartListener),
        ),
        findsNWidgets(3),
      );

      // Reorder first item to end and verify undo/redo.
      scene.reorderNumber(0, 3);
      await tester.pumpAndSettle();
      expect(
        scene.data.objects.whereType<NumberObject>().map((n) => n.name),
        equals(['r2', 'r3', 'r1']),
      );

      scene.undoManager.undo();
      await tester.pumpAndSettle();
      expect(
        scene.data.objects.whereType<NumberObject>().map((n) => n.name),
        equals(['r1', 'r2', 'r3']),
      );

      scene.undoManager.redo();
      await tester.pumpAndSettle();
      expect(
        scene.data.objects.whereType<NumberObject>().map((n) => n.name),
        equals(['r2', 'r3', 'r1']),
      );
    },
  );

  testWidgets(
    'Select drag keeps already-selected nearby point, selects closest otherwise, and is a no-op away from points',
    (WidgetTester tester) async {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());
      scene.transform.size = const Size(400, 400);

      final origin = scene.transform.diskToScreen(
        const HyperbolicPoint(0.0, 0.0),
      );
      final p1 = scene.createFreePoint(scene.transform.screenToDisk(origin));
      final p2 = scene.createFreePoint(
        scene.transform.screenToDisk(origin + const Offset(8, 0)),
      );
      final p2Start = p2.point;

      // 1. p1 is already selected; click & drag at p2 (8px from p1, within 9px
      //    mouse radius) must keep p1 selected and move p1, not p2.
      scene.selected = p1;
      final downAtP2 = origin + const Offset(8, 0);
      final dragTarget = origin + const Offset(40, 20);
      scene.onPointerDown(
        PointerDownEvent(
          position: downAtP2,
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerMove(
        PointerMoveEvent(
          position: dragTarget,
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerUp(
        PointerUpEvent(position: dragTarget, kind: PointerDeviceKind.mouse),
      );

      expect(scene.selected, equals(p1));
      expect(p1.point, isNot(equals(const HyperbolicPoint(0.0, 0.0))));
      expect(p2.point, equals(p2Start));

      // 2. Nothing selected near spot: selects closest point (p2) and moves it.
      scene.selected = null;
      final p2Screen = scene.transform.diskToScreen(p2.point);
      final p2Down = p2Screen + const Offset(2, 0);
      final p2DragTo = p2Screen + const Offset(0, -30);
      scene.onPointerDown(
        PointerDownEvent(
          position: p2Down,
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerMove(
        PointerMoveEvent(
          position: p2DragTo,
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerUp(
        PointerUpEvent(position: p2DragTo, kind: PointerDeviceKind.mouse),
      );

      expect(scene.selected, equals(p2));
      expect(p2.point, isNot(equals(p2Start)));

      // 3. Mouse hit radius is 9.0 (150% of 6px dot): 10px away misses and
      //    dragging has no effect.
      final p2After = p2.point;
      final missPos =
          scene.transform.diskToScreen(p2.point) + const Offset(10, 0);
      scene.onPointerDown(
        PointerDownEvent(
          position: missPos,
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerMove(
        PointerMoveEvent(
          position: missPos + const Offset(25, 25),
          kind: PointerDeviceKind.mouse,
          buttons: 1,
        ),
      );
      scene.onPointerUp(
        PointerUpEvent(
          position: missPos + const Offset(25, 25),
          kind: PointerDeviceKind.mouse,
        ),
      );

      expect(scene.selected, isNull);
      expect(p2.point, equals(p2After));
    },
  );

  testWidgets('Touch platform shows Undo, Redo, Delete in toolbar', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('toolbar_undo_btn')), findsOneWidget);
    expect(find.byKey(const ValueKey('toolbar_redo_btn')), findsOneWidget);
    expect(find.byKey(const ValueKey('toolbar_delete_btn')), findsOneWidget);
  });

  testWidgets('Ray-circle intersection only creates visible-side point', (
    WidgetTester tester,
  ) async {
    final settings = Settings();
    final fileManager = FileManager(settings);
    final scene = SceneView(fileManager, settings, SceneData());

    final a = scene.createFreePoint(const HyperbolicPoint(0.0, 0.0));
    final b = scene.createFreePoint(const HyperbolicPoint(0.5, 0.0));
    // Circle radius smaller than d(a, b): wrong-side hit (-0.25, 0) is closer
    // to a than b is, and must NOT be treated as on the ray.
    final rSmall = scene.createFreePoint(const HyperbolicPoint(0.25, 0.0));
    final ray = scene.createLine(a.id, b.id, style: LineStyle.ray);
    final circSmall = scene.createCircle(a.id, rSmall.id);

    final hitSmall = scene.createIntersection(ray.id, circSmall.id);
    expect(hitSmall, isNotNull);
    var pts = scene.data.objects.whereType<PointObject>().toList();
    // Only 1 intersection point (on +x side of ray), not 2.
    expect(pts.length, equals(4));
    expect(hitSmall!.point.x, closeTo(0.25, 1e-4));
    expect(hitSmall.point.y, closeTo(0.0, 1e-4));

    // Intersecting again must not create a second invisible point.
    expect(scene.createIntersection(ray.id, circSmall.id), isNull);
    expect(scene.data.objects.whereType<PointObject>().length, equals(4));

    // Circle radius larger than d(a, b) also creates only 1 visible-side point.
    final rBig = scene.createFreePoint(const HyperbolicPoint(0.7, 0.0));
    final circBig = scene.createCircle(a.id, rBig.id);
    final hitBig = scene.createIntersection(ray.id, circBig.id);
    expect(hitBig, isNotNull);
    expect(scene.data.objects.whereType<PointObject>().length, equals(6));
    expect(hitBig!.point.x, closeTo(0.7, 1e-4));

    // Circle entirely behind ray origin creates 0 points.
    final cBehind = scene.createFreePoint(const HyperbolicPoint(-0.5, 0.0));
    final cBehindRim = scene.createFreePoint(const HyperbolicPoint(-0.4, 0.0));
    final circBehind = scene.createCircle(cBehind.id, cBehindRim.id);
    expect(scene.createIntersection(ray.id, circBehind.id), isNull);
    expect(scene.data.objects.whereType<PointObject>().length, equals(8));

    // Segment-segment intersection outside visible segment creates 0 points.
    final s1a = scene.createFreePoint(const HyperbolicPoint(0.1, 0.2));
    final s1b = scene.createFreePoint(const HyperbolicPoint(0.4, 0.2));
    final s2a = scene.createFreePoint(const HyperbolicPoint(-0.2, -0.3));
    final s2b = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.3));
    final seg1 = scene.createLine(s1a.id, s1b.id, style: LineStyle.segment);
    final seg2 = scene.createLine(s2a.id, s2b.id, style: LineStyle.segment);
    final countBefore = scene.data.objects.whereType<PointObject>().length;
    expect(scene.createIntersection(seg1.id, seg2.id), isNull);
    expect(
      scene.data.objects.whereType<PointObject>().length,
      equals(countBefore),
    );
  });

  testWidgets('Minimized TutorialCard border turns green when step is done', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    app.manager.startTutorial(
      Tutorial.fromMarkdown(
        '# Minimized Border Test\n\n## 1. Slide R\n\n'
        '> setup: number(name="R", value=1.0)\n'
        '> slider = R(val=2.0, tol=0.2)\n',
      ),
    );
    await tester.pumpAndSettle();

    // Minimize the tutorial card.
    final minimizeBtn = find.descendant(
      of: find.byType(TutorialCard),
      matching: find.byIcon(Icons.remove),
    );
    expect(minimizeBtn, findsOneWidget);
    await tester.tap(minimizeBtn);
    await tester.pumpAndSettle();

    Card getMinimizedCard() => tester.widget<Card>(
      find.descendant(
        of: find.byType(TutorialCard),
        matching: find.byType(Card),
      ),
    );

    final initialShape = getMinimizedCard().shape as RoundedRectangleBorder;
    expect(initialShape.side.color, isNot(equals(Colors.green.shade600)));
    expect(initialShape.side.width, equals(1.0));

    // Satisfy the step while minimized.
    final scene = app.manager.current.scene!;
    final rNum = scene.data.objects.whereType<NumberObject>().firstWhere(
      (n) => n.name == 'R',
    );
    rNum.value = 2.0;
    app.manager.activeTutorial.value!.notifyListeners();
    await tester.pumpAndSettle();

    final doneShape = getMinimizedCard().shape as RoundedRectangleBorder;
    expect(doneShape.side.color, equals(Colors.green.shade600));
    expect(doneShape.side.width, equals(2.0));
  });

  testWidgets(
    'hitDistance setting controls tap selection distance for points and lines',
    (WidgetTester tester) async {
      final settings = Settings();
      final fileManager = FileManager(settings);
      final scene = SceneView(fileManager, settings, SceneData());
      scene.transform.size = const Size(400, 400);

      final p1 = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
      final line = scene.createLine(p1.id, p2.id);

      final p1Screen = scene.transform.diskToScreen(p1.point);
      final lineMidScreen = scene.transform.diskToScreen(
        const HyperbolicPoint(0.0, 0.0),
      );

      // 10px away from p1 (above) and 10px away from line (below).
      final nearPoint = p1Screen + const Offset(0, -10);
      final nearLine = lineMidScreen + const Offset(0, 10);

      // Default hitDistance (14.0): both are selected.
      expect(settings.hitDistance.value, equals(14.0));
      scene.onPointerDown(PointerDownEvent(position: nearPoint, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: nearPoint));
      expect(scene.selected, equals(p1));

      scene.selected = null;
      scene.onPointerDown(PointerDownEvent(position: nearLine, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: nearLine));
      expect(scene.selected, equals(line));

      // Smaller hitDistance (5.0): 10px away selects nothing.
      settings.hitDistance.value = 5.0;
      scene.selected = null;
      scene.onPointerDown(PointerDownEvent(position: nearPoint, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: nearPoint));
      expect(scene.selected, isNull);

      scene.onPointerDown(PointerDownEvent(position: nearLine, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: nearLine));
      expect(scene.selected, isNull);

      // Larger hitDistance (25.0): 20px away selects point and line.
      settings.hitDistance.value = 25.0;
      final farPoint = p1Screen + const Offset(-20, 0);
      final farLine = lineMidScreen + const Offset(0, 20);
      scene.onPointerDown(PointerDownEvent(position: farPoint, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: farPoint));
      expect(scene.selected, equals(p1));

      scene.selected = null;
      scene.onPointerDown(PointerDownEvent(position: farLine, buttons: 1));
      scene.onPointerUp(PointerUpEvent(position: farLine));
      expect(scene.selected, equals(line));
    },
  );

  testWidgets('hitDistance setting is shown on SettingsScreen', (
    WidgetTester tester,
  ) async {
    final settings = Settings();
    SceneView.initSettings(settings);
    settings.status = SettingsStatus.initialized;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(settings),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Hit Distance'), findsOneWidget);
  });

  testWidgets('Tutorial 2 step 5 highlights slider when R is selected', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final md = File(
      'assets/tutorials/02_distance_and_boundary.md',
    ).readAsStringSync();
    app.manager.startTutorial(Tutorial.fromMarkdown(md));
    await tester.pump();

    final controller = app.manager.activeTutorial.value!;
    // Advance through steps 1-4 to reach step 5.
    for (int i = 0; i < 4; i++) {
      if (!controller.isContinueEnabled) {
        controller.doItForMe();
      }
      controller.nextStep();
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Select R in the scene.
    final scene = app.manager.current.scene!;
    final rObj = scene.data.objects.whereType<NumberObject>().firstWhere(
      (n) => n.name == 'R',
    );
    scene.selectObject(rObj);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(controller.currentHighlightId, equals('slider.R'));

    final sliderCanvas = find.byKey(const ValueKey('canvas-R'));
    expect(sliderCanvas, findsOneWidget);
    final sliderHighlight = tester.widget<TutorialHighlight>(
      find
          .ancestor(of: sliderCanvas, matching: find.byType(TutorialHighlight))
          .first,
    );
    expect(sliderHighlight.highlightId, equals('slider.R'));
    expect(sliderHighlight.activeHighlightId, equals('slider.R'));
  });

  testWidgets('Tutorial 2 step 2 flashes A then B when measuring distance', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final md = File(
      'assets/tutorials/02_distance_and_boundary.md',
    ).readAsStringSync();
    app.manager.startTutorial(Tutorial.fromMarkdown(md));
    await tester.pump();

    final controller = app.manager.activeTutorial.value!;
    controller.nextStep();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final scene = app.manager.current.scene!;
    final ptA = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == 'A',
    );
    final ptB = scene.data.objects.whereType<PointObject>().firstWhere(
      (p) => p.name == 'B',
    );

    // Before selecting the Distance tool, tool is highlighted and no point is flashed.
    expect(controller.highlightedPoint, isNull);

    // Select Distance tool -> A is flashed first.
    scene.currentTool.value = HyperbolicTool.measureDistance;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.highlightedPoint, equals(ptA.point));
    expect(
      find.descendant(
        of: find.byType(TutorialCanvasOverlay),
        matching: find.byType(TutorialPulseBuilder),
      ),
      findsOneWidget,
    );

    // Pick A -> B is flashed next.
    scene.onPointerDown(
      PointerDownEvent(
        position: scene.transform.diskToScreen(ptA.point),
        buttons: 1,
      ),
    );
    scene.onPointerUp(
      PointerUpEvent(position: scene.transform.diskToScreen(ptA.point)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.highlightedPoint, equals(ptB.point));

    // Pick B -> distance created, flashing stops.
    scene.onPointerDown(
      PointerDownEvent(
        position: scene.transform.diskToScreen(ptB.point),
        buttons: 1,
      ),
    );
    scene.onPointerUp(
      PointerUpEvent(position: scene.transform.diskToScreen(ptB.point)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.highlightedPoint, isNull);
  });

  testWidgets(
    'Tutorial 2 step 3 highlights d1 then name field, step 4 shows dragHand',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final md = File(
        'assets/tutorials/02_distance_and_boundary.md',
      ).readAsStringSync();
      app.manager.startTutorial(Tutorial.fromMarkdown(md));
      await tester.pump();

      final controller = app.manager.activeTutorial.value!;
      // Advance to Step 3 (Rename d1 to R).
      for (int i = 0; i < 2; i++) {
        if (!controller.isContinueEnabled) controller.doItForMe();
        controller.nextStep();
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.currentHighlightId, equals('object.A-B'));

      // Selecting A-B switches highlight to edit.name.
      final scene = app.manager.current.scene!;
      final d1Obj = scene.data.objects.whereType<NumberObject>().firstWhere(
        (n) => n.name == 'A-B',
      );
      scene.selectObject(d1Obj);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.currentHighlightId, equals('edit.name'));

      // Advance to Step 4 (Approach the Boundary -> tool=select, then drag B).
      controller.doItForMe();
      controller.nextStep();
      scene.currentTool.value = HyperbolicTool.select;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.canvasCue?.kind, equals(TutorialCueKind.dragHand));
      expect(
        find.descendant(
          of: find.byType(TutorialCanvasOverlay),
          matching: find.byIcon(Icons.pan_tool_alt),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('TutorialHighlight does not change child size when flashing', (
    WidgetTester tester,
  ) async {
    Widget buildSample(String? activeId) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: TutorialHighlight(
              highlightId: 'card.ok',
              activeHighlightId: activeId,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Continue'),
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildSample(null));
    final unhighlightedSize = tester.getSize(find.byType(TutorialHighlight));

    await tester.pumpWidget(buildSample('card.ok'));
    final highlightedSize = tester.getSize(find.byType(TutorialHighlight));

    expect(highlightedSize, equals(unhighlightedSize));
  });

  testWidgets(
    'Sum Numbers tool sums selected numbers via NumberPanel and Done button',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      final pA = scene.createFreePoint(const HyperbolicPoint(-0.35, -0.25));
      final pB = scene.createFreePoint(const HyperbolicPoint(0.35, -0.25));
      final pC = scene.createFreePoint(const HyperbolicPoint(0.0, 0.35));
      final a1 = scene.createAngleMeasurement(pB.id, pA.id, pC.id);
      final a2 = scene.createAngleMeasurement(pA.id, pB.id, pC.id);
      final a3 = scene.createAngleMeasurement(pA.id, pC.id, pB.id);

      scene.currentTool.value = HyperbolicTool.sumNumbers;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Done button should not appear until at least 2 numbers are selected.
      expect(
        find.byKey(const ValueKey('constructor_done_button')),
        findsNothing,
      );

      await tester.tap(find.text(a1.name));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('constructor_done_button')),
        findsNothing,
      );

      await tester.tap(find.text(a2.name));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('constructor_done_button')),
        findsOneWidget,
      );

      await tester.tap(find.text(a3.name));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('constructor_done_button')));
      await tester.pumpAndSettle();

      final sums = scene.data.constraints.whereType<SumConstraint>().toList();
      expect(sums, hasLength(1));
      final sumObj = scene.data.graph.getNumber(sums.first.numberId)!;
      expect(sumObj.unit, equals(NumberUnit.angleRadians));
      expect(sumObj.value, closeTo(a1.value + a2.value + a3.value, 1e-6));
      expect(sumObj.value, lessThan(math.pi));

      // Applying a Mobius translation does not change the angle sum.
      final sumBeforeMobius = sumObj.value;
      scene.transform.translateDiskCenter(const HyperbolicPoint(0.5, 0.3));
      scene.data.graph.evaluateAll();
      expect(sumObj.value, closeTo(sumBeforeMobius, 1e-9));
    },
  );

  testWidgets('Hide object and unhide/lock via ObjectsListDialog', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    final p1 = scene.createFreePoint(const HyperbolicPoint(0.1, 0.1));
    scene.selectObject(p1);
    await tester.pumpAndSettle();

    // Hide p1 via toolbar button.
    await tester.ensureVisible(find.byKey(const ValueKey('toolbar_hide_btn')));
    await tester.tap(find.byKey(const ValueKey('toolbar_hide_btn')));
    await tester.pumpAndSettle();

    expect(p1.visible, isFalse);
    expect(scene.hitTestAll(scene.transform.diskToScreen(p1.point)), isEmpty);

    // Open Objects list dialog and unhide + lock p1.
    await tester.tap(find.byKey(const ValueKey('objects_list_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Objects'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('obj_list_vis_${p1.id}')));
    await tester.tap(find.byKey(ValueKey('obj_list_lock_${p1.id}')));
    await tester.pumpAndSettle();

    expect(p1.visible, isTrue);
    expect(p1.locked, isTrue);
  });

  testWidgets(
    'NumberPanel shows Add Free Parameter button at bottom when freeNumber active and PointOnLine creates constrained point',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;
      scene.currentTool.value = HyperbolicTool.freeNumber;
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const ValueKey('add_free_number_button'));
      expect(addBtn, findsOneWidget);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();
      expect(scene.data.objects.whereType<NumberObject>().length, equals(1));

      final p1 = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0));
      final p2 = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
      final line = scene.createLine(p1.id, p2.id);

      final ptOnLine = scene.createPointOnLine(
        line.id,
        const HyperbolicPoint(0.1, 0.2),
      );
      expect(line.line!.containsPoint(ptOnLine.point, eps: 1e-6), isTrue);
    },
  );

  testWidgets('DiskPainter renders point labels outside the disk boundary', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final scene = app.manager.current.scene!;
    final pt = scene.createFreePoint(const HyperbolicPoint(0.95, 0.0));
    pt.name = 'LONG_EDGE_LABEL';

    const size = Size(400, 300);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    DiskPainter(scene).paint(canvas, size);
    final picture = recorder.endRecording();
    final bytes = await tester.runAsync(() async {
      final image = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      image.dispose();
      return byteData!.buffer.asUint8List();
    });
    picture.dispose();

    // Sample a horizontal band just outside the right edge of the disk
    // (center is (200, 150), radius is ~135, so x = 350..385 is outside the disk
    // but inside the outer canvas frame, where the label is painted).
    final bgColor = scene.settings.theme.scheme.surface;
    final bgR = (bgColor.r * 255).round();
    final bgG = (bgColor.g * 255).round();
    final bgB = (bgColor.b * 255).round();

    int nonBgPixels = 0;
    final int startX =
        (scene.transform.screenCenter.dx + scene.transform.screenRadius + 6)
            .round();
    final int endX = (size.width - 5).round();
    final int centerY = scene.transform.screenCenter.dy.round();
    for (int y = centerY - 12; y <= centerY + 12; y++) {
      for (int x = startX; x < endX; x++) {
        final idx = (y * size.width.toInt() + x) * 4;
        if ((bytes![idx] - bgR).abs() > 5 ||
            (bytes[idx + 1] - bgG).abs() > 5 ||
            (bytes[idx + 2] - bgB).abs() > 5) {
          nonBgPixels++;
        }
      }
    }
    expect(nonBgPixels, greaterThan(0));
  });

  testWidgets(
    'Colors are stored as palette indices, adapt to theme changes, and match via Color-Chooser',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final scene = app.manager.current.scene!;

      // Setup a tutorial with palette-named colors ("red"=7, "blue"=2).
      final tutorial = Tutorial.fromMarkdown(
        '# Color Test\n\n## 1. Setup\n\n'
        '> setup: point(name="A", x=-0.3, y=0.0, color="red"), '
        'point(name="B", x=0.3, y=0.0, color="red"), '
        'line(name="AB", p1="A", p2="B", style="ray", color="blue")\n'
        '> ok\n',
      );
      app.manager.startTutorial(tutorial);
      await tester.pumpAndSettle();

      final ray = scene.data.objects.whereType<LineObject>().first;
      expect(ray.color, equals(2));

      // Changing theme palette updates the resolved color for the same index.
      final lightBlue = SceneView.colorForIndex(ray.color);
      SceneView.colorList.value = List.from(SceneView.colorListLight);
      expect(SceneView.colorForIndex(ray.color), equals(Colors.blue.shade300));
      SceneView.colorList.value = List.from(SceneView.colorListDark);
      expect(SceneView.colorForIndex(ray.color), equals(Colors.blue.shade900));
      expect(lightBlue, isNotNull);

      // Legacy 32-bit ARGB JSON color maps to nearest palette index on load.
      final legacyPt = PointObject.fromJson({
        'id': 'legacy_1',
        'type': 'point',
        'name': 'L',
        'color': 0xFF1565C0, // blue
      });
      expect(legacyPt.color, equals(2));

      // Switch drawing color to green (index 5) and select the blue ray.
      scene.currentColorIndex.value = 5;
      scene.selectObject(ray);
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      // Open Color-Chooser menu: checkmark appears on blue swatch (index 2)
      // and "Use for new objects" appears because current color is green (5).
      await tester.tap(find.byKey(const ValueKey('Color-Chooser')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('Color-Chooser-2')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('Color-Chooser-match')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('Color-Chooser-match')));
      await tester.pumpAndSettle();
      expect(scene.currentColorIndex.value, equals(2));
    },
  );

  test('Blank names stay blank on same tool and reset on tool change', () {
    final settings = Settings();
    final fileManager = FileManager(settings);
    final scene = SceneView(fileManager, settings, SceneData());

    scene.currentTool.value = HyperbolicTool.point;
    scene.currentName.value = '';
    final p1 = scene.createFreePoint(const HyperbolicPoint(0.1, 0.1));
    final p2 = scene.createFreePoint(const HyperbolicPoint(0.2, 0.2));
    expect(p1.name, equals(''));
    expect(p2.name, equals(''));
    expect(scene.currentName.value, equals(''));

    // Switching tool resets default name prefix.
    scene.currentTool.value = HyperbolicTool.circle;
    expect(scene.currentName.value, equals('C1'));
    final c1 = scene.createCircle(p1.id, p2.id);
    final c2 = scene.createCircle(p2.id, p1.id);
    expect(c1.name, equals('C1'));
    expect(c2.name, equals('C2'));

    // Single-character endpoints auto-name line as AB.
    scene.currentTool.value = HyperbolicTool.line;
    final a = scene.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
    a.name = 'A';
    final b = scene.createFreePoint(const HyperbolicPoint(0.2, 0.0));
    b.name = 'B';
    final ab = scene.createLine(a.id, b.id);
    expect(ab.name, equals('AB'));
    expect(scene.currentName.value, equals('L1'));
  });

  test('labelPos and labelOffset serialize only when non-null', () {
    final pt = PointObject(id: 'pt_1', name: 'A');
    final jsonDefault = pt.toJson();
    expect(jsonDefault.containsKey('labelPos'), isFalse);
    expect(jsonDefault.containsKey('labelOffset'), isFalse);

    final line = LineObject(
      id: 'line_1',
      name: 'AB',
      labelPos: 0.35,
      labelOffset: const Offset(12.5, -7.0),
    );
    final lineJson = line.toJson();
    expect(lineJson['labelPos'], equals(0.35));
    expect(lineJson['labelOffset'], equals({'dx': 12.5, 'dy': -7.0}));
    final roundTrip = LineObject.fromJson(lineJson);
    expect(roundTrip.labelPos, equals(0.35));
    expect(roundTrip.labelOffset, equals(const Offset(12.5, -7.0)));
  });

  testWidgets(
    'Line and circle labels render and dragging selected label updates labelOffset with undo/redo',
    (WidgetTester tester) async {
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final appState = tester.state<AppWidgetState>(find.byType(AppWidget));
      final scene = appState.widget.sceneViewer;
      final a = scene.createFreePoint(const HyperbolicPoint(-0.3, 0.0));
      a.name = 'A';
      final b = scene.createFreePoint(const HyperbolicPoint(0.3, 0.0));
      b.name = 'B';
      final line = scene.createLine(a.id, b.id);
      final circle = scene.createCircle(a.id, b.id);
      scene.requestRepaintScene();
      await tester.pumpAndSettle();

      expect(scene.labelRects.containsKey(a.id), isTrue);
      expect(scene.labelRects.containsKey(line.id), isTrue);
      expect(scene.labelRects.containsKey(circle.id), isTrue);

      // Select line and drag its label.
      scene.selected = line;
      final startCenter = scene.labelRects[line.id]!.center;
      const dragDelta = Offset(25.0, -15.0);
      final expectedPos = scene
          .projectScreenPointToCurve(line, startCenter + dragDelta)!
          .param;
      scene.onPointerDown(PointerDownEvent(pointer: 1, position: startCenter));
      scene.onPointerMove(
        PointerMoveEvent(
          pointer: 1,
          position: startCenter + dragDelta,
          buttons: kPrimaryButton,
        ),
      );
      scene.onPointerUp(
        PointerUpEvent(pointer: 1, position: startCenter + dragDelta),
      );
      await tester.pumpAndSettle();

      expect(line.labelPos, closeTo(expectedPos, 1e-6));
      final savedOffset = line.labelOffset;
      final savedPos = line.labelPos;
      scene.undoManager.undo();
      await tester.pumpAndSettle();
      expect(line.labelOffset, isNull);
      expect(line.labelPos, isNull);
      scene.undoManager.redo();
      await tester.pumpAndSettle();
      expect(line.labelOffset, equals(savedOffset));
      expect(line.labelPos, equals(savedPos));

      // Moving Euclidean endpoints keeps line label at the same ratio t.
      scene.data.geometry = GeometryKind.euclidean;
      line.labelPos = 0.5;
      line.labelOffset = Offset.zero;
      scene.requestRepaintScene();
      await tester.pumpAndSettle();
      final s1 = scene.transform.viewToScreen(a.point);
      final s2 = scene.transform.viewToScreen(b.point);
      final midBefore = (s1 + s2) / 2.0 + const Offset(6.0, -6.0);
      expect(
        (scene.labelRects[line.id]!.topLeft - midBefore).distance,
        lessThan(1.0),
      );
      scene.data.graph.dragPoint(a.id, const HyperbolicPoint(-0.1, 0.2));
      scene.data.graph.dragPoint(b.id, const HyperbolicPoint(0.2, 0.2));
      scene.requestRepaintScene();
      await tester.pumpAndSettle();
      final s1After = scene.transform.viewToScreen(a.point);
      final s2After = scene.transform.viewToScreen(b.point);
      final midAfter = (s1After + s2After) / 2.0 + const Offset(6.0, -6.0);
      expect(
        (scene.labelRects[line.id]!.topLeft - midAfter).distance,
        lessThan(1.0),
      );
    },
  );
}
