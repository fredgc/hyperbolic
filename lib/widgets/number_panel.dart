import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show BrowserContextMenu;

import '../edit.dart';
import '../l10n/l10n_extension.dart';
import '../name.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import '../script/tutorial_controller.dart';
import '../tutorial_widget.dart';

/// Panel displaying the list of all Number objects with editable values,
/// units, lock toggles, and animated interactive sliders.
class NumberPanel extends StatefulWidget {
  final SceneView scene;

  const NumberPanel({super.key, required this.scene});

  @override
  State<NumberPanel> createState() => _NumberPanelState();
}

class _NumberPanelState extends State<NumberPanel> {
  final GlobalKey<PopupMenuButtonState<Object>> _measureMenuKey =
      GlobalKey<PopupMenuButtonState<Object>>();
  HyperbolicTool _lastMeasureTool = HyperbolicTool.freeNumber;

  String _shortUnit(NumberUnit unit) {
    switch (unit) {
      case NumberUnit.distance:
        return 'ρ';
      case NumberUnit.angleRadians:
        return 'rad';
      case NumberUnit.angleDegrees:
        return '°';
      case NumberUnit.coordinate:
        return '';
      case NumberUnit.scalar:
        return '';
    }
  }

  Widget _wrapMeasureHighlight(Widget child, {HyperbolicTool? specificTool}) {
    return ValueListenableBuilder<TutorialController?>(
      valueListenable: widget.scene.fileManager.activeTutorial,
      builder: (context, controller, _) {
        if (controller == null) return child;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final activeId = controller.currentHighlightId;
            final matches = specificTool != null
                ? activeId == 'tool.${specificTool.name}'
                : activeId != null &&
                      ToolGroup.measure.tools.any(
                        (t) => 'tool.${t.name}' == activeId,
                      );
            return TutorialHighlight(
              highlightId: specificTool != null
                  ? 'tool.${specificTool.name}'
                  : (matches && activeId != null ? activeId : 'tool.measure'),
              activeHighlightId: activeId,
              child: child,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.scene.repaintCounter,
        widget.scene.currentTool,
      ]),
      builder: (context, child) {
        final numbers = widget.scene.data.objects
            .whereType<NumberObject>()
            .where((n) => n.visible)
            .toList();
        final activeTool = widget.scene.currentTool.value;
        final isMeasureToolActive = ToolGroup.measure.tools.contains(
          activeTool,
        );
        if (isMeasureToolActive) {
          _lastMeasureTool = activeTool;
        }
        final isFreeNumberActive = activeTool == HyperbolicTool.freeNumber;
        final isReorderActive = activeTool == HyperbolicTool.reorderNumbers;

        return Container(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with Number Constructor menu
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor.withOpacity(0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 18.0,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6.0),
                    Expanded(
                      child: Text(
                        context.l10n.parametersTitle,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: isMeasureToolActive
                            ? Theme.of(
                                context,
                              ).colorScheme.primaryContainer.withOpacity(0.3)
                            : null,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color: isMeasureToolActive
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.5)
                              : Theme.of(context).dividerColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isMeasureToolActive)
                            InkWell(
                              borderRadius: BorderRadius.circular(6.0),
                              onTap: () => _measureMenuKey.currentState
                                  ?.showButtonMenu(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6.0,
                                  vertical: 4.0,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      activeTool.icon,
                                      size: 15.0,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      activeTool.localizedLabel(context.l10n),
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            IconButton(
                              icon: Icon(_lastMeasureTool.icon, size: 18.0),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 24.0,
                                minHeight: 28.0,
                              ),
                              style: IconButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              tooltip: _lastMeasureTool.localizedLabel(
                                context.l10n,
                              ),
                              onPressed: () => _onNumberConstructorSelected(
                                _lastMeasureTool,
                              ),
                            ),
                          _wrapMeasureHighlight(
                            KeyedSubtree(
                              key: const ValueKey('number_constructor_menu'),
                              child: PopupMenuButton<Object>(
                                key: _measureMenuKey,
                                icon: const Icon(
                                  Icons.arrow_drop_down,
                                  size: 16.0,
                                ),
                                tooltip: context.l10n.toolGroupOptionsTooltip(
                                  ToolGroup.measure.localizedLabel(
                                    context.l10n,
                                  ),
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 18.0,
                                  minHeight: 28.0,
                                ),
                                style: IconButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(18.0, 28.0),
                                ),
                                onSelected: _onNumberConstructorSelected,
                                itemBuilder: (context) => [
                                  for (final tool in ToolGroup.measure.tools)
                                    PopupMenuItem<Object>(
                                      value: tool,
                                      child: _wrapMeasureHighlight(
                                        Row(
                                          children: [
                                            Icon(
                                              tool.icon,
                                              size: 18.0,
                                              color: activeTool == tool
                                                  ? Theme.of(
                                                      context,
                                                    ).colorScheme.primary
                                                  : null,
                                            ),
                                            const SizedBox(width: 8.0),
                                            Text(
                                              tool.shortcutKey != null
                                                  ? '${tool.localizedLabel(context.l10n)} (${tool.shortcutKey})'
                                                  : tool.localizedLabel(
                                                      context.l10n,
                                                    ),
                                              style: TextStyle(
                                                fontWeight: activeTool == tool
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: activeTool == tool
                                                    ? Theme.of(
                                                        context,
                                                      ).colorScheme.primary
                                                    : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                        specificTool: tool,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable list
              Expanded(
                child: isReorderActive
                    ? (numbers.isEmpty
                          ? Center(
                              child: Text(
                                context.l10n.noParametersMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontSize: 12.0,
                                ),
                              ),
                            )
                          : ReorderableListView.builder(
                              buildDefaultDragHandles: false,
                              itemCount: numbers.length,
                              onReorder: widget.scene.reorderNumber,
                              itemBuilder: (context, index) {
                                final numObj = numbers[index];
                                final isSelected =
                                    widget.scene.selected == numObj;
                                return _buildNumberTile(
                                  numObj,
                                  isSelected,
                                  index: index,
                                  showDragHandle: true,
                                );
                              },
                            ))
                    : (numbers.isEmpty && !isFreeNumberActive)
                    ? Center(
                        child: Text(
                          context.l10n.noParametersMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontSize: 12.0,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount:
                            numbers.length + (isFreeNumberActive ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == numbers.length) {
                            return _buildAddFreeNumberButton();
                          }
                          final numObj = numbers[index];
                          final isSelected = widget.scene.selected == numObj;
                          return _buildNumberTile(numObj, isSelected);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAddFreeNumberButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: Tooltip(
        message: context.l10n.addFreeParameterTooltip,
        child: OutlinedButton.icon(
          key: const ValueKey('add_free_number_button'),
          onPressed: _addFreeNumber,
          icon: const Icon(Icons.add, size: 18.0),
          label: Text(context.l10n.addFreeParameterTooltip),
          style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
        ),
      ),
    );
  }

  Widget _buildNumberTile(
    NumberObject numObj,
    bool isSelected, {
    int? index,
    bool showDragHandle = false,
  }) {
    final isPickedForSum =
        widget.scene.currentTool.value == HyperbolicTool.sumNumbers &&
        widget.scene.creationSelectedIds.contains(numObj.id);
    final tile = Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      color: isPickedForSum
          ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.45)
          : null,
      elevation: (isSelected || isPickedForSum) ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(
          color: (isSelected || isPickedForSum)
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor.withOpacity(0.3),
          width: (isSelected || isPickedForSum) ? 1.5 : 1.0,
        ),
      ),
      child: MouseRegion(
        onEnter: (_) {
          if (kIsWeb) BrowserContextMenu.disableContextMenu();
        },
        onExit: (_) {
          if (kIsWeb) BrowserContextMenu.enableContextMenu();
        },
        child: InkWell(
          borderRadius: BorderRadius.circular(8.0),
          onTap: () {
            widget.scene.selectObject(numObj);
          },
          onSecondaryTap: () =>
              showNumberLimitsDialog(context, widget.scene, numObj),
          onLongPress: () =>
              showNumberLimitsDialog(context, widget.scene, numObj),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                if (showDragHandle && index != null)
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Icon(
                        Icons.drag_handle,
                        key: ValueKey('number_drag_handle_${numObj.id}'),
                        size: 18.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                // Selection check or Color dot
                if (isPickedForSum)
                  Icon(
                    Icons.check_circle,
                    size: 16.0,
                    color: Theme.of(context).colorScheme.primary,
                  )
                else
                  Container(
                    width: 10.0,
                    height: 10.0,
                    decoration: BoxDecoration(
                      color: SceneView.colorForIndex(numObj.color),
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(width: 8.0),

                // Name
                Expanded(
                  child: Text(
                    numObj.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Value display (with clickable rad/deg toggle for angles)
                if (numObj.isAngle)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        numObj.unit == NumberUnit.angleDegrees
                            ? numObj.displayValue.toStringAsFixed(2)
                            : numObj.displayValue.toStringAsFixed(3),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13.0,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 3.0),
                      ValueListenableBuilder<TutorialController?>(
                        valueListenable:
                            widget.scene.fileManager.activeTutorial,
                        builder: (context, controller, _) {
                          final unitBtn = Tooltip(
                            message: numObj.unit == NumberUnit.angleDegrees
                                ? context.l10n.switchToRadiansTooltip
                                : context.l10n.switchToDegreesTooltip,
                            child: InkWell(
                              key: ValueKey('number_unit_${numObj.id}'),
                              borderRadius: BorderRadius.circular(4.0),
                              onTap: () => widget.scene.setNumberUnit(
                                numObj,
                                numObj.unit == NumberUnit.angleDegrees
                                    ? NumberUnit.angleRadians
                                    : NumberUnit.angleDegrees,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.0,
                                  vertical: 1.0,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(4.0),
                                ),
                                child: Text(
                                  _shortUnit(numObj.unit),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          );
                          if (controller == null) return unitBtn;
                          return ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => TutorialHighlight(
                              highlightId: 'unit.${numObj.name}',
                              activeHighlightId: controller.currentHighlightId,
                              child: unitBtn,
                            ),
                          );
                        },
                      ),
                    ],
                  )
                else
                  Text(
                    _shortUnit(numObj.unit).isNotEmpty
                        ? '${numObj.displayValue.toStringAsFixed(3)} ${_shortUnit(numObj.unit)}'
                        : numObj.displayValue.toStringAsFixed(3),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.0,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                const SizedBox(width: 8.0),

                // Lock button
                Tooltip(
                  message: numObj.locked
                      ? context.l10n.unlockTooltip
                      : context.l10n.lockTooltip,
                  child: InkWell(
                    onTap: () {
                      final prev = numObj.locked;
                      widget.scene.undoManager.add(
                        UndoCallback(
                          '${!prev ? "Lock" : "Unlock"} ${numObj.name}',
                          undoCallback: () {
                            numObj.locked = prev;
                            widget.scene.requestRepaintScene();
                          },
                          redoCallback: () {
                            numObj.locked = !prev;
                            widget.scene.requestRepaintScene();
                          },
                        ),
                      );
                      widget.scene.fileManager.maybeChange();
                      widget.scene.requestRepaintScene();
                    },
                    child: Icon(
                      numObj.locked ? Icons.lock : Icons.lock_open,
                      size: 16.0,
                      color: numObj.locked
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 6.0),

                // Delete button
                Tooltip(
                  message: context.l10n.deleteParameterTooltip,
                  child: InkWell(
                    onTap: () {
                      final removedConstraints = widget
                          .scene
                          .data
                          .graph
                          .constraints
                          .where(
                            (c) =>
                                c.inputIds.contains(numObj.id) ||
                                c.outputIds.contains(numObj.id),
                          )
                          .toList();
                      if (widget.scene.selected == numObj) {
                        widget.scene.selected = null;
                      }
                      widget.scene.undoManager.add(
                        UndoCallback(
                          'Delete ${numObj.name}',
                          undoCallback: () {
                            widget.scene.data.graph.addObject(numObj);
                            for (final c in removedConstraints) {
                              widget.scene.data.graph.addConstraint(c);
                            }
                            widget.scene.data.graph.evaluateAll();
                            widget.scene.requestRepaintScene();
                          },
                          redoCallback: () {
                            widget.scene.data.graph.removeObject(numObj.id);
                            widget.scene.requestRepaintScene();
                          },
                        ),
                      );
                      widget.scene.fileManager.maybeChange();
                      widget.scene.requestRepaintScene();
                    },
                    child: Icon(
                      Icons.close,
                      size: 16.0,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ValueListenableBuilder<TutorialController?>(
      key: ValueKey('number_tile_${numObj.id}'),
      valueListenable: widget.scene.fileManager.activeTutorial,
      builder: (context, controller, _) {
        if (controller == null) return tile;
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return TutorialHighlight(
              highlightId: 'object.${numObj.name}',
              activeHighlightId: controller.currentHighlightId,
              child: tile,
            );
          },
        );
      },
    );
  }

  void _onNumberConstructorSelected(Object value) {
    if (value is HyperbolicTool) {
      final selectedObj = widget.scene.selected;
      if ((value == HyperbolicTool.measureCoordinateX ||
              value == HyperbolicTool.measureCoordinateY) &&
          selectedObj is PointObject) {
        final coord = value == HyperbolicTool.measureCoordinateY ? 'y' : 'x';
        widget.scene.createCoordinateMeasurement(selectedObj.id, coord);
        return;
      }
      widget.scene.currentTool.value = value;
      widget.scene.cancelActiveCreation();
      widget.scene.selected = null;
      widget.scene.updateDefaultNameForCurrentTool();
      widget.scene.requestRepaintScene();
    }
  }

  void _addFreeNumber() {
    final name = NameGuess.nextAvailableName(
      'r1',
      widget.scene.data.objects.map((o) => o.name),
    );
    final id = SceneView.nextObjectId('num');
    final numObj = NumberObject(
      id: id,
      name: name,
      value: 1.0,
      min: 0.0,
      max: 5.0,
      unit: NumberUnit.distance,
    );

    widget.scene.undoManager.add(
      UndoCallback(
        'Add Parameter $name',
        undoCallback: () {
          widget.scene.data.graph.removeObject(id);
          widget.scene.requestRepaintScene();
        },
        redoCallback: () {
          widget.scene.data.graph.addObject(numObj);
          widget.scene.selectObject(numObj);
          widget.scene.requestRepaintScene();
        },
      ),
    );
    widget.scene.fileManager.maybeChange();
    widget.scene.requestRepaintScene();
  }
}

/// Opens a dialog to edit the minimum and maximum slider limits of [numObj].
Future<void> showNumberLimitsDialog(
  BuildContext context,
  SceneView scene,
  NumberObject numObj, {
  bool focusMax = false,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _NumberLimitsDialog(scene: scene, numObj: numObj, focusMax: focusMax),
  );
}

class _NumberLimitsDialog extends StatefulWidget {
  final SceneView scene;
  final NumberObject numObj;
  final bool focusMax;

  const _NumberLimitsDialog({
    required this.scene,
    required this.numObj,
    required this.focusMax,
  });

  @override
  State<_NumberLimitsDialog> createState() => _NumberLimitsDialogState();
}

class _NumberLimitsDialogState extends State<_NumberLimitsDialog> {
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late NumberUnit _selectedUnit;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedUnit = widget.numObj.unit;
    _minController = TextEditingController(
      text: widget.numObj.displayMin.toString(),
    );
    _maxController = TextEditingController(
      text: widget.numObj.displayMax.toString(),
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _switchAngleUnit(NumberUnit nextUnit) {
    if (nextUnit == _selectedUnit) return;
    final curMin = double.tryParse(_minController.text.trim());
    final curMax = double.tryParse(_maxController.text.trim());
    final factor = nextUnit == NumberUnit.angleDegrees
        ? 180.0 / 3.141592653589793
        : 3.141592653589793 / 180.0;
    setState(() {
      _selectedUnit = nextUnit;
      if (curMin != null && curMin.isFinite) {
        _minController.text = (curMin * factor).toStringAsFixed(3);
      }
      if (curMax != null && curMax.isFinite) {
        _maxController.text = (curMax * factor).toStringAsFixed(3);
      }
    });
  }

  void _submit() {
    final parsedMin = double.tryParse(_minController.text.trim());
    final parsedMax = double.tryParse(_maxController.text.trim());
    if (parsedMin == null ||
        parsedMax == null ||
        !parsedMin.isFinite ||
        !parsedMax.isFinite ||
        parsedMin >= parsedMax) {
      setState(() {
        _errorText = context.l10n.limitsValidationError;
      });
      return;
    }

    final numObj = widget.numObj;
    final scene = widget.scene;
    if (numObj.isAngle && _selectedUnit != numObj.unit) {
      scene.setNumberUnit(numObj, _selectedUnit);
    }
    final newMin = numObj.fromDisplayValue(parsedMin);
    final newMax = numObj.fromDisplayValue(parsedMax);
    final oldMin = numObj.min;
    final oldMax = numObj.max;
    final oldVal = numObj.value;
    if ((oldMin - newMin).abs() > 1e-9 || (oldMax - newMax).abs() > 1e-9) {
      void applyLimits(double minV, double maxV, double? clampedVal) {
        numObj.min = minV;
        numObj.max = maxV;
        if (clampedVal != null) {
          numObj.value = clampedVal;
        }
        scene.data.graph.evaluateAll();
        scene.fileManager.maybeChange();
        scene.requestRepaintScene();
      }

      final double? newVal =
          (!numObj.locked &&
              numObj.constraintId == null &&
              (oldVal < newMin || oldVal > newMax))
          ? oldVal.clamp(newMin, newMax)
          : null;
      applyLimits(newMin, newMax, newVal);
      scene.undoManager.add(
        UndoCallback(
          'Limits ${numObj.name}',
          undoCallback: () => applyLimits(oldMin, oldMax, oldVal),
          redoCallback: () => applyLimits(newMin, newMax, newVal),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.limitsDialogTitle(widget.numObj.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('number_limit_min_field'),
            controller: _minController,
            autofocus: !widget.focusMax,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(labelText: l10n.minLabel),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8.0),
          TextField(
            key: const ValueKey('number_limit_max_field'),
            controller: _maxController,
            autofocus: widget.focusMax,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(labelText: l10n.maxLabel),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.numObj.isAngle) ...[
            const SizedBox(height: 12.0),
            Row(
              children: [
                Text(l10n.displayUnitLabel),
                const SizedBox(width: 8.0),
                ChoiceChip(
                  key: const ValueKey('number_unit_rad_chip'),
                  label: Text(l10n.unitRad),
                  selected: _selectedUnit == NumberUnit.angleRadians,
                  onSelected: (_) => _switchAngleUnit(NumberUnit.angleRadians),
                ),
                const SizedBox(width: 6.0),
                ChoiceChip(
                  key: const ValueKey('number_unit_deg_chip'),
                  label: Text(l10n.unitDeg),
                  selected: _selectedUnit == NumberUnit.angleDegrees,
                  onSelected: (_) => _switchAngleUnit(NumberUnit.angleDegrees),
                ),
              ],
            ),
          ],
          if (_errorText != null) ...[
            const SizedBox(height: 8.0),
            Text(
              _errorText!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12.0,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const ValueKey('number_limit_save_btn'),
          onPressed: _submit,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
