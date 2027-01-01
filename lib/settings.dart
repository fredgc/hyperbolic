import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'color.dart';
import 'l10n/l10n_extension.dart';
import 'navigation.dart';
import 'printer.dart';
import 'script/macro.dart';
import 'js_stub.dart' if (dart.library.html) 'js_interface.dart';

enum SettingsStatus { notInitialized, initialized }

abstract class Savable<T> {
  final String name;
  final String description;
  final String tip;
  T value;

  bool visible = true;
  bool debugOnly = false;

  Savable(
    this.name,
    this.description,
    this.value, {
    this.tip = "",
    this.debugOnly = false,
  });

  void load(SharedPreferencesWithCache prefs);
  void save(SharedPreferencesWithCache prefs);

  void updateTheme(ColorScheme scheme) {}

  List<Widget?> build(BuildContext context, VoidCallback rebuild);
  void dispose() {}

  @override
  String toString() {
    return "Savable $name ($description) value=$value";
  }
}

class SavableBool extends Savable<bool> {
  SavableBool(
    super.name,
    super.description,
    super.value, {
    super.tip = "",
    super.debugOnly,
  });

  @override
  void load(SharedPreferencesWithCache prefs) {
    value = prefs.getBool(name) ?? value;
  }

  @override
  void save(SharedPreferencesWithCache prefs) {
    prefs.setBool(name, value);
  }

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("$description: "),
          Checkbox(
            value: value,
            onChanged: (bool? value) {
              this.value = value!;
              rebuild();
            },
          ),
        ],
      ),
    ];
  }
}

class SavableDouble extends Savable<double> {
  TextEditingController? _controller;

  SavableDouble(super.name, super.description, super.value, {super.tip = ""});

  @override
  void load(SharedPreferencesWithCache prefs) {
    value = prefs.getDouble(name) ?? value;
  }

  @override
  void save(SharedPreferencesWithCache prefs) {
    try {
      if (_controller != null) {
        value = double.parse(_controller!.text);
      }
    } catch (ex) {
      Log.settings.log("Parse error in ${_controller!.text} for $name");
    }
    prefs.setDouble(name, value);
  }

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    _controller = TextEditingController();
    _controller!.text = value.toString();
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("$description: "),
          SizedBox(
            width: 80,
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(hintText: tip),
            ),
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}

class SavableInt extends Savable<int> {
  TextEditingController? _controller;

  SavableInt(super.name, super.description, super.value, {super.tip = ""});

  @override
  void load(SharedPreferencesWithCache prefs) {
    value = prefs.getInt(name) ?? value;
  }

  @override
  void save(SharedPreferencesWithCache prefs) {
    try {
      if (_controller != null) {
        value = int.parse(_controller!.text);
      }
    } catch (ex) {
      Log.settings.log("Parse error in ${_controller!.text} for $name");
    }
    prefs.setInt(name, value);
  }

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    _controller = TextEditingController();
    _controller!.text = value.toString();
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("$description: "),
          SizedBox(
            width: 80,
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: tip),
            ),
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}

class SavableString extends Savable<String> {
  TextEditingController? _controller;
  final Key? fieldKey;
  final Key? saveButtonKey;
  final Future<void> Function()? onQuickSave;
  final double width;

  SavableString(
    super.name,
    super.description,
    super.value, {
    super.tip = "",
    super.debugOnly = false,
    this.fieldKey,
    this.saveButtonKey,
    this.onQuickSave,
    this.width = 140,
  });

  void setValue(String newValue) {
    value = newValue;
    if (_controller != null && _controller!.text != newValue) {
      _controller!.text = newValue;
    }
  }

  @override
  void load(SharedPreferencesWithCache prefs) {
    value = prefs.getString(name) ?? value;
  }

  @override
  void save(SharedPreferencesWithCache prefs) {
    if (_controller != null) {
      value = _controller!.text;
    }
    prefs.setString(name, value);
  }

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    _controller ??= TextEditingController(text: value);
    if (_controller!.text != value) {
      _controller!.text = value;
    }
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(child: Text("$description: ")),
          SizedBox(
            width: width,
            child: TextField(
              key: fieldKey,
              controller: _controller,
              decoration: InputDecoration(hintText: tip),
              onChanged: (text) => value = text,
            ),
          ),
          if (onQuickSave != null) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              key: saveButtonKey,
              onPressed: () {
                value = _controller?.text ?? value;
                onQuickSave!();
              },
              child: Text(context.l10n.save),
            ),
          ],
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}

class EndOfGroup extends Savable<int> {
  static int count = 0;
  EndOfGroup() : super("row $count", "UI Feature", count++);

  @override
  void load(SharedPreferencesWithCache prefs) {}
  @override
  void save(SharedPreferencesWithCache prefs) {}

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    return [null];
  }
}

class SavableBoolGroup extends Savable<int> {
  final List<SavableBool> items;

  SavableBoolGroup(String name, String description, this.items)
    : super(name, description, 0);

  @override
  void load(SharedPreferencesWithCache prefs) {}

  @override
  void save(SharedPreferencesWithCache prefs) {}

  void turnAllOn(VoidCallback rebuild) {
    for (var item in items) {
      item.value = true;
    }
    rebuild();
  }

  void turnAllOff(VoidCallback rebuild) {
    for (var item in items) {
      item.value = false;
    }
    rebuild();
  }

  @override
  List<Widget?> build(BuildContext context, VoidCallback rebuild) {
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("$description: "),
          ElevatedButton(
            onPressed: () => turnAllOn(rebuild),
            child: const Text("Turn All On"),
          ),
        ],
      ),
      ElevatedButton(
        onPressed: () => turnAllOff(rebuild),
        child: const Text("Turn All Off"),
      ),
    ];
  }
}

class Settings {
  static SavableBool enableDebug = SavableBool(
    "enable_debug",
    "Enable Debug Mode",
    false,
    tip: "Enable debug settings and controls.",
  );

  final SavableBool showAllTools = SavableBool(
    "show_all_tools",
    "Show All Tools",
    false,
    tip: "Unlock all construction tools without completing tutorials.",
  );

  final SavableBool showGrid = SavableBool(
    "show_grid",
    "Show Grid",
    true,
    tip: "Show the background coordinate grid.",
  );

  final SavableDouble hitDistance = SavableDouble(
    "hit_distance",
    "Hit Distance",
    14.0,
    tip: "How close in pixels a tap must be to select a point or line.",
  );

  final Set<String> completedTutorials = {};

  static const bool kDebugEnabled =
      foundation.kDebugMode ||
      bool.fromEnvironment('DEBUG_ENABLED', defaultValue: false);

  static bool get debugEnabled => kDebugEnabled && enableDebug.value;

  SettingsStatus _status = SettingsStatus.notInitialized;
  final StreamController<SettingsStatus> _statusStream =
      StreamController<SettingsStatus>.broadcast();

  static const String lastSeenVersionKey = 'last_seen_app_version';
  static const String launchCountKey = 'launch_count';

  /// Number of times the app has been launched (used for onboarding hints).
  int launchCount = 0;

  /// True for the first 3 launches until the user completes a tutorial.
  bool get shouldShowTutorialHint =>
      launchCount <= 3 && completedTutorials.isEmpty;

  Future<void> resetLaunchCount() async {
    launchCount = 0;
    final prefs = await getPrefs();
    await prefs.remove(launchCountKey);
    notify();
  }

  /// The most recent release version whose Recent Changes page should open
  /// automatically the first time a user launches the app on or after that
  /// version. Bump this constant for releases with important user-facing
  /// changes; leave it unchanged for minor/bugfix releases.
  static const String latestImportantChangesVersion = '2.1.0';

  String appName = "uninitialized";
  String version = "uninitialized";
  String buildNumber = "-";
  String? lastSeenVersion;
  bool shouldShowRecentChanges = false;
  bool noKeyboard = false;
  Future<void>? _loadingFuture;

  late final SavableString lastSeenVersionSetting = SavableString(
    lastSeenVersionKey,
    "Saved App Version",
    "",
    tip: "e.g. 1.0.0",
    debugOnly: true,
    fieldKey: const ValueKey('saved_app_version_field'),
  );

  /// Parses a semantic version string (ignoring any `+build` suffix) into
  /// `[major, minor, patch]`, or returns null if unparseable.
  static List<int>? parseVersion(String? raw) {
    if (raw == null) return null;
    final clean = raw.trim().split('+').first.split('-').first;
    if (clean.isEmpty) return null;
    final parts = clean.split('.');
    if (parts.isEmpty) return null;
    final nums = <int>[];
    for (final p in parts) {
      final n = int.tryParse(p);
      if (n == null) return null;
      nums.add(n);
    }
    while (nums.length < 3) {
      nums.add(0);
    }
    return nums.sublist(0, 3);
  }

  /// Compares two semantic version strings (ignoring `+build` metadata).
  /// Returns negative if [a] < [b], 0 if equal, positive if [a] > [b],
  /// or null if either version cannot be parsed.
  static int? compareVersions(String? a, String? b) {
    final pa = parseVersion(a);
    final pb = parseVersion(b);
    if (pa == null || pb == null) return null;
    for (int i = 0; i < 3; i++) {
      if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
    }
    return 0;
  }

  /// Returns true if the Recent Changes page should automatically open for
  /// [currentVersion] given the [previousVersion] stored in preferences.
  static bool computeShouldShowRecentChanges({
    required String? previousVersion,
    required String currentVersion,
    String importantVersion = latestImportantChangesVersion,
  }) {
    final cmpCurrent = compareVersions(currentVersion, importantVersion);
    if (cmpCurrent == null || cmpCurrent < 0) {
      return false;
    }
    if (previousVersion == null || previousVersion.isEmpty) {
      return true;
    }
    final cmpPrev = compareVersions(previousVersion, importantVersion);
    if (cmpPrev == null) {
      return true;
    }
    return cmpPrev < 0;
  }

  String get fullVersion {
    if (version == "uninitialized") return "1.0.0+1";
    if (buildNumber.isNotEmpty && buildNumber != "-") {
      return "$version+$buildNumber";
    }
    return version;
  }

  List<Savable> savables = [];
  Map<String, Savable> savablesMap = {};

  SavableTheme theme = SavableTheme();
  Color get backgroundColor => theme.backgroundColor.value;
  Color get gridColor => theme.gridColor.value;

  Settings();

  void initDebug() {
    if (kDebugEnabled) {
      add(EndOfGroup());
      add(enableDebug);
      add(lastSeenVersionSetting);
    }
  }

  Future<void>? _initializeFuture;
  Future<void> initialize([BuildContext? context]) {
    return _initializeFuture ??= _doInitialize(context);
  }

  Future<void> _doInitialize([BuildContext? context]) {
    _checkKeyboard();
    theme.initialize(resetColorsAndNotify, context);
    resetColors();
    return load();
  }

  void _checkKeyboard() {
    noKeyboard =
        (foundation.defaultTargetPlatform == TargetPlatform.iOS ||
        foundation.defaultTargetPlatform == TargetPlatform.android);
  }

  SettingsStatus get status => _status;

  set status(SettingsStatus newStatus) {
    _status = newStatus;
    if (_statusStream.hasListener) _statusStream.add(_status);
  }

  Stream<SettingsStatus> statusStream() async* {
    yield _status;
    yield* _statusStream.stream;
  }

  void addTheme() {
    add(theme);
  }

  void add(Savable savable) {
    savables.add(savable);
  }

  Future<void> load() {
    _loadingFuture ??= _loadFuture();
    return _loadingFuture!;
  }

  Future<SharedPreferencesWithCache> getPrefs() {
    var options = const SharedPreferencesWithCacheOptions();
    return SharedPreferencesWithCache.create(cacheOptions: options);
  }

  Future<void> _loadFuture() async {
    Log.settings.log("In _loadFuture.");
    await dsleep("settings", 3);
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      appName = packageInfo.appName;
      version = packageInfo.version;
      buildNumber = packageInfo.buildNumber;
      Log.settings.log("Package info: $appName, $buildNumber, $version");
    } catch (e) {
      Log.settings.log("Error loading package info: $e");
    }
    var prefs = await getPrefs();
    theme.load(prefs);
    resetColors();
    for (var s in savables) {
      s.load(prefs);
    }
    lastSeenVersion = prefs.getString(lastSeenVersionKey);
    shouldShowRecentChanges = computeShouldShowRecentChanges(
      previousVersion: lastSeenVersion,
      currentVersion: version,
    );
    if (!shouldShowRecentChanges && parseVersion(version) != null) {
      if (lastSeenVersion != version) {
        lastSeenVersion = version;
        await prefs.setString(lastSeenVersionKey, version);
      }
    }
    lastSeenVersionSetting.setValue(lastSeenVersion ?? '');
    launchCount = (prefs.getInt(launchCountKey) ?? 0) + 1;
    await prefs.setInt(launchCountKey, launchCount);
    completedTutorials
      ..clear()
      ..addAll(prefs.getStringList('completed_tutorials') ?? const []);
    inactiveMacroIds
      ..clear()
      ..addAll(prefs.getStringList('inactive_macros') ?? const []);
    userMacros.clear();
    final rawMacros = prefs.getString('user_macros');
    if (rawMacros != null && rawMacros.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMacros);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              userMacros.add(MacroDefinition.fromJson(item));
            }
          }
        }
      } catch (e) {
        Log.settings.log('Error loading user_macros: $e');
      }
    }
    Log.settings.log("Settings done initialized.");
    status = SettingsStatus.initialized;
    _loadingFuture = null;
    Log.settings.log("Finished loading settings.");

    if (foundation.kIsWeb) {
      unawaited(checkServerVersionAndReload());
    }
  }

  Future<void> checkServerVersionAndReload() async {
    try {
      final uri = Uri.parse(
        "version.json?nocache=${DateTime.now().millisecondsSinceEpoch}",
      );
      final response = await http.get(
        uri,
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String? serverVer = data['version'];
        final String? serverBuild = data['build_number'];
        final String? serverVersion =
            (serverBuild != null && serverBuild.isNotEmpty && serverVer != null)
            ? '$serverVer+$serverBuild'
            : serverVer;
        final String clientVersion = "$version+$buildNumber";
        Log.settings.log(
          "Server version check: client=$clientVersion, server=$serverVersion",
        );
        if (serverVersion != null &&
            serverVersion.isNotEmpty &&
            serverVersion != clientVersion &&
            serverVersion != version) {
          Log.settings.log(
            "PURPLE: Server version ($serverVersion) differs from client ($clientVersion). Auto reloading...",
          );
          await reloadAndFlushCache();
        }
      }
    } catch (e) {
      Log.settings.log("Error checking server version: $e");
    }
  }

  Future<void> markRecentChangesShown() async {
    shouldShowRecentChanges = false;
    if (parseVersion(version) != null) {
      lastSeenVersion = version;
      lastSeenVersionSetting.setValue(version);
      final prefs = await getPrefs();
      await prefs.setString(lastSeenVersionKey, version);
    }
  }

  Future<void> save() async {
    final prefs = await getPrefs();
    for (var s in savables) {
      s.save(prefs);
    }
    if (kDebugEnabled) {
      final trimmed = lastSeenVersionSetting.value.trim();
      if (trimmed.isEmpty) {
        lastSeenVersion = null;
        await prefs.remove(lastSeenVersionKey);
      } else {
        lastSeenVersion = trimmed;
        await prefs.setString(lastSeenVersionKey, trimmed);
      }
    }
  }

  void notify() {
    if (_statusStream.hasListener) _statusStream.add(_status);
  }

  final List<MacroDefinition> userMacros = [];
  final Set<String> inactiveMacroIds = {};

  List<MacroDefinition> get builtInMacros => MacroDefinition.builtInMacros;

  List<MacroDefinition> get allMacros {
    final userIds = userMacros.map((m) => m.id).toSet();
    return [
      for (final m in builtInMacros)
        if (!userIds.contains(m.id)) m,
      ...userMacros,
    ];
  }

  List<MacroDefinition> get activeMacros =>
      allMacros.where((m) => !inactiveMacroIds.contains(m.id)).toList();

  bool isMacroActive(String id) => !inactiveMacroIds.contains(id);

  Future<void> setMacroActive(String id, bool active) async {
    bool changed;
    if (active) {
      changed = inactiveMacroIds.remove(id);
    } else {
      changed = inactiveMacroIds.add(id);
    }
    if (!changed) return;
    notify();
    final prefs = await getPrefs();
    await prefs.setStringList('inactive_macros', inactiveMacroIds.toList());
  }

  Future<void> saveUserMacro(MacroDefinition macro) async {
    final idx = userMacros.indexWhere((m) => m.id == macro.id);
    if (idx >= 0) {
      userMacros[idx] = macro;
    } else {
      userMacros.add(macro);
    }
    inactiveMacroIds.remove(macro.id);
    notify();
    final prefs = await getPrefs();
    await prefs.setString(
      'user_macros',
      jsonEncode(userMacros.map((m) => m.toJson()).toList()),
    );
    await prefs.setStringList('inactive_macros', inactiveMacroIds.toList());
  }

  Future<void> removeUserMacro(String id) async {
    userMacros.removeWhere((m) => m.id == id);
    inactiveMacroIds.remove(id);
    notify();
    final prefs = await getPrefs();
    await prefs.setString(
      'user_macros',
      jsonEncode(userMacros.map((m) => m.toJson()).toList()),
    );
    await prefs.setStringList('inactive_macros', inactiveMacroIds.toList());
  }

  bool isTutorialCompleted(String path) => completedTutorials.contains(path);

  Future<void> markTutorialCompleted(String path) async {
    if (completedTutorials.add(path)) {
      notify();
      final prefs = await getPrefs();
      await prefs.setStringList(
        'completed_tutorials',
        completedTutorials.toList(),
      );
    }
  }

  void resetColorsAndNotify() {
    resetColors();
    notify();
  }

  void resetColors() {
    for (var s in savables) {
      s.updateTheme(theme.scheme);
    }
  }
}

class SettingsScreen extends StatefulWidget {
  final Settings settings;
  static const routeName = "/settings";
  const SettingsScreen(this.settings, {super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late StreamSubscription _statusListener;

  @override
  void initState() {
    super.initState();
    _statusListener = widget.settings.statusStream().listen((status) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _statusListener.cancel();
    for (var s in widget.settings.savables) {
      s.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.settings.status == SettingsStatus.notInitialized) {
      widget.settings.initialize(context).then((_) {
        setState(() {});
      });
      return const Text("Initializing Settings...");
    }
    List<Widget?> children = _pickChildren(context);
    List<List<Widget>> rows = [for (var s in MyIterator(children)) s];
    final list = ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: rows.length,
      itemBuilder: (buildContext, int index) {
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: rows[index],
        );
      },
      separatorBuilder: (BuildContext context, int index) => const Divider(),
    );
    return Scaffold(appBar: appBar(context), body: list);
  }

  AppBar appBar(BuildContext context) {
    return AppBar(
      title: Text(context.l10n.settingsTitle),
      actions: <Widget>[
        LanguageMenuButton(
          buttonKey: const ValueKey('settings-language-switcher-btn'),
          onLocaleChanged: () => setState(() {}),
        ),
        ElevatedButton(
          child: const Icon(Icons.close),
          onPressed: () {
            quit(context);
          },
        ),
        ElevatedButton(
          child: const Icon(Icons.done),
          onPressed: () {
            done(context);
          },
        ),
      ],
    );
  }

  List<Widget?> _pickChildren(BuildContext context) {
    if (widget.settings.status == SettingsStatus.notInitialized) {
      return [const Text("Initializing App...")];
    }
    List<List<Widget?>> list1 = [
      [
        SelectableText(
          "Application ${widget.settings.appName} "
          "version ${widget.settings.version}.${widget.settings.buildNumber}",
        ),
        if (foundation.kIsWeb) ...[
          const SizedBox(width: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text("Clear Cache & Reload App"),
            onPressed: () => reloadAndFlushCache(),
          ),
        ],
        null,
      ],
      for (var s in widget.settings.savables)
        if (s.visible && (!s.debugOnly || Settings.debugEnabled))
          if (identical(s, widget.settings.lastSeenVersionSetting))
            [
              ...s.build(context, () {
                setState(() {});
              }),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('reset_launch_count_btn'),
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text(
                  'Reset launch count (${widget.settings.launchCount})',
                ),
                onPressed: () async {
                  await widget.settings.resetLaunchCount();
                  if (mounted) setState(() {});
                },
              ),
              null,
            ]
          else
            s.build(context, () {
              setState(() {});
            }),
      [
        null,
        ElevatedButton(
          onPressed: () => done(context),
          child: const Text("Done"),
        ),
        ElevatedButton(
          onPressed: () => quit(context),
          child: const Text("Cancel"),
        ),
      ],
    ];
    return [
      for (var sublist in list1)
        for (var w in sublist) w,
    ];
  }

  void done(BuildContext context) async {
    await widget.settings.save();
    widget.settings.notify();
    if (!context.mounted) return;
    popOrHome(context);
  }

  void quit(BuildContext context) async {
    await widget.settings.load();
    widget.settings.notify();
    if (!context.mounted) return;
    popOrHome(context);
  }
}

class MyIterator extends Iterable<List<Widget>>
    implements Iterator<List<Widget>> {
  List<Widget?> input;
  List<Widget> _current = [];
  @override
  List<Widget> get current => _current;
  @override
  Iterator<List<Widget>> get iterator => this;

  MyIterator(this.input);

  @override
  bool moveNext() {
    while (input.isNotEmpty) {
      int i = input.indexWhere((s) => s == null);
      if (i < 0) {
        _current = input.nonNulls.toList();
        input = [];
      } else {
        _current = input.sublist(0, i).nonNulls.toList();
        input = input.sublist(i + 1);
      }
      if (_current.isNotEmpty) {
        return true;
      }
    }
    return false;
  }
}
