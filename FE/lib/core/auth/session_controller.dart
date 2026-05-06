import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_user.dart';

class SessionController extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user_json';

  final SharedPreferences preferences;

  SessionController(this.preferences);

  String? _token;
  AuthUser? _user;

  String? get token => _token;
  AuthUser? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<void> loadFromStorage() async {
    _token = preferences.getString(_tokenKey);
    final rawUser = preferences.getString(_userKey);
    if (rawUser != null && rawUser.trim().isNotEmpty) {
      try {
        _user = AuthUser.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawUser) as Map),
        );
      } catch (_) {
        _user = null;
      }
    }
    notifyListeners();
  }

  Future<void> saveSession({
    required String token,
    required AuthUser user,
  }) async {
    _token = token;
    _user = user;
    await preferences.setString(_tokenKey, token);
    await preferences.setString(_userKey, jsonEncode(user.toJson()));
    notifyListeners();
  }

  Future<void> updateUser(AuthUser user) async {
    _user = user;
    await preferences.setString(_userKey, jsonEncode(user.toJson()));
    notifyListeners();
  }

  Future<void> clearSession() async {
    _token = null;
    _user = null;
    await preferences.remove(_tokenKey);
    await preferences.remove(_userKey);
    notifyListeners();
  }
}
