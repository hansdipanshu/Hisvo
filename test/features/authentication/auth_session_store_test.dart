import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/auth_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('writeUid and readUid round-trip', () async {
    expect(await AuthSessionStore.readUid(), isNull);
    await AuthSessionStore.writeUid('uid_abc');
    expect(await AuthSessionStore.readUid(), 'uid_abc');
    await AuthSessionStore.clear();
    expect(await AuthSessionStore.readUid(), isNull);
  });
}