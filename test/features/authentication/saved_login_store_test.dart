import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/saved_login_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SavedLoginStore.clear();
  });

  test('remember flag defaults to true', () async {
    expect(await SavedLoginStore.readRememberEnabled(), isTrue);
  });

  test('save stores normalized user id in preferences', () async {
    await SavedLoginStore.save(userId: 'Test_User', password: 'secret12', remember: true);
    final saved = await SavedLoginStore.read();
    expect(saved?.userId, 'test_user');
  });
}