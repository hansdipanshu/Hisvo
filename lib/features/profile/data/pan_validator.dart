final _panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');

String? normalizePan(String raw) {
  final value = raw.trim().toUpperCase();
  if (value.isEmpty) return null;
  return value;
}

bool isValidPanFormat(String pan) => _panPattern.hasMatch(pan);

String? validatePanInput(String raw) {
  final pan = normalizePan(raw);
  if (pan == null) return 'Enter your PAN number.';
  if (pan.length != 10) return 'PAN must be 10 characters (e.g. ABCDE1234F).';
  if (!isValidPanFormat(pan)) return 'PAN format looks invalid.';
  return null;
}