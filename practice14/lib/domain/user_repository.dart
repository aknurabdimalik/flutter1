import 'user.dart';

class UsersResult {
  const UsersResult(this.users, {this.fromCache = false});

  final List<User> users;
  final bool fromCache;
}

abstract interface class UserRepository {
  Future<UsersResult> getUsers();
}
