import 'dart:js_interop';

@JS('window.open')
external JSAny? _jsWindowOpen(String url, String target, String features);

/// Opens an external URL in a new browser tab/window on Flutter Web.
Future<bool> openExternalUrl(String url) async {
  try {
    _jsWindowOpen(url, '_blank', 'noopener,noreferrer');
    return true;
  } catch (_) {
    return false;
  }
}
