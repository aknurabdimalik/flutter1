import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:users/app.dart';
import 'package:users/core/dev_settings.dart';
import 'package:users/core/env.dart';
import 'package:users/data/fake_user_repository.dart';

void main() {
  testWidgets('with fakes the list shows two users', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      UsersApp(
        repository: FakeUserRepository(),
        devSettings: DevSettings(prefs),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsOneWidget);
  });

  test('Env has safe defaults when nothing is defined', () {
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.name, 'local');
    expect(Env.useFakes, isFalse);
  });
}
