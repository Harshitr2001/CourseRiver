import 'dart:convert';

import 'package:courseriver/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef SavedSession = ({String token, User user});

/// Keeps the login on the device between app starts.
class SessionStore {
  static const _tokenKey = 'session_token';
  static const _userKey = 'session_user';

  final _preferences = SharedPreferencesAsync();

  Future<SavedSession?> read() async {
    final token = await _preferences.getString(_tokenKey);
    final user = await _preferences.getString(_userKey);
    if (token == null || user == null) return null;
    return (token: token, user: User.fromJson(jsonDecode(user) as Map<String, dynamic>));
  }

  Future<void> save(SavedSession session) async {
    await _preferences.setString(_tokenKey, session.token);
    await _preferences.setString(_userKey, jsonEncode(session.user.toJson()));
  }

  Future<void> clear() => _preferences.clear(allowList: {_tokenKey, _userKey});
}
