import 'dart:math' as math;

import 'geometry.dart';
import 'objects/line_object.dart';
import 'transform.dart';

/// Pure Euclidean 2D geometry helpers operating on `(x, y)` coordinates.
class EuclideanGeometry {
  /// Maps a point in [from] model coordinates into [to] model coordinates
  /// via the common tangent plane $v \in \mathbb{R}^2$ at the origin.
  ///
  /// Scale convention (matching small geodesic distances near the origin):
  /// - Hyperbolic: `r = tanh(|v| / 2)`
  /// - Spherical:  `r = tan(|v| / 2)` (south pole nudged to `(0.01, 0, -0.99)`)
  /// - Euclidean:  `p = v / 2` (so distance near origin matches `2 * |p|`)
  ///
  /// Note: `v` has magnitude `2 * r_hyp` / `2 * r_sph`, so small Euclidean
  /// drawings (using `EuclideanGeometry.distance` * 2 or matching disk scale)
  /// convert A -> B -> A accurately to machine precision.
  static HyperbolicPoint convertPoint(
    HyperbolicPoint p, {
    required GeometryKind from,
    required GeometryKind to,
  }) {
    if (from == to) return p;
    final v = _toTangentPlane(p, from);
    return _fromTangentPlane(v, to);
  }

  /// Nudges a sphere point near the south pole `(0, 0, -1)` to avoid the
  /// stereographic singularity at `z = -1`.
  static SpherePoint guardSouthPole(SpherePoint p) {
    final dx = p.x;
    final dy = p.y;
    final dz = p.z + 1.0;
    if (dx * dx + dy * dy + dz * dz < 0.01 * 0.01) {
      return SpherePoint.normalized(0.01, 0.0, -0.99);
    }
    return p;
  }

  /// Converts a 2D point from [from] (Euclidean or Hyperbolic) directly to a
  /// native unit-sphere [SpherePoint] via the common tangent plane at origin.
  static SpherePoint convertToSphere(
    HyperbolicPoint p, {
    required GeometryKind from,
  }) {
    if (from == GeometryKind.spherical) {
      return SphericalGeometry.fromDiskCoords(p.x, p.y);
    }
    final v = _toTangentPlane(p, from);
    final dist = v.magnitude;
    if (dist < 1e-15) return const SpherePoint(0.0, 0.0, 1.0);
    final ux = v.x / dist;
    final uy = v.y / dist;
    return SpherePoint.normalized(
      ux * math.sin(dist),
      uy * math.sin(dist),
      math.cos(dist),
    );
  }

  /// Converts a native [SpherePoint] directly to a 2D point in [to]
  /// (Euclidean or Hyperbolic) via the common tangent plane at origin.
  static HyperbolicPoint convertFromSphere(
    SpherePoint sp, {
    required GeometryKind to,
  }) {
    final safe = guardSouthPole(sp);
    if (to == GeometryKind.spherical) {
      return SphericalGeometry.toDiskCoords(safe);
    }
    final xyMag = math.sqrt(safe.x * safe.x + safe.y * safe.y);
    if (xyMag < 1e-15) return const HyperbolicPoint.origin();
    final dist = safe.arcLength(const SpherePoint(0.0, 0.0, 1.0));
    final v = HyperbolicPoint(safe.x / xyMag * dist, safe.y / xyMag * dist);
    return _fromTangentPlane(v, to);
  }

  static HyperbolicPoint _toTangentPlane(HyperbolicPoint p, GeometryKind kind) {
    final r = p.magnitude;
    if (r < 1e-15) return const HyperbolicPoint.origin();
    final ux = p.x / r;
    final uy = p.y / r;
    switch (kind) {
      case GeometryKind.euclidean:
        // Euclidean unit scale matches tangent plane: d(0, p) = 2 * |p|.
        return HyperbolicPoint(2.0 * p.x, 2.0 * p.y);
      case GeometryKind.hyperbolic:
        final safeR = r.clamp(0.0, 1.0 - 1e-12);
        final dist = 2.0 * artanh(safeR);
        return HyperbolicPoint(ux * dist, uy * dist);
      case GeometryKind.spherical:
        final sp = guardSouthPole(SphericalGeometry.fromDiskCoords(p.x, p.y));
        final dist = sp.arcLength(const SpherePoint(0, 0, 1));
        return HyperbolicPoint(ux * dist, uy * dist);
    }
  }

  static HyperbolicPoint _fromTangentPlane(
    HyperbolicPoint v,
    GeometryKind kind,
  ) {
    final dist = v.magnitude;
    if (dist < 1e-15) return const HyperbolicPoint.origin();
    final ux = v.x / dist;
    final uy = v.y / dist;
    switch (kind) {
      case GeometryKind.euclidean:
        return HyperbolicPoint(v.x / 2.0, v.y / 2.0);
      case GeometryKind.hyperbolic:
        final r = tanh(dist / 2.0).clamp(0.0, 1.0 - 1e-12);
        return HyperbolicPoint.fromDiskCoords(ux * r, uy * r);
      case GeometryKind.spherical:
        final sp = guardSouthPole(
          SpherePoint.normalized(
            ux * math.sin(dist),
            uy * math.sin(dist),
            math.cos(dist),
          ),
        );
        return SphericalGeometry.toDiskCoords(sp);
    }
  }

  /// Converts a Euclidean distance between two points into the tangent-plane
  /// scale matching Hyperbolic and Spherical distances near the origin.
  static double distance(HyperbolicPoint a, HyperbolicPoint b) {
    return 2.0 * a.euclideanDistance(b);
  }

  static HyperbolicPoint midpoint(HyperbolicPoint a, HyperbolicPoint b) {
    return HyperbolicPoint((a.x + b.x) / 2.0, (a.y + b.y) / 2.0);
  }

  /// Intersects two infinite lines `(a1, a2)` and `(b1, b2)`.
  ///
  /// Returns `null` when parallel or degenerate.
  static HyperbolicPoint? lineIntersection(
    HyperbolicPoint a1,
    HyperbolicPoint a2,
    HyperbolicPoint b1,
    HyperbolicPoint b2, {
    double eps = 1e-12,
  }) {
    final dx1 = a2.x - a1.x;
    final dy1 = a2.y - a1.y;
    final dx2 = b2.x - b1.x;
    final dy2 = b2.y - b1.y;
    final denom = dx1 * dy2 - dy1 * dx2;
    if (denom.abs() < eps) return null;

    final t = ((b1.x - a1.x) * dy2 - (b1.y - a1.y) * dx2) / denom;
    return HyperbolicPoint(a1.x + t * dx1, a1.y + t * dy1);
  }

  /// Intersects line `(p1, p2)` with circle `(center, radius)`.
  static List<HyperbolicPoint> lineCircleIntersections(
    HyperbolicPoint p1,
    HyperbolicPoint p2,
    HyperbolicPoint center,
    double radius, {
    double eps = 1e-12,
  }) {
    final dx = p2.x - p1.x;
    final dy = p2.y - p1.y;
    final fx = p1.x - center.x;
    final fy = p1.y - center.y;

    final a = dx * dx + dy * dy;
    if (a < eps) return const [];
    final b = 2.0 * (fx * dx + fy * dy);
    final c = fx * fx + fy * fy - radius * radius;
    final disc = b * b - 4.0 * a * c;
    if (disc < -eps) return const [];
    if (disc <= eps) {
      final t = -b / (2.0 * a);
      return [HyperbolicPoint(p1.x + t * dx, p1.y + t * dy)];
    }
    final sqrtDisc = math.sqrt(disc);
    final t1 = (-b - sqrtDisc) / (2.0 * a);
    final t2 = (-b + sqrtDisc) / (2.0 * a);
    return [
      HyperbolicPoint(p1.x + t1 * dx, p1.y + t1 * dy),
      HyperbolicPoint(p1.x + t2 * dx, p1.y + t2 * dy),
    ];
  }

  /// Intersects two circles `(c1, r1)` and `(c2, r2)`.
  static List<HyperbolicPoint> circleCircleIntersections(
    HyperbolicPoint c1,
    double r1,
    HyperbolicPoint c2,
    double r2, {
    double eps = 1e-12,
  }) {
    final dx = c2.x - c1.x;
    final dy = c2.y - c1.y;
    final d = math.sqrt(dx * dx + dy * dy);
    if (d < eps || d > r1 + r2 + eps || d < (r1 - r2).abs() - eps) {
      return const [];
    }
    final a = (r1 * r1 - r2 * r2 + d * d) / (2.0 * d);
    final hSq = r1 * r1 - a * a;
    final mx = c1.x + a * dx / d;
    final my = c1.y + a * dy / d;
    if (hSq <= eps) {
      return [HyperbolicPoint(mx, my)];
    }
    final h = math.sqrt(hSq);
    final rx = -dy * (h / d);
    final ry = dx * (h / d);
    return [
      HyperbolicPoint(mx + rx, my + ry),
      HyperbolicPoint(mx - rx, my - ry),
    ];
  }

  /// Angle `p1-vertex-p2` in radians in `[0, pi]`.
  static double angleAtVertex(
    HyperbolicPoint p1,
    HyperbolicPoint vertex,
    HyperbolicPoint p2, {
    double eps = 1e-12,
  }) {
    final ux = p1.x - vertex.x;
    final uy = p1.y - vertex.y;
    final vx = p2.x - vertex.x;
    final vy = p2.y - vertex.y;
    final cross = (ux * vy - uy * vx).abs();
    final dot = ux * vx + uy * vy;
    if (cross < eps && dot.abs() < eps) return 0.0;
    return math.atan2(cross, dot);
  }
}

/// Spherical geometry helpers on the unit sphere $S^2$.
class SphericalGeometry {
  /// Maps a 2D disk coordinate `(x, y)` onto the front hemisphere of $S^2$
  /// via inverse stereographic projection (or clamped to equator if outside).
  static SpherePoint fromDiskCoords(double x, double y) {
    final rSq = x * x + y * y;
    final denom = 1.0 + rSq;
    return SpherePoint.normalized(
      2.0 * x / denom,
      2.0 * y / denom,
      (1.0 - rSq) / denom,
    );
  }

  /// Stereographic projection from $S^2$ back to 2D disk coordinates `(x, y)`.
  static HyperbolicPoint toDiskCoords(SpherePoint p) {
    final denom = (1.0 + p.z).abs() < 1e-6
        ? (p.z >= 0 ? 1e-6 : -1e-6)
        : (1.0 + p.z);
    return HyperbolicPoint(p.x / denom, p.y / denom);
  }

  /// Inverse orthographic projection from view `(vx, vy)` to a rotated unit
  /// sphere point on either the front (`backHalf = false`) or back
  /// (`backHalf = true`) hemisphere. Clamps to the horizon when `vx^2 + vy^2 >= 1`.
  static SpherePoint unprojectOrthographic(
    double vx,
    double vy, {
    required bool backHalf,
  }) {
    final rSq = vx * vx + vy * vy;
    if (rSq >= 1.0) {
      final r = math.sqrt(rSq);
      return SpherePoint(vx / r, vy / r, 0.0);
    }
    final z = math.sqrt(1.0 - rSq);
    return SpherePoint(vx, vy, backHalf ? -z : z);
  }

  /// Orthographic projection of a rotated [SpherePoint] to 2D view `(x, y)`
  /// plus depth `z` (`z < 0` is the faint back hemisphere).
  static (double x, double y, double z) projectOrthographic(SpherePoint p) {
    return (p.x, p.y, p.z);
  }

  /// Great-circle arc length in `[0, pi]`.
  static double distance(SpherePoint a, SpherePoint b) => a.arcLength(b);

  /// Shorter-arc midpoint between [a] and [b] (null if antipodal).
  static SpherePoint? midpoint(SpherePoint a, SpherePoint b) => a.midpoint(b);

  /// Samples points along a spherical segment, ray (half great circle), or
  /// full great circle defined by [p1] and [p2].
  static List<SpherePoint> sampleGeodesic(
    SpherePoint p1,
    SpherePoint p2, {
    required LineStyle style,
    int segments = 96,
  }) {
    final normal = p1.greatCircleNormal(p2);
    if (normal == null) return [p1, p2];
    final tangent = SpherePoint.normalized(
      normal.cross(p1).x,
      normal.cross(p1).y,
      normal.cross(p1).z,
    );

    double sweep;
    switch (style) {
      case LineStyle.segment:
        sweep = p1.arcLength(p2);
        break;
      case LineStyle.ray:
        sweep = math.pi; // Half great circle per design decision.
        break;
      case LineStyle.fullLine:
        sweep = 2.0 * math.pi;
        break;
    }

    final pts = <SpherePoint>[];
    for (int i = 0; i <= segments; i++) {
      final theta = sweep * (i / segments);
      final c = math.cos(theta);
      final s = math.sin(theta);
      pts.add(
        SpherePoint.normalized(
          p1.x * c + tangent.x * s,
          p1.y * c + tangent.y * s,
          p1.z * c + tangent.z * s,
        ),
      );
    }
    return pts;
  }

  /// Samples points along a spherical circle of geodesic radius [radius]
  /// centered at [center]. Handles arbitrary radii (wrapping naturally mod `2*pi`).
  static List<SpherePoint> sampleCircle(
    SpherePoint center,
    double radius, {
    int segments = 96,
  }) {
    final ref = center.x.abs() < 0.9
        ? const SpherePoint(1, 0, 0)
        : const SpherePoint(0, 1, 0);
    final u = center.greatCircleNormal(ref)!;
    final v = SpherePoint.normalized(
      center.cross(u).x,
      center.cross(u).y,
      center.cross(u).z,
    );
    final cosR = math.cos(radius);
    final sinR = math.sin(radius);

    final pts = <SpherePoint>[];
    for (int i = 0; i <= segments; i++) {
      final theta = 2.0 * math.pi * (i / segments);
      final ct = math.cos(theta);
      final st = math.sin(theta);
      pts.add(
        SpherePoint.normalized(
          center.x * cosR + (u.x * ct + v.x * st) * sinR,
          center.y * cosR + (u.y * ct + v.y * st) * sinR,
          center.z * cosR + (u.z * ct + v.z * st) * sinR,
        ),
      );
    }
    return pts;
  }
}
