import 'package:flutter/foundation.dart';

const _baseUrl = String.fromEnvironment('BASE_URL');
const _localPort = 4201;

/// The server address, without a slash at the end.
///
/// Set it with `--dart-define=BASE_URL=https://...`. Without it, debug builds use
/// a server on this computer, which the Android emulator sees as 10.0.2.2.
final String baseUrl = _readBaseUrl();

String _readBaseUrl() {
  if (_baseUrl.isNotEmpty) return _baseUrl.replaceFirst(RegExp(r'/+$'), '');
  if (kReleaseMode) {
    throw StateError('Release builds need --dart-define=BASE_URL=<server address>.');
  }
  final host = defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
  return 'http://$host:$_localPort';
}

/// The server sends full addresses for hosted images and paths for its own files.
String imageAddress(String image) => image.startsWith('/') ? '$baseUrl$image' : image;
