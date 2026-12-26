import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/transform.dart';
import 'package:hyperbolic/widgets/app_widget.dart';
import 'package:hyperbolic/widgets/macro_editor_dialog.dart';
import 'package:hyperbolic/widgets/objects_dialog.dart';
import 'package:hyperbolic/scene/scene_view.dart';

MacroDefinition _makeMacro(String id, String name) {
  return MacroDefinition.fromMarkdown(
    '''# $name

Test macro $id.

## 1. Pick Inputs

> input \$A: point
> input \$B: point

## 2. Construct

> \$s1 = segment(p1=\$A, p2=\$B)
> output \$s1
''',
    id: id,
    isBuiltIn: false,
  );
}

Future<MyApp> _pumpApp(
  WidgetTester tester, {
  Size viewport = const Size(1280, 800),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final app = MyApp.fullApp();
  app.manager.driveAccess.isTesting = true;
  await app.initialize();

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: viewport,
        textScaler: TextScaler.linear(textScale),
      ),
      child: app.build(),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

SceneView _sceneView(WidgetTester tester) =>
    tester.widget<AppWidget>(find.byType(AppWidget)).sceneViewer;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Hyperbolic Stress Test',
      packageName: 'org.gchouse.hyperbolic',
      version: '1.0.0',
      buildNumber: '4',
      buildSignature: 'signature',
    );
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('Long macro list scrolling and selection', () {
    testWidgets(
      'Construct popup menu scrolls through 40 macros and selects the last one',
      (tester) async {
        final app = await _pumpApp(tester, viewport: const Size(800, 600));
        final sv = _sceneView(tester);

        for (int i = 1; i <= 40; i++) {
          await app.settings.saveUserMacro(
            _makeMacro('stress_macro_$i', 'Stress Macro $i'),
          );
        }
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('tool_group_menu_construct')),
        );
        await tester.pumpAndSettle();

        final lastItem = find.text('Stress Macro 40');
        final scrollable = find.byType(Scrollable).last;
        await tester.scrollUntilVisible(lastItem, 200, scrollable: scrollable);
        expect(lastItem, findsOneWidget);

        await tester.tap(lastItem);
        await tester.pumpAndSettle();

        expect(sv.activeMacro?.id, 'stress_macro_40');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MacroEditorDialog scrolls through 40 macros and selects the last one',
      (tester) async {
        final app = await _pumpApp(tester, viewport: const Size(1280, 800));

        for (int i = 1; i <= 40; i++) {
          await app.settings.saveUserMacro(
            _makeMacro('editor_macro_$i', 'Editor Macro $i'),
          );
        }

        final ctx = tester.element(
          find.byKey(const ValueKey('objects_list_btn')),
        );
        showDialog<void>(
          context: ctx,
          builder: (_) => MacroEditorDialog(
            fileManager: app.manager,
            settings: app.settings,
            sceneView: _sceneView(tester),
          ),
        );
        await tester.pumpAndSettle();

        final lastItem = find.text('Editor Macro 40');
        final listView = find.descendant(
          of: find.byType(MacroEditorDialog),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          lastItem,
          200,
          scrollable: listView.first,
        );
        await tester.ensureVisible(lastItem);
        await tester.pumpAndSettle();
        expect(lastItem, findsOneWidget);

        await tester.tap(lastItem);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Long titles, macro names, and object names layout stability', () {
    const longUnbroken =
        'SuperLongUnbrokenIdentifierNameForTestingHorizontalOverflowWithoutSpaces_0123456789ABCDEF';
    const longSpaced =
        'Very Long Descriptive Title With Many Words Including Unicode αβγΔ 漢字 ひらがな 日本語 测试';

    final viewports = <String, Size>{
      'mobile_compact': const Size(360, 640),
      'tablet': const Size(768, 1024),
      'desktop': const Size(1280, 800),
    };

    for (final entry in viewports.entries) {
      testWidgets(
        'No overflow with long names on ${entry.key} at 1.5x text scale',
        (tester) async {
          final app = await _pumpApp(
            tester,
            viewport: entry.value,
            textScale: 1.5,
          );
          final sv = _sceneView(tester);

          // Long drawing title + long object names (points, line, number).
          sv.data.title = longSpaced;
          final pA = sv.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
            ..name = longUnbroken;
          final pB = sv.createFreePoint(const HyperbolicPoint(0.3, 0.0))
            ..name = longSpaced;
          sv.createLine(pA.id, pB.id, style: LineStyle.segment)
            ..name = 'seg_$longUnbroken';
          sv.data.graph.addObject(
            NumberObject(id: 'num_long', name: longUnbroken, value: 1.23),
          );
          sv.selectObject(pA);
          sv.requestRepaintScene();

          await app.settings.saveUserMacro(
            _makeMacro('long_macro_1', longUnbroken),
          );
          await app.settings.saveUserMacro(
            _makeMacro('long_macro_2', longSpaced),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Main canvas overflow on ${entry.key}',
          );

          // Construct popup menu with long macro names.
          await tester.tap(
            find.byKey(const ValueKey('tool_group_menu_construct')),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Construct menu overflow on ${entry.key}',
          );
          // Dismiss popup menu.
          await tester.tapAt(const Offset(10, 10));
          await tester.pumpAndSettle();

          // ObjectsListDialog with long object names.
          final ctx = tester.element(
            find.byKey(const ValueKey('objects_list_btn')),
          );
          showDialog<void>(
            context: ctx,
            builder: (_) => const SizedBox.shrink(),
          );
          Navigator.of(ctx).pop();
          showObjectsListDialog(ctx, sv);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'ObjectsListDialog overflow on ${entry.key}',
          );
          Navigator.of(ctx).pop();
          await tester.pumpAndSettle();

          // MacroEditorDialog with long macro names.
          showDialog<void>(
            context: ctx,
            builder: (_) => MacroEditorDialog(
              fileManager: app.manager,
              settings: app.settings,
              sceneView: sv,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'MacroEditorDialog overflow on ${entry.key}',
          );
        },
      );
    }
  });

  group('Undo and redo UI flows', () {
    testWidgets(
      'Toolbar undo/redo tracks create, rename, hide, lock, delete, and unsaved state',
      (tester) async {
        final app = await _pumpApp(tester);
        final sv = _sceneView(tester);
        final undo = sv.undoManager;

        final pA = sv.createFreePoint(const HyperbolicPoint(-0.2, 0.0));
        final pB = sv.createFreePoint(const HyperbolicPoint(0.2, 0.0));
        sv.createLine(pA.id, pB.id);
        sv.requestRepaintScene();
        await tester.pumpAndSettle();

        expect(sv.data.objects.length, 3);
        expect(undo.canUndo, isTrue);

        // Save checkpoint clears unsaved.
        undo.markSaved();
        app.manager.unsaved.value = undo.isUnsaved;
        await tester.pumpAndSettle();
        expect(app.manager.unsaved.value, isFalse);

        // Rename, hide, lock.
        final origName = pA.name;
        sv.renameObject(pA, 'Alpha');
        sv.setObjectVisible(pA, false);
        sv.setObjectLocked(pA, true);
        await tester.pumpAndSettle();

        expect(pA.name, 'Alpha');
        expect(pA.visible, isFalse);
        expect(pA.locked, isTrue);
        expect(app.manager.unsaved.value, isTrue);

        // Tap toolbar undo 3 times back to save point.
        for (int i = 0; i < 3; i++) {
          await tester.tap(find.byKey(const ValueKey('toolbar_undo_btn')));
          await tester.pumpAndSettle();
        }
        expect(pA.name, origName);
        expect(pA.visible, isTrue);
        expect(pA.locked, isFalse);
        expect(app.manager.unsaved.value, isFalse);

        // Redo 3 times via toolbar button.
        for (int i = 0; i < 3; i++) {
          await tester.tap(find.byKey(const ValueKey('toolbar_redo_btn')));
          await tester.pumpAndSettle();
        }
        expect(pA.name, 'Alpha');
        expect(pA.visible, isFalse);
        expect(pA.locked, isTrue);
        expect(app.manager.unsaved.value, isTrue);

        // Delete selected object via toolbar delete, then undo & redo via keyboard.
        sv.setObjectLocked(pA, false);
        sv.setObjectVisible(pA, true);
        sv.selectObject(pA);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('toolbar_delete_btn')));
        await tester.pumpAndSettle();
        expect(sv.data.graph.getObject(pA.id), isNull);
        expect(sv.selected, isNull);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(sv.data.graph.getObject(pA.id), isNotNull);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Macro execution undo/redo removes and restores created objects cleanly',
      (tester) async {
        final app = await _pumpApp(tester);
        final sv = _sceneView(tester);

        final pA = sv.createFreePoint(const HyperbolicPoint(-0.3, 0.0))
          ..name = 'A';
        final pB = sv.createFreePoint(const HyperbolicPoint(0.3, 0.0))
          ..name = 'B';
        final eqMacro = app.settings.builtInMacros.firstWhere(
          (m) => m.name == 'Equilateral Triangle',
        );
        final res = MacroRunner.execute(sv, eqMacro, [pA.id, pB.id]);
        expect(res.ok, isTrue);
        final countAfterMacro = sv.data.objects.length;
        expect(countAfterMacro, greaterThan(2));
        await tester.pumpAndSettle();

        // Undo macro via toolbar button.
        await tester.tap(find.byKey(const ValueKey('toolbar_undo_btn')));
        await tester.pumpAndSettle();
        expect(sv.data.objects.length, 2);

        // Redo macro via toolbar button.
        await tester.tap(find.byKey(const ValueKey('toolbar_redo_btn')));
        await tester.pumpAndSettle();
        expect(sv.data.objects.length, countAfterMacro);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Large scene stress test', () {
    testWidgets(
      '200+ objects render, scroll in ObjectsListDialog, and JSON round-trip',
      (tester) async {
        final app = await _pumpApp(tester, viewport: const Size(1280, 800));
        final sv = _sceneView(tester);

        final pts = <PointObject>[];
        for (int i = 0; i < 120; i++) {
          final r = 0.1 + (i % 10) * 0.07;
          final angle = i * 0.43;
          final x = r * (i.isEven ? 1 : -1) * (angle % 1.0);
          final y = r * ((angle * 0.7) % 1.0) * (i % 3 == 0 ? -1 : 1);
          final clampedX = x.clamp(-0.9, 0.9);
          final clampedY = y.clamp(-0.9, 0.9);
          final p = sv.createFreePoint(
            HyperbolicPoint(clampedX * 0.7, clampedY * 0.7),
          )..name = 'Pt_$i';
          pts.add(p);
        }
        for (int i = 0; i < 90; i++) {
          sv.createLine(pts[i].id, pts[i + 1].id, style: LineStyle.segment)
            ..name = 'Seg_$i';
        }
        sv.requestRepaintScene();
        await tester.pumpAndSettle();

        expect(sv.data.objects.length, 210);
        expect(tester.takeException(), isNull);

        // JSON round-trip preserves count.
        final encoded = jsonEncode(sv.data.toJson());
        final decoded = SceneData.fromJsonString(encoded);
        expect(decoded.graph.objects.length, 210);

        // Scroll ObjectsListDialog to the final segment.
        final ctx = tester.element(
          find.byKey(const ValueKey('objects_list_btn')),
        );
        showObjectsListDialog(ctx, sv);
        await tester.pumpAndSettle();

        final lastSeg = find.text('Seg_89');
        final dialogScroll = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          lastSeg,
          300,
          scrollable: dialogScroll.first,
        );
        expect(lastSeg, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
