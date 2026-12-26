import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:hyperbolic/file_holder.dart';
import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/scene.dart';
import 'package:hyperbolic/settings.dart';
import 'package:hyperbolic/upload.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Clipboard URL save and load', () {
    String? clipboardText;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      clipboardText = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboardText = (call.arguments as Map)['text'] as String?;
              return null;
            }
            if (call.method == 'Clipboard.getData') {
              return <String, dynamic>{'text': clipboardText};
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test('ClipboardHolder saves JSON as URL and loads it back cleanly', () async {
      final settings = Settings();
      final manager = FileManager(settings);
      final saveHolder = ClipboardHolder(true);

      final sampleScene = SceneData();
      sampleScene.title = "Hyperbolic Triangle";
      final sampleJson = jsonEncode(sampleScene);

      final saved = await saveHolder.saveData(sampleJson, manager);
      expect(saved, isTrue);
      expect(clipboardText, isNotNull);
      expect(clipboardText!, contains('/scene?json='));

      clipboardText =
          'https://hyperbolic.gchouse.org/scene?json=${Uri.encodeQueryComponent(sampleJson)}';
      final loadHolder = ClipboardHolder(false);
      final loadedJson = await loadHolder.loadData(manager);
      final loadedScene = SceneData.fromJsonString(loadedJson);
      expect(loadedScene.title, equals("Hyperbolic Triangle"));
    });

    test('ClipboardHolder loads hash-routed URL (#/scene?json=...)', () async {
      final settings = Settings();
      final manager = FileManager(settings);

      final sampleScene = SceneData();
      sampleScene.title = "Poincare Disk Geodesic";
      final sampleJson = jsonEncode(sampleScene);

      clipboardText =
          'https://hyperbolic.gchouse.org/#/scene?json=${Uri.encodeQueryComponent(sampleJson)}';
      final loadHolder = ClipboardHolder(false);
      final loadedJson = await loadHolder.loadData(manager);
      final loadedScene = SceneData.fromJsonString(loadedJson);
      expect(loadedScene.title, equals("Poincare Disk Geodesic"));
    });

    test(
      'ClipboardHolder saves and loads script URLs (?script=... and #/scene?script=...)',
      () async {
        final settings = Settings();
        final manager = FileManager(settings);
        const script = '# Shared Tutorial\n\n## 1. Step\n\n> ok\n';

        final saveHolder = ClipboardHolder(true, kind: FileKind.tutorial);
        final saved = await saveHolder.saveData(script, manager);
        expect(saved, isTrue);
        expect(clipboardText, isNotNull);
        expect(
          clipboardText!,
          startsWith('https://hyperbolic.gchouse.org/scene?script='),
        );

        final loadHolder = ClipboardHolder(false, kind: FileKind.tutorial);
        final loaded = await loadHolder.loadData(manager);
        expect(loaded, equals(script));

        clipboardText =
            'https://hyperbolic.gchouse.org/#/scene?script=${Uri.encodeQueryComponent(script)}';
        final loadedHash = await loadHolder.loadData(manager);
        expect(loadedHash, equals(script));
      },
    );

    test('JsonHolder.saveData copies updated scene URL to clipboard', () async {
      final settings = Settings();
      final manager = FileManager(settings);
      final holder = JsonHolder('{"title":"Old"}');
      const updated = '{"title":"Updated"}';

      final saved = await holder.saveData(updated, manager);
      expect(saved, isTrue);
      expect(holder.id, equals(updated));
      expect(clipboardText, isNotNull);
      expect(clipboardText!, contains('/scene?json='));
    });
  });
}
