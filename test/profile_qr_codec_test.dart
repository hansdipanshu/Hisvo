import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/profile/data/profile_qr_codec.dart';

void main() {
  test('encodes and parses hisvo profile URI', () {
    const uid = 'abc123';
    final encoded = ProfileQrCodec.encode(uid);
    expect(encoded, 'hisvo://profile/abc123');
    expect(ProfileQrCodec.parseUid(encoded), uid);
  });

  test('parses JSON payload', () {
    expect(ProfileQrCodec.parseUid('{"v":1,"uid":"user-9","type":"hisvo_profile"}'), 'user-9');
  });
}