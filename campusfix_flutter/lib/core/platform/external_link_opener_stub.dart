import 'package:flutter/services.dart';

const MethodChannel _launcherChannel = MethodChannel('campusfix/launcher');

/// Opens an external `https://` or `http://` link via Android `ACTION_VIEW`.
Future<bool> openExternalUrl(String url) async {
  try {
    final launched = await _launcherChannel.invokeMethod<bool>('openUrl', {
      'url': url,
    });
    return launched ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
