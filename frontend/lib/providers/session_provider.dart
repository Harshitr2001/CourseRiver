import 'package:courseriver/models/user.dart';
import 'package:courseriver/services/api_client.dart';
import 'package:courseriver/services/session_store.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// The signed-in user, and everything that changes who that is.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._api, this._store) {
    _api.onSessionExpired = logout;
  }

  final ApiClient _api;
  final SessionStore _store;

  User? _user;
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Signs the user back in from the last run, then checks the login with the server.
  Future<void> restore() async {
    final saved = await _store.read();
    if (saved == null) return;
    _api.token = saved.token;
    _setUser(saved.user);
    try {
      final body = await _api.get('/auth/me');
      await _start(saved.token, body);
    } on ApiException {
      // Offline: keep the saved login. An expired one has already been cleared.
    }
  }

  Future<void> login(String email, String password) async {
    final body = await _api.post('/auth/login', {'email': email, 'password': password});
    await _start(body['token'] as String, body);
  }

  Future<String> signup({
    required String name,
    required String email,
    required String password,
    XFile? image,
  }) async {
    final fields = {'name': name, 'email': email, 'password': password};
    return _message(await _api.postForm('/auth/signup', fields, image: image));
  }

  Future<String> verifyEmail(String email, String otp) async =>
      _message(await _api.post('/auth/verify-email', {'email': email, 'otp': otp}));

  Future<String> resendCode(String email) async =>
      _message(await _api.post('/auth/resend-code', {'email': email}));

  Future<String> sendResetCode(String email) async =>
      _message(await _api.post('/auth/forgot-password', {'email': email}));

  Future<String> resetPassword(String email, String otp, String password) async => _message(
    await _api.post('/auth/reset-password', {'email': email, 'otp': otp, 'password': password}),
  );

  Future<void> logout() async {
    _api.token = null;
    _setUser(null);
    await _store.clear();
  }

  Future<void> _start(String token, Map<String, dynamic> body) async {
    final user = User.fromJson(body['user'] as Map<String, dynamic>);
    _api.token = token;
    await _store.save((token: token, user: user));
    _setUser(user);
  }

  void _setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  String _message(Map<String, dynamic> body) => body['message'] as String;
}
