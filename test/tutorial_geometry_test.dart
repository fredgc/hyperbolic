import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/constraints/constraints.dart';
import 'package:hyperbolic/geometry.dart';
import 'package:hyperbolic/geometry_engine.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/objects/objects.dart';
import 'package:hyperbolic/scene/scene_data.dart';
import 'package:hyperbolic/scene/scene_view.dart';
import 'package:hyperbolic/script.dart';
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
  });

  final builtInTutorials = getBuiltInTutorials(includeDev: false);

  group('Multi-geometry tutorial Do-It-For-Me sweep', () {
    for (final entry in builtInTutorials) {
      for (final geometry in GeometryKind.values) {
        test('${entry.assetPath} completes in ${geometry.name}', () async {
          final file = File(entry.assetPath);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Missing ${entry.assetPath}',
          );

          final app = MyApp.fullApp();
          app.manager.driveAccess.isTesting = true;
          await app.initialize();

          final data = SceneData(geometry: geometry);
          final scene = SceneView(app.manager, app.settings, data);
          app.manager.current.scene = scene;

          final tutorial = Tutorial.fromMarkdown(
            file.readAsStringSync(),
            geometry: geometry,
          );
          expect(
            tutorial.steps,
            isNotEmpty,
            reason: '${entry.assetPath} has no steps for ${geometry.name}',
          );

          final controller = TutorialController(scene, tutorial);
          addTearDown(controller.dispose);

          for (var i = 0; i < tutorial.steps.length; i++) {
            final step = controller.currentStep!;
            var guard = 0;
            while (!controller.isContinueEnabled && guard < 10) {
              controller.doItForMe();
              guard++;
            }
            expect(
              controller.isContinueEnabled,
              isTrue,
              reason:
                  '${entry.assetPath} (${geometry.name}) step ${i + 1} '
                  '"${step.title}" could not be satisfied via Do-It-For-Me.',
            );

            // Sanity-check all coordinates and numeric values are finite.
            for (final pt in scene.data.objects.whereType<PointObject>()) {
              expect(
                pt.point.x.isFinite && pt.point.y.isFinite,
                isTrue,
                reason:
                    '${entry.assetPath} (${geometry.name}) step ${i + 1}: '
                    'point ${pt.name} has non-finite coords ${pt.point}.',
              );
              if (pt.spherePoint != null) {
                final sp = pt.spherePoint!;
                expect(
                  sp.x.isFinite && sp.y.isFinite && sp.z.isFinite,
                  isTrue,
                  reason:
                      '${entry.assetPath} (${geometry.name}) step ${i + 1}: '
                      'point ${pt.name} has non-finite spherePoint $sp.',
                );
              }
            }
            for (final n in scene.data.objects.whereType<NumberObject>()) {
              expect(
                n.value.isFinite,
                isTrue,
                reason:
                    '${entry.assetPath} (${geometry.name}) step ${i + 1}: '
                    'number ${n.name} is non-finite (${n.value}).',
              );
            }
            for (final c
                in scene.data.graph.constraints
                    .whereType<IntersectionConstraint>()) {
              expect(
                c.isUndefined,
                isFalse,
                reason:
                    '${entry.assetPath} (${geometry.name}) step ${i + 1}: '
                    'intersection ${c.pointId} became undefined.',
              );
            }

            for (final c
                in scene.data.graph.constraints
                    .whereType<PointOnCircleConstraint>()) {
              final circleObj = scene.data.graph.getCircle(c.circleId);
              final ptObj = scene.data.graph.getPoint(c.pointId);
              if (circleObj?.circle != null && ptObj != null) {
                final expected = circleObj!.circle!.hyperbolicRadius;
                final center = circleObj.circle!.hyperbolicCenter;
                final actual = switch (geometry) {
                  GeometryKind.euclidean => EuclideanGeometry.distance(
                    center,
                    ptObj.point,
                  ),
                  GeometryKind.spherical => SphericalGeometry.distance(
                    SphericalGeometry.fromDiskCoords(center.x, center.y),
                    ptObj.effectiveSpherePoint,
                  ),
                  GeometryKind.hyperbolic => center.hyperbolicDistance(
                    ptObj.point,
                  ),
                };
                expect(
                  actual,
                  closeTo(expected, 1e-4),
                  reason:
                      '${entry.assetPath} (${geometry.name}) step ${i + 1}: '
                      'point ${ptObj.name} is not on circle ${circleObj.name} '
                      '(dist=$actual, expected=$expected).',
                );
              }
            }

            // Check key mathematical claims on the final step.
            if (i == tutorial.steps.length - 1) {
              _checkTutorialClaim(entry.assetPath, geometry, scene);
            }

            controller.nextStep();
          }

          expect(
            controller.isCompleted,
            isTrue,
            reason:
                '${entry.assetPath} (${geometry.name}) did not finish cleanly.',
          );
        });
      }
    }
  });
}

NumberObject? _findNumber(SceneView scene, String name) {
  for (final n in scene.data.objects.whereType<NumberObject>()) {
    if (n.name == name) return n;
  }
  return null;
}

void _checkTutorialClaim(
  String assetPath,
  GeometryKind geometry,
  SceneView scene,
) {
  if (assetPath.contains('14_saccheri_quadrilateral')) {
    final sum = _findNumber(scene, 'sum1');
    expect(sum, isNotNull, reason: 'Saccheri tutorial missing sum1');
    final deg = sum!.value * 180.0 / math.pi;
    switch (geometry) {
      case GeometryKind.hyperbolic:
        expect(deg, lessThan(180.0 - 0.1));
      case GeometryKind.euclidean:
        expect(deg, closeTo(180.0, 0.1));
      case GeometryKind.spherical:
        expect(deg, greaterThan(180.0 + 0.1));
    }
  } else if (assetPath.contains('15_lambert_quadrilateral')) {
    final a = _findNumber(scene, 'α 1');
    expect(a, isNotNull, reason: 'Lambert tutorial missing α 1');
    final deg = a!.value * 180.0 / math.pi;
    switch (geometry) {
      case GeometryKind.hyperbolic:
        expect(deg, lessThan(90.0 - 0.1));
      case GeometryKind.euclidean:
        expect(deg, closeTo(90.0, 0.1));
      case GeometryKind.spherical:
        expect(deg, greaterThan(90.0 + 0.1));
    }
  } else if (assetPath.contains('16_triangle_angle_sum')) {
    final sum = _findNumber(scene, 'sum1');
    expect(sum, isNotNull, reason: 'Triangle angle sum tutorial missing sum1');
    switch (geometry) {
      case GeometryKind.hyperbolic:
        expect(sum!.value, lessThan(math.pi - 0.01));
      case GeometryKind.euclidean:
        expect(sum!.value, closeTo(math.pi, 0.01));
      case GeometryKind.spherical:
        expect(sum!.value, greaterThan(math.pi + 0.01));
    }
  } else if (assetPath.contains('17_triangles_dont_tile')) {
    final a = _findNumber(scene, 'α 1');
    expect(a, isNotNull, reason: 'Tiling tutorial missing α 1');
    final deg = a!.value * 180.0 / math.pi;
    switch (geometry) {
      case GeometryKind.hyperbolic:
        expect(deg, lessThan(60.0 - 0.1));
      case GeometryKind.euclidean:
        expect(deg, closeTo(60.0, 0.1));
      case GeometryKind.spherical:
        expect(deg, greaterThan(60.0 + 0.1));
    }
  }
}
