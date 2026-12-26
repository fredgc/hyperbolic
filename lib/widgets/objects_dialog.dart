import 'package:flutter/material.dart';

import '../l10n/l10n_extension.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import 'tap_to_edit.dart';

/// Opens a dialog listing all objects in the scene so users can inspect and
/// edit each object's name, visibility (hidden state), and lock state.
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
                return ListTile(
                  dense: true,
                  selected: isSelected,
                  leading: Icon(
                    _iconFor(obj),
                    size: 16,
                    color: SceneView.colorForIndex(obj.color),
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
                      IconButton(
                        key: ValueKey('obj_list_vis_${obj.id}'),
                        icon: Icon(
                          obj.visible ? Icons.visibility : Icons.visibility_off,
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
