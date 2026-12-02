import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DevSettings {
  DevSettings(this._prefs);

  final SharedPreferences _prefs;

  static const hostKey = 'dev_api_host';

  static const presets = <String>[
    'jsonplaceholder.typicode.com',
    '10.0.2.2:8080',
    'example.invalid',
  ];

  String? get hostOverride => kDebugMode ? _prefs.getString(hostKey) : null;

  Future<void> setHostOverride(String? host) async {
    if (host == null || host.isEmpty) {
      await _prefs.remove(hostKey);
    } else {
      await _prefs.setString(hostKey, host);
    }
  }
}
