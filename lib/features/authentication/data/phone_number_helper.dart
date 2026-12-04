import 'country_dial_codes.dart';

abstract final class PhoneNumberHelper {
  /// Normalizes Indian mobiles to E.164 (+91…).
  static String normalizeIndian(String raw) {
    return toE164(country: CountryDialCode.india, nationalNumber: raw);
  }

  static String toE164({
    required CountryDialCode country,
    required String nationalNumber,
  }) {
    var digits = nationalNumber.replaceAll(RegExp(r'\D'), '');
    if (country.isIndia) {
      if (digits.length == 10) digits = '91$digits';
      if (digits.startsWith('0') && digits.length == 11) digits = '91${digits.substring(1)}';
    } else if (digits.startsWith('0')) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
    }
    final prefix = country.dialCode.replaceAll('+', '');
    if (digits.startsWith(prefix)) {
      return '+$digits';
    }
    return '${country.e164Prefix}$digits';
  }

  static String? validateMobile({
    required String nationalNumber,
    required CountryDialCode country,
  }) {
    if (nationalNumber.trim().isEmpty) {
      return 'Enter your mobile number.';
    }
    final e164 = toE164(country: country, nationalNumber: nationalNumber);
    if (country.isIndia) {
      if (!RegExp(r'^\+91[6-9]\d{9}$').hasMatch(e164)) {
        return 'Enter a valid 10-digit Indian mobile number.';
      }
      return null;
    }
    if (!RegExp(r'^\+\d{8,15}$').hasMatch(e164)) {
      return 'Enter a valid mobile number with country code.';
    }
    return null;
  }

  static String? validateIndianMobile(String raw) {
    return validateMobile(nationalNumber: raw, country: CountryDialCode.india);
  }

  static String mask(String e164) {
    if (e164.length < 8) return e164;
    return '${e164.substring(0, e164.length - 4)}****';
  }
}