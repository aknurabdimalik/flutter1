import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/dev_settings.dart';
import 'core/env.dart';
import 'data/fake_user_repository.dart';
import 'data/http_user_repository.dart';
import 'domain/user_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final devSettings = DevSettings(prefs);

  final host = devSettings.hostOverride ?? Env.host;

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(ApiClient(http.Client(), host: host), prefs);

  runApp(UsersApp(repository: repo, devSettings: devSettings));
}
