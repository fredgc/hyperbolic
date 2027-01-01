import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../geometry.dart';
import '../geometry_engine.dart';
import '../objects/objects.dart';
import '../transform.dart';
import 'scene_view.dart';

/// CustomPainter rendering the Poincaré disk boundary, hyperbolic lines/segments,
/// hyperbolic circles, points, labels, and selection highlights.
class DiskPainter extends CustomPainter {
  final SceneView scene;

  DiskPainter(this.scene, {super.repaint});

  @override
  void paint(Canvas canvas, Size size) {
    scene.transform.size = size;
    scene.labelRects.clear();
    final transform = scene.transform;
    final screenCenter = transform.screenCenter;
    final screenRadius = transform.screenRadius;

    if (screenRadius <= 0.0) return;

    // Clip all rendering to the outer canvas frame
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Outer canvas background
    final canvasBgPaint = Paint()
      ..color = scene.settings.theme.scheme.surface
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      canvasBgPaint,
    );

    final geometry = scene.data.geometry;

    // 1. Background inside disk/sphere (hyperbolic and spherical only).
    final diskBgPaint = Paint()
      ..color = scene.settings.backgroundColor
      ..style = PaintingStyle.fill;
    if (geometry == GeometryKind.euclidean) {
      canvas.drawRect(Offset.zero & size, diskBgPaint);
    } else {
      canvas.drawCircle(screenCenter, screenRadius, diskBgPaint);
    }

    // Subtle grid/axes if enabled
    if (scene.showAxes.value) {
      _drawAxes(canvas, transform);
    }

    if (geometry == GeometryKind.euclidean) {
      if (scene.settings.showGrid.value) {
        _drawEuclideanGrid(canvas, transform, size);
      }
      for (final obj in scene.data.objects.whereType<CircleObject>()) {
        if (!obj.visible) continue;
        _drawEuclideanCircle(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
        );
      }
      for (final obj in scene.data.objects.whereType<LineObject>()) {
        if (!obj.visible) continue;
        _drawEuclideanLine(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
        );
      }
      _drawToolPreview(canvas, transform);
      for (final obj in scene.data.objects.whereType<PointObject>()) {
        if (!obj.visible) continue;
        _drawPoint(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
          isHovered: obj == scene.hoveredObject,
        );
      }
    } else if (geometry == GeometryKind.spherical) {
      canvas.save();
      final clipPath = Path()
        ..addOval(Rect.fromCircle(center: screenCenter, radius: screenRadius));
      canvas.clipPath(clipPath);

      if (scene.settings.showGrid.value) {
        _drawSphericalGrid(canvas, transform);
      }

      for (final obj in scene.data.objects.whereType<CircleObject>()) {
        if (!obj.visible) continue;
        _drawSphericalCircle(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
        );
      }
      for (final obj in scene.data.objects.whereType<LineObject>()) {
        if (!obj.visible) continue;
        _drawSphericalLine(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
        );
      }
      _drawToolPreview(canvas, transform);
      for (final obj in scene.data.objects.whereType<PointObject>()) {
        if (!obj.visible) continue;
        _drawSphericalPoint(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
          isHovered: obj == scene.hoveredObject,
        );
      }
      canvas.restore();

      final boundaryPaint = Paint()
        ..color = scene.settings.theme.scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      canvas.drawCircle(screenCenter, screenRadius, boundaryPaint);
    } else {
      // Clip all hyperbolic geometry to the Poincaré Disk boundary
      canvas.save();
      final clipPath = Path()
        ..addOval(Rect.fromCircle(center: screenCenter, radius: screenRadius));
      canvas.clipPath(clipPath);

      if (scene.settings.showGrid.value) {
        _drawHyperbolicGrid(canvas, transform);
      }

      // 2. Render Hyperbolic Circles
      for (final obj in scene.data.objects.whereType<CircleObject>()) {
        if (!obj.visible) continue;
        _drawCircle(canvas, transform, obj, isSelected: obj == scene.selected);
      }

      // 3. Render Hyperbolic Lines / Segments / Rays
      for (final obj in scene.data.objects.whereType<LineObject>()) {
        if (!obj.visible) continue;
        _drawLine(canvas, transform, obj, isSelected: obj == scene.selected);
      }

      // 4. Render Active Tool Previews
      _drawToolPreview(canvas, transform);

      // 5. Render Hyperbolic Points (dots clipped by unit circle)
      for (final obj in scene.data.objects.whereType<PointObject>()) {
        if (!obj.visible) continue;
        _drawPoint(
          canvas,
          transform,
          obj,
          isSelected: obj == scene.selected,
          isHovered: obj == scene.hoveredObject,
        );
      }

      canvas.restore();

      // 6. Poincaré Boundary Circle Outline
      final boundaryPaint = Paint()
        ..color = scene.settings.theme.scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      canvas.drawCircle(screenCenter, screenRadius, boundaryPaint);
    }

    // 7. Render Point Labels (clipped only to the outer canvas frame, not the disk)
    for (final obj in scene.data.objects.whereType<PointObject>()) {
      if (!obj.visible || obj.name.isEmpty) continue;
      _drawPointLabel(canvas, transform, obj);
    }

    // 8. Render Line and Circle Labels (avoiding points and existing labels)
    final pointScreenPositions = <Offset>[];
    for (final pt in scene.data.objects.whereType<PointObject>()) {
      if (!pt.visible) continue;
      if (geometry == GeometryKind.spherical) {
        final sp = transform.rotateSphere(pt.effectiveSpherePoint);
        final (x, y, _) = SphericalGeometry.projectOrthographic(sp);
        pointScreenPositions.add(transform.viewToScreen(HyperbolicPoint(x, y)));
      } else {
        pointScreenPositions.add(transform.diskToScreen(pt.point));
      }
    }
    for (final obj in scene.data.objects.whereType<LineObject>()) {
      if (!obj.visible || obj.name.isEmpty) continue;
      _drawLineLabel(canvas, transform, size, obj, pointScreenPositions);
    }
    for (final obj in scene.data.objects.whereType<CircleObject>()) {
      if (!obj.visible || obj.name.isEmpty) continue;
      _drawCircleLabel(canvas, transform, size, obj, pointScreenPositions);
    }

    canvas.restore();
  }

  void _drawEuclideanGrid(
    Canvas canvas,
    CoordinateTransform transform,
    Size size,
  ) {
    // 15° arc length on the unit sphere is pi/12. Under Euclidean tangent-plane
    // scaling (d = 2 * |p|), the matching spacing is pi/24 (~0.1309).
    const double step = math.pi / 24.0;
    final gridColor = scene.settings.gridColor;
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final axisPaint = Paint()
      ..color = gridColor.withOpacity((gridColor.a * 1.8).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final topLeft = transform.screenToView(Offset.zero);
    final bottomRight = transform.screenToView(Offset(size.width, size.height));
    final minX = math.min(topLeft.x, bottomRight.x);
    final maxX = math.max(topLeft.x, bottomRight.x);
    final minY = math.min(topLeft.y, bottomRight.y);
    final maxY = math.max(topLeft.y, bottomRight.y);

    final startIx = (minX / step).floor();
    final endIx = (maxX / step).ceil();
    if (endIx - startIx <= 200) {
      for (int i = startIx; i <= endIx; i++) {
        final x = i * step;
        final p1 = transform.viewToScreen(HyperbolicPoint(x, minY));
        final p2 = transform.viewToScreen(HyperbolicPoint(x, maxY));
        canvas.drawLine(p1, p2, i == 0 ? axisPaint : gridPaint);
      }
    }

    final startIy = (minY / step).floor();
    final endIy = (maxY / step).ceil();
    if (endIy - startIy <= 200) {
      for (int i = startIy; i <= endIy; i++) {
        final y = i * step;
        final p1 = transform.viewToScreen(HyperbolicPoint(minX, y));
        final p2 = transform.viewToScreen(HyperbolicPoint(maxX, y));
        canvas.drawLine(p1, p2, i == 0 ? axisPaint : gridPaint);
      }
    }
  }

  void _drawSphericalGrid(Canvas canvas, CoordinateTransform transform) {
    // Globe grid at 15° intervals centered at (lat = 0, lon = 0) with the
    // north pole at the top: (cos(lat)*sin(lon), sin(lat), cos(lat)*cos(lon)).
    const double stepRad = math.pi / 12.0; // 15 degrees
    final gridColor = scene.settings.gridColor;
    final frontPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final backPaint = Paint()
      ..color = gridColor.withOpacity(gridColor.a * 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    SpherePoint geoPoint(double lat, double lon) {
      final cosLat = math.cos(lat);
      return SpherePoint(
        cosLat * math.sin(lon),
        math.sin(lat),
        cosLat * math.cos(lon),
      );
    }

    void drawCurve(List<SpherePoint> pts, {bool isPrimary = false}) {
      final fp = isPrimary
          ? (Paint()
              ..color = gridColor.withOpacity(
                (gridColor.a * 1.8).clamp(0.0, 1.0),
              )
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5)
          : frontPaint;
      for (int i = 0; i < pts.length - 1; i++) {
        final (x1, y1, z1) = SphericalGeometry.projectOrthographic(
          transform.rotateSphere(pts[i]),
        );
        final (x2, y2, z2) = SphericalGeometry.projectOrthographic(
          transform.rotateSphere(pts[i + 1]),
        );
        final p1 = transform.viewToScreen(HyperbolicPoint(x1, y1));
        final p2 = transform.viewToScreen(HyperbolicPoint(x2, y2));
        canvas.drawLine(p1, p2, (z1 + z2) * 0.5 >= 0.0 ? fp : backPaint);
      }
    }

    // Parallels of latitude: -75° .. +75°
    for (int k = -5; k <= 5; k++) {
      final lat = k * stepRad;
      final pts = <SpherePoint>[
        for (int s = 0; s <= 72; s++) geoPoint(lat, 2.0 * math.pi * s / 72),
      ];
      drawCurve(pts, isPrimary: k == 0);
    }

    // Meridians of longitude: 0° .. 165° (each is a full great circle)
    for (int k = 0; k < 12; k++) {
      final lon = k * stepRad;
      final pts = <SpherePoint>[
        for (int s = 0; s <= 72; s++)
          geoPoint(-math.pi + 2.0 * math.pi * s / 72, lon),
      ];
      drawCurve(pts, isPrimary: k == 0);
    }
  }

  void _drawHyperbolicGrid(Canvas canvas, CoordinateTransform transform) {
    // Polar geodesic grid: concentric hyperbolic circles at multiples of pi/12
    // plus diameters every 30° (both transformed under the current Mobius view).
    final gridColor = scene.settings.gridColor;
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int k = 1; k <= 12; k++) {
      final double rho = k * (math.pi / 12.0);
      final centerView = transform.diskToView(const HyperbolicPoint.origin());
      final double t = tanh(rho / 2.0);
      final double pSq = centerView.magnitudeSquared;
      final double denom = 1.0 - pSq * t * t;
      if (denom.abs() < 1e-12) continue;
      final centerEuclid = centerView.scale((1.0 - t * t) / denom);
      final radiusEuclid = ((1.0 - pSq) * t) / denom;
      final centerScreen = transform.viewToScreen(centerEuclid);
      final radiusScreen = radiusEuclid * transform.screenRadius;
      if (radiusScreen > 1.0) {
        canvas.drawCircle(centerScreen, radiusScreen, gridPaint);
      }
    }

    for (int k = 0; k < 6; k++) {
      final angle = k * (math.pi / 6.0); // 30° intervals
      final p1 = HyperbolicPoint.fromPolar(0.5, angle);
      final p2 = HyperbolicPoint.fromPolar(0.5, angle + math.pi);
      final w1 = transform.diskToView(p1);
      final w2 = transform.diskToView(p2);
      if (w1 == w2) continue;
      final viewLine = HyperbolicLine.fromPoints(w1, w2);
      _renderLineGeometry(
        canvas,
        transform,
        viewLine,
        LineStyle.fullLine,
        w1,
        w2,
        gridPaint,
      );
    }
  }

  void _drawAxes(Canvas canvas, CoordinateTransform transform) {
    final axisPaint = Paint()
      ..color = scene.settings.theme.scheme.onSurface.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Origin in view coordinates
    final originView = transform.diskToView(const HyperbolicPoint.origin());
    final originScreen = transform.viewToScreen(originView);

    // Center crosshairs
    canvas.drawLine(
      Offset(originScreen.dx - 12, originScreen.dy),
      Offset(originScreen.dx + 12, originScreen.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(originScreen.dx, originScreen.dy - 12),
      Offset(originScreen.dx, originScreen.dy + 12),
      axisPaint,
    );
  }

  void _drawCircle(
    Canvas canvas,
    CoordinateTransform transform,
    CircleObject obj, {
    required bool isSelected,
  }) {
    if (obj.circle == null) return;
    final circle = obj.circle!;

    // Transform hyperbolic center under current Mobius view isometry:
    final centerView = transform.diskToView(circle.hyperbolicCenter);
    final double rho = circle.hyperbolicRadius;
    final double t = tanh(rho / 2.0);
    final double pSq = centerView.magnitudeSquared;
    final double denom = 1.0 - pSq * t * t;
    if (denom.abs() < 1e-12) return;

    final factorC = (1.0 - t * t) / denom;
    final centerEuclidView = centerView.scale(factorC);
    final double radiusEuclidView = ((1.0 - pSq) * t) / denom;

    final centerScreen = transform.viewToScreen(centerEuclidView);
    final radiusScreen = radiusEuclidView * transform.screenRadius;

    if (radiusScreen <= 0.0) return;

    final isCreationPick = obj.id == scene.creationFirstObjId;
    if (isSelected || isCreationPick) {
      final haloPaint = Paint()
        ..color = isSelected
            ? Colors.amber.withOpacity(0.35)
            : scene.settings.theme.scheme.primary.withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = obj.strokeWidth + 6.0;
      canvas.drawCircle(centerScreen, radiusScreen, haloPaint);
    }

    if (obj.filled) {
      final fillPaint = Paint()
        ..color = SceneView.colorForIndex(obj.color).withOpacity(0.18)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(centerScreen, radiusScreen, fillPaint);
    }

    final strokePaint = Paint()
      ..color = SceneView.colorForIndex(obj.color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth;
    canvas.drawCircle(centerScreen, radiusScreen, strokePaint);
  }

  void _drawEuclideanCircle(
    Canvas canvas,
    CoordinateTransform transform,
    CircleObject obj, {
    required bool isSelected,
  }) {
    if (obj.circle == null) return;
    final centerScreen = transform.viewToScreen(obj.circle!.hyperbolicCenter);
    final radiusScreen =
        (obj.circle!.hyperbolicRadius / 2.0) * transform.screenRadius;
    if (radiusScreen <= 0.0) return;

    final baseColor = SceneView.colorForIndex(obj.color);
    if (obj.filled) {
      canvas.drawCircle(
        centerScreen,
        radiusScreen,
        Paint()
          ..color = baseColor.withOpacity(0.18)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawCircle(
      centerScreen,
      radiusScreen,
      Paint()
        ..color = baseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth,
    );
  }

  void _drawEuclideanLine(
    Canvas canvas,
    CoordinateTransform transform,
    LineObject obj, {
    required bool isSelected,
  }) {
    if (obj.p1 == null || obj.p2 == null) return;
    final s1 = transform.viewToScreen(obj.p1!);
    final s2 = transform.viewToScreen(obj.p2!);
    final dx = s2.dx - s1.dx;
    final dy = s2.dy - s1.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1e-9) return;
    final ux = dx / len;
    final uy = dy / len;
    final far = math.max(transform.size.width, transform.size.height) * 2.0;

    final Offset start;
    final Offset end;
    switch (obj.lineStyle) {
      case LineStyle.segment:
        start = s1;
        end = s2;
        break;
      case LineStyle.ray:
        start = s1;
        end = Offset(s1.dx + ux * far, s1.dy + uy * far);
        break;
      case LineStyle.fullLine:
        start = Offset(s1.dx - ux * far, s1.dy - uy * far);
        end = Offset(s1.dx + ux * far, s1.dy + uy * far);
        break;
    }

    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = SceneView.colorForIndex(obj.color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth,
    );
  }

  void _drawSphericalPolyline(
    Canvas canvas,
    CoordinateTransform transform,
    List<SpherePoint> points,
    Color baseColor,
    double strokeWidth,
  ) {
    if (points.length < 2) return;
    final frontPaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final backPaint = Paint()
      ..color = baseColor.withOpacity(0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, strokeWidth * 0.75);

    for (int i = 0; i < points.length - 1; i++) {
      final (x1, y1, z1) = SphericalGeometry.projectOrthographic(
        transform.rotateSphere(points[i]),
      );
      final (x2, y2, z2) = SphericalGeometry.projectOrthographic(
        transform.rotateSphere(points[i + 1]),
      );
      final p1 = transform.viewToScreen(HyperbolicPoint(x1, y1));
      final p2 = transform.viewToScreen(HyperbolicPoint(x2, y2));
      final isFront = (z1 + z2) * 0.5 >= 0.0;
      canvas.drawLine(p1, p2, isFront ? frontPaint : backPaint);
    }
  }

  void _drawSphericalCircle(
    Canvas canvas,
    CoordinateTransform transform,
    CircleObject obj, {
    required bool isSelected,
  }) {
    if (obj.circle == null) return;
    final center = SphericalGeometry.fromDiskCoords(
      obj.circle!.hyperbolicCenter.x,
      obj.circle!.hyperbolicCenter.y,
    );
    final pts = SphericalGeometry.sampleCircle(
      center,
      obj.circle!.hyperbolicRadius,
    );
    _drawSphericalPolyline(
      canvas,
      transform,
      pts,
      SceneView.colorForIndex(obj.color),
      isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth,
    );
  }

  void _drawSphericalLine(
    Canvas canvas,
    CoordinateTransform transform,
    LineObject obj, {
    required bool isSelected,
  }) {
    if (obj.p1 == null || obj.p2 == null) return;
    final s1 = SphericalGeometry.fromDiskCoords(obj.p1!.x, obj.p1!.y);
    final s2 = SphericalGeometry.fromDiskCoords(obj.p2!.x, obj.p2!.y);
    final pts = SphericalGeometry.sampleGeodesic(s1, s2, style: obj.lineStyle);
    _drawSphericalPolyline(
      canvas,
      transform,
      pts,
      SceneView.colorForIndex(obj.color),
      isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth,
    );
  }

  void _drawSphericalPoint(
    Canvas canvas,
    CoordinateTransform transform,
    PointObject obj, {
    required bool isSelected,
    required bool isHovered,
  }) {
    final sp = transform.rotateSphere(obj.effectiveSpherePoint);
    final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
    final pos = transform.viewToScreen(HyperbolicPoint(x, y));
    final opacity = z >= 0.0 ? 1.0 : 0.25;
    final color = SceneView.colorForIndex(obj.color).withOpacity(opacity);

    if (isSelected) {
      canvas.drawCircle(
        pos,
        13.0,
        Paint()
          ..color = Colors.amber.withOpacity(0.45 * opacity)
          ..style = PaintingStyle.fill,
      );
    } else if (isHovered) {
      canvas.drawCircle(
        pos,
        9.0,
        Paint()
          ..color = scene.settings.theme.scheme.primary.withOpacity(
            0.4 * opacity,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(
      pos,
      6.0,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      pos,
      6.0,
      Paint()
        ..color = scene.settings.backgroundColor.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    if (obj.locked) {
      canvas.drawCircle(
        pos,
        2.5,
        Paint()
          ..color = Colors.red.shade700.withOpacity(opacity)
          ..style = PaintingStyle.fill,
      );
    }
  }

  void _drawLine(
    Canvas canvas,
    CoordinateTransform transform,
    LineObject obj, {
    required bool isSelected,
  }) {
    if (obj.line == null) return;

    // Pick two representative points on the geodesic to transform into view coordinates:
    HyperbolicPoint p1, p2;
    if (obj.p1 != null && obj.p2 != null) {
      p1 = obj.p1!;
      p2 = obj.p2!;
    } else if (obj.line!.isDiameter) {
      p1 = const HyperbolicPoint.origin();
      p2 = obj.line!.direction.scale(0.5);
    } else {
      final line = obj.line!;
      final double d = line.euclideanCenter.magnitude;
      final double rClosest = d - line.euclideanRadius;
      p1 = line.euclideanCenter.normalized().scale(rClosest);
      p2 = HyperbolicPoint(
        line.euclideanCenter.x +
            line.euclideanRadius *
                math.cos(line.startAngle + line.sweepAngle * 0.25),
        line.euclideanCenter.y +
            line.euclideanRadius *
                math.sin(line.startAngle + line.sweepAngle * 0.25),
      );
    }

    final w1 = transform.diskToView(p1);
    final w2 = transform.diskToView(p2);

    if (w1 == w2) return;

    final viewLine = HyperbolicLine.fromPoints(w1, w2);

    final strokePaint = Paint()
      ..color = SceneView.colorForIndex(obj.color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? obj.strokeWidth + 1.5 : obj.strokeWidth;

    final isCreationPick = obj.id == scene.creationFirstObjId;
    if (isSelected || isCreationPick) {
      final haloPaint = Paint()
        ..color = isSelected
            ? Colors.amber.withOpacity(0.35)
            : scene.settings.theme.scheme.primary.withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = obj.strokeWidth + 6.0;
      _renderLineGeometry(
        canvas,
        transform,
        viewLine,
        obj.lineStyle,
        w1,
        w2,
        haloPaint,
      );
    }

    _renderLineGeometry(
      canvas,
      transform,
      viewLine,
      obj.lineStyle,
      w1,
      w2,
      strokePaint,
    );
  }

  void _renderLineGeometry(
    Canvas canvas,
    CoordinateTransform transform,
    HyperbolicLine viewLine,
    LineStyle style,
    HyperbolicPoint w1,
    HyperbolicPoint w2,
    Paint paint,
  ) {
    if (viewLine.isDiameter) {
      // Euclidean straight line
      Offset startScreen, endScreen;
      if (style == LineStyle.segment) {
        startScreen = transform.viewToScreen(w1);
        endScreen = transform.viewToScreen(w2);
      } else if (style == LineStyle.ray) {
        startScreen = transform.viewToScreen(w1);
        final d1 = w2.euclideanDistance(viewLine.idealPoint1);
        final d2 = w2.euclideanDistance(viewLine.idealPoint2);
        final ideal = d1 < d2 ? viewLine.idealPoint1 : viewLine.idealPoint2;
        endScreen = transform.viewToScreen(ideal);
      } else {
        startScreen = transform.viewToScreen(viewLine.idealPoint1);
        endScreen = transform.viewToScreen(viewLine.idealPoint2);
      }
      canvas.drawLine(startScreen, endScreen, paint);
    } else {
      // Circular arc
      final centerScreen = transform.viewToScreen(viewLine.euclideanCenter);
      final radiusScreen = viewLine.euclideanRadius * transform.screenRadius;
      final rect = Rect.fromCircle(center: centerScreen, radius: radiusScreen);

      if (style == LineStyle.segment) {
        final s1 = transform.viewToScreen(w1);
        final s2 = transform.viewToScreen(w2);
        final mid = HyperbolicSegment(w1, w2).midpoint;
        final sm = transform.viewToScreen(mid);

        final (startAngle, sweepAngle) = _arcFromPoints(
          centerScreen,
          s1,
          sm,
          s2,
        );
        canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      } else if (style == LineStyle.ray) {
        final s1 = transform.viewToScreen(w1);
        final s2 = transform.viewToScreen(w2);
        final sIdeal1 = transform.viewToScreen(viewLine.idealPoint1);
        final sIdeal2 = transform.viewToScreen(viewLine.idealPoint2);

        final (start1, sweep1) = _arcFromPoints(centerScreen, s1, s2, sIdeal1);
        final (start2, sweep2) = _arcFromPoints(centerScreen, s1, s2, sIdeal2);
        final (startAngle, sweepAngle) = sweep1.abs() <= sweep2.abs()
            ? (start1, sweep1)
            : (start2, sweep2);
        canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      } else {
        // Full line across disk:
        final sIdeal1 = transform.viewToScreen(viewLine.idealPoint1);
        final sIdeal2 = transform.viewToScreen(viewLine.idealPoint2);

        // Point on geodesic closest to origin inside disk:
        final double d = viewLine.euclideanCenter.magnitude;
        final double rClosest = d - viewLine.euclideanRadius;
        final midView = viewLine.euclideanCenter.normalized().scale(rClosest);
        final sMid = transform.viewToScreen(midView);

        final (startAngle, sweepAngle) = _arcFromPoints(
          centerScreen,
          sIdeal1,
          sMid,
          sIdeal2,
        );
        canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      }
    }
  }

  (double, double) _arcFromPoints(
    Offset center,
    Offset start,
    Offset through,
    Offset end,
  ) {
    final a1 = math.atan2(start.dy - center.dy, start.dx - center.dx);
    final am = math.atan2(through.dy - center.dy, through.dx - center.dx);
    final a2 = math.atan2(end.dy - center.dy, end.dx - center.dx);

    double sweep = (a2 - a1) % (2 * math.pi);
    double midAngle = (am - a1) % (2 * math.pi);

    if (midAngle > sweep) {
      sweep -= 2 * math.pi;
    }
    return (a1, sweep);
  }

  void _drawPoint(
    Canvas canvas,
    CoordinateTransform transform,
    PointObject obj, {
    required bool isSelected,
    required bool isHovered,
  }) {
    final pos = transform.diskToScreen(obj.point);

    final isCreationPick =
        obj.id == scene.creationFirstObjId ||
        obj.id == scene.creationSecondObjId;

    if (isSelected) {
      final haloPaint = Paint()
        ..color = Colors.amber.withOpacity(0.45)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 13.0, haloPaint);
    } else if (isCreationPick) {
      final pickPaint = Paint()
        ..color = scene.settings.theme.scheme.primary.withOpacity(0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 13.0, pickPaint);
    } else if (isHovered) {
      final hoverPaint = Paint()
        ..color = scene.settings.theme.scheme.primary.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(pos, 9.0, hoverPaint);
    }

    final fillPaint = Paint()
      ..color = SceneView.colorForIndex(obj.color)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pos, 6.0, fillPaint);

    final borderPaint = Paint()
      ..color = scene.settings.backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(pos, 6.0, borderPaint);

    if (obj.locked) {
      final lockPaint = Paint()
        ..color = Colors.red.shade700
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 2.5, lockPaint);
    }
  }

  void _drawPointLabel(
    Canvas canvas,
    CoordinateTransform transform,
    PointObject obj,
  ) {
    if (obj.name.isEmpty) return;
    final Offset pos;
    double opacity = 1.0;
    if (scene.data.geometry == GeometryKind.spherical) {
      final sp = transform.rotateSphere(obj.effectiveSpherePoint);
      final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
      pos = transform.viewToScreen(HyperbolicPoint(x, y));
      opacity = z >= 0.0 ? 1.0 : 0.35;
    } else {
      pos = transform.diskToScreen(obj.point);
    }
    final drawPos =
        Offset(pos.dx + 8.0, pos.dy - 8.0) + (obj.labelOffset ?? Offset.zero);
    _paintLabelText(canvas, obj.id, obj.name, drawPos, opacity: opacity);
  }

  void _paintLabelText(
    Canvas canvas,
    String id,
    String text,
    Offset drawPos, {
    double opacity = 1.0,
  }) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(
        color: scene.settings.theme.scheme.onSurface.withOpacity(opacity),
        fontSize: 12.0,
        fontWeight: FontWeight.bold,
        backgroundColor: scene.settings.backgroundColor.withOpacity(
          0.75 * opacity,
        ),
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(canvas, drawPos);
    scene.labelRects[id] = drawPos & textPainter.size;
  }

  ({Offset pos, double opacity, double param})? _pickBestLabelCandidate(
    List<({Offset pos, double opacity, double param})> candidates,
    Size size,
    List<Offset> pointPositions, {
    double? previousParam,
  }) {
    if (candidates.isEmpty) return null;
    final bounds = Rect.fromLTWH(
      16,
      16,
      math.max(1, size.width - 32),
      math.max(1, size.height - 32),
    );
    final inBounds = candidates.where((c) => bounds.contains(c.pos)).toList();
    final pool = inBounds.isNotEmpty ? inBounds : candidates;

    ({Offset pos, double opacity, double param})? best;
    double bestScore = double.negativeInfinity;

    for (final c in pool) {
      double minDist = 200.0;
      for (final p in pointPositions) {
        final d = (c.pos - p).distance;
        if (d < minDist) minDist = d;
      }
      double overlapPenalty = 0.0;
      final candidateRect = Rect.fromCenter(
        center: c.pos,
        width: 28,
        height: 18,
      );
      for (final rect in scene.labelRects.values) {
        if (rect.inflate(4).overlaps(candidateRect)) {
          overlapPenalty += 120.0;
        } else {
          final d = (c.pos - rect.center).distance;
          if (d < minDist) minDist = d;
        }
      }
      final frontBonus = c.opacity >= 0.9 ? 40.0 : 0.0;
      // Hysteresis: strongly prefer the previously chosen auto-placement
      // parameter so labels do not jump around when other objects move.
      final stickyBonus =
          (previousParam != null && (c.param - previousParam).abs() < 0.05)
          ? 80.0
          : 0.0;
      final score = minDist + frontBonus + stickyBonus - overlapPenalty;
      if (score > bestScore) {
        bestScore = score;
        best = c;
      }
    }
    return best;
  }

  void _drawLineLabel(
    Canvas canvas,
    CoordinateTransform transform,
    Size size,
    LineObject obj,
    List<Offset> pointPositions,
  ) {
    if (obj.p1 == null || obj.p2 == null) return;
    final geometry = scene.data.geometry;
    final candidates = <({Offset pos, double opacity, double param})>[];

    if (geometry == GeometryKind.euclidean) {
      final s1 = transform.viewToScreen(obj.p1!);
      final s2 = transform.viewToScreen(obj.p2!);
      final d = s2 - s1;
      final len = d.distance;
      if (len < 1e-6) return;
      if (obj.labelPos != null) {
        final t = obj.labelPos!;
        candidates.add((pos: s1 + d * t, opacity: 1.0, param: t));
      } else {
        final double tMin = obj.lineStyle == LineStyle.fullLine ? -0.6 : 0.08;
        final double tMax = obj.lineStyle == LineStyle.segment ? 0.92 : 1.6;
        const int steps = 15;
        for (int i = 0; i < steps; i++) {
          final t = tMin + (tMax - tMin) * (i / (steps - 1));
          candidates.add((pos: s1 + d * t, opacity: 1.0, param: t));
        }
      }
    } else if (geometry == GeometryKind.spherical) {
      final s1 = SphericalGeometry.fromDiskCoords(obj.p1!.x, obj.p1!.y);
      final s2 = SphericalGeometry.fromDiskCoords(obj.p2!.x, obj.p2!.y);
      final pts = SphericalGeometry.sampleGeodesic(
        s1,
        s2,
        style: obj.lineStyle,
      );
      if (pts.isEmpty) return;
      if (obj.labelPos != null) {
        final t = obj.labelPos!.clamp(0.0, 1.0);
        final idx = (t * (pts.length - 1)).round();
        final sp = transform.rotateSphere(pts[idx]);
        final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
        candidates.add((
          pos: transform.viewToScreen(HyperbolicPoint(x, y)),
          opacity: z >= 0.0 ? 1.0 : 0.35,
          param: t,
        ));
      } else {
        final step = math.max(1, pts.length ~/ 16);
        for (int i = 0; i < pts.length; i += step) {
          final t = pts.length > 1 ? i / (pts.length - 1) : 0.0;
          final sp = transform.rotateSphere(pts[i]);
          final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
          candidates.add((
            pos: transform.viewToScreen(HyperbolicPoint(x, y)),
            opacity: z >= 0.0 ? 1.0 : 0.35,
            param: t,
          ));
        }
      }
    } else {
      final line = obj.line;
      if (line == null) return;
      final p1v = transform.diskToView(obj.p1!);
      final p2v = transform.diskToView(obj.p2!);
      if (p1v == p2v) return;
      final viewLine = HyperbolicLine.fromPoints(p1v, p2v);
      final int steps = obj.labelPos != null ? 1 : 15;
      if (viewLine.isDiameter) {
        final d = p2v - p1v;
        for (int i = 0; i < steps; i++) {
          final t =
              obj.labelPos ??
              (obj.lineStyle == LineStyle.fullLine
                  ? -0.6 + 2.2 * (i / (steps - 1))
                  : obj.lineStyle == LineStyle.ray
                  ? 0.08 + 1.52 * (i / (steps - 1))
                  : 0.08 + 0.84 * (i / (steps - 1)));
          final pv = p1v + d.scale(t);
          if (pv.magnitudeSquared < 0.995) {
            candidates.add((
              pos: transform.viewToScreen(pv),
              opacity: 1.0,
              param: t,
            ));
          }
        }
      } else {
        final c = viewLine.euclideanCenter;
        final r = viewLine.euclideanRadius;
        final a1 = math.atan2(p1v.y - c.y, p1v.x - c.x);
        final a2 = math.atan2(p2v.y - c.y, p2v.x - c.x);
        double delta = a2 - a1;
        while (delta <= -math.pi) {
          delta += 2 * math.pi;
        }
        while (delta > math.pi) {
          delta -= 2 * math.pi;
        }
        for (int i = 0; i < steps; i++) {
          final t =
              obj.labelPos ??
              (obj.lineStyle == LineStyle.fullLine
                  ? -0.8 + 2.6 * (i / (steps - 1))
                  : obj.lineStyle == LineStyle.ray
                  ? 0.08 + 1.72 * (i / (steps - 1))
                  : 0.08 + 0.84 * (i / (steps - 1)));
          final ang = a1 + delta * t;
          final pv = HyperbolicPoint(
            c.x + r * math.cos(ang),
            c.y + r * math.sin(ang),
          );
          if (pv.magnitudeSquared < 0.995) {
            candidates.add((
              pos: transform.viewToScreen(pv),
              opacity: 1.0,
              param: t,
            ));
          }
        }
      }
    }

    final best = obj.labelPos != null
        ? (candidates.isNotEmpty ? candidates.first : null)
        : _pickBestLabelCandidate(
            candidates,
            size,
            pointPositions,
            previousParam: scene.lastAutoLabelPos[obj.id],
          );
    if (best == null) return;
    if (obj.labelPos == null) {
      scene.lastAutoLabelPos[obj.id] = best.param;
    }
    final drawPos =
        Offset(best.pos.dx + 6.0, best.pos.dy - 6.0) +
        (obj.labelOffset ?? Offset.zero);
    _paintLabelText(canvas, obj.id, obj.name, drawPos, opacity: best.opacity);
  }

  void _drawCircleLabel(
    Canvas canvas,
    CoordinateTransform transform,
    Size size,
    CircleObject obj,
    List<Offset> pointPositions,
  ) {
    if (obj.circle == null) return;
    final circle = obj.circle!;
    final geometry = scene.data.geometry;
    final candidates = <({Offset pos, double opacity, double param})>[];

    if (geometry == GeometryKind.euclidean) {
      final centerScreen = transform.viewToScreen(circle.hyperbolicCenter);
      final radiusScreen =
          (circle.hyperbolicRadius / 2.0) * transform.screenRadius;
      if (radiusScreen <= 0.0) return;
      if (obj.labelPos != null) {
        final a = obj.labelPos!;
        candidates.add((
          pos: Offset(
            centerScreen.dx + radiusScreen * math.cos(a),
            centerScreen.dy + radiusScreen * math.sin(a),
          ),
          opacity: 1.0,
          param: a,
        ));
      } else {
        const int steps = 16;
        for (int i = 0; i < steps; i++) {
          final a = (2 * math.pi * i) / steps;
          candidates.add((
            pos: Offset(
              centerScreen.dx + radiusScreen * math.cos(a),
              centerScreen.dy + radiusScreen * math.sin(a),
            ),
            opacity: 1.0,
            param: a,
          ));
        }
      }
    } else if (geometry == GeometryKind.spherical) {
      final center = SphericalGeometry.fromDiskCoords(
        circle.hyperbolicCenter.x,
        circle.hyperbolicCenter.y,
      );
      final pts = SphericalGeometry.sampleCircle(
        center,
        circle.hyperbolicRadius,
      );
      if (pts.isEmpty) return;
      if (obj.labelPos != null) {
        final a = obj.labelPos!;
        final t = (a % (2 * math.pi)) / (2 * math.pi);
        final idx = (t.clamp(0.0, 1.0) * (pts.length - 1)).round();
        final sp = transform.rotateSphere(pts[idx]);
        final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
        candidates.add((
          pos: transform.viewToScreen(HyperbolicPoint(x, y)),
          opacity: z >= 0.0 ? 1.0 : 0.35,
          param: a,
        ));
      } else {
        final step = math.max(1, pts.length ~/ 16);
        for (int i = 0; i < pts.length; i += step) {
          final a = pts.length > 1 ? (2 * math.pi * i) / (pts.length - 1) : 0.0;
          final sp = transform.rotateSphere(pts[i]);
          final (x, y, z) = SphericalGeometry.projectOrthographic(sp);
          candidates.add((
            pos: transform.viewToScreen(HyperbolicPoint(x, y)),
            opacity: z >= 0.0 ? 1.0 : 0.35,
            param: a,
          ));
        }
      }
    } else {
      final centerView = transform.diskToView(circle.hyperbolicCenter);
      final double rho = circle.hyperbolicRadius;
      final double t = tanh(rho / 2.0);
      final double pSq = centerView.magnitudeSquared;
      final double denom = 1.0 - pSq * t * t;
      if (denom.abs() < 1e-12) return;
      final centerEuclidView = centerView.scale((1.0 - t * t) / denom);
      final radiusEuclidView = ((1.0 - pSq) * t) / denom;
      final centerScreen = transform.viewToScreen(centerEuclidView);
      final radiusScreen = radiusEuclidView * transform.screenRadius;
      if (radiusScreen <= 0.0) return;
      if (obj.labelPos != null) {
        final a = obj.labelPos!;
        candidates.add((
          pos: Offset(
            centerScreen.dx + radiusScreen * math.cos(a),
            centerScreen.dy + radiusScreen * math.sin(a),
          ),
          opacity: 1.0,
          param: a,
        ));
      } else {
        const int steps = 16;
        for (int i = 0; i < steps; i++) {
          final a = (2 * math.pi * i) / steps;
          candidates.add((
            pos: Offset(
              centerScreen.dx + radiusScreen * math.cos(a),
              centerScreen.dy + radiusScreen * math.sin(a),
            ),
            opacity: 1.0,
            param: a,
          ));
        }
      }
    }

    final best = obj.labelPos != null
        ? (candidates.isNotEmpty ? candidates.first : null)
        : _pickBestLabelCandidate(
            candidates,
            size,
            pointPositions,
            previousParam: scene.lastAutoLabelPos[obj.id],
          );
    if (best == null) return;
    if (obj.labelPos == null) {
      scene.lastAutoLabelPos[obj.id] = best.param;
    }
    final drawPos =
        Offset(best.pos.dx + 6.0, best.pos.dy - 6.0) +
        (obj.labelOffset ?? Offset.zero);
    _paintLabelText(canvas, obj.id, obj.name, drawPos, opacity: best.opacity);
  }

  void _drawToolPreview(Canvas canvas, CoordinateTransform transform) {
    final first = scene.creationFirstPoint;
    final hover = scene.hoverPoint;
    if (first == null || hover == null) return;

    final previewPaint = Paint()
      ..color = scene.settings.theme.scheme.primary.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final geometry = scene.data.geometry;
    if (scene.currentTool.value == HyperbolicTool.line && first != hover) {
      if (geometry == GeometryKind.euclidean) {
        canvas.drawLine(
          transform.viewToScreen(first),
          transform.viewToScreen(hover),
          previewPaint,
        );
      } else if (geometry == GeometryKind.spherical) {
        final s1 = SphericalGeometry.fromDiskCoords(first.x, first.y);
        final s2 = SphericalGeometry.fromDiskCoords(hover.x, hover.y);
        final pts = SphericalGeometry.sampleGeodesic(
          s1,
          s2,
          style: LineStyle.segment,
        );
        _drawSphericalPolyline(
          canvas,
          transform,
          pts,
          previewPaint.color,
          previewPaint.strokeWidth,
        );
      } else {
        final w1 = transform.diskToView(first);
        final w2 = transform.diskToView(hover);
        final viewLine = HyperbolicLine.fromPoints(w1, w2);
        _renderLineGeometry(
          canvas,
          transform,
          viewLine,
          LineStyle.segment,
          w1,
          w2,
          previewPaint,
        );
      }
    } else if (scene.currentTool.value == HyperbolicTool.circle &&
        first != hover) {
      if (geometry == GeometryKind.euclidean) {
        final centerScreen = transform.viewToScreen(first);
        final radiusScreen =
            first.euclideanDistance(hover) * transform.screenRadius;
        canvas.drawCircle(centerScreen, radiusScreen, previewPaint);
      } else if (geometry == GeometryKind.spherical) {
        final s1 = SphericalGeometry.fromDiskCoords(first.x, first.y);
        final s2 = SphericalGeometry.fromDiskCoords(hover.x, hover.y);
        final pts = SphericalGeometry.sampleCircle(s1, s1.arcLength(s2));
        _drawSphericalPolyline(
          canvas,
          transform,
          pts,
          previewPaint.color,
          previewPaint.strokeWidth,
        );
      } else {
        final circle = HyperbolicCircle.fromPoints(first, hover);
        final centerView = transform.diskToView(circle.hyperbolicCenter);
        final double rho = circle.hyperbolicRadius;
        final double t = tanh(rho / 2.0);
        final double pSq = centerView.magnitudeSquared;
        final double denom = 1.0 - pSq * t * t;
        if (denom.abs() > 1e-12) {
          final centerEuclidView = centerView.scale((1.0 - t * t) / denom);
          final double radiusEuclidView = ((1.0 - pSq) * t) / denom;
          final centerScreen = transform.viewToScreen(centerEuclidView);
          final radiusScreen = radiusEuclidView * transform.screenRadius;
          canvas.drawCircle(centerScreen, radiusScreen, previewPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
