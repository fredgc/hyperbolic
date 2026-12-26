import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'file_manager.dart';
import 'help.dart';
import 'js_stub.dart' if (dart.library.js_interop) 'js_interface.dart';
import 'keyboard_detector.dart';
import 'l10n/l10n_extension.dart';
import 'printer.dart';
import 'scene.dart';
import 'settings.dart';
import 'widget.dart';

class MyApp {
  final Settings settings;
  final FileManager manager;
  late final GoRouter router;
  Uri? _lastHandledRouteUri;

  MyApp(this.settings, this.manager, String initialLocation) {
    router = GoRouter(
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(path: '/scene', builder: makeSplash),
        GoRoute(path: '/tutorial/:id', builder: makeTutorial),
        GoRoute(path: '/settings', builder: makeSettings),
        GoRoute(path: '/help', builder: makeHelp),
        GoRoute(path: '/about', builder: makeHelp),
        GoRoute(path: '/changes', builder: makeHelp),
        GoRoute(path: '/privacy', builder: makeHelp),
        GoRoute(path: '/terms', builder: makeHelp),
      ],
      errorBuilder: errorBuilder,
    );
  }

  factory MyApp.fullApp() {
    final settings = Settings();
    final manager = FileManager(settings);
    return MyApp(settings, manager, '/scene');
  }

  Future<void> initialize() async {
    KeyboardDetector.init();
    settings.addTheme();
    SceneView.initSettings(settings);
    initJavascriptInterface();

    settings.initDebug();
    SceneView.initDebugSettings(settings);
    Log.initSettings(settings);

    await settings.initialize();

    manager.initialize();
  }

  Widget build() {
    return StreamBuilder<SettingsStatus>(
      stream: settings.statusStream(),
      builder: (context, snapshot) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: LocaleController.currentLocale,
          builder: (context, locale, _) {
            return MaterialApp.router(
              locale: locale,
              localeResolutionCallback: (deviceLocale, supportedLocales) {
                if (deviceLocale != null) {
                  for (final supported in supportedLocales) {
                    if (supported.languageCode == deviceLocale.languageCode) {
                      return supported;
                    }
                  }
                }
                return const Locale('en');
              },
              onGenerateTitle: (context) => context.l10n.appTitle,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: settings.theme.themeData,
              darkTheme: settings.theme.themeData,
              themeMode: settings.theme.themeMode,
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                final mediaQueryData = MediaQuery.of(context);
                final browserFontSize = getBrowserRootFontSize();
                final scaleFactor = browserFontSize / 16.0;
                final textScaler = scaleFactor != 1.0
                    ? TextScaler.linear(scaleFactor)
                    : mediaQueryData.textScaler;
                return MediaQuery(
                  data: mediaQueryData.copyWith(textScaler: textScaler),
                  child: child!,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget makeSettings(BuildContext context, GoRouterState state) {
    return SettingsScreen(settings);
  }

  Widget makeHelp(BuildContext context, GoRouterState state) {
    String initialPage = 'about.html';
    if (state.uri.path == '/about') {
      initialPage = 'about.html';
    } else if (state.uri.path == '/changes') {
      initialPage = 'changes.html';
    } else if (state.uri.path == '/privacy') {
      initialPage = 'privacy.html';
    } else if (state.uri.path == '/terms') {
      initialPage = 'terms.html';
    } else {
      initialPage = state.uri.queryParameters['page'] ?? 'overview.html';
    }
    return HelpScreen(settings, initialPage: initialPage);
  }

  Widget errorBuilder(BuildContext context, GoRouterState state) {
    return makeSplash(context, state);
  }

  int _sceneCount = 0;
  bool _isActiveRoute(GoRouterState state) {
    final currentUri = router.routerDelegate.currentConfiguration.uri;
    return currentUri.path == state.uri.path &&
        currentUri.query == state.uri.query;
  }

  Widget makeSplash(BuildContext context, GoRouterState state) {
    if (_isActiveRoute(state)) {
      _sceneCount++;
      manager.setContext('scene $_sceneCount', context);
      if (_lastHandledRouteUri != state.uri) {
        _lastHandledRouteUri = state.uri;
        manager.checkNavigation(state.uri.queryParameters);
      }
    }
    return SplashWidget(settings, manager);
  }

  Widget makeTutorial(BuildContext context, GoRouterState state) {
    if (_isActiveRoute(state)) {
      _sceneCount++;
      manager.setContext('tutorial $_sceneCount', context);
      if (_lastHandledRouteUri != state.uri) {
        _lastHandledRouteUri = state.uri;
        final tutorialId = state.pathParameters['id'];
        manager.checkNavigation({
          ...state.uri.queryParameters,
          if (tutorialId != null) 'tutorial': tutorialId,
        });
      }
    }
    return SplashWidget(settings, manager);
  }
}
