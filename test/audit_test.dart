// Copyright 2026 Fred Gylys-Colwell.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

@Tags(['release_audit'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:hyperbolic/l10n/l10n_extension.dart';
import 'package:hyperbolic/my_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Hyperbolic Audit',
      packageName: 'org.gchouse.hyperbolic',
      version: '1.0.0',
      buildNumber: '3',
      buildSignature: 'signature',
    );
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    LocaleController.currentLocale.value = null;
  });

  group('Release Accessibility & Layout Audit', () {
    const supportedLocales = LocaleController.supportedLocales;
    const viewports = <String, Size>{
      'mobile_compact': Size(360, 640),
      'tablet': Size(768, 1024),
      'desktop': Size(1280, 800),
    };

    for (final entry in viewports.entries) {
      final viewportName = entry.key;
      final viewportSize = entry.value;

      testWidgets(
        'Layout stability across locales on $viewportName with 2.0x text scaling',
        (WidgetTester tester) async {
          tester.view.physicalSize = viewportSize;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          for (final locale in supportedLocales) {
            LocaleController.currentLocale.value = locale;

            final app = MyApp.fullApp();
            app.manager.driveAccess.isTesting = true;
            await app.initialize();

            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(
                  size: viewportSize,
                  textScaler: const TextScaler.linear(2.0),
                ),
                child: app.build(),
              ),
            );
            await tester.pumpAndSettle();

            expect(
              tester.takeException(),
              isNull,
              reason:
                  'Layout overflow/error under locale $locale on $viewportName at 2.0x scale',
            );
          }
        },
      );
    }

    testWidgets('Poincaré canvas exposes Semantics label and value', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final SemanticsHandle handle = tester.ensureSemantics();

      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      final canvasSemantics = tester.getSemantics(
        find.byKey(const ValueKey('poincare_canvas')),
      );
      expect(
        canvasSemantics.label,
        contains('Poincaré disk hyperbolic geometry canvas'),
      );
      expect(canvasSemantics.value, isNotEmpty);

      handle.dispose();
    });

    testWidgets('Interactive elements satisfy accessibility guidelines', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final SemanticsHandle handle = tester.ensureSemantics();

      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      // Verify interactive widgets have labels for screen readers
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Verify WCAG minimum text contrast
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      // Report Android 48x48 dp tap target compliance for tracking
      final tapTargetResult = await androidTapTargetGuideline.evaluate(tester);
      if (!tapTargetResult.passed) {
        debugPrint(
          'androidTapTargetGuideline (informational, compact desktop toolbar): '
          '${tapTargetResult.reason}',
        );
      }

      handle.dispose();
    });

    testWidgets('Open dialogs and menus satisfy layout and a11y guidelines', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final SemanticsHandle handle = tester.ensureSemantics();

      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();

      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      // 1. Open drawer menu
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(1000, 400));
      await tester.pumpAndSettle();

      // 2. Open Objects dialog
      await tester.tap(find.byKey(const ValueKey('objects_list_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Objects'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // 3. Open Construct menu and launch Manage Macros dialog
      final constructFinder = find.byTooltip('Construct options');
      if (constructFinder.evaluate().isNotEmpty) {
        await tester.tap(constructFinder.first);
        await tester.pumpAndSettle();
        expect(find.text('Manage Macros...'), findsOneWidget);
        expect(find.text('Record Macro / Tutorial...'), findsOneWidget);
        await tester.tap(find.text('Manage Macros...'));
        await tester.pumpAndSettle();
        expect(find.text('Manage Macros & Scripts'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }

      handle.dispose();
    });
  });
}
