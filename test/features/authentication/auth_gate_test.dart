import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/authentication/data/auth_gate.dart';
import 'package:hisvo/features/authentication/data/auth_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthSessionStore.clear();
    await HisvoAuthGate.instance.noteLoggedOut();
  });

  test('noteLoggedOut clears persisted session', () async {
    await AuthSessionStore.writeUid('uid1');
    await HisvoAuthGate.instance.noteLoggedOut();
    expect(await AuthSessionStore.readUid(), isNull);
    expect(HisvoAuthGate.instance.isAuthenticated, isFalse);
  });
}