import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'file_manager.dart';
import 'geometry.dart';
import 'l10n/l10n_extension.dart';
import 'navigation.dart';
import 'printer.dart';
import 'scene.dart';

enum FileKind { scene, tutorial }

class FileHolder {
  String id;
  String title = "Untitled Drawing";
  String get name => title;
  SceneView? viewer;
  bool changed = false;
  bool wasCancelled = false;
  FileKind kind;

  static int _debugCounter = 0;
  final int _debugId = ++_debugCounter;

  FileHolder(this.id, {this.kind = FileKind.scene});

  String get type => "empty";

  // For debug and testing.
  String tag = "holder-$_debugCounter";

  // Return true if save worked. If not, then the file manager will try saveAs.
  Future<bool> saveData(String data, FileManager manager) async => false;
  // Loads the scene, or throws an exception.
  Future<String> loadData(FileManager manager) async => "";
  String get path => "/scene";
  bool get skipRecent =>
      true; // Controls if this type shows up in the "recent tab"

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return id == (other as FileHolder).id;
    // Note: we do not check title because it might have changed.
  }

  @override
  int get hashCode => id.hashCode;

  // Called to pull extra information from json.
  void extraJson(Map<String, dynamic> json) {}

  Map<String, dynamic> toJson() => <String, dynamic>{
    "type": type,
    "title": title,
    "id": id,
  };

  @override
  String toString() {
    return "Holder $type-$_debugId ($tag): '$title'  (id='$id')";
  }

  String userDescription() {
    return "Empty File";
  }
}

class FileHolderRow extends StatelessWidget {
  final FileHolder holder;
  final VoidCallback? onPressed;
  final Icon? extraIcon;
  final String? extraTooltip;
  final VoidCallback? extraCallback;

  const FileHolderRow(
    this.holder, {
    super.key,
    this.onPressed,
    this.extraIcon,
    this.extraTooltip,
    this.extraCallback,
  });

  @override
  Widget build(BuildContext context) {
    Log.files.log("BUilding row for ${holder.tag} -> $holder");
    return Row(
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.file_open),
          label: Expanded(
            child: Text(
              holder.userDescription(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          key: ValueKey('open-${holder.tag}'),
          onPressed: onPressed,
        ),
        if (extraIcon != null)
          IconButton(
            key: ValueKey('extra-${holder.tag}'),
            tooltip: extraTooltip ?? 'Action',
            icon: extraIcon!,
            onPressed: extraCallback,
          ),
      ],
    );
  }
}

class JsonHolder extends FileHolder {
  String get data => id;
  static int _jsonCount = 0; // Give each json object a unique id.
  final int counter = _jsonCount++;
  JsonHolder(super.id);

  // XXX Is this a good idea?
  @override
  bool get skipRecent => false;

  static final String typeName = "json";
  @override
  String get type => typeName;

  // Updates URL and copies the updated scene URL to clipboard.
  @override
  Future<bool> saveData(String data, FileManager manager) async {
    Log.files.log("Json save $this -> updating URL and clipboard.");
    manager.recent.remove(this);
    id = data;
    final uri = ClipboardHolder.buildSceneUrl(
      data,
      geometry: manager.current.scene?.data.geometry,
    );
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (manager.context != null && manager.context!.mounted) {
      fixAddressBar(manager.context!, path);
    }
    return true;
  }

  // Loads from clipboard? Or from text edit?
  @override
  Future<String> loadData(FileManager manager) async {
    Log.files.log("Json load $this");
    return data;
  }

  @override
  String get path {
    var uri = Uri(path: "/scene", queryParameters: {"json": data});
    return uri.toString();
  }

  @override
  String userDescription() {
    return "$title (json)";
  }

  @override
  String toString() {
    return "Holder $type-$_debugId ($tag): '$title' ${trunc(data)}";
  }
}

class ScriptHolder extends FileHolder {
  String get data => id;
  ScriptHolder(super.id) : super(kind: FileKind.tutorial);

  @override
  bool get skipRecent => true;

  static const String typeName = "script";
  @override
  String get type => typeName;

  @override
  Future<bool> saveData(String data, FileManager manager) async {
    id = data;
    final uri = ClipboardHolder.buildScriptUrl(data);
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (manager.context != null && manager.context!.mounted) {
      GoRouter.maybeOf(manager.context!)?.go(path);
    }
    return true;
  }

  @override
  Future<String> loadData(FileManager manager) async => data;

  @override
  String get path {
    final uri = Uri(path: "/scene", queryParameters: {"script": data});
    return uri.toString();
  }

  @override
  String userDescription() => "$title (script)";
}

class ClipboardHolder extends FileHolder {
  static final Uri defaultBaseUri = Uri.parse('https://hyperbolic.gchouse.org');

  bool makeUrl;
  ClipboardHolder(this.makeUrl, {super.kind = FileKind.scene}) : super("");

  static final String typeName = "clipboard";
  @override
  String get type => typeName;

  @override
  String userDescription() {
    return "$title (clipboard)";
  }

  static Uri _effectiveBaseUri([Uri? baseUri, GeometryKind? geometry]) {
    final base = baseUri ?? Uri.base;
    final useBase =
        (base.scheme == 'http' || base.scheme == 'https') &&
        base.host.isNotEmpty;
    return useBase ? base : (geometry?.defaultBaseUri ?? defaultBaseUri);
  }

  static Uri buildSceneUrl(
    String data, {
    Uri? baseUri,
    GeometryKind? geometry,
  }) {
    final effectiveBase = _effectiveBaseUri(baseUri, geometry);
    return Uri(
      scheme: effectiveBase.scheme,
      host: effectiveBase.host,
      port: effectiveBase.hasPort ? effectiveBase.port : null,
      path: "/scene",
      queryParameters: {"json": data},
    );
  }

  static Uri buildScriptUrl(String script, {Uri? baseUri}) {
    final effectiveBase = _effectiveBaseUri(baseUri);
    return Uri(
      scheme: effectiveBase.scheme,
      host: effectiveBase.host,
      port: effectiveBase.hasPort ? effectiveBase.port : null,
      path: "/scene",
      queryParameters: {"script": script},
    );
  }

  static Uri buildDriveUrl(String driveFileId, {Uri? baseUri}) {
    final effectiveBase = _effectiveBaseUri(baseUri);
    return Uri(
      scheme: effectiveBase.scheme,
      host: effectiveBase.host,
      port: effectiveBase.hasPort ? effectiveBase.port : null,
      path: "/scene",
      queryParameters: {"drive": driveFileId},
    );
  }

  @override
  Future<bool> saveData(String data, FileManager manager) async {
    Log.files.log("Save to clipboard.");
    if (makeUrl) {
      Log.files.log("URI.base = ${Uri.base}");
      final uri = kind == FileKind.tutorial
          ? buildScriptUrl(data)
          : buildSceneUrl(data);
      Log.files.log("BLUE: Copy URL to clipboard: $uri");
      await Clipboard.setData(ClipboardData(text: uri.toString()));
    } else {
      await Clipboard.setData(ClipboardData(text: data));
    }
    return true;
  }

  static String? extractUrlParam(Uri uri, String key) {
    final direct = uri.queryParameters[key];
    if (direct != null) return direct;
    if (uri.fragment.isNotEmpty) {
      final fragUri = Uri.parse(
        uri.fragment.startsWith('/') ? uri.fragment : '/${uri.fragment}',
      );
      return fragUri.queryParameters[key];
    }
    return null;
  }

  @override
  Future<String> loadData(FileManager manager) async {
    Log.files.log("Load from clipboard.");
    ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data == null || data.text == null) {
      throw const FormatException("Empty clipboard");
    }
    String text = data.text!.trim();
    Log.files.log("BLUE: From clipboard $text");
    if (text.startsWith("http://") ||
        text.startsWith("https://") ||
        text.startsWith("/scene?")) {
      Uri uri = Uri.parse(text);
      String? scriptParam = extractUrlParam(uri, 'script');
      String? jsonParam = extractUrlParam(uri, 'json');
      if (kind == FileKind.tutorial) {
        if (scriptParam != null) {
          return scriptParam;
        }
        throw const FormatException(
          "URL in clipboard does not contain script data",
        );
      }
      if (jsonParam != null) {
        text = jsonParam;
        Log.files.log("Using from uri in clipboard: $text");
      } else if (scriptParam != null) {
        kind = FileKind.tutorial;
        text = scriptParam;
      } else {
        Log.files.log("XXX uri in clipboard did not have any json data.");
        throw const FormatException(
          "URL in clipboard does not contain JSON data",
        );
      }
    }
    return text;
  }
}

class AssetHolder extends FileHolder {
  final String assetPath;
  final String description;
  final Map<String, String> localizedTitles;

  AssetHolder(
    this.assetPath, {
    String? title,
    this.description = '',
    this.localizedTitles = const {},
    super.kind = FileKind.tutorial,
  }) : super(assetPath) {
    this.title = title ?? assetPath.split('/').last.replaceAll('.md', '');
    tag = "asset-${assetPath.split('/').last}";
  }

  /// Returns [description] filtered for [geometry] with single-space wrapping
  /// suitable for hover tooltips.
  String descriptionForGeometry(GeometryKind geometry) {
    if (description.isEmpty) return '';
    final out = <String>[];
    GeometryKind? activeBlock;
    final openRe = RegExp(
      r'^:::\s*(hyperbolic|euclidean|euclid|spherical|sphere)\s*$',
      caseSensitive: false,
    );
    final normalized = description.replaceAll(r'\n', '\n');
    for (final line in normalized.split('\n')) {
      final trimmed = line.trim();
      if (activeBlock != null) {
        if (trimmed == ':::') {
          activeBlock = null;
        } else if (activeBlock == geometry) {
          out.add(trimmed);
        }
        continue;
      }
      final m = openRe.firstMatch(trimmed);
      if (m != null) {
        activeBlock = GeometryKind.fromString(m.group(1));
        continue;
      }
      out.add(trimmed);
    }
    return out
        .where((s) => s.isNotEmpty)
        .join(' ')
        .replaceAll('**', '')
        .replaceAll('`', '')
        .trim();
  }

  String titleForLocale([String? localeKey]) {
    if (localeKey != null) {
      final normalized = localeKey.toLowerCase();
      if (localizedTitles.containsKey(normalized)) {
        return localizedTitles[normalized]!;
      }
      if (normalized.contains('_')) {
        final lang = normalized.split('_')[0];
        if (localizedTitles.containsKey(lang)) {
          return localizedTitles[lang]!;
        }
      }
    }
    return title;
  }

  static const String typeName = "asset";
  @override
  String get type => typeName;

  /// Canonical tutorial identifier derived from the asset filename
  /// (e.g. `assets/tutorials/07_perpendicular_on_line.md` -> `'7'`,
  /// `assets/dev/tutorials/debug_test.md` -> `'debug_test'`).
  String get tutorialId {
    final filename = assetPath.split('/').last.replaceAll('.md', '');
    final numMatch = RegExp(r'^0*(\d+)_').firstMatch(filename);
    if (numMatch != null) return numMatch.group(1)!;
    return filename;
  }

  @override
  String get path =>
      kind == FileKind.tutorial ? '/tutorial/$tutorialId' : super.path;

  @override
  bool get skipRecent => true;

  @override
  Future<String> loadData(FileManager manager) async {
    Log.files.log("Loading asset: $assetPath");
    final activeLocale = LocaleController.currentLocale.value;
    if (activeLocale != null) {
      if (activeLocale.countryCode != null &&
          activeLocale.countryCode!.isNotEmpty) {
        final countryKey =
            '${activeLocale.languageCode}_${activeLocale.countryCode!.toLowerCase()}';
        final countryPath = assetPath.replaceAll(
          RegExp(r'\.md$'),
          '_$countryKey.md',
        );
        try {
          return await rootBundle.loadString(countryPath);
        } catch (_) {}
      }
      if (activeLocale.languageCode != 'en') {
        final localizedPath = assetPath.replaceAll(
          RegExp(r'\.md$'),
          '_${activeLocale.languageCode}.md',
        );
        try {
          return await rootBundle.loadString(localizedPath);
        } catch (_) {
          Log.files.log("Fallback to base asset: $assetPath");
        }
      }
    }
    return await rootBundle.loadString(assetPath);
  }

  @override
  Future<bool> saveData(String data, FileManager manager) async {
    return false;
  }

  @override
  String userDescription() {
    return "$title (tutorial)";
  }
}
