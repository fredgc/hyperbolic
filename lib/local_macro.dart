import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'drive.dart';
import 'file_holder.dart';
import 'file_manager.dart';
import 'geometry.dart';
import 'l10n/l10n_extension.dart';
import 'name.dart';
import 'recent_file.dart';
import 'script/macro.dart';
import 'upload.dart';

/// Persistent local-storage holder for user macro/tutorial scripts (separate
/// from drawings in [LocalFileHolder]).
class LocalMacroHolder extends FileHolder {
  bool isNew = false;

  LocalMacroHolder(super.id, {this.isNew = false}) {
    tag = 'local-macro-$id';
    kind = FileKind.tutorial;
  }

  static const String typeName = 'local_macro';
  @override
  String get type => typeName;
  @override
  bool get skipRecent => false;

  static const String localMacroLabel = 'local_macro';
  static const String idLabel = 'local_macro_id';
  static Map<String, String> titles = {};
  static List<String> ids = [];

  static Future<void> initialize() async {
    final prefs = SharedPreferencesAsync();
    final savedTitles = await prefs.getStringList(localMacroLabel);
    if (savedTitles == null) {
      titles = {};
      ids = [];
      return;
    }
    final savedIds =
        await prefs.getStringList(idLabel) ??
        List<String>.generate(savedTitles.length, (i) => '${i + 1}');
    ids = List<String>.from(savedIds);
    titles = Map.fromIterables(ids, savedTitles);
  }

  @override
  String userDescription() => '$title (local script $id)';

  static LocalMacroHolder makeNew({String initialTitle = 'New Script'}) {
    int index = ids.length;
    String id;
    do {
      index++;
      id = index.toRadixString(36);
    } while (titles.containsKey(id));
    ids.add(id);
    titles[id] = initialTitle;
    return LocalMacroHolder(id, isNew: true)..title = initialTitle;
  }

  Future<void> setTitle(String newTitle) async {
    title = newTitle;
    titles[id] = newTitle;
    if (!ids.contains(id)) {
      ids.add(id);
    }
    await saveTitles();
  }

  static Future<void> deleteMacro(String id) async {
    ids.remove(id);
    titles.remove(id);
    await saveTitles();
    final prefs = SharedPreferencesAsync();
    await prefs.remove('$localMacroLabel-$id');
  }

  static Future<void> reorder(int oldIndex, int newIndex) {
    if (oldIndex >= ids.length) return Future.value();
    if (oldIndex < newIndex) newIndex -= 1;
    final id = ids.removeAt(oldIndex);
    ids.insert(newIndex, id);
    return saveTitles();
  }

  static Future<void> saveTitles() async {
    final values = ids.map((id) => titles[id] ?? 'Local script $id').toList();
    final prefs = SharedPreferencesAsync();
    await prefs.setStringList(idLabel, ids);
    await prefs.setStringList(localMacroLabel, values);
  }

  @override
  Future<bool> saveData(String data, FileManager manager) async {
    await setTitle(title);
    final prefs = SharedPreferencesAsync();
    await prefs.setString('$localMacroLabel-$id', data);
    return true;
  }

  @override
  Future<String> loadData(FileManager manager) async {
    final prefs = SharedPreferencesAsync();
    return await prefs.getString('$localMacroLabel-$id') ?? '';
  }
}

/// Tab showing saved local scripts, mirroring [LocalFileTab].
class LocalMacroTab extends OneTab {
  final String? defaultSaveTitle;
  const LocalMacroTab(
    bool load,
    RecentFiles recent, {
    this.defaultSaveTitle,
    super.key,
  }) : super('Local Data', load, recent);

  @override
  State<OneTab> createState() => _LocalMacroTabState();
}

class _LocalMacroTabState extends State<LocalMacroTab> {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    LocalMacroHolder.initialize().then((_) {
      if (mounted) {
        setState(() {
          _loaded = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    final titles = LocalMacroHolder.titles;
    final Widget? footer = widget.load
        ? null
        : ListTile(
            key: const ValueKey('new-local-macro'),
            title: const Text('New Local Script'),
            leading: const Icon(Icons.add_circle_outline),
            onTap: () {
              final existing = titles.values.toSet();
              final proposed = NameGuess.nextAvailableName(
                widget.defaultSaveTitle ?? 'Custom Macro',
                existing,
              );
              Navigator.of(
                context,
              ).pop(LocalMacroHolder.makeNew(initialTitle: proposed));
            },
          );
    if (widget.load && LocalMacroHolder.ids.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text('No local scripts saved yet.'),
        ),
      );
    }
    return ReorderableListView(
      footer: footer,
      primary: true,
      onReorder: (int oldIndex, int newIndex) {
        setState(() {
          LocalMacroHolder.reorder(oldIndex, newIndex);
        });
      },
      children: [
        for (final id in LocalMacroHolder.ids)
          ListTile(
            key: ValueKey('open-local-macro-$id'),
            title: Text(
              '$id) ${titles[id]}',
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leading: const Icon(Icons.auto_fix_high),
            onTap: () {
              Navigator.of(context).pop(
                LocalMacroHolder(id)..title = titles[id] ?? 'Local script $id',
              );
            },
            trailing: IconButton(
              key: ValueKey('delete-local-macro-$id'),
              icon: const Icon(Icons.delete),
              tooltip: context.l10n.deleteLocalFileTooltip,
              onPressed: () {
                setState(() {
                  LocalMacroHolder.deleteMacro(id);
                  widget.recent.remove(LocalMacroHolder(id));
                });
              },
            ),
          ),
      ],
    );
  }
}

/// Tab for file upload/download, clipboard (with Copy as URL), and recent
/// scripts, mirroring [RecentTab] for drawings.
class MacroRecentTab extends OneTab {
  final String defaultFilename;
  const MacroRecentTab(
    bool load,
    RecentFiles recent, {
    required this.defaultFilename,
    super.key,
  }) : super('Recent', load, recent);

  @override
  State<OneTab> createState() => _MacroRecentTabState();
}

class _MacroRecentTabState extends State<MacroRecentTab> {
  late final TextEditingController _filenameController;
  bool _makeUrl = false;

  @override
  void initState() {
    super.initState();
    _filenameController = TextEditingController(
      text: MyDriveAccess.ensureScriptFilename(widget.defaultFilename),
    );
  }

  @override
  void dispose() {
    _filenameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recents = widget.recent.toList();
    return ListView(
      padding: const EdgeInsets.all(8.0),
      children: [
        if (widget.load) ...[
          Row(
            children: [
              ElevatedButton.icon(
                key: const ValueKey('macro-chooser-upload-btn'),
                icon: const Icon(Icons.file_open_outlined),
                label: Text(context.l10n.uploadFromFile),
                onPressed: () async {
                  final (name, data) = await UploadHolder.downloadManager
                      .loadFile();
                  if (!context.mounted) return;
                  if (name.isEmpty) {
                    Navigator.of(context).pop(null);
                  } else {
                    final holder = UploadHolder(name)
                      ..data = data
                      ..kind = FileKind.tutorial;
                    Navigator.of(context).pop(holder);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton.icon(
                key: const ValueKey('macro-chooser-paste-btn'),
                icon: const Icon(Icons.paste),
                label: const Text('Load from Clipboard'),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop(ClipboardHolder(false, kind: FileKind.tutorial));
                },
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('macro-chooser-filename'),
                  controller: _filenameController,
                  decoration: const InputDecoration(
                    labelText: 'Filename',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                key: const ValueKey('macro-chooser-download-btn'),
                icon: const Icon(Icons.download_outlined),
                label: Text(context.l10n.downloadToFile),
                onPressed: () {
                  final filename = MyDriveAccess.ensureScriptFilename(
                    _filenameController.text.trim(),
                  );
                  Navigator.of(
                    context,
                  ).pop(UploadHolder(filename)..kind = FileKind.tutorial);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton.icon(
                key: const ValueKey('macro-chooser-copy-btn'),
                icon: const Icon(Icons.copy),
                label: const Text('Copy to Clipboard'),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop(ClipboardHolder(_makeUrl, kind: FileKind.tutorial));
                },
              ),
              const SizedBox(width: 8),
              Text(context.l10n.copyAsUrl),
              Checkbox(
                key: const ValueKey('macro-chooser-copy-url-checkbox'),
                value: _makeUrl,
                onChanged: (bool? value) {
                  if (value != null) {
                    setState(() {
                      _makeUrl = value;
                    });
                  }
                },
              ),
            ],
          ),
        ],
        if (recents.isNotEmpty) ...[
          const Divider(height: 16),
          for (var (index, r) in recents.indexed)
            ListTile(
              key: ValueKey('open-recent-macro-$index'),
              leading: const Icon(Icons.auto_fix_high),
              onTap: () => Navigator.of(context).pop(r),
              title: Text(
                r.userDescription(),
                softWrap: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                key: ValueKey('forget-recent-macro-$index'),
                icon: const Icon(Icons.playlist_remove),
                tooltip: context.l10n.removeFromRecentTooltip,
                onPressed: () {
                  setState(() {
                    widget.recent.remove(r);
                  });
                },
              ),
            ),
        ],
      ],
    );
  }
}

/// Tab listing built-in tutorials and built-in macros so users can load,
/// modify, save, and share them.
class BuiltInScriptTab extends OneTab {
  final FileManager fileManager;
  const BuiltInScriptTab(this.fileManager, RecentFiles recent, {super.key})
    : super('Built-in', true, recent);

  @override
  State<OneTab> createState() => _BuiltInScriptTabState();
}

class _BuiltInScriptTabState extends State<BuiltInScriptTab> {
  @override
  Widget build(BuildContext context) {
    final currentLang = LocaleController.localeKey(
      LocaleController.currentLocale.value,
    );
    final tutorials = widget.fileManager.builtInTutorials;
    final macros = MacroDefinition.builtInMacros;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            'Built-in Tutorials',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final t in tutorials)
          Tooltip(
            message: t.descriptionForGeometry(
              widget.fileManager.current.scene?.data.geometry ??
                  GeometryKind.hyperbolic,
            ),
            child: ListTile(
              key: ValueKey('open-builtin-tutorial-${t.tutorialId}'),
              leading: const Icon(Icons.school_outlined),
              title: Text(
                t.titleForLocale(currentLang),
                softWrap: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.of(context).pop(t),
            ),
          ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            'Built-in Macros',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final m in macros)
          ListTile(
            key: ValueKey('open-builtin-macro-${m.id}'),
            leading: const Icon(Icons.auto_fix_high),
            title: Text(
              m.name,
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.of(
              context,
            ).pop(ScriptHolder(m.source)..title = m.name),
          ),
      ],
    );
  }
}

/// Tabbed load/save chooser for macro & tutorial scripts matching
/// [FileChooser] for drawings (Recent, Local Data, Google Drive, plus Built-in
/// when loading).
class MacroFileChooser {
  final BuildContext context;
  final FileManager fileManager;
  final bool load;
  final String defaultName;

  MacroFileChooser(
    this.context,
    this.fileManager, {
    required this.load,
    this.defaultName = 'custom_macro',
  });

  Future<FileHolder?> choose() {
    final tabs = <OneTab>[
      MacroRecentTab(
        load,
        fileManager.recentMacros,
        defaultFilename: defaultName,
      ),
      LocalMacroTab(
        load,
        fileManager.recentMacros,
        defaultSaveTitle: defaultName,
      ),
      if (!fileManager.driveAccess.isTesting)
        DriveTab(
          load,
          fileManager,
          fileManager.recentMacros,
          mimeTypes: const [MyDriveAccess.scriptMimeType],
        ),
      if (load) BuiltInScriptTab(fileManager, fileManager.recentMacros),
    ];

    return showDialog<FileHolder?>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 520),
          child: DefaultTabController(
            initialIndex: 0,
            length: tabs.length,
            child: Scaffold(
              appBar: AppBar(
                title: Text(load ? 'Load Script' : 'Save Script'),
                actions: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(ctx).pop(null),
                  ),
                ],
                bottom: TabBar(
                  tabs: tabs.map((t) => Tab(text: t.title)).toList(),
                ),
              ),
              body: TabBarView(children: tabs),
            ),
          ),
        ),
      ),
    );
  }
}
