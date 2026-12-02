import '../domain/user.dart';
import '../domain/user_repository.dart';

class FakeUserRepository implements UserRepository {
  @override
  Future<UsersResult> getUsers() async {
    return const UsersResult([
      User(
        id: 1,
        name: 'Leanne Graham',
        username: 'Bret',
        email: 'Sincere@april.biz',
      ),
      User(
        id: 2,
        name: 'Ervin Howell',
        username: 'Antonette',
        email: 'Shanna@melissa.tv',
      ),
    ]);
  }
}
