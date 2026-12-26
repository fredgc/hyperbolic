import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../drive.dart';
import '../file_holder.dart';
import '../file_manager.dart';
import '../help.dart';
import '../l10n/l10n_extension.dart';
import '../local_macro.dart';
import '../scene/scene_view.dart';
import '../script.dart';
import '../settings.dart';
import '../upload.dart';

/// Manager and script editor dialog for active construction macros and
/// tutorials.
///
/// Displays the list of active built-in and user/loaded macros alongside a
/// script editor and unified Load / Save / Save As choosers (Recent & File &
/// Clipboard with Copy as URL, Local Data, Google Drive, Built-in Tutorials &
/// Macros) matching the drawing file workflow.
class MacroEditorDialog extends StatefulWidget {
  final FileManager fileManager;
  final Settings settings;
  final SceneView sceneView;
  final MacroDefinition? initialMacro;
  final VoidCallback? onStartRecording;

  const MacroEditorDialog({
    required this.fileManager,
    required this.settings,
    required this.sceneView,
    this.initialMacro,
    this.onStartRecording,
    super.key,
  });

  @override
  State<MacroEditorDialog> createState() => _MacroEditorDialogState();
}

class _MacroEditorDialogState extends State<MacroEditorDialog> {
  late final TextEditingController _controller;
  String? _selectedMacroId;
  bool _selectedIsBuiltIn = false;
  String? _driveFileId;
  String? _localFileId;
  FileHolder? _currentHolder;
  bool _dirty = false;
  List<String> _errors = const [];
  List<String> _warnings = const [];
  bool _warningsInitialized = false;
  String? _statusMessage;

  List<MacroDefinition> get _availableMacros => [
    ...widget.settings.builtInMacros,
    ...widget.settings.userMacros,
  ];

  List<String> _missingMacrosForSource(String source) {
    final available = _availableMacros;
    final missing = <String>{};
    missing.addAll(
      MacroDefinition.fromMarkdown(source).missingMacros(available),
    );
    missing.addAll(Tutorial.fromMarkdown(source).missingMacros(available));
    return missing.toList();
  }

  List<String> _warningsForSource(String source) {
    final missing = _missingMacrosForSource(source);
    if (missing.isEmpty) return const [];
    final l10n = mounted
        ? context.l10n
        : lookupAppLocalizations(const Locale('en'));
    return [l10n.macroWarningMissing(missing.join(', '))];
  }

  @override
  void initState() {
    super.initState();
    final initial =
        widget.initialMacro ??
        (widget.settings.userMacros.isNotEmpty
            ? widget.settings.userMacros.first
            : null);
    _selectedMacroId = initial?.id;
    _selectedIsBuiltIn = initial?.isBuiltIn ?? false;
    _driveFileId = initial?.driveFileId;
    _localFileId = initial?.localFileId;
    _currentHolder = _holderForIds(
      driveFileId: _driveFileId,
      localFileId: _localFileId,
      title: initial?.name,
    );
    _controller = TextEditingController(
      text: initial?.source ?? MacroDefinition.defaultTemplate,
    );
    _controller.addListener(_onTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_warningsInitialized) {
      _warnings = _warningsForSource(_controller.text);
      _warningsInitialized = true;
    }
  }

  void _onTextChanged() {
    if (!_dirty) {
      _dirty = true;
    }
  }

  FileHolder? _holderForIds({
    String? driveFileId,
    String? localFileId,
    String? title,
  }) {
    if (driveFileId != null && driveFileId.isNotEmpty) {
      return DriveHolder(
        driveFileId,
        kind: FileKind.tutorial,
        mimeType: MyDriveAccess.scriptMimeType,
      )..title = title ?? 'Custom Script';
    }
    if (localFileId != null && localFileId.isNotEmpty) {
      return LocalMacroHolder(localFileId)..title = title ?? 'Custom Script';
    }
    return null;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  String _extractScriptTitle(String source) {
    for (final rawLine in source.split('\n')) {
      final line = rawLine.trim();
      if (line.startsWith('# ')) {
        final title = line.substring(2).trim();
        if (title.isNotEmpty) return title;
      }
    }
    return 'Custom Script';
  }

  MacroDefinition? _parseAndValidate({bool preserveBuiltInId = false}) {
    final targetId = (_selectedIsBuiltIn && !preserveBuiltInId)
        ? null
        : _selectedMacroId;
    final macro = MacroDefinition.fromMarkdown(
      _controller.text,
      id: targetId,
      driveFileId: _driveFileId,
      localFileId: _localFileId,
    );
    final errors = macro.validate();
    setState(() {
      _errors = errors;
      _statusMessage = null;
    });
    if (errors.isNotEmpty) return null;
    return macro;
  }

  void _selectMacro(MacroDefinition? macro) {
    if (macro == null) {
      setState(() {
        _selectedMacroId = null;
        _selectedIsBuiltIn = false;
        _driveFileId = null;
        _localFileId = null;
        _currentHolder = null;
        _controller.text = MacroDefinition.defaultTemplate;
        _dirty = false;
        _errors = const [];
        _warnings = const [];
        _statusMessage = null;
      });
      return;
    }
    setState(() {
      _selectedMacroId = macro.id;
      _selectedIsBuiltIn = macro.isBuiltIn;
      _driveFileId = macro.driveFileId;
      _localFileId = macro.localFileId;
      _currentHolder = _holderForIds(
        driveFileId: macro.driveFileId,
        localFileId: macro.localFileId,
        title: macro.name,
      );
      _controller.text = macro.source;
      _dirty = false;
      _errors = const [];
      _warnings = _warningsForSource(macro.source);
      _statusMessage = null;
    });
  }

  Future<void> _saveToList({bool activateTool = false}) async {
    final l10n = context.l10n;
    final macro = _parseAndValidate();
    if (macro == null) return;
    final missing = macro.missingMacros(_availableMacros);
    if (activateTool && missing.isNotEmpty) {
      setState(() {
        _errors = [
          l10n.macroErrorMissingForRun(macro.name, missing.join(', ')),
        ];
        _warnings = const [];
        _statusMessage = null;
      });
      return;
    }
    await widget.settings.saveUserMacro(macro);
    setState(() {
      _selectedMacroId = macro.id;
      _selectedIsBuiltIn = false;
      _driveFileId = macro.driveFileId;
      _localFileId = macro.localFileId;
      _warnings = _warningsForSource(macro.source);
      _statusMessage = l10n.macroSavedStatus(macro.name);
    });
    if (activateTool) {
      widget.sceneView.selectMacro(macro);
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  void _runAsTutorial() {
    final l10n = context.l10n;
    final source = _controller.text;
    if (source.trim().isEmpty) {
      setState(() {
        _errors = [l10n.macroErrorEmptyScript];
        _statusMessage = null;
      });
      return;
    }
    final tutorial = Tutorial.fromMarkdown(source);
    if (tutorial.steps.isEmpty) {
      setState(() {
        _errors = [l10n.macroErrorNoTutorialSteps];
        _statusMessage = null;
      });
      return;
    }
    final missing = tutorial.missingMacros(_availableMacros);
    if (missing.isNotEmpty) {
      setState(() {
        _errors = [
          l10n.tutorialErrorMissingForRun(tutorial.title, missing.join(', ')),
        ];
        _warnings = const [];
        _statusMessage = null;
      });
      return;
    }
    setState(() {
      _errors = const [];
      _warnings = const [];
      _statusMessage = null;
    });
    widget.fileManager.startTutorial(tutorial);
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _removeMacro(MacroDefinition macro) async {
    final l10n = context.l10n;
    if (macro.isBuiltIn) return;
    await widget.settings.removeUserMacro(macro.id);
    if (widget.sceneView.activeMacro?.id == macro.id) {
      widget.sceneView.clearActiveMacro();
    }
    if (_selectedMacroId == macro.id) {
      _selectMacro(
        widget.settings.userMacros.isNotEmpty
            ? widget.settings.userMacros.first
            : null,
      );
    }
    setState(() {
      _statusMessage = l10n.macroRemovedStatus(macro.name);
    });
  }

  /// Opens the tabbed Load chooser (Recent, Local Data, Google Drive, Built-in)
  /// and loads the selected macro or tutorial into the editor.
  Future<void> _loadScript() async {
    final l10n = context.l10n;
    final chooser = MacroFileChooser(context, widget.fileManager, load: true);
    final FileHolder? picked = await chooser.choose();
    if (picked == null) return;

    try {
      final source = await picked.loadData(widget.fileManager);
      if (source.trim().isEmpty) {
        setState(() {
          _errors = [l10n.macroErrorLoadedEmpty];
        });
        return;
      }

      if (!picked.skipRecent) {
        await widget.fileManager.recentMacros.add(picked);
      }

      final title = _extractScriptTitle(source);
      final isBuiltInSource = picked is AssetHolder || picked is ScriptHolder;
      final macro = MacroDefinition.fromMarkdown(
        source,
        driveFileId: picked is DriveHolder ? picked.id : null,
        localFileId: picked is LocalMacroHolder ? picked.id : null,
      );
      final macroErrors = macro.validate();
      final tutorial = Tutorial.fromMarkdown(source);
      final isTutorialOnly = macro.steps.isEmpty && tutorial.steps.isNotEmpty;

      if (macroErrors.isEmpty && !isBuiltInSource) {
        await widget.settings.saveUserMacro(macro);
      }

      setState(() {
        if (macroErrors.isEmpty && !isBuiltInSource) {
          _selectedMacroId = macro.id;
          _selectedIsBuiltIn = false;
        } else {
          _selectedMacroId = null;
          _selectedIsBuiltIn = isBuiltInSource;
        }
        _driveFileId = picked is DriveHolder ? picked.id : null;
        _localFileId = picked is LocalMacroHolder ? picked.id : null;
        _currentHolder = (picked is LocalMacroHolder || picked is DriveHolder)
            ? picked
            : null;
        _controller.text = source;
        _dirty = false;
        _warnings = _warningsForSource(source);
        if (isTutorialOnly) {
          _errors = const [];
          _statusMessage = l10n.macroStatusLoadedTutorial(title);
        } else if (macroErrors.isEmpty) {
          _errors = const [];
          _statusMessage = isBuiltInSource
              ? l10n.macroStatusLoadedBuiltIn(macro.name)
              : l10n.macroStatusLoadedCustom(macro.name);
        } else {
          _errors = macroErrors;
          _statusMessage = l10n.macroStatusLoadedWithErrors;
        }
      });
    } catch (e) {
      setState(() {
        _errors = [l10n.macroErrorLoadFailed('$e')];
      });
    }
  }

  /// Saves to the currently linked Local Data or Google Drive file if one
  /// exists; otherwise opens [MacroFileChooser] via [_saveScriptAs].
  Future<void> _saveScript() async {
    final holder = _currentHolder;
    if (holder == null ||
        (holder is! LocalMacroHolder && holder is! DriveHolder)) {
      await _saveScriptAs();
      return;
    }
    await _saveToHolder(holder);
  }

  /// Opens the tabbed Save As chooser (Recent / File & Clipboard + URL, Local
  /// Data, Google Drive) and persists the current macro or tutorial script.
  Future<void> _saveScriptAs() async {
    final l10n = context.l10n;
    final source = _controller.text;
    if (source.trim().isEmpty) {
      setState(() {
        _errors = [l10n.macroErrorSaveEmpty];
        _statusMessage = null;
      });
      return;
    }
    final title = _extractScriptTitle(source);
    final chooser = MacroFileChooser(
      context,
      widget.fileManager,
      load: false,
      defaultName: title,
    );
    final FileHolder? picked = await chooser.choose();
    if (picked == null) return;

    await _saveToHolder(picked);
  }

  Future<void> _saveToHolder(FileHolder picked) async {
    final l10n = context.l10n;
    final source = _controller.text;
    final title = _extractScriptTitle(source);
    final targetId = _selectedIsBuiltIn ? null : _selectedMacroId;
    final macro = MacroDefinition.fromMarkdown(
      source,
      id: targetId,
      driveFileId: _driveFileId,
      localFileId: _localFileId,
    );
    final isValidMacro = macro.validate().isEmpty;

    try {
      picked.kind = FileKind.tutorial;
      if (picked is DriveHolder) {
        picked.mimeType = MyDriveAccess.scriptMimeType;
        picked.title = MyDriveAccess.ensureScriptFilename(title);
      } else if (picked is LocalMacroHolder) {
        picked.title = title;
      } else if (picked is UploadHolder) {
        picked.title = title;
      } else if (picked is ClipboardHolder) {
        picked.title = title;
      }

      picked.wasCancelled = false;
      final ok = await picked.saveData(source, widget.fileManager);
      if (!ok) {
        if (picked.wasCancelled) return;
        setState(() {
          _errors = [l10n.macroErrorSaveFailed];
        });
        return;
      }

      if (!picked.skipRecent) {
        await widget.fileManager.recentMacros.add(picked);
      }

      final newDriveId = picked is DriveHolder ? picked.id : _driveFileId;
      final newLocalId = picked is LocalMacroHolder ? picked.id : _localFileId;

      if (isValidMacro) {
        final updated = macro.copyWith(
          driveFileId: newDriveId,
          localFileId: newLocalId,
        );
        await widget.settings.saveUserMacro(updated);
        _selectedMacroId = updated.id;
        _selectedIsBuiltIn = false;
      }

      setState(() {
        _errors = const [];
        _driveFileId = newDriveId;
        _localFileId = newLocalId;
        if (picked is LocalMacroHolder || picked is DriveHolder) {
          _currentHolder = picked;
        }
        _dirty = false;
        if (picked is ClipboardHolder) {
          _statusMessage = picked.makeUrl
              ? l10n.macroStatusCopiedUrl(title)
              : l10n.macroStatusCopiedClipboard(title);
        } else if (picked is LocalMacroHolder) {
          _statusMessage = l10n.macroStatusSavedLocal(title);
        } else if (picked is DriveHolder) {
          _statusMessage = l10n.macroStatusSavedDrive(picked.title);
        } else {
          _statusMessage = l10n.macroStatusSavedGeneric(
            picked.userDescription(),
          );
        }
      });
    } catch (e) {
      setState(() {
        _errors = [l10n.macroErrorSaveFailedDetail('$e')];
      });
    }
  }

  /// Copies a shareable URL for the current script (Drive link if saved to
  /// Drive and unmodified, otherwise an inline `?script=` link).
  Future<void> _copyShareUrl() async {
    final l10n = context.l10n;
    final source = _controller.text;
    if (source.trim().isEmpty) {
      setState(() {
        _errors = [l10n.macroErrorShareEmpty];
        _statusMessage = null;
      });
      return;
    }
    final title = _extractScriptTitle(source);
    final Uri uri =
        (_driveFileId != null && _driveFileId!.isNotEmpty && !_dirty)
        ? ClipboardHolder.buildDriveUrl(_driveFileId!)
        : ClipboardHolder.buildScriptUrl(source);
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (!mounted) return;
    setState(() {
      _errors = const [];
      _statusMessage = l10n.macroStatusCopiedShareLink(title);
    });
  }

  void _startRecordingFromDialog() {
    final callback = widget.onStartRecording;
    if (callback == null) return;
    Navigator.of(context).pop(false);
    callback();
  }

  Widget _buildMacroListPane(BuildContext context) {
    final l10n = context.l10n;
    final builtIns = widget.settings.builtInMacros;
    final customs = widget.settings.userMacros;
    final scheme = Theme.of(context).colorScheme;

    Widget buildRow(MacroDefinition macro) {
      final isSelected = _selectedMacroId == macro.id;
      final isActive = widget.settings.isMacroActive(macro.id);
      return ListTile(
        key: ValueKey('macro-list-item-${macro.id}'),
        dense: true,
        selected: isSelected,
        selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.only(left: 4, right: 4),
        leading: Semantics(
          label: macro.name,
          child: Checkbox(
            key: ValueKey('macro-active-${macro.id}'),
            value: isActive,
            visualDensity: VisualDensity.compact,
            onChanged: (val) async {
              if (val == null) return;
              await widget.settings.setMacroActive(macro.id, val);
              if (!val && widget.sceneView.activeMacro?.id == macro.id) {
                widget.sceneView.clearActiveMacro();
              }
              if (mounted) setState(() {});
            },
          ),
        ),
        title: Text(
          macro.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: macro.isBuiltIn
            ? Text(
                l10n.builtInLabel,
                style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
              )
            : IconButton(
                key: ValueKey('macro-remove-${macro.id}'),
                icon: const Icon(Icons.delete_outline, size: 16),
                tooltip: l10n.removeMacroTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: () => _removeMacro(macro),
              ),
        onTap: () => _selectMacro(macro),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.activeMacrosHeading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: const ValueKey('macro-new-btn'),
                  icon: const Icon(Icons.add, size: 18),
                  tooltip: l10n.newMacroTooltip,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _selectMacro(null),
                ),
                IconButton(
                  key: const ValueKey('macro-load-btn'),
                  icon: const Icon(Icons.folder_open_outlined, size: 18),
                  tooltip: l10n.loadScriptTooltip,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: _loadScript,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              children: [
                if (customs.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                    child: Text(
                      l10n.loadedAndCustomHeading,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final m in customs) buildRow(m),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                  child: Text(
                    l10n.builtInLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final m in builtIns) buildRow(m),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorPane(
    BuildContext context, {
    bool compactVertical = false,
  }) {
    final editorField = TextField(
      key: const ValueKey('macro-script-field'),
      controller: _controller,
      maxLines: compactVertical ? 8 : null,
      minLines: compactVertical ? 5 : null,
      expands: !compactVertical,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: TextInputType.multiline,
      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText:
            '# Macro Name\n\n> input \$A: point\n> input \$B: point\n> \$m = midpoint(p1=\$A, p2=\$B)\n> output \$m',
      ),
    );
    return Column(
      mainAxisSize: compactVertical ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              key: const ValueKey('macro-editor-load-btn'),
              onPressed: _loadScript,
              icon: const Icon(Icons.folder_open_outlined, size: 16),
              label: Text(context.l10n.loadEllipsis),
            ),
            TextButton.icon(
              key: const ValueKey('macro-editor-save-btn'),
              onPressed: _saveScript,
              icon: const Icon(Icons.save_outlined, size: 16),
              label: Text(context.l10n.save),
            ),
            TextButton.icon(
              key: const ValueKey('macro-save-as-btn'),
              onPressed: _saveScriptAs,
              icon: const Icon(Icons.save_as_outlined, size: 16),
              label: Text(context.l10n.saveAsEllipsis),
            ),
            TextButton.icon(
              key: const ValueKey('macro-share-url-btn'),
              onPressed: _copyShareUrl,
              icon: const Icon(Icons.share_outlined, size: 16),
              label: Text(context.l10n.shareLinkButton),
            ),
            if (widget.onStartRecording != null)
              TextButton.icon(
                key: const ValueKey('macro-record-btn'),
                onPressed: _startRecordingFromDialog,
                icon: const Icon(Icons.fiber_manual_record_outlined, size: 16),
                label: Text(context.l10n.recordEllipsis),
              ),
            if (_selectedIsBuiltIn)
              Text(
                context.l10n.editingBuiltInNotice,
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (_errors.isNotEmpty) ...[
          Container(
            key: const ValueKey('macro-editor-errors'),
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Theme.of(context).colorScheme.error),
            ),
            child: Text(
              _errors.join('\n'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_warnings.isNotEmpty) ...[
          Container(
            key: const ValueKey('macro-editor-warnings'),
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Theme.of(context).colorScheme.tertiary),
            ),
            child: Text(
              _warnings.join('\n'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onTertiaryContainer,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_statusMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _statusMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (compactVertical) editorField else Expanded(child: editorField),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog(
      insetPadding: const EdgeInsets.all(16.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_fix_high),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.manageMacrosTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('macro-help-btn'),
                    icon: const Icon(Icons.help_outline),
                    tooltip: l10n.macroHelpTooltip,
                    onPressed: () {
                      final router = GoRouter.maybeOf(context);
                      if (router != null) {
                        router.push('/help?page=macros.html');
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HelpScreen(
                              widget.settings,
                              initialPage: 'macros.html',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l10n.closeTooltip,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 600) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 240,
                            child: _buildMacroListPane(context),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _buildEditorPane(context)),
                        ],
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 170,
                            child: _buildMacroListPane(context),
                          ),
                          const SizedBox(height: 8),
                          _buildEditorPane(context, compactVertical: true),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('macro-run-tutorial-btn'),
                    onPressed: _runAsTutorial,
                    icon: const Icon(Icons.school_outlined, size: 18),
                    label: Text(l10n.runAsTutorialButton),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('macro-save-btn'),
                    onPressed: () => _saveToList(activateTool: false),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: Text(l10n.saveToolButton),
                  ),
                  ElevatedButton.icon(
                    key: const ValueKey('macro-save-run-btn'),
                    onPressed: () => _saveToList(activateTool: true),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: Text(l10n.saveAndRunToolButton),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
