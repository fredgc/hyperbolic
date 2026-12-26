import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/tutorial_widget.dart';
import 'package:hyperbolic/widgets/app_widget.dart';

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

  tearDown(() {
    TutorialHighlight.forceAnimationInTests = null;
  });

  testWidgets('TutorialPulseBuilder pauses and resumes with app lifecycle', (
    WidgetTester tester,
  ) async {
    TutorialHighlight.forceAnimationInTests = true;
    final pulses = <double>[];

    await tester.pumpWidget(
      MaterialApp(
        home: TutorialPulseBuilder(
          enabled: true,
          builder: (context, pulse) {
            pulses.add(pulse);
            return SizedBox(width: 10 + pulse * 10, height: 10);
          },
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.binding.hasScheduledFrame, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final countWhilePaused = pulses.length;

    await tester.pump(const Duration(milliseconds: 500));
    expect(pulses.length, equals(countWhilePaused));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pump(const Duration(milliseconds: 200));
    expect(pulses.length, greaterThan(countWhilePaused));
  });

  testWidgets('AppWidget pauses slider ticker on lifecycle pause and resumes', (
    WidgetTester tester,
  ) async {
    final app = MyApp.fullApp();
    app.manager.driveAccess.isTesting = true;
    await app.initialize();

    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    final state = tester.state<AppWidgetState>(find.byType(AppWidget));
    state.numberSlider.setSpeed(1.0);
    await tester.pump(const Duration(milliseconds: 50));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    // Should settle cleanly with no active repeating ticker frames.
    await tester.pump(const Duration(milliseconds: 100));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 50));

    // Cleanly stop animation before test teardown.
    state.numberSlider.setSpeed(0.0);
    await tester.pump();
  });
}
