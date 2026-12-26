import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/drive/v3.dart' show File, Media;
import 'package:googleapis_auth/googleapis_auth.dart' as auth;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:hyperbolic/drive.dart';
import 'package:hyperbolic/file_holder.dart';
import 'package:hyperbolic/file_manager.dart';
import 'package:hyperbolic/l10n/app_localizations.dart';
import 'package:hyperbolic/my_app.dart';
import 'package:hyperbolic/recent_file.dart';
import 'package:hyperbolic/script.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Hyperbolic Drawing Tool',
      packageName: 'org.gchouse.hyperbolic',
      version: '1.0.0',
      buildNumber: '4',
      buildSignature: 'signature',
    );
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('Drive subsystem unit tests', () {
    test('TokenStorage saveCredentials and getTokens', () async {
      final expiry = DateTime.now().toUtc().add(const Duration(hours: 1));
      final credentials = auth.AccessCredentials(
        auth.AccessToken('Bearer', 'test_access_token', expiry),
        'test_refresh_token',
        [MyDriveAccess.scopes.first],
        idToken: 'test_id_token',
      );

      await TokenStorage.saveCredentials(credentials);
      final tokens = await TokenStorage.getTokens();

      expect(tokens, isNotNull);
      expect(tokens!['access_token'], equals('test_access_token'));
      expect(tokens['refresh_token'], equals('test_refresh_token'));
      expect(tokens['id_token'], equals('test_id_token'));
      expect(tokens['expiry_date'], equals(expiry.toIso8601String()));
    });

    test('TokenStorage clearTokens', () async {
      final expiry = DateTime.now().toUtc().add(const Duration(hours: 1));
      final credentials = auth.AccessCredentials(
        auth.AccessToken('Bearer', 'test_access_token', expiry),
        'test_refresh_token',
        [MyDriveAccess.scopes.first],
      );

      await TokenStorage.saveCredentials(credentials);
      expect(await TokenStorage.getTokens(), isNotNull);

      await TokenStorage.clearTokens();
      expect(await TokenStorage.getTokens(), isNull);
      expect(await TokenStorage.getUserInfo(), isNull);
    });

    test('buildDriveQuery handles search terms and owner filters', () {
      expect(buildDriveQuery(''), equals(''));
      expect(buildDriveQuery('my_scene'), equals("name contains 'my_scene'"));
      expect(buildDriveQuery('owner:me'), equals("'me' in owners"));
      expect(
        buildDriveQuery('owner:test@example.com triangle'),
        equals("'test@example.com' in owners and name contains 'triangle'"),
      );
    });

    test(
      'MyDriveAccess uses driveFileScope, drive.install, and dual MIME types',
      () {
        expect(
          MyDriveAccess.scopes,
          equals([
            drive.DriveApi.driveFileScope,
            MyDriveAccess.driveInstallScope,
          ]),
        );
        expect(MyDriveAccess.mimeType, equals('application/hyperbolic'));
        expect(MyDriveAccess.sceneMimeType, equals('application/hyperbolic'));
        expect(
          MyDriveAccess.scriptMimeType,
          equals('application/hyperbolic-script'),
        );
        expect(
          MyDriveAccess.buildMimeTypeClause(MyDriveAccess.allMimeTypes),
          equals(
            "(mimeType = 'application/hyperbolic' or mimeType = 'application/hyperbolic-script')",
          ),
        );
        expect(
          MyDriveAccess.buildMimeTypeClause(const [
            MyDriveAccess.scriptMimeType,
          ]),
          equals("mimeType = 'application/hyperbolic-script'"),
        );
        expect(
          MyDriveAccess.isScriptMimeType('application/hyperbolic-script'),
          isTrue,
        );
        expect(
          MyDriveAccess.isScriptMimeType('application/hyperbolic'),
          isFalse,
        );
        expect(
          MyDriveAccess.isScriptFilename('bisector.hyperbolic.md'),
          isTrue,
        );
        expect(MyDriveAccess.isScriptFilename('scene.hyperbolic'), isFalse);
        expect(
          MyDriveAccess.ensureScriptFilename('Midpoint'),
          equals('Midpoint.hyperbolic.md'),
        );
        expect(
          MyDriveAccess.ensureScriptFilename('Midpoint.md'),
          equals('Midpoint.hyperbolic.md'),
        );
        expect(
          MyDriveAccess.ensureScriptFilename('Midpoint.hyperbolic.md'),
          equals('Midpoint.hyperbolic.md'),
        );
        expect(
          MyDriveAccess.ensureSceneFilename('Triangle'),
          equals('Triangle.hyperbolic'),
        );
      },
    );

    test('DriveHolder create and initial properties', () {
      final holder = DriveHolder.create();
      expect(holder.type, equals('drive'));
      expect(holder.id, equals('_new_'));
      expect(holder.path, equals('/scene?drive=_new_'));
      expect(holder.skipRecent, isFalse);
    });

    test('DriveHolder saveData creates new file via driveAccess', () async {
      final app = MyApp.fullApp();
      final mockAccess = TestMockDriveAccess();
      app.manager.driveAccess = mockAccess;

      final holder = DriveHolder.create();
      holder.title = 'Hyperbolic Tessellation';

      const jsonContent =
          '{"title": "Hyperbolic Tessellation", "description": "Poincaré Disk model"}';
      final success = await holder.saveData(jsonContent, app.manager);

      expect(success, isTrue);
      expect(holder.id, equals('created_drive_file_id'));
      expect(mockAccess.lastCreatedName, equals('Hyperbolic Tessellation'));
      expect(
        mockAccess.lastCreatedMimeType,
        equals(MyDriveAccess.sceneMimeType),
      );
    });

    test(
      'DriveHolder saveData saves scripts with scriptMimeType and .hyperbolic.md',
      () async {
        final app = MyApp.fullApp();
        final mockAccess = TestMockDriveAccess();
        app.manager.driveAccess = mockAccess;

        final holder = DriveHolder.create(
          kind: FileKind.tutorial,
          mimeType: MyDriveAccess.scriptMimeType,
        );
        holder.title = 'Custom Perp Bisector';

        final success = await holder.saveData(
          MacroDefinition.defaultTemplate,
          app.manager,
        );

        expect(success, isTrue);
        expect(
          mockAccess.lastCreatedName,
          equals('Custom Perp Bisector.hyperbolic.md'),
        );
        expect(
          mockAccess.lastCreatedMimeType,
          equals(MyDriveAccess.scriptMimeType),
        );
      },
    );

    test(
      'FileManager auto-detects Drive script vs scene by mimeType and extension',
      () async {
        final app = MyApp.fullApp();
        final mockAccess = TestMockDriveAccess()
          ..mockFileName = 'bisector.hyperbolic.md'
          ..mockFileMimeType = MyDriveAccess.scriptMimeType
          ..mockFileContent = MacroDefinition.defaultTemplate;
        app.manager.driveAccess = mockAccess;
        app.manager.isTesting = true;
        await app.initialize();
        await app.manager.statusStream().firstWhere(
          (s) => s == LoadingStatus.loaded,
        );

        // Open via Drive ?drive= style holder -> registers macro and activates it.
        await app.manager.loadFile(
          DriveHolder('script_drive_id'),
          navigate: false,
        );
        expect(app.settings.userMacros.length, equals(1));
        expect(
          app.settings.userMacros.first.driveFileId,
          equals('script_drive_id'),
        );
        expect(
          app.manager.current.scene?.activeMacro?.name,
          equals('Custom Perp. Bisector'),
        );

        // Open external tutorial content via openExternalContent -> starts tutorial.
        const tutorialMd = '''
# External Tutorial

## 1. Welcome

Read this step.

> ok
''';
        await app.manager.openExternalContent(
          tutorialMd,
          name: 'lesson.hyperbolic.md',
          mimeType: MyDriveAccess.scriptMimeType,
        );
        expect(app.manager.activeTutorial.value, isNotNull);
        expect(
          app.manager.activeTutorial.value!.tutorial.title,
          equals('External Tutorial'),
        );

        // Open external scene JSON via openExternalContent -> loads scene.
        await app.manager.openExternalContent(
          '{"title": "Imported Scene", "objects": [], "constraints": []}',
          name: 'diagram.hyperbolic',
          mimeType: MyDriveAccess.sceneMimeType,
        );
        expect(app.manager.activeTutorial.value, isNull);
        expect(app.manager.current.scene?.data.title, equals('Imported Scene'));
      },
    );

    test('DriveHolder loadData retrieves content stream', () async {
      final app = MyApp.fullApp();
      final mockAccess = TestMockDriveAccess();
      app.manager.driveAccess = mockAccess;

      final holder = DriveHolder('existing_id');
      final content = await holder.loadData(app.manager);

      expect(content, contains('mock_content'));
      expect(holder.title, equals('Remote Diagram'));
    });

    test('DriveHolder loadData throws when unauthenticated', () async {
      final app = MyApp.fullApp();
      final mockAccess = TestMockDriveAccess()..authenticated = false;
      app.manager.driveAccess = mockAccess;

      final holder = DriveHolder('missing_id');
      expect(() => holder.loadData(app.manager), throwsA(isA<Exception>()));
    });

    testWidgets('DriveAuthorizeWidget displays lastAuthError banner', (
      tester,
    ) async {
      final access = TestMockDriveAccess()
        ..authenticated = false
        ..lastAuthError = 'Sign-in failed (canceled): User cancelled';

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: DriveAuthorizeWidget(access, (_) {}))),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('drive-auth-error')), findsOneWidget);
      expect(
        find.text('Sign-in failed (canceled): User cancelled'),
        findsOneWidget,
      );
    });

    test('TokenStorage persists and clears granted_scopes', () async {
      final expiry = DateTime.now().toUtc().add(const Duration(hours: 1));
      final credentials = auth.AccessCredentials(
        auth.AccessToken('Bearer', 'tok', expiry),
        null,
        MyDriveAccess.scopes,
      );
      await TokenStorage.saveCredentials(
        credentials,
        grantedScopes: {MyDriveAccess.driveFileScope},
      );
      final tokens = await TokenStorage.getTokens();
      expect(tokens?['granted_scopes'], equals(MyDriveAccess.driveFileScope));

      final access = MyDriveAccess()..isTesting = true;
      final api = await access.getCachedDriveApi();
      expect(api, isNotNull);
      expect(access.hasDriveFileScope, isTrue);
      expect(access.hasDriveInstallScope, isFalse);
      expect(access.isMissingDriveInstallScope, isTrue);
    });

    testWidgets(
      'DriveTab shows Enable Open with banner when drive.install is missing',
      (tester) async {
        final app = MyApp.fullApp();
        final mockAccess = TestMockDriveAccess()
          ..grantedScopes = {MyDriveAccess.driveFileScope};
        app.manager.driveAccess = mockAccess;
        app.manager.isTesting = true;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: DriveTab(true, app.manager, RecentFiles())),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('drive-install-banner')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('drive-enable-open-with-btn')),
          findsOneWidget,
        );
      },
    );
  });
}

class TestMockDriveAccess extends MyDriveAccess {
  bool authenticated = true;
  String? lastCreatedName;
  String? lastCreatedMimeType;
  String mockFileName = 'Remote Diagram';
  String mockFileMimeType = MyDriveAccess.sceneMimeType;
  String mockFileContent = '{"data": "mock_content"}';

  TestMockDriveAccess() {
    isTesting = true;
    if (authenticated) {
      status = DriveAccessStatus.authorized;
    }
  }

  @override
  DriveAccessStatus get status => authenticated
      ? DriveAccessStatus.authorized
      : DriveAccessStatus.loggedOut;

  @override
  Future<bool> checkAuthorization() async => authenticated;

  @override
  Future<bool> getAuthorization(BuildContext? context) async => authenticated;

  @override
  Future<File?> newFile(
    BuildContext? context,
    String title,
    String description,
    Media media, {
    String? mimeType,
  }) async {
    lastCreatedName = title;
    lastCreatedMimeType = mimeType ?? MyDriveAccess.sceneMimeType;
    return File(
      id: 'created_drive_file_id',
      name: title,
      description: description,
      mimeType: lastCreatedMimeType,
    );
  }

  @override
  Future<File?> getFileById(BuildContext? context, String id) async {
    if (!authenticated) return null;
    return File(id: id, name: mockFileName, mimeType: mockFileMimeType);
  }

  @override
  Stream<List<File>> listFiles({
    String specialQuery = '',
    List<String>? mimeTypes,
  }) async* {
    yield const [];
  }

  @override
  Future<Media?> loadData(BuildContext? context, File file) async {
    if (!authenticated) return null;
    final bytes = mockFileContent.codeUnits;
    return Media(Stream.value(bytes), bytes.length);
  }
}
