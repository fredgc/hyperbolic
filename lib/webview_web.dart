// ignore_for_file: depend_on_referenced_packages
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_flutter_web/webview_flutter_web.dart';

typedef HelpNavUnsubscribe = void Function();

void initWebviewPlatform() {
  WebViewPlatform.instance ??= WebWebViewPlatform();
}

HelpNavUnsubscribe listenHelpNavMessages(
  void Function(String page) onNavigate,
) {
  final JSFunction listener = ((web.MessageEvent event) {
    final data = event.data;
    if (data != null && data.isA<JSString>()) {
      final msg = (data as JSString).toDart;
      const prefix = 'hyperbolic-help-nav:';
      if (msg.startsWith(prefix)) {
        final page = msg.substring(prefix.length).trim();
        if (page.isNotEmpty) {
          onNavigate(page);
        }
      }
    }
  }).toJS;
  web.window.addEventListener('message', listener);
  return () => web.window.removeEventListener('message', listener);
}
