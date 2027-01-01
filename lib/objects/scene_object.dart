import 'package:flutter/material.dart';

/// Supported types of scene objects in hyperbolic geometry diagrams.
enum ObjectType {
  point('point', 'Point'),
  line('line', 'Line'),
  circle('circle', 'Circle'),
  number('number', 'Number');

  final String jsonKey;
  final String label;

  const ObjectType(this.jsonKey, this.label);

  static ObjectType fromJson(String key) {
    for (final t in values) {
      if (t.jsonKey == key) return t;
    }
    throw ArgumentError('Unknown ObjectType json key: $key');
  }
}

/// Abstract base class for all geometric and numeric objects in the scene.
abstract class SceneObject {
  final String id;
  String name;

  /// Palette index into `SceneView.colorList.value`.
  int color;
  bool visible;
  bool locked;

  /// ID of the constraint that generates or governs this object.
  /// Null if this object is not attached to any constraint.
  String? constraintId;

  /// Optional parametric position for curve labels:
  /// - Line/segment/ray: parameter `t` along `p1 -> p2` (may be `< 0` or `> 1`).
  /// - Circle: angle in radians around the center.
  /// Null means auto-place to minimize overlap.
  double? labelPos;

  /// Optional screen-space offset applied relative to the label anchor point.
  Offset? labelOffset;

  SceneObject({
    required this.id,
    required this.name,
    this.color = 0,
    this.visible = true,
    this.locked = false,
    this.constraintId,
    this.labelPos,
    this.labelOffset,
  });

  static final List<Color> _legacyDarkPalette = [
    Colors.black,
    Colors.purple.shade900,
    Colors.blue.shade900,
    Colors.teal.shade900,
    Colors.cyan.shade900,
    Colors.green.shade900,
    Colors.orange.shade900,
    Colors.red.shade900,
    Colors.brown.shade900,
  ];

  static final List<Color> _legacyLightPalette = [
    Colors.white,
    Colors.purple.shade300,
    Colors.blue.shade300,
    Colors.teal.shade300,
    Colors.cyan.shade300,
    Colors.green.shade300,
    Colors.orange.shade300,
    Colors.red.shade300,
    Colors.brown.shade300,
  ];

  /// Parses a JSON `color` field as a palette index.
  ///
  /// Legacy files that stored a 32-bit ARGB integer (e.g. `0xFF1E88E5`) are
  /// mapped to the nearest index in the standard palette.
  static int parseColorIndex(dynamic raw, {int defaultIndex = 0}) {
    if (raw is! num) return defaultIndex;
    final intVal = raw.toInt();
    if (intVal >= 0 && intVal < 256) return intVal;

    // Legacy 32-bit ARGB color -> nearest palette index.
    final int r = (intVal >> 16) & 0xFF;
    final int g = (intVal >> 8) & 0xFF;
    final int b = intVal & 0xFF;
    int bestIndex = defaultIndex;
    int bestDist = 1 << 30;
    for (int i = 0; i < _legacyDarkPalette.length; i++) {
      for (final candidate in [_legacyDarkPalette[i], _legacyLightPalette[i]]) {
        final int cr = (candidate.r * 255.0).round();
        final int cg = (candidate.g * 255.0).round();
        final int cb = (candidate.b * 255.0).round();
        final int dr = r - cr;
        final int dg = g - cg;
        final int db = b - cb;
        final int dist = dr * dr + dg * dg + db * db;
        if (dist < bestDist) {
          bestDist = dist;
          bestIndex = i;
        }
      }
    }
    return bestIndex;
  }

  ObjectType get type;

  /// Whether this object is an ancestor input that can be freely edited.
  bool get isFree => constraintId == null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.jsonKey,
    'name': name,
    'color': color,
    'visible': visible,
    'locked': locked,
    if (constraintId != null) 'constraintId': constraintId,
    if (labelPos != null) 'labelPos': labelPos,
    if (labelOffset != null)
      'labelOffset': {'dx': labelOffset!.dx, 'dy': labelOffset!.dy},
  };

  static Offset? parseLabelOffset(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final dx = (raw['dx'] as num?)?.toDouble();
      final dy = (raw['dy'] as num?)?.toDouble();
      if (dx != null && dy != null) return Offset(dx, dy);
    }
    return null;
  }

  void copyBasePropertiesFrom(SceneObject other) {
    name = other.name;
    color = other.color;
    visible = other.visible;
    locked = other.locked;
    constraintId = other.constraintId;
    labelPos = other.labelPos;
    labelOffset = other.labelOffset;
  }

  SceneObject clone();
}
