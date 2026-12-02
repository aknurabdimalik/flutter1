import 'package:flutter/material.dart';

import 'core/dev_settings.dart';
import 'domain/user_repository.dart';
import 'presentation/users_screen.dart';

class UsersApp extends StatelessWidget {
  const UsersApp({
    super.key,
    required this.repository,
    required this.devSettings,
  });

  final UserRepository repository;
  final DevSettings devSettings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Users',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3F51B5),
        useMaterial3: true,
      ),
      home: UsersScreen(repository: repository, devSettings: devSettings),
    );
  }
}
