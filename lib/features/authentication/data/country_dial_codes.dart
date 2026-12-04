class CountryDialCode {
  const CountryDialCode({
    required this.name,
    required this.iso,
    required this.dialCode,
  });

  final String name;
  final String iso;
  final String dialCode;

  bool get isIndia => iso == 'IN';

  String get e164Prefix => dialCode.startsWith('+') ? dialCode : '+$dialCode';

  static const india = CountryDialCode(name: 'India', iso: 'IN', dialCode: '+91');

  static const defaults = [
    india,
    CountryDialCode(name: 'United States', iso: 'US', dialCode: '+1'),
    CountryDialCode(name: 'United Kingdom', iso: 'GB', dialCode: '+44'),
    CountryDialCode(name: 'United Arab Emirates', iso: 'AE', dialCode: '+971'),
    CountryDialCode(name: 'Singapore', iso: 'SG', dialCode: '+65'),
    CountryDialCode(name: 'Canada', iso: 'CA', dialCode: '+1'),
    CountryDialCode(name: 'Australia', iso: 'AU', dialCode: '+61'),
    CountryDialCode(name: 'Germany', iso: 'DE', dialCode: '+49'),
    CountryDialCode(name: 'Nepal', iso: 'NP', dialCode: '+977'),
    CountryDialCode(name: 'Bangladesh', iso: 'BD', dialCode: '+880'),
  ];

  static CountryDialCode? byIso(String iso) {
    for (final c in defaults) {
      if (c.iso == iso) return c;
    }
    return null;
  }
}