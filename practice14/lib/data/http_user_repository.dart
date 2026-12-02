import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../domain/user.dart';
import '../domain/user_repository.dart';

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._prefs);

  final ApiClient _api;
  final SharedPreferences _prefs;

  String get _cacheKey => 'users_cache_${_api.host}';

  @override
  Future<UsersResult> getUsers() async {
    try {
      final json = await _api.getJson('/users') as List<dynamic>;
      final users =
          json.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
      await _prefs.setString(
        _cacheKey,
        jsonEncode(users.map((u) => u.toJson()).toList()),
      );
      return UsersResult(users);
    } catch (_) {
      final cached = _prefs.getString(_cacheKey);
      if (cached == null) rethrow;
      final users = (jsonDecode(cached) as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
      return UsersResult(users, fromCache: true);
    }
  }
}
