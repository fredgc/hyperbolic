import 'package:flutter/material.dart';

import '../l10n/l10n_extension.dart';
import '../objects/objects.dart';
import '../script.dart';

/// User choice for handling an existing scene before starting a recording.
enum StartRecordingSceneAction { stash, save, discard, cancel }

/// Prompts the user how to handle the current non-empty scene before clearing
/// the canvas for a new recording session.
Future<StartRecordingSceneAction> showStartRecordingSceneDialog(
  BuildContext context, {
  required bool isUnsaved,
}) async {
  final choice = await showDialog<StartRecordingSceneAction>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final l10n = ctx.l10n;
      return AlertDialog(
        key: const ValueKey('recorder-scene-prompt'),
        title: Text(l10n.startRecordingBlankTitle),
        content: Text(
          isUnsaved
              ? l10n.startRecordingUnsavedMessage
              : l10n.startRecordingSavedMessage,
        ),
        actions: [
          TextButton(
            key: const ValueKey('recorder-scene-cancel'),
            onPressed: () =>
                Navigator.of(ctx).pop(StartRecordingSceneAction.cancel),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('recorder-scene-discard'),
            onPressed: () =>
                Navigator.of(ctx).pop(StartRecordingSceneAction.discard),
            child: Text(isUnsaved ? l10n.discard : l10n.clearAction),
          ),
          if (isUnsaved)
            TextButton(
              key: const ValueKey('recorder-scene-save'),
              onPressed: () =>
                  Navigator.of(ctx).pop(StartRecordingSceneAction.save),
              child: Text(l10n.save),
            ),
          FilledButton(
            key: const ValueKey('recorder-scene-stash'),
            onPressed: () =>
                Navigator.of(ctx).pop(StartRecordingSceneAction.stash),
            child: Text(l10n.stashAction),
          ),
        ],
      );
    },
  );
  return choice ?? StartRecordingSceneAction.cancel;
}

/// Floating overlay card shown during live macro/tutorial recording.
class MacroRecorderCard extends StatelessWidget {
  final MacroRecorderController controller;
  final VoidCallback onCancel;
  final VoidCallback onFinish;

  const MacroRecorderCard({
    required this.controller,
    required this.onCancel,
    required this.onFinish,
    super.key,
  });

  String _kindLabel(AppLocalizations l10n, SceneObject obj) {
    if (obj is PointObject) return l10n.objectKindPoint;
    if (obj is LineObject) return obj.lineStyle.name;
    if (obj is CircleObject) return l10n.objectKindCircle;
    if (obj is NumberObject) return l10n.objectKindNumber;
    return l10n.objectKindObject;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final isInputs = controller.phase == RecorderPhase.inputs;
        final step = controller.currentStep;

        return Material(
          key: const ValueKey('macro-recorder-card'),
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          color: scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.fiber_manual_record,
                      size: 14,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isInputs
                            ? l10n.recordCreateInputsTitle
                            : l10n.recordingStepTitle(controller.steps.length),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('recorder-close-btn'),
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: l10n.cancelRecordingTooltip,
                      visualDensity: VisualDensity.compact,
                      onPressed: onCancel,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (isInputs) ...[
                  Text(
                    l10n.recordInputsInstructions,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  if (controller.currentInputObjects.isEmpty)
                    Text(
                      l10n.noInputObjectsYet,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final obj in controller.currentInputObjects)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  '${obj.name} (${_kindLabel(l10n, obj)})',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ] else ...[
                  Text(
                    l10n.recordStepsInstructions,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  if (controller.steps.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Text(
                        l10n.previousStepsRecorded(controller.steps.length - 1),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (step == null || step.actions.isEmpty)
                    Text(
                      l10n.noActionsInStepYet,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: step.actions.length,
                        itemBuilder: (ctx, i) {
                          final a = step.actions[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1.5),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 14,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    a.summary,
                                    style: theme.textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    TextButton(
                      key: const ValueKey('recorder-cancel-btn'),
                      onPressed: onCancel,
                      child: Text(l10n.cancel),
                    ),
                    if (isInputs)
                      FilledButton.icon(
                        key: const ValueKey('recorder-start-steps-btn'),
                        onPressed: controller.beginRecordingSteps,
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: Text(l10n.startStepsButton),
                      )
                    else ...[
                      OutlinedButton.icon(
                        key: const ValueKey('recorder-next-step-btn'),
                        onPressed: controller.canAdvanceStep
                            ? controller.nextStep
                            : null,
                        icon: const Icon(Icons.skip_next, size: 18),
                        label: Text(l10n.nextStepButton),
                      ),
                      FilledButton.icon(
                        key: const ValueKey('recorder-finish-btn'),
                        onPressed: controller.totalRecordedActions > 0
                            ? onFinish
                            : null,
                        icon: const Icon(Icons.stop, size: 18),
                        label: Text(l10n.tutorialFinish),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Result returned from [RecordOutputPickerDialog].
class RecordOutputPickerResult {
  final String title;
  final String description;
  final List<String> outputIds;

  const RecordOutputPickerResult({
    required this.title,
    required this.description,
    required this.outputIds,
  });
}

/// Quick output picker shown when finishing a macro/tutorial recording.
class RecordOutputPickerDialog extends StatefulWidget {
  final MacroRecorderController controller;

  const RecordOutputPickerDialog({required this.controller, super.key});

  @override
  State<RecordOutputPickerDialog> createState() =>
      _RecordOutputPickerDialogState();
}

class _RecordOutputPickerDialogState extends State<RecordOutputPickerDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final Set<String> _selectedOutputIds;

  bool _titleInitialized = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descController = TextEditingController();
    _selectedOutputIds = widget.controller.defaultOutputIds.toSet();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_titleInitialized) {
      _titleController.text = context.l10n.defaultCustomConstructionTitle;
      _titleInitialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  IconData _iconFor(SceneObject obj) {
    if (obj is PointObject) return Icons.fiber_manual_record;
    if (obj is LineObject) return Icons.show_chart;
    if (obj is CircleObject) return Icons.circle_outlined;
    if (obj is NumberObject) return Icons.numbers;
    return Icons.category_outlined;
  }

  String _kindLabel(AppLocalizations l10n, SceneObject obj) {
    if (obj is PointObject) return l10n.objectKindPoint;
    if (obj is LineObject) return obj.lineStyle.name;
    if (obj is CircleObject) return l10n.objectKindCircle;
    if (obj is NumberObject) return l10n.objectKindNumber;
    return l10n.objectKindObject;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final candidates = widget.controller.derivedCandidateOutputs;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AlertDialog(
      key: const ValueKey('recorder-output-picker'),
      title: Text(l10n.finishRecordingTitle),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('recorder-output-title'),
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.titleLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('recorder-output-desc'),
              controller: _descController,
              decoration: InputDecoration(
                labelText: l10n.descriptionOptionalLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.macroOutputsHeading(_selectedOutputIds.length),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.macroOutputsHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: candidates.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          l10n.noDerivedOutputsMessage,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final obj in candidates)
                            CheckboxListTile(
                              key: ValueKey('recorder-output-${obj.id}'),
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: _selectedOutputIds.contains(obj.id),
                              secondary: Icon(_iconFor(obj), size: 16),
                              title: Text(
                                obj.visible
                                    ? obj.name
                                    : l10n.objectHiddenSuffix(obj.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                _kindLabel(l10n, obj),
                                style: const TextStyle(fontSize: 11),
                              ),
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedOutputIds.add(obj.id);
                                  } else {
                                    _selectedOutputIds.remove(obj.id);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('recorder-output-back-btn'),
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.keepRecordingButton),
        ),
        FilledButton(
          key: const ValueKey('recorder-output-confirm-btn'),
          onPressed: () {
            final orderedOutputs = [
              for (final obj in candidates)
                if (_selectedOutputIds.contains(obj.id)) obj.id,
            ];
            Navigator.of(context).pop(
              RecordOutputPickerResult(
                title: _titleController.text.trim(),
                description: _descController.text.trim(),
                outputIds: orderedOutputs,
              ),
            );
          },
          child: Text(l10n.editScriptButton),
        ),
      ],
    );
  }
}
