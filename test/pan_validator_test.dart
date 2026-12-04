import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/profile/data/pan_validator.dart';

void main() {
  test('valid PAN passes', () {
    expect(validatePanInput('ABCDE1234F'), isNull);
  });

  test('invalid PAN fails', () {
    expect(validatePanInput('ABC123'), isNotNull);
  });
}