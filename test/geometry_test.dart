import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/script.dart';
import 'package:hyperbolic/widget.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('GeometryKind', () {
    test('fromString parses ids and aliases with hyperbolic default', () {
      expect(GeometryKind.fromString('hyperbolic'), GeometryKind.hyperbolic);
      expect(GeometryKind.fromString('euclidean'), GeometryKind.euclidean);
      expect(GeometryKind.fromString('euclid'), GeometryKind.euclidean);
      expect(GeometryKind.fromString('spherical'), GeometryKind.spherical);
      expect(GeometryKind.fromString('sphere'), GeometryKind.spherical);
      expect(GeometryKind.fromString(null), GeometryKind.hyperbolic);
      expect(GeometryKind.fromString('unknown'), GeometryKind.hyperbolic);
    });

    test('fromUri checks query param first, then subdomain host', () {
      expect(
        GeometryKind.fromUri(Uri.parse('https://sphere.gchouse.org/#/scene')),
        GeometryKind.spherical,
      );
      expect(
        GeometryKind.fromUri(Uri.parse('https://euclid.gchouse.org/#/scene')),
        GeometryKind.euclidean,
      );
      expect(
        GeometryKind.fromUri(
          Uri.parse('https://hyperbolic.gchouse.org/#/scene'),
        ),
        GeometryKind.hyperbolic,
      );
      expect(
        GeometryKind.fromUri(
          Uri.parse('https://hyperbolic.gchouse.org/#/scene?geometry=sphere'),
        ),
        GeometryKind.spherical,
      );
      expect(
        GeometryKind.fromUri(
          Uri.parse('https://sphere.gchouse.org/#/scene?geometry=euclidean'),
        ),
        GeometryKind.euclidean,
      );
      expect(
        GeometryKind.fromUri(Uri.parse('http://localhost:5510/#/scene')),
        GeometryKind.hyperbolic,
      );
    });

    test('capability flags match design decisions', () {
      expect(GeometryKind.hyperbolic.hasMobiusMove, isTrue);
      expect(GeometryKind.euclidean.hasMobiusMove, isFalse);
      expect(GeometryKind.spherical.hasMobiusMove, isFalse);

      expect(GeometryKind.spherical.panZoomLabel, '3D Rotate & Zoom');
      expect(GeometryKind.spherical.hasBackHalf, isTrue);
      expect(GeometryKind.euclidean.hasBackHalf, isFalse);
      expect(GeometryKind.hyperbolic.hasBackHalf, isFalse);

      expect(GeometryKind.spherical.coordXLabel, 'Latitude');
      expect(GeometryKind.spherical.coordYLabel, 'Longitude');
      expect(GeometryKind.euclidean.coordXLabel, 'X Coordinate');

      expect(GeometryKind.hyperbolic.supportsLimitingParallel, isTrue);
      expect(GeometryKind.euclidean.supportsLimitingParallel, isFalse);
      expect(GeometryKind.spherical.supportsLimitingParallel, isFalse);

      expect(GeometryKind.hyperbolic.supportsCommonPerpendicular, isTrue);
      expect(GeometryKind.euclidean.supportsCommonPerpendicular, isFalse);
      expect(GeometryKind.spherical.supportsCommonPerpendicular, isFalse);
    });
  });

  group('SpherePoint', () {
    test('arcLength uses great-circle distance accurately', () {
      const a = SpherePoint(1, 0, 0);
      const b = SpherePoint(0, 1, 0);
      const c = SpherePoint(-1, 0, 0);

      expect(a.arcLength(a), closeTo(0.0, 1e-12));
      expect(a.arcLength(b), closeTo(math.pi / 2, 1e-12));
      expect(a.arcLength(c), closeTo(math.pi, 1e-12));
    });

    test('fromLatLon and toLatLon round-trip', () {
      final p = SpherePoint.fromLatLon(0.4, -1.1);
      expect(p.norm, closeTo(1.0, 1e-12));
      final (lat, lon) = p.toLatLon();
      expect(lat, closeTo(0.4, 1e-12));
      expect(lon, closeTo(-1.1, 1e-12));
    });

    test('greatCircleIntersections orders closest point to viewer first', () {
      // Equator (normal Z) and prime meridian (normal Y) intersect at (+/-1,0,0)
      const n1 = SpherePoint(0, 0, 1);
      const n2 = SpherePoint(0, 1, 0);
      final viewer = SpherePoint.normalized(1, 0, 0.2);

      final result = SpherePoint.greatCircleIntersections(
        n1,
        n2,
        viewer: viewer,
      );
      expect(result, isNotNull);
      final (first, second) = result!;
      expect(first.x, closeTo(1.0, 1e-12));
      expect(second.x, closeTo(-1.0, 1e-12));
      expect(first.dot(viewer), greaterThan(second.dot(viewer)));
    });

    test('greatCircleIntersections returns null for coincident circles', () {
      const n = SpherePoint(0, 0, 1);
      expect(SpherePoint.greatCircleIntersections(n, n.antipode), isNull);
    });

    test('midpoint returns shorter arc midpoint and null for antipodes', () {
      const a = SpherePoint(1, 0, 0);
      const b = SpherePoint(0, 1, 0);
      final mid = a.midpoint(b)!;
      expect(mid.arcLength(a), closeTo(math.pi / 4, 1e-12));
      expect(mid.arcLength(b), closeTo(math.pi / 4, 1e-12));
      expect(a.midpoint(a.antipode), isNull);
    });

    test('3D rotations preserve unit norm', () {
      final p = SpherePoint.normalized(1, 2, 3);
      final r = p.rotateX(0.7).rotateY(-1.2).rotateZ(0.3);
      expect(r.norm, closeTo(1.0, 1e-12));
    });
  });

  group('SceneData geometry serialization', () {
    test('defaults missing geometry field to hyperbolic and omits it', () {
      final scene = SceneData.fromJsonString(jsonEncode({'title': 'Legacy'}));
      expect(scene.geometry, GeometryKind.hyperbolic);
      expect(scene.toJson().containsKey('geometry'), isFalse);
    });

    test('round-trips euclidean and spherical geometry fields', () {
      final s1 = SceneData()..geometry = GeometryKind.euclidean;
      final r1 = SceneData.fromJsonString(jsonEncode(s1.toJson()));
      expect(r1.geometry, GeometryKind.euclidean);

      final s2 = SceneData()..geometry = GeometryKind.spherical;
      final r2 = SceneData.fromJsonString(jsonEncode(s2.toJson()));
      expect(r2.geometry, GeometryKind.spherical);
    });
  });

  group('Geometry drawer menu', () {
    testWidgets('switches active scene geometry under View in drawer', (
      tester,
    ) async {
      PackageInfo.setMockInitialValues(
        appName: 'Hyperbolic Drawing Tool',
        packageName: 'org.gchouse.hyperbolic',
        version: '1.0.0',
        buildNumber: '7',
        buildSignature: 'signature',
      );
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final app = MyApp.fullApp();
      app.manager.driveAccess.isTesting = true;
      await app.initialize();
      await tester.pumpWidget(app.build());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('drawer-menu-btn')));
      await tester.pumpAndSettle();

      final viewFinder = find.text('View');
      final geomFinder = find.text('Geometry');
      expect(viewFinder, findsOneWidget);
      expect(geomFinder, findsOneWidget);
      expect(
        tester.getTopLeft(geomFinder).dy,
        greaterThan(tester.getTopLeft(viewFinder).dy),
      );

      await tester.tap(geomFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spherical'));
      await tester.pumpAndSettle();

      final state = tester.state<AppWidgetState>(find.byType(AppWidget));
      expect(state.widget.sceneViewer.data.geometry, GeometryKind.spherical);
      expect(state.widget.fileManager.defaultGeometry, GeometryKind.spherical);
      expect(
        state.widget.fileManager.buildSceneRoute(),
        '/scene?geometry=spherical',
      );
      // Let fixAddressBar delayed future settle before test teardown.
      await tester.pump(const Duration(milliseconds: 150));
    });
  });

  group('Tutorial geometry filtering', () {
    const sampleMd = '''# Intro
:::hyperbolic
Hyperbolic desc
:::
:::euclidean
Euclidean desc
:::
:::spherical
Spherical desc
:::

## 1. Welcome
Shared body.
> ok

## 2. Mobius Step
Hyperbolic only.
> tool = moveDisk
> move_disk

## 3. Done
End.
> ok
''';

    test(
      'keeps matching geometry blocks and skips moveDisk outside hyperbolic',
      () {
        final hyp = Tutorial.fromMarkdown(
          sampleMd,
          geometry: GeometryKind.hyperbolic,
        );
        expect(hyp.description, 'Hyperbolic desc');
        expect(hyp.steps.length, 3);

        final euc = Tutorial.fromMarkdown(
          sampleMd,
          geometry: GeometryKind.euclidean,
        );
        expect(euc.description, 'Euclidean desc');
        expect(euc.steps.length, 2);
        expect(euc.steps[1].title, 'Done');

        final sph = Tutorial.fromMarkdown(
          sampleMd,
          geometry: GeometryKind.spherical,
        );
        expect(sph.description, 'Spherical desc');
        expect(sph.steps.length, 2);
        expect(sph.steps[1].stepNumber, 2);
      },
    );
  });
}
