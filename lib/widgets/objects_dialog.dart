import 'package:flutter/material.dart';

import '../constraints/constraints.dart';
import '../edit.dart';
import '../l10n/l10n_extension.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import 'tap_to_edit.dart';

const _paletteNames = <String>[
  'Default',
  'Purple',
  'Blue',
  'Teal',
  'Cyan',
  'Green',
  'Orange',
  'Red',
  'Brown',
];

/// Opens a dialog listing all objects in the scene so users can inspect and
/// edit each object's name, color, visibility (hidden state), and lock state.
Future<void> showObjectsListDialog(BuildContext context, SceneView scene) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _ObjectsListDialog(scene: scene),
  );
}

class _ObjectsListDialog extends StatelessWidget {
  final SceneView scene;

  const _ObjectsListDialog({required this.scene});

  IconData _iconFor(SceneObject obj) {
    if (obj is PointObject) return Icons.lens;
    if (obj is LineObject) return Icons.linear_scale;
    if (obj is CircleObject) return Icons.radio_button_unchecked;
    if (obj is NumberObject) return Icons.straighten;
    return Icons.circle_outlined;
  }

  String _objName(ConstraintGraph graph, String id) {
    final obj = graph.getObject(id);
    if (obj != null && obj.name.isNotEmpty) return obj.name;
    return id;
  }

  String _describeCreation(
    SceneObject obj,
    Constraint? constraint,
    ConstraintGraph graph,
  ) {
    if (constraint == null) return 'Free ${obj.type.name}';
    if (constraint is FreePointConstraint) return 'Free point';
    if (constraint is PointOnLineConstraint) {
      return 'Point on ${_objName(graph, constraint.lineId)}';
    }
    if (constraint is PointOnCircleConstraint) {
      return 'Point on ${_objName(graph, constraint.circleId)}';
    }
    if (constraint is MidpointConstraint) {
      return 'Midpoint of ${_objName(graph, constraint.p1Id)} and '
          '${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is EquilateralPointConstraint) {
      return 'Equilateral vertex from ${_objName(graph, constraint.p1Id)} '
          'and ${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is SaccheriSummitConstraint) {
      return 'Saccheri summit vertex of ${_objName(graph, constraint.p1Id)} '
          'and ${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is LineThroughPointsConstraint) {
      final kind = obj is LineObject
          ? switch (obj.lineStyle) {
              LineStyle.segment => 'Segment',
              LineStyle.ray => 'Ray',
              LineStyle.fullLine => 'Line',
            }
          : 'Line';
      return '$kind through ${_objName(graph, constraint.p1Id)} and '
          '${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is AngleLineConstraint) {
      return 'Line through ${_objName(graph, constraint.pointId)} at angle '
          '${_objName(graph, constraint.angleNumberId)} from '
          '${_objName(graph, constraint.baseLineId)}';
    }
    if (constraint is PerpendicularLineConstraint) {
      return 'Perpendicular to ${_objName(graph, constraint.baseLineId)} '
          'through ${_objName(graph, constraint.pointId)}';
    }
    if (constraint is PerpendicularBisectorConstraint) {
      return 'Perpendicular bisector of ${_objName(graph, constraint.p1Id)} '
          'and ${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is AngleBisectorConstraint) {
      return 'Angle bisector of ${_objName(graph, constraint.p1Id)}-'
          '${_objName(graph, constraint.vertexId)}-'
          '${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is LimitingParallelConstraint) {
      return 'Limiting parallel to ${_objName(graph, constraint.baseLineId)} '
          'through ${_objName(graph, constraint.pointId)}';
    }
    if (constraint is CommonPerpendicularConstraint) {
      return 'Common perpendicular of ${_objName(graph, constraint.line1Id)} '
          'and ${_objName(graph, constraint.line2Id)}';
    }
    if (constraint is IntersectionConstraint) {
      final base =
          'Intersection of ${_objName(graph, constraint.obj1Id)} and '
          '${_objName(graph, constraint.obj2Id)}';
      return constraint.isUndefined ? '$base (undefined)' : base;
    }
    if (constraint is CircleCenterPointConstraint) {
      return 'Circle centered at ${_objName(graph, constraint.centerId)} '
          'through ${_objName(graph, constraint.pointOnCircleId)}';
    }
    if (constraint is CircleCenterRadiusConstraint) {
      return 'Circle centered at ${_objName(graph, constraint.centerId)} '
          'with radius ${_objName(graph, constraint.radiusNumberId)}';
    }
    if (constraint is CompassCircleConstraint) {
      return 'Compass circle at ${_objName(graph, constraint.centerId)} '
          'with radius d(${_objName(graph, constraint.p1Id)}, '
          '${_objName(graph, constraint.p2Id)})';
    }
    if (constraint is DistanceMeasurementConstraint) {
      return 'Distance from ${_objName(graph, constraint.p1Id)} to '
          '${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is AngleMeasurementConstraint) {
      return 'Angle ${_objName(graph, constraint.p1Id)}-'
          '${_objName(graph, constraint.vertexId)}-'
          '${_objName(graph, constraint.p2Id)}';
    }
    if (constraint is CoordinateMeasurementConstraint) {
      return '${constraint.coordinate.toUpperCase()} coordinate of '
          '${_objName(graph, constraint.pointId)}';
    }
    if (constraint is SumConstraint) {
      final parts = constraint.inputIds
          .map((id) => _objName(graph, id))
          .join(', ');
      return 'Sum of $parts';
    }
    return constraint.type;
  }

  void _changeObjectColor(SceneObject obj, int newColor) {
    final oldColor = obj.color;
    if (oldColor == newColor) return;
    obj.color = newColor;
    scene.undoManager.add(
      UndoCallback(
        'Change color of ${obj.name}',
        undoCallback: () {
          obj.color = oldColor;
          scene.requestRepaintScene();
        },
        redoCallback: () {
          obj.color = newColor;
          scene.requestRepaintScene();
        },
      ),
    );
    scene.fileManager.maybeChange();
    scene.requestRepaintScene();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.objectsTitle),
      content: SizedBox(
        width: 380,
        height: 400,
        child: AnimatedBuilder(
          animation: scene.repaintCounter,
          builder: (context, _) {
            final objects = scene.data.objects;
            if (objects.isEmpty) {
              return Center(child: Text(l10n.noObjectsInScene));
            }
            return ListView.separated(
              itemCount: objects.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final obj = objects[index];
                final isSelected = scene.selected == obj;
                final cid = obj.constraintId;
                final constraint = cid != null
                    ? scene.data.graph.constraints
                          .where((c) => c.id == cid)
                          .firstOrNull
                    : null;
                final isUndefinedIntersection =
                    constraint is IntersectionConstraint &&
                    constraint.isUndefined;
                final palette = SceneView.colorList.value;
                return Tooltip(
                  message: _describeCreation(obj, constraint, scene.data.graph),
                  child: ListTile(
                    dense: true,
                    selected: isSelected,
                    leading: PopupMenuButton<int>(
                      key: ValueKey('obj_list_color_${obj.id}'),
                      tooltip: 'Change color',
                      initialValue: obj.color,
                      onSelected: (newColor) =>
                          _changeObjectColor(obj, newColor),
                      itemBuilder: (ctx) => [
                        for (int i = 0; i < palette.length; i++)
                          PopupMenuItem<int>(
                            value: i,
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 16, color: palette[i]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    i < _paletteNames.length
                                        ? _paletteNames[i]
                                        : 'Color $i',
                                  ),
                                ),
                                if (obj.color == i)
                                  const Icon(Icons.check, size: 16),
                              ],
                            ),
                          ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          _iconFor(obj),
                          size: 16,
                          color: SceneView.colorForIndex(obj.color),
                        ),
                      ),
                    ),
                    title: TapToEditText(
                      'obj_list_${obj.id}',
                      obj.name.isEmpty ? l10n.unnamedObject : obj.name,
                      scene.undoManager,
                      (newName) => scene.renameObject(obj, newName),
                      key: ValueKey('obj_list_name_${obj.id}'),
                    ),
                    subtitle: Text(obj.type.name),
                    onTap: obj.visible ? () => scene.selectObject(obj) : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isUndefinedIntersection)
                          Tooltip(
                            message: context.l10n.undefinedIntersectionTooltip,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Icon(
                                Icons.link_off,
                                key: ValueKey('obj_list_undef_${obj.id}'),
                                size: 18,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                          ),
                        IconButton(
                          key: ValueKey('obj_list_vis_${obj.id}'),
                          icon: Icon(
                            obj.visible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            size: 20,
                          ),
                          tooltip: obj.visible
                              ? l10n.hideTooltip
                              : l10n.showTooltip,
                          onPressed: () =>
                              scene.setObjectVisible(obj, !obj.visible),
                        ),
                        IconButton(
                          key: ValueKey('obj_list_lock_${obj.id}'),
                          icon: Icon(
                            obj.locked ? Icons.lock : Icons.lock_open,
                            size: 20,
                            color: obj.locked
                                ? Theme.of(context).colorScheme.error
                                : null,
                          ),
                          tooltip: obj.locked
                              ? l10n.unlockTooltip
                              : l10n.lockTooltip,
                          onPressed: () =>
                              scene.setObjectLocked(obj, !obj.locked),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeTooltip),
        ),
      ],
    );
  }
}
