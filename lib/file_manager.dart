import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'drive.dart';
import 'file_holder.dart';
import 'geometry.dart';
import 'l10n/l10n_extension.dart';
import 'local_file.dart';
import 'local_macro.dart';
import 'menus.dart';
import 'name.dart';
import 'navigation.dart';
import 'printer.dart';
import 'recent_file.dart';
import 'scene.dart';
import 'settings.dart';
import 'upload.dart';
import 'script.dart';
import 'tutorials.g.dart';
import 'js_stub.dart' if (dart.library.html) 'js_interface.dart';
import 'platform_stub.dart' if (dart.library.io) 'platform_io.dart';

enum LoadingStatus { notInitialized, initialized, loading, loaded, error }

class ContextHolder {
  String source;
  BuildContext? context;
  ContextHolder(this.source, this.context);
}

class FileAndScene {
  FileHolder holder = FileHolder("");
  SceneView? scene;
  @override
  String toString() => "$holder ($scene)";
  void dispose() {
    scene?.dispose();
  }
}

class FileManager {
  final Settings settings;
  GeometryKind defaultGeometry;
  ValueNotifier<bool> unsaved = ValueNotifier(false);
  ValueNotifier<TutorialController?> activeTutorial = ValueNotifier(null);
  FileAndScene? _stashedUserScene;
  FileAndScene current = FileAndScene();
  FileAndScene previous = FileAndScene();
  Object? exception;
  Object? lastError;
  String rawBlob = "";
  bool isTesting = false;
  bool _checkedInitialBaseUri = false;

  /// Builds the `/scene` route preserving active `drive` ID and non-default
  /// `geometry` query parameters (works on staging, localhost, and production).
  String buildSceneRoute({GeometryKind? geometry}) {
    final params = <String, String>{};
    final g = geometry ?? current.scene?.data.geometry ?? defaultGeometry;
    if (g != GeometryKind.hyperbolic) {
      params['geometry'] = g.id;
    }
    if (current.holder is DriveHolder && current.holder.id.isNotEmpty) {
      params['drive'] = current.holder.id;
    }
    return Uri(
      path: '/scene',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  /// Updates the browser address bar to match the active scene's `geometry`
  /// and `drive` ID without triggering a reload or changing the host.
  void syncAddressBar({GeometryKind? geometry}) {
    final ctx = _context.context;
    if (ctx == null || !ctx.mounted) return;
    fixAddressBar(ctx, buildSceneRoute(geometry: geometry));
  }

  void _resetRouteToScene() {
    final ctx = _context.context;
    if (ctx == null || !ctx.mounted) return;
    final router = GoRouter.maybeOf(ctx);
    if (router == null) return;
    final target = buildSceneRoute();
    final currentUri = router.routerDelegate.currentConfiguration.uri;
    if (currentUri.toString() != target) {
      router.go(target);
    }
  }

  void finishTutorial() {
    if (activeTutorial.value != null) {
      final tutorialTitle = activeTutorial.value!.tutorial.title;
      final holder = current.holder;
      if (holder is AssetHolder && holder.kind == FileKind.tutorial) {
        settings.markTutorialCompleted(holder.assetPath);
      }
      activeTutorial.value?.dispose();
      activeTutorial.value = null;
      // Discard stashed scene so the tutorial scene remains!
      _stashedUserScene?.dispose();
      _stashedUserScene = null;
      // Keep scene and convert holder to an editable FileHolder with tutorial title.
      current.holder = FileHolder("");
      current.holder.title = tutorialTitle;
      if (current.scene != null) {
        current.scene!.data.title = tutorialTitle;
      }
      unsaved.value = true;
      status = LoadingStatus.loaded;
      _resetRouteToScene();
      notify();
    }
  }

  void closeTutorial({bool keepScene = true}) {
    if (keepScene) {
      finishTutorial();
    } else {
      if (activeTutorial.value != null) {
        activeTutorial.value?.dispose();
        activeTutorial.value = null;
        if (_stashedUserScene != null) {
          current.dispose();
          current = _stashedUserScene!;
          _stashedUserScene = null;
          status = LoadingStatus.loaded;
          unsaved.value = false;
        }
        _resetRouteToScene();
        notify();
      }
    }
  }

  bool startTutorial(Tutorial tutorial) {
    final available = [...settings.builtInMacros, ...settings.userMacros];
    final missing = tutorial.missingMacros(available);
    if (missing.isNotEmpty) {
      final msg =
          'Cannot run tutorial "${tutorial.title}": required macro(s) not '
          'loaded: ${missing.join(', ')}.';
      final ctx = context;
      if (ctx != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg)));
      }
      return false;
    }
    if (activeTutorial.value != null) {
      activeTutorial.value?.dispose();
    }
    if (current.scene != null) {
      current.scene!.data.title = tutorial.title;
      current.holder.title = tutorial.title;
      activeTutorial.value = TutorialController(current.scene!, tutorial);
      notify();
      return true;
    }
    return false;
  }

  // XXX This seems hacky.
  ContextHolder _context = ContextHolder("empty", null);
  void setContext(String source, BuildContext context) {
    // Log.files.log("ORANGE: set context = $source for $this");
    _context = ContextHolder(source, context);
  }

  BuildContext? get context {
    return _context.context;
  }

  LoadingStatus _status = LoadingStatus.notInitialized;
  final StreamController<LoadingStatus> _statusStream =
      StreamController<LoadingStatus>.broadcast();

  RecentFiles recent = RecentFiles();
  RecentFiles recentMacros = RecentFiles(storageKey: 'recent_macros');
  MyDriveAccess driveAccess = MyDriveAccess();

  FileManager(this.settings, {GeometryKind? defaultGeometry})
    : defaultGeometry = defaultGeometry ?? GeometryKind.fromUri(Uri.base);

  LoadingStatus get status {
    return _status;
  }

  void notify() {
    // Log.files.log("BLUE: file manager notify this=$this.");
    if (_statusStream.hasListener) _statusStream.add(_status);
  }

  set status(LoadingStatus newStatus) {
    _status = newStatus;
    if (_statusStream.hasListener) {
      _statusStream.add(_status);
    } else {
      Log.files.log("RED: No status listeners.");
    }
  }

  // Emits the current status and all subsequent status updates without an
  // async* subscription gap that could drop synchronous/fast transitions.
  Stream<LoadingStatus> statusStream() {
    late StreamController<LoadingStatus> controller;
    StreamSubscription<LoadingStatus>? sub;
    controller = StreamController<LoadingStatus>(
      onListen: () {
        sub = _statusStream.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        controller.add(_status);
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  static const MethodChannel _intentChannel = MethodChannel(
    'org.gchouse.hyperbolic/intent',
  );

  Future<void> _openFromIntentPayload(dynamic args) async {
    if (args is! Map) return;
    final content = args['content']?.toString();
    if (content == null || content.isEmpty) return;
    final rawName = args['name']?.toString();
    final rawMime = args['mimeType']?.toString();
    await openExternalContent(
      content,
      name: (rawName != null && rawName.isNotEmpty) ? rawName : null,
      mimeType: (rawMime != null && rawMime.isNotEmpty) ? rawMime : null,
    );
  }

  Future<void> initialize() async {
    // Log.files.log("BLUE: Initialize file manager.");
    await dsleep("file_manager", 5);

    await LocalFileHolder.initialize();
    await LocalMacroHolder.initialize();
    await DownloadManager.initialize();
    await driveAccess.initialize();
    await recent.initialize();
    await recentMacros.initialize();

    // XXX add this here? Instead of for menus?
    unsaved.addListener(notify);
    recent.addListener(notify);
    initUnsavedCallback(this);

    if (current.holder.kind != FileKind.tutorial) {
      current.scene = SceneView(
        this,
        settings,
        SceneData(geometry: defaultGeometry),
      );
    }
    previous.scene = SceneView(
      this,
      settings,
      SceneData(geometry: defaultGeometry),
    );

    status = LoadingStatus.initialized;
    bool loadedFromIntent = false;
    if (isAndroidPlatform && !isTesting && !driveAccess.isTesting) {
      _intentChannel.setMethodCallHandler((call) async {
        if (call.method == 'openFile') {
          await _openFromIntentPayload(call.arguments);
        }
      });
      try {
        final initial = await _intentChannel.invokeMethod<dynamic>(
          'getInitialFile',
        );
        if (initial != null) {
          loadedFromIntent = true;
          await _openFromIntentPayload(initial);
        }
      } catch (_) {
        // Platform does not implement the Android intent channel.
      }
    }
    if (!loadedFromIntent) {
      await reload();
    }
    // Log.files.log("Done with reload in initialization.");
  }

  // XXX What about when current has an error. Don't do this.
  void setCurrent(FileHolder holder) {
    // If opening a tutorial and currently on a regular scene, stash it.
    if (holder.kind == FileKind.tutorial &&
        current.holder.kind == FileKind.scene &&
        current.scene != null &&
        _stashedUserScene == null) {
      _stashedUserScene = current;
    } else {
      if (current.scene != null) {
        previous.dispose();
        previous = current;
      }
    }
    current = FileAndScene();
    current.holder = holder;
    exception = null;
    unsaved.value = false;
  }

  // When there was an error, we might want to pop back to the previous valid scene.
  void popCurrentFile(BuildContext? context) {
    // Log.files.log("RED: maybe therew as an error?");
    // Log.files.log("CYAN: Popping from ${current} to $previous");
    exception = null;
    status = LoadingStatus.loaded;
    unsaved.value = false; //XXX -- is this true? -- make it current?
    current = previous;
    previous = FileAndScene();
    previous.scene = SceneView(this, settings, SceneData());
    _resetRouteToScene();
  }

  /// Looks up a built-in tutorial by number (e.g. `'7'` or `'07'`) or filename
  /// slug (e.g. `'debug_test'`).
  AssetHolder? findTutorial(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final numericTarget = int.tryParse(normalized);
    for (final t in builtInTutorials) {
      if (numericTarget != null) {
        final tNum = int.tryParse(t.tutorialId);
        if (tNum == numericTarget) return t;
      }
      final slug = t.assetPath
          .split('/')
          .last
          .replaceAll('.md', '')
          .toLowerCase();
      if (t.tutorialId.toLowerCase() == normalized || slug == normalized) {
        return t;
      }
    }
    return null;
  }

  // Handle incoming deep-link navigation parameters (Google Drive, shared JSON,
  // local file, or /tutorial/:id). Plain /scene visits do not overwrite state.
  void checkNavigation(Map<String, String> parameters) {
    final effectiveParams = <String, String>{
      if (!_checkedInitialBaseUri) ...Uri.base.queryParameters,
      ...parameters,
    };
    _checkedInitialBaseUri = true;
    FileHolder? holder;
    if (effectiveParams['tutorial'] != null) {
      holder = findTutorial(effectiveParams['tutorial']!);
    } else if (effectiveParams['drive'] != null) {
      holder = DriveHolder(effectiveParams['drive']!);
    } else if (effectiveParams['state'] != null) {
      try {
        final stateJson = jsonDecode(effectiveParams['state']!);
        if (stateJson is Map &&
            stateJson['ids'] is List &&
            (stateJson['ids'] as List).isNotEmpty) {
          final fileId = (stateJson['ids'] as List).first.toString();
          holder = DriveHolder(fileId);
        }
      } catch (_) {}
    } else if (effectiveParams['script'] != null) {
      holder = ScriptHolder(effectiveParams['script']!);
    } else if (effectiveParams['json'] != null) {
      holder = JsonHolder(effectiveParams['json']!);
    } else if (effectiveParams['local'] != null) {
      holder = LocalFileHolder(effectiveParams['local']!);
    }
    if (holder == null || holder.path == current.holder.path) {
      // Log.files.log("CYAN: checkNavigation already at ${current}, holder=$holder");
      return;
    }
    // Log.files.log("CYAN: checkNavigation moving from ${current} to $holder.");
    Future.microtask(() {
      if (holder!.path != current.holder.path) {
        loadFile(holder, navigate: false);
      }
    });
  }

  /// Cancels any active creation/macro and resets the active tool to Select.
  void cancelActiveTool() {
    final scene = current.scene;
    if (scene == null) return;
    scene.cancelActiveCreation();
    scene.clearActiveMacro();
    if (scene.currentTool.value != HyperbolicTool.select) {
      scene.currentTool.value = HyperbolicTool.select;
    }
    scene.requestRepaintScene();
  }

  Future<void> loadFile(FileHolder holder, {bool navigate = true}) async {
    // Log.files.log("BLUE: loadFile $holder, status = $status");
    cancelActiveTool();
    if (status == LoadingStatus.loaded) {
      bool saved = await checkSave(_context.context);
      if (!saved) return;
    }
    if (navigate && holder is DriveHolder) {
      bool authorized = await driveAccess.checkAuthorization();
      if (!authorized) {
        if (_context.context != null && _context.context!.mounted) {
          authorized = await driveAccess.getAuthorization(_context.context);
        }
        if (!authorized) {
          Log.files.log("User cancelled drive authorization or is logged out.");
          return;
        }
      }
    }
    setCurrent(holder);
    if (navigate) _resetRouteToScene();
    // Log.files.log("Waiting on reload ${current}");
    await reload();
    // Log.files.log("Done with reload ${current}");
    // Log.files.log("check holder = $holder");
  }

  /// Detects whether loaded content represents a markdown script (macro or
  /// tutorial) rather than a JSON scene, using MIME type, filename, and content
  /// heuristics.
  static bool isScriptContent(
    String content, {
    String? mimeType,
    String? filename,
  }) {
    if (MyDriveAccess.isScriptMimeType(mimeType)) return true;
    if (MyDriveAccess.isScriptFilename(filename)) return true;
    final trimmed = content.trimLeft();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) return false;
    if (trimmed.startsWith('# ') || trimmed.startsWith('>')) return true;
    return false;
  }

  /// Opens external file content (for example, from an Android ACTION_VIEW
  /// intent) and automatically routes scenes vs scripts.
  Future<void> openExternalContent(
    String content, {
    String? name,
    String? mimeType,
  }) async {
    final bool isScript = isScriptContent(
      content,
      mimeType: mimeType,
      filename: name,
    );
    final String fallbackName = isScript
        ? 'imported${MyDriveAccess.scriptExtension}'
        : 'imported${MyDriveAccess.sceneExtension}';
    final holder =
        UploadHolder(
            (name != null && name.trim().isNotEmpty)
                ? name.trim()
                : fallbackName,
          )
          ..data = content
          ..kind = isScript ? FileKind.tutorial : FileKind.scene;
    await loadFile(holder, navigate: false);
  }

  Future<void> reload() async {
    bool saved = await checkSave(_context.context);
    if (!saved) return;
    //Cache the holder to prevent a race condition.
    FileHolder holder = current.holder;
    if (status == LoadingStatus.notInitialized) {
      // This happens if the app is loaded from a deep link and
      // we know what file to load before initialization is complete.
      // After initialization is complete, LoadFile is called again.
      // Log.files.log("CYAN: Not loading ${holder} because manager not initialized.");
      return;
    }
    // Log.files.log("BLUE: Start reload of $holder");
    status = LoadingStatus.loading;
    String blob = "not loaded";
    try {
      if (holder is DriveHolder) {
        bool authorized = await driveAccess.checkAuthorization();
        if (!authorized) {
          if (_context.context != null && _context.context!.mounted) {
            authorized = await driveAccess.getAuthorization(_context.context);
          }
          if (!authorized) {
            throw Exception(
              "Not logged in or permissions not granted for Google Drive.",
            );
          }
        }
      }
      // Log.files.log("reload $holder");
      await dsleep("reload-${holder.tag}", 5);
      blob = await holder.loadData(this);
      rawBlob = blob;
      final String? detectedMime = holder is DriveHolder
          ? holder.mimeType
          : null;
      final String? detectedFilename = holder is UploadHolder
          ? holder.filename
          : (holder is DriveHolder ? holder.file?.name ?? holder.title : null);
      final bool isScript =
          holder.kind == FileKind.tutorial ||
          isScriptContent(
            blob,
            mimeType: detectedMime,
            filename: detectedFilename,
          );
      if (isScript) {
        holder.kind = FileKind.tutorial;
      }

      // External macro scripts (from Drive, local upload, or Android intent)
      // register as a custom macro tool and keep the user's scene intact.
      if (isScript && holder is! AssetHolder) {
        final macro = MacroDefinition.fromMarkdown(
          blob,
          driveFileId: holder is DriveHolder ? holder.id : null,
        );
        if (macro.steps.isNotEmpty && macro.validate().isEmpty) {
          if (!identical(holder, current.holder)) return;
          await settings.saveUserMacro(macro);
          final restoredScene =
              _stashedUserScene?.scene ??
              previous.scene ??
              SceneView(this, settings, SceneData());
          final restoredHolder = _stashedUserScene?.holder ?? previous.holder;
          _stashedUserScene = null;
          previous = FileAndScene();
          previous.scene = SceneView(this, settings, SceneData());
          current = FileAndScene()
            ..holder = restoredHolder
            ..scene = restoredScene;
          current.scene!.selectMacro(macro);
          unsaved.value = false;
          status = LoadingStatus.loaded;
          notify();
          return;
        }
      }

      SceneData scene;
      Tutorial? tutorial;
      if (isScript) {
        final targetGeometry = current.scene?.data.geometry ?? defaultGeometry;
        tutorial = Tutorial.fromMarkdown(blob, geometry: targetGeometry);
        scene = SceneData(geometry: targetGeometry);
        scene.title = tutorial.title;
        holder.title = tutorial.title;
      } else {
        if (activeTutorial.value != null) {
          activeTutorial.value?.dispose();
          activeTutorial.value = null;
        }
        _stashedUserScene?.dispose();
        _stashedUserScene = null;
        if (blob == "") {
          scene = SceneData(geometry: defaultGeometry);
        } else {
          scene = SceneData.fromJsonString(blob);
        }
      }
      if (!identical(holder, current.holder)) {
        // loadFile must have been called on top of this instance. Give up.
        // Log.files.log("XXX: done loading $holder, but it is not same as ${current}");
        return;
      }
      if (!isScript) {
        syncAddressBar(geometry: scene.geometry);
        if (holder is DriveHolder &&
            holder.title.isNotEmpty &&
            holder.title != "-unknown-") {
          scene.title = holder.title;
        } else {
          holder.title = scene.title;
        }
        if (holder is DriveHolder && holder.file?.description != null) {
          String driveDesc = holder.file!.description!.trim();
          if (driveDesc.isNotEmpty &&
              (scene.description.isEmpty ||
                  driveDesc !=
                      "A hyperbolic diagram created with the Hyperbolic Drawing Tool.\nhttps://hyperbolic.gchouse.org")) {
            scene.description = driveDesc;
          }
        }
      }
      unsaved.value = false;
      if (!isScript) {
        recent.add(holder);
      }
      current.scene = SceneView(this, settings, scene);
      if (tutorial != null) {
        startTutorial(tutorial);
      }
      status = LoadingStatus.loaded;
      Log.files.log("CYAN: Loaded scene for $holder");
      if (scene.isLegacy &&
          _context.context != null &&
          _context.context!.mounted) {
        showDialog<void>(
          context: _context.context!,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Legacy File Format"),
              content: const Text(
                "This file was saved by an older version of the "
                "Hyperbolic Drawing Tool. It has been loaded "
                "successfully.\n\n"
                "If you save the file, it will be converted to "
                "the new file format.",
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text("OK"),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        );
      }
    } catch (ex) {
      Log.errors.log("Error loading ${holder.type} '${holder.title}': $ex");
      if (ex is Error) {
        Log.files.log("(file_manager says) Stack Trace: ${ex.stackTrace}");
      }
      // Log.files.log("Reload error $ex");
      // Log.files.log("Data = $blob");
      if (!identical(holder, current.holder)) {
        // loadFile must have been called on top of this instance. Give up.
        // Log.files.log("XXX: exception when loading $holder, but not curent ${current}");
        return;
      }
      exception = ex;
      unsaved.value = false;
      status = LoadingStatus.error;
    }
  }

  void loadFromRawJson(String rawJson) {
    try {
      rawBlob = rawJson;
      SceneData scene = SceneData.fromJsonString(rawJson);
      unsaved.value = true;
      current.scene = SceneView(this, settings, scene);
      exception = null;
      status = LoadingStatus.loaded;
    } catch (ex) {
      exception = ex;
      status = LoadingStatus.error;
    }
  }

  void makeNew() {
    // Log.files.log("XXX makeNew. unsaved=${unsaved.value}");
    loadFile(FileHolder(""));
  }

  void change() {
    unsaved.value = true;
  }

  // Only mark the file as changed if there are objects. This is called when
  // time or velocity change.
  void maybeChange() {
    // Log.files.log("BLUE: maybeChange. unsaved was ${unsaved.value}");
    if (current.scene != null && current.scene!.data.drawables.isNotEmpty) {
      // Log.files.log("RED: now unsaved = true. this=$this, scene=${current.scene}");
      unsaved.value = true;
    }
  }

  void clearUnsaved() {
    current.scene?.undoManager.markSaved();
    unsaved.value = false;
    // Log.files.log("Cleared unsaved.");
  }

  Future<bool> open() async {
    // Log.files.log("action Open.. unsaved=${unsaved.value}");
    cancelActiveTool();
    bool saved = await checkSave(_context.context);
    if (!saved) {
      // Log.files.log("Skipping open because checkSave returned false.");
      return false;
    }
    // Log.files.log("Open file for $this, context from ${_context.source}");
    if (_context.context == null) {
      Log.files.log("XXX --- open with null context.");
      return false;
    }
    FileChooser chooser = FileChooser(_context.context!, this, load: true);
    FileHolder? file = await chooser.choose();
    if (file == null) {
      return false;
    }
    // Log.files.log("BLUE: from open, calling loadFile $file");
    await loadFile(file);
    // Log.files.log("BLUE: after open $file");
    // XXX deal with errors.
    return true;
  }

  Future<bool> save() async {
    if (status != LoadingStatus.loaded) {
      Log.files.log("RED: trying to save while not loaded.");
      return false;
    }
    if (current.scene == null) {
      Log.files.log("RED: trying to save while viewer is null.");
      return false;
    }
    SceneView viewer = current.scene!;
    Log.files.log("action save. current = $current.. unsaved=${unsaved.value}");
    if (viewer.data.title == "Untitled Drawing" &&
        _context.context != null &&
        !isTesting) {
      Log.files.log("untitled, prompting for new title.");
      final titleController = TextEditingController(text: viewer.data.title);
      bool? confirmed = await showDialog<bool>(
        context: _context.context!,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(context.l10n.nameYourDrawing),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.nameDrawingPrompt),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.drawingTitleLabel,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                child: Text(context.l10n.cancel),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              TextButton(
                child: Text(context.l10n.save),
                onPressed: () {
                  if (titleController.text.trim().isNotEmpty) {
                    viewer.data.title = titleController.text.trim();
                  }
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      );
      if (confirmed != true) return false;
    }
    Log.files.log(
      "Trying to save '${viewer.data.title}', type = ${current.holder.type}.",
    );
    current.holder.title = viewer.data.title;
    var encoder = const JsonEncoder.withIndent("  ");
    String data = encoder.convert(viewer.data);
    bool saved = false;
    if ("empty" == current.holder.type) {
      return saveAs();
    }
    current.holder.wasCancelled = false;
    try {
      saved = await current.holder.saveData(data, this);
    } catch (e) {
      Log.files.log("Save Error: '$e.");
      lastError = e;
      saved = false;
    }
    await dsleep("save-${current.holder.tag}", 5);
    if (saved) {
      clearUnsaved();
      recent.add(current.holder);
      // Log.files.log("Done with save ${current}.");
      return true;
    }
    if (current.holder.wasCancelled) {
      return false;
    }
    if (lastError != null) {
      final errorMsg = lastError?.toString() ?? "Save failed";
      if (_context.context != null && _context.context!.mounted) {
        await showDialog<void>(
          context: _context.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Save Failed"),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    const Text('The attempt to save failed.'),
                    const SizedBox(height: 12),
                    ExpansionTile(
                      key: const ValueKey("expand_save_error_details"),
                      title: const Text(
                        "Expand Error Details",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SelectableText(
                            errorMsg,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }
      return false;
    }
    Log.files.log("Not saved, but no error. Trying to use saveAs.");
    return saveAs(current.holder);
  }

  Future<bool> saveAs([FileHolder? targetHolder]) async {
    Log.files.log("action save As.. unsaved=${unsaved.value}");
    if (_context.context == null) {
      Log.files.log("XXX --- saveAs with null context.");
      return false;
    }
    if (status != LoadingStatus.loaded) {
      Log.files.log("RED: trying to save while not loaded.");
      return false;
    }
    if (current.scene == null) {
      Log.files.log("RED: trying to save while viewer is null.");
      return false;
    }
    SceneView viewer = current.scene!;
    FileHolder? file = targetHolder;
    if (file == null) {
      FileChooser chooser = FileChooser(_context.context!, this, load: false);
      file = await chooser.choose();
    }
    if (file == null) {
      return false;
    }

    if (!isTesting) {
      String proposedTitle = viewer.data.title.isNotEmpty
          ? viewer.data.title
          : file.title;
      final existingTitles = <String>{
        for (final entry in LocalFileHolder.titles.entries)
          if (!(file is LocalFileHolder && entry.key == file.id)) entry.value,
        for (final r in recent.toList()) r.title,
        ...DriveState.lastFetchedNames,
      };
      if ((file is LocalFileHolder && file.isNew) ||
          (file is DriveHolder && file.id == DriveHolder.createString) ||
          file is UploadHolder) {
        proposedTitle = NameGuess.nextAvailableName(
          proposedTitle,
          existingTitles,
        );
      }
      final titleController = TextEditingController(text: proposedTitle);
      final descController = TextEditingController(
        text: viewer.data.description,
      );

      bool? confirmed = await showDialog<bool>(
        context: _context.context!,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Confirm Properties Before Saving"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: "Title"),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: "Description"),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              TextButton(
                child: const Text('Save'),
                onPressed: () {
                  viewer.data.title = titleController.text;
                  file!.title = titleController.text;
                  viewer.data.description = descController.text;
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          );
        },
      );

      if (confirmed != true) return false;
    } else {
      file.title = viewer.data.title;
    }

    var encoder = const JsonEncoder.withIndent("  ");
    String data = encoder.convert(viewer.data);
    bool saved = false;
    file.wasCancelled = false;
    try {
      saved = await file.saveData(data, this);
    } catch (e) {
      lastError = e;
      saved = false;
    }
    await dsleep("saveas-${current.holder.tag}", 5);
    // Log.files.log("Done with saving $file.");
    if (!saved) {
      if (file.wasCancelled) {
        return false;
      }
      Log.files.log("XXX figure out why and share error with user?");
      final errorMsg =
          lastError?.toString() ??
          "Save failed for file ${file.userDescription()}";
      if (_context.context != null && _context.context!.mounted) {
        await showDialog<void>(
          context: _context.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Save Failed"),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    const Text('The attempt to save failed.'),
                    const SizedBox(height: 12),
                    ExpansionTile(
                      key: const ValueKey("expand_save_error_details"),
                      title: const Text(
                        "Expand Error Details",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SelectableText(
                            errorMsg,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }
      return false;
    }
    // Don't move current to previous, just change the file holder.
    // Log.files.log("Current changes $current to holder $file");
    current.holder = file;
    recent.add(file);
    clearUnsaved();
    // Log.files.log("Done with saveAs ${current}.");
    return true;
  }

  Future<void> editDescription(BuildContext context) async {
    if (status != LoadingStatus.loaded || current.scene == null) return;
    SceneView viewer = current.scene!;
    FileHolder holder = current.holder;

    final titleController = TextEditingController(
      text: viewer.data.title.isNotEmpty ? viewer.data.title : holder.title,
    );
    final descController = TextEditingController(text: viewer.data.description);

    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Edit Properties"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Title"),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                viewer.data.title = titleController.text;
                holder.title = titleController.text;
                viewer.data.description = descController.text;
                unsaved.value = true;
                Navigator.of(context).pop();
                notify();
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> share() async {
    Log.files.log("Share.. unsaved=${unsaved.value}");
    return false;
  }

  Future<void> logout() async {
    Log.files.log("Logout.. unsaved=${unsaved.value}");
    await driveAccess.logout();
  }

  MyMenu makeMenu() {
    MyMenu menu = MyMenu("File");
    void updateItems() {
      menu.items = [
        for (var r in recent.toList())
          MyMenuItem(
            r.userDescription(),
            callback: () {
              // Log.files.log("CYAN: recent choosen $r");
              loadFile(r);
            },
          ),
        MyMenuItem("New", callback: makeNew, key: LogicalKeyboardKey.keyN),
        MyMenuItem("Open", callback: open, key: LogicalKeyboardKey.keyO),
        MyMenuItem("Reload", callback: reload),
        MyMenuItem(
          "Save",
          callback: save,
          isEnabledCallback: () => unsaved.value,
          key: LogicalKeyboardKey.keyS,
        ),
        MyMenuItem("Save As", callback: saveAs),
        MyMenuItem(
          "Edit Description",
          callback: () {
            if (_context.context != null) {
              editDescription(_context.context!);
            }
          },
        ),
        if (Settings.kDebugEnabled && Settings.debugEnabled)
          MyMenuItem("Share", callback: share),
        MyMenuItem("Log Out", callback: logout),
      ];
      menu.rebuild();
    }

    updateItems();
    unsaved.addListener(menu.rebuild);
    recent.addListener(updateItems);
    return menu;
  }

  List<AssetHolder> get builtInTutorials => getBuiltInTutorials();

  MyMenu makeTutorialMenu([MyMenu? existingMenu]) {
    MyMenu menu = existingMenu ?? MyMenu("Tutorials");
    final currentLang = LocaleController.localeKey(
      LocaleController.currentLocale.value,
    );
    final geom = current.scene?.data.geometry ?? GeometryKind.hyperbolic;
    menu.items = [
      for (var tutorial in builtInTutorials)
        MyMenuItem(
          tutorial.titleForLocale(currentLang),
          tip: tutorial.descriptionForGeometry(geom),
          callback: () {
            loadFile(tutorial);
          },
        ),
    ];
    return menu;
  }

  // Returns true if the user has saved or wants to abandon. Returns false
  // if the user wants to cancel the current action.
  Future<bool> checkSave(BuildContext? parentContext) async {
    // Log.files.log("checkSave. unsaved=${unsaved.value}, context = ${_context.source}");
    if (!unsaved.value) return true;
    // XXX Can this ever be null?
    if (parentContext == null || !parentContext.mounted) return false;
    bool? result =
        await showDialog<bool>(
          context: parentContext,
          barrierDismissible: false, // user must tap button!
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(context.l10n.unsavedSceneTitle),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[Text(context.l10n.unsavedSceneMessage)],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  key: const ValueKey('check-discard'),
                  child: Text(context.l10n.discard),
                  onPressed: () {
                    // Log.files.log("CYAN: checksave discard.");
                    Navigator.of(context).pop(true);
                    // Log.files.log("CYAN: After pop - checksave discard.");
                  },
                ),
                TextButton(
                  key: const ValueKey('check-save'),
                  child: Text(context.l10n.save),
                  onPressed: () async {
                    bool result = await save();
                    // Log.files.log("CYAN: checksave save $result.");
                    if (!context.mounted) return;
                    Navigator.of(context).pop(result);
                    // Log.files.log("CYAN: After pop - check save $result.");
                  },
                ),
                TextButton(
                  key: const ValueKey('check-saveas'),
                  child: Text(context.l10n.menuSaveAs),
                  onPressed: () async {
                    // XXX handle error.
                    bool result = await saveAs();
                    // Log.files.log("CYAN: checksave save as $result.");
                    if (!context.mounted) return;
                    Navigator.of(context).pop(result);
                    // Log.files.log("CYAN: After pop - checksave saveas $result.");
                  },
                ),
                TextButton(
                  key: const ValueKey('check-cancel'),
                  child: Text(context.l10n.cancel),
                  onPressed: () {
                    // Log.files.log("CYAN: checksave cancel.");
                    Navigator.of(context).pop(false);
                    // Log.files.log("CYAN: After pop - checksave cancel.");
                  },
                ),
              ],
            );
          },
        ) ??
        false; // Assume false if null return value.
    if (result) {
      unsaved.value = false;
    }
    return result;
  }

  void dumpDebugInfo() {
    Log.dump.log("Current file holder = $current, viewer=${current.scene}");
    Log.dump.log("Previous file = $previous, viewer=${previous.scene}");
    // List<FileHolder> r = recent.toList();
    // for (int i = 0; i < r.length; i++) {
    //   Log.files.log(" Recent $i: ${r[i]}");
    // }
  }
}

abstract class OneTab extends StatefulWidget {
  final String title;
  final bool load;
  final RecentFiles recent;

  const OneTab(this.title, this.load, this.recent, {super.key});
}

class ClipboardRow extends StatefulWidget {
  final bool load;
  const ClipboardRow(this.load, {super.key});

  @override
  State<ClipboardRow> createState() {
    return ClipboardRowState();
  }
}

class ClipboardRowState extends State<ClipboardRow> {
  bool makeUrl = false;

  @override
  Widget build(BuildContext context) {
    // XXX Turn into a ListTile.  (how to do checkbox?)
    return Row(
      children: [
        ElevatedButton(
          child: Text(
            widget.load ? "Load from Clipboard" : "Copy to Clipboard",
          ),
          onPressed: () {
            // XXX Does not work on web.
            // Log.files.log("CYAN: clipboard holder pop");
            Navigator.of(context).pop(ClipboardHolder(makeUrl));
            // Log.files.log("CYAN: After pop - clipboard.");
          },
        ),
        if (!widget.load) Text(context.l10n.copyAsUrl),
        if (!widget.load)
          Checkbox(
            value: makeUrl,
            onChanged: (bool? value) => setState(() {
              // Log.files.log("Checkbox changed to $value");
              if (value != null) makeUrl = value;
            }),
          ),
      ],
    );
  }
}

class RecentTab extends OneTab {
  final FileHolder current;
  const RecentTab(bool load, RecentFiles recent, this.current, {super.key})
    : super("Recent", load, recent);
  @override
  State<OneTab> createState() => RecentTabState();
}

class RecentTabState extends State<RecentTab> {
  @override
  void initState() {
    super.initState();
    // Log.files.log("Init State for Recent tabs.");
    // Add listener to rebuild if list changes.
  }

  @override
  Widget build(BuildContext context) {
    // Log.files.log("Building recent tab with ${widget.recent.length} recent files.");
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        UploadRow(widget.load, widget.current, recent: widget.recent),
        ClipboardRow(widget.load),
        for (var (index, r) in widget.recent.toList().indexed)
          if (r.kind != FileKind.tutorial)
            ListTile(
              key: ValueKey('open-recent-$index'),
              leading: const Icon(Icons.file_open),
              onTap: () {
                // Log.files.log("BLUE: recent choosen $r");
                Navigator.of(context).pop(r);
                // Log.files.log("BLUE: After pop - recent $r.");
              },
              title: Text(
                r.userDescription(),
                softWrap: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                key: ValueKey('forget-recent-$index'),
                icon: const Icon(Icons.playlist_remove),
                // Other possible icons:
                // Icons.bookmark_remove, highlight_remove, playlist_remove,
                // remove_circle,
                tooltip: context.l10n.removeFromRecentTooltip,
                onPressed: () {
                  setState(() {
                    // Log.files.log("BLUE: button remove recent $r");
                    widget.recent.remove(r);
                  });
                },
              ),
            ),
      ],
    );
  }
}

class FileChooser {
  BuildContext context;
  FileManager fileManager;
  bool load;

  FileChooser(this.context, this.fileManager, {required this.load});

  Future<FileHolder?> choose() {
    final tabs = <OneTab>[
      RecentTab(load, fileManager.recent, fileManager.current.holder),
      LocalFileTab(load, fileManager.recent), // Combine with recent?
      DriveTab(load, fileManager, fileManager.recent),
    ];

    return showDialog<FileHolder?>(
      context: context,
      builder: (BuildContext context) => Dialog(
        child: DefaultTabController(
          initialIndex: 0,
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              title: Text(context.l10n.chooseAFile),
              actions: <Widget>[
                ElevatedButton(
                  child: const Icon(Icons.close),
                  onPressed: () {
                    // Log.files.log("BLUE: Choose a file. Cancel.");
                    Navigator.of(context).pop(null);
                    // Log.files.log("BLUE: After pop - cancel / close tab.");
                  },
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
    );
  }
}
