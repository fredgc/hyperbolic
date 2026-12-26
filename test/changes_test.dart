import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:hyperbolic/help.dart';
import 'package:hyperbolic/keyboard_detector.dart';
import 'package:hyperbolic/settings.dart';

void main() {
  group('Version comparison and Recent Changes trigger logic', () {
    test('parseVersion parses semver with optional build metadata', () {
      expect(Settings.parseVersion('2.0.0'), [2, 0, 0]);
      expect(Settings.parseVersion('2.0.36+4'), [2, 0, 36]);
      expect(Settings.parseVersion('2.1'), [2, 1, 0]);
      expect(Settings.parseVersion('mock version'), isNull);
      expect(Settings.parseVersion(''), isNull);
      expect(Settings.parseVersion(null), isNull);
    });

    test('compareVersions compares semantic versions accurately', () {
      expect(Settings.compareVersions('1.9.9', '2.0.0'), lessThan(0));
      expect(Settings.compareVersions('2.0.0', '2.0.0'), 0);
      expect(Settings.compareVersions('2.0.0+6', '2.0.0+1'), 0);
      expect(Settings.compareVersions('2.0.1', '2.0.0'), greaterThan(0));
      expect(Settings.compareVersions('3.0.0', '2.9.9'), greaterThan(0));
      expect(Settings.compareVersions('mock version', '2.0.0'), isNull);
    });

    test('computeShouldShowRecentChanges handles upgrades and bugfixes', () {
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: null,
          currentVersion: '2.0.0',
          importantVersion: '2.0.0',
        ),
        isTrue,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: '1.5.0',
          currentVersion: '2.0.0',
          importantVersion: '2.0.0',
        ),
        isTrue,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: '2.0.0',
          currentVersion: '2.0.0',
          importantVersion: '2.0.0',
        ),
        isFalse,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: '2.0.0',
          currentVersion: '2.0.36',
          importantVersion: '2.0.0',
        ),
        isFalse,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: '1.9.0',
          currentVersion: '2.0.36',
          importantVersion: '2.0.0',
        ),
        isTrue,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: null,
          currentVersion: '1.9.0',
          importantVersion: '2.0.0',
        ),
        isFalse,
      );
      expect(
        Settings.computeShouldShowRecentChanges(
          previousVersion: null,
          currentVersion: 'mock version',
          importantVersion: '2.0.0',
        ),
        isFalse,
      );
    });
  });

  group('HelpScreen HTTP decoding and SPA fallback detection', () {
    test('decodeHttpResponse decodes UTF-8 without charset header', () {
      final bytes = utf8.encode('Poincaré — “disk”');
      final response = http.Response.bytes(
        bytes,
        200,
        headers: {'content-type': 'text/html'},
      );
      expect(HelpScreen.decodeHttpResponse(response), 'Poincaré — “disk”');
    });

    test('isSpaFallback detects flutter_bootstrap.js', () {
      expect(
        HelpScreen.isSpaFallback(
          '<script src="flutter_bootstrap.js"></script>',
        ),
        isTrue,
      );
      expect(
        HelpScreen.isSpaFallback('<html><body><h1>Help</h1></body></html>'),
        isFalse,
      );
    });
  });

  group('KeyboardDetector', () {
    tearDown(() {
      KeyboardDetector.reset();
    });

    test('onKeyEvent flips hasKeyboard from false to true', () {
      KeyboardDetector.reset(overrideValue: false);
      expect(KeyboardDetector.hasKeyboard.value, isFalse);

      KeyboardDetector.onKeyEvent(
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.keyA,
          logicalKey: LogicalKeyboardKey.keyA,
          timeStamp: Duration.zero,
        ),
      );
      expect(KeyboardDetector.hasKeyboard.value, isTrue);
    });
  });
}
