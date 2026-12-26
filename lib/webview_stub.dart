typedef HelpNavUnsubscribe = void Function();

void initWebviewPlatform() {
  // Stub - does nothing on mobile/VM.
}

HelpNavUnsubscribe listenHelpNavMessages(
  void Function(String page) onNavigate,
) {
  return () {};
}
