import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// A failed request, with a message that can be shown to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.code});

  final String message;

  /// A name for failures the app reacts to, such as `EMAIL_NOT_VERIFIED`.
  final String? code;

  @override
  String toString() => message;
}

/// Sends every request to the CourseRiver server: adds the login token, applies a
/// timeout and turns each failure into an [ApiException].
class ApiClient {
  ApiClient(this._http, {required String baseUrl}) : _root = '$baseUrl/api';

  static const _timeout = Duration(seconds: 30);

  final http.Client _http;
  final String _root;

  String? token;

  /// Called when the server no longer accepts [token].
  void Function()? onSessionExpired;

  Future<Map<String, dynamic>> get(String path, [Map<String, String>? query]) =>
      _send(http.Request('GET', _uri(path, query)));

  Future<Map<String, dynamic>> post(String path, Map<String, Object?> body) =>
      _sendJson('POST', path, body);

  Future<Map<String, dynamic>> put(String path, [Map<String, Object?> body = const {}]) =>
      _sendJson('PUT', path, body);

  Future<Map<String, dynamic>> delete(String path) => _send(http.Request('DELETE', _uri(path)));

  Future<Map<String, dynamic>> postForm(
    String path,
    Map<String, String> fields, {
    XFile? image,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path))..fields.addAll(fields);
    if (image != null) {
      // The server reads the image type from the content, so the name does not matter.
      final bytes = await image.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: 'image'));
    }
    return _send(request);
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_root$path').replace(queryParameters: query);

  Future<Map<String, dynamic>> _sendJson(String method, String path, Map<String, Object?> body) =>
      _send(
        http.Request(method, _uri(path))
          ..headers['Content-Type'] = 'application/json'
          ..body = jsonEncode(body),
      );

  Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
    final sentToken = token;
    if (sentToken != null) request.headers['Authorization'] = 'Bearer $sentToken';

    final http.Response response;
    try {
      response = await _http.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on Exception {
      throw const ApiException("Can't reach CourseRiver. Check your connection and try again.");
    }

    final body = _decode(response);
    if (response.statusCode >= 200 && response.statusCode < 300) return body;

    if (response.statusCode == 401 && sentToken != null && sentToken == token) {
      onSessionExpired?.call();
    }
    throw ApiException(
      body['error'] as String? ?? 'Something went wrong. Please try again.',
      code: body['code'] as String?,
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      return body is Map<String, dynamic> ? body : const {};
    } on FormatException {
      return const {};
    }
  }
}
