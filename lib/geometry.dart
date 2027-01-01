import 'dart:math' as math;

/// Supported 2D constant-curvature geometries.
enum GeometryKind {
  hyperbolic(
    id: 'hyperbolic',
    displayName: 'Hyperbolic',
    defaultHost: 'hyperbolic.gchouse.org',
  ),
  euclidean(
    id: 'euclidean',
    displayName: 'Euclidean',
    defaultHost: 'euclid.gchouse.org',
  ),
  spherical(
    id: 'spherical',
    displayName: 'Spherical',
    defaultHost: 'sphere.gchouse.org',
  );

  final String id;
  final String displayName;
  final String defaultHost;

  const GeometryKind({
    required this.id,
    required this.displayName,
    required this.defaultHost,
  });

  /// Default base URI for sharing links in this geometry.
  Uri get defaultBaseUri => Uri.https(defaultHost);

  /// Whether the geometry has a separate Möbius Move mode (hyperbolic only).
  bool get hasMobiusMove => this == GeometryKind.hyperbolic;

  /// Label for the primary viewport navigation tool.
  String get panZoomLabel =>
      this == GeometryKind.spherical ? '3D Rotate & Zoom' : 'Pan & Zoom';

  /// Whether the model has a back hemisphere rendered faintly.
  bool get hasBackHalf => this == GeometryKind.spherical;

  /// Whether rays are half great circles.
  bool get raysAreHalfGreatCircles => this == GeometryKind.spherical;

  /// Whether limiting parallels exist in this geometry.
  bool get supportsLimitingParallel => this == GeometryKind.hyperbolic;

  /// Whether two non-intersecting lines have a unique common perpendicular.
  bool get supportsCommonPerpendicular => this == GeometryKind.hyperbolic;

  /// Label for the first coordinate measurement tool.
  String get coordXLabel =>
      this == GeometryKind.spherical ? 'Latitude' : 'X Coordinate';

  /// Label for the second coordinate measurement tool.
  String get coordYLabel =>
      this == GeometryKind.spherical ? 'Longitude' : 'Y Coordinate';

  /// Parses a geometry identifier, defaulting to [hyperbolic].
  static GeometryKind fromString(String? raw) {
    if (raw == null) return GeometryKind.hyperbolic;
    switch (raw.trim().toLowerCase()) {
      case 'euclidean':
      case 'euclid':
        return GeometryKind.euclidean;
      case 'spherical':
      case 'sphere':
        return GeometryKind.spherical;
      case 'hyperbolic':
      default:
        return GeometryKind.hyperbolic;
    }
  }

  /// Resolves the initial geometry from a URL.
  ///
  /// Priority:
  /// 1. Explicit `?geometry=<kind>` query parameter (either in the main query
  ///    string or inside a hash-routed fragment like `/#/scene?geometry=sphere`).
  /// 2. Subdomain host (`sphere.gchouse.org`, `euclid.gchouse.org`).
  /// 3. Default [GeometryKind.hyperbolic].
  static GeometryKind fromUri(Uri uri) {
    final param = uri.queryParameters['geometry'];
    if (param != null && param.trim().isNotEmpty) {
      return fromString(param);
    }
    if (uri.fragment.isNotEmpty) {
      final fragUri = Uri.tryParse(uri.fragment);
      final fragParam = fragUri?.queryParameters['geometry'];
      if (fragParam != null && fragParam.trim().isNotEmpty) {
        return fromString(fragParam);
      }
    }
    final host = uri.host.toLowerCase();
    if (host.startsWith('sphere.')) {
      return GeometryKind.spherical;
    }
    if (host.startsWith('euclid.')) {
      return GeometryKind.euclidean;
    }
    return GeometryKind.hyperbolic;
  }
}

/// A point on the unit sphere $S^2 = \{(x, y, z) \in \mathbb{R}^3 : x^2+y^2+z^2 = 1\}$.
class SpherePoint {
  final double x;
  final double y;
  final double z;

  const SpherePoint(this.x, this.y, this.z);

  /// Creates a normalized point from arbitrary non-zero 3D coordinates.
  factory SpherePoint.normalized(double x, double y, double z) {
    final mag = math.sqrt(x * x + y * y + z * z);
    if (mag < 1e-15) {
      throw ArgumentError('Cannot normalize zero vector to SpherePoint');
    }
    return SpherePoint(x / mag, y / mag, z / mag);
  }

  /// Creates a point from latitude and longitude in radians.
  ///
  /// `latRad` is in $[-\pi/2, \pi/2]$ (0 at equator, $+\pi/2$ at north pole).
  /// `lonRad` is in $[-\pi, \pi]$ (0 at $(1, 0, 0)$).
  factory SpherePoint.fromLatLon(double latRad, double lonRad) {
    final cosLat = math.cos(latRad);
    return SpherePoint(
      cosLat * math.cos(lonRad),
      cosLat * math.sin(lonRad),
      math.sin(latRad),
    );
  }

  /// Returns `(latRad, lonRad)` in radians.
  (double latRad, double lonRad) toLatLon() {
    final clampedZ = z.clamp(-1.0, 1.0);
    return (math.asin(clampedZ), math.atan2(y, x));
  }

  double get normSquared => x * x + y * y + z * z;
  double get norm => math.sqrt(normSquared);

  SpherePoint get antipode => SpherePoint(-x, -y, -z);

  double dot(SpherePoint other) => x * other.x + y * other.y + z * other.z;

  SpherePoint cross(SpherePoint other) => SpherePoint(
    y * other.z - z * other.y,
    z * other.x - x * other.z,
    x * other.y - y * other.x,
  );

  /// Great-circle arc length to [other] in $[0, \pi]$.
  ///
  /// Uses `atan2(||u x v||, u · v)` for numerical accuracy near 0 and pi.
  double arcLength(SpherePoint other) {
    return math.atan2(cross(other).norm, dot(other));
  }

  /// Unit normal of the great circle passing through `this` and [other].
  ///
  /// Returns `null` if the points are identical or antipodal.
  SpherePoint? greatCircleNormal(SpherePoint other, {double eps = 1e-12}) {
    final c = cross(other);
    if (c.norm < eps) return null;
    return SpherePoint.normalized(c.x, c.y, c.z);
  }

  /// Intersects two distinct great circles defined by unit normals [n1] and [n2].
  ///
  /// Returns the two antipodal intersection points ordered so that the first
  /// point is closest to [viewer]. Returns `null` if the great circles coincide.
  static (SpherePoint, SpherePoint)? greatCircleIntersections(
    SpherePoint n1,
    SpherePoint n2, {
    SpherePoint viewer = const SpherePoint(0, 0, 1),
    double eps = 1e-12,
  }) {
    final dir = n1.cross(n2);
    if (dir.norm < eps) return null;
    final p1 = SpherePoint.normalized(dir.x, dir.y, dir.z);
    final p2 = p1.antipode;
    if (p1.dot(viewer) >= p2.dot(viewer)) {
      return (p1, p2);
    }
    return (p2, p1);
  }

  /// Midpoint along the shorter great-circle arc between `this` and [other].
  ///
  /// Returns `null` if the points are antipodal.
  SpherePoint? midpoint(SpherePoint other, {double eps = 1e-12}) {
    final sx = x + other.x;
    final sy = y + other.y;
    final sz = z + other.z;
    final mag = math.sqrt(sx * sx + sy * sy + sz * sz);
    if (mag < eps) return null;
    return SpherePoint(sx / mag, sy / mag, sz / mag);
  }

  /// Rotates around the X axis by [angleRad].
  SpherePoint rotateX(double angleRad) {
    final c = math.cos(angleRad);
    final s = math.sin(angleRad);
    return SpherePoint(x, c * y - s * z, s * y + c * z);
  }

  /// Rotates around the Y axis by [angleRad].
  SpherePoint rotateY(double angleRad) {
    final c = math.cos(angleRad);
    final s = math.sin(angleRad);
    return SpherePoint(c * x + s * z, y, -s * x + c * z);
  }

  /// Rotates around the Z axis by [angleRad].
  SpherePoint rotateZ(double angleRad) {
    final c = math.cos(angleRad);
    final s = math.sin(angleRad);
    return SpherePoint(c * x - s * y, s * x + c * y, z);
  }
}
