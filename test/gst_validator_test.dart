import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/gst/data/gst_validator.dart';

void main() {
  test('accepts valid GSTIN', () {
    expect(validateGstinInput('07AAAAA0000A1Z5'), isNull);
  });

  test('rejects short GSTIN', () {
    expect(validateGstinInput('07AAA'), isNotNull);
  });

  test('normalizes lowercase input', () {
    expect(normalizeGstin(' 07aaaaa0000a1z5 '), '07AAAAA0000A1Z5');
  });

  test('typing hint while incomplete', () {
    expect(gstinTypingHint('07AAA'), '5/15 characters');
    expect(gstinTypingHint('07AAAAA0000A1Z5'), 'Checking with GSTN…');
  });
}