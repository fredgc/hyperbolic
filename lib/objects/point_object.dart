import '../geometry.dart';
import '../geometry_engine.dart';
import '../transform.dart';
import 'scene_object.dart';

/// A point in the active geometry:
/// - Hyperbolic: Poincaré disk coordinate `point` (`|z| < 1`).
/// - Euclidean: Cartesian plane coordinate `point` `(x, y)`.
/// - Spherical: native unit-sphere coordinate `spherePoint` `(x, y, z)` in S^2.
class PointObject extends SceneObject {
  HyperbolicPoint point;
  SpherePoint? spherePoint;

  PointObject({
    required super.id,
    required super.name,
    this.point = const HyperbolicPoint.origin(),
    this.spherePoint,
    super.color = 2,
    super.visible = true,
    super.locked = false,
    super.constraintId,
    super.labelPos,
    super.labelOffset,
  });

  /// Returns the native 3D sphere point if set, or converts from `point`.
  SpherePoint get effectiveSpherePoint =>
      spherePoint ?? SphericalGeometry.fromDiskCoords(point.x, point.y);

  /// Updates the native 3D sphere point and keeps `point` synchronized as a
  /// fallback stereographic projection.
  void setSpherePoint(SpherePoint sp) {
    spherePoint = sp;
    point = SphericalGeometry.toDiskCoords(sp);
  }

  @override
  ObjectType get type => ObjectType.point;

  @override
  Map<String, dynamic> toJson() {
    final map = super.toJson();
    final sp = spherePoint;
    if (sp != null) {
      map['point'] = <String, dynamic>{'x': sp.x, 'y': sp.y, 'z': sp.z};
    } else {
      map['point'] = point.toJson();
    }
    return map;
  }

  factory PointObject.fromJson(Map<String, dynamic> json) {
    HyperbolicPoint pt = const HyperbolicPoint.origin();
    SpherePoint? sp;
    final rawPt = json['point'];
    if (rawPt is Map<String, dynamic>) {
      if (rawPt['z'] is num) {
        final x = (rawPt['x'] as num?)?.toDouble() ?? 0.0;
        final y = (rawPt['y'] as num?)?.toDouble() ?? 0.0;
        final z = (rawPt['z'] as num).toDouble();
        sp = SpherePoint.normalized(x, y, z);
        pt = SphericalGeometry.toDiskCoords(sp);
      } else {
        pt = HyperbolicPoint.fromJson(rawPt);
      }
    }
    return PointObject(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'P',
      point: pt,
      spherePoint: sp,
      color: SceneObject.parseColorIndex(json['color'], defaultIndex: 2),
      visible: json['visible'] as bool? ?? true,
      locked: json['locked'] as bool? ?? false,
      constraintId: json['constraintId'] as String?,
      labelPos: (json['labelPos'] as num?)?.toDouble(),
      labelOffset: SceneObject.parseLabelOffset(json['labelOffset']),
    );
  }

  @override
  PointObject clone() {
    return PointObject(
      id: id,
      name: name,
      point: point,
      spherePoint: spherePoint,
      color: color,
      visible: visible,
      locked: locked,
      constraintId: constraintId,
      labelPos: labelPos,
      labelOffset: labelOffset,
    );
  }

  @override
  String toString() => spherePoint != null
      ? 'PointObject($name: $spherePoint, locked: $locked)'
      : 'PointObject($name: $point, locked: $locked)';
}
