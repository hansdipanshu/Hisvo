final _gstinPattern = RegExp(
  r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
);

String? normalizeGstin(String raw) {
  final value = raw.trim().toUpperCase();
  if (value.isEmpty) return null;
  return value;
}

bool isValidGstinFormat(String gstin) => _gstinPattern.hasMatch(gstin);

String? validateGstinInput(String raw) {
  final gstin = normalizeGstin(raw);
  if (gstin == null) return 'Enter your GSTIN.';
  if (gstin.length != 15) return 'GSTIN must be 15 characters.';
  if (!isValidGstinFormat(gstin)) return 'GSTIN format looks invalid.';
  return null;
}

/// Inline hint while typing (before API verification).
String? gstinTypingHint(String raw) {
  final gstin = normalizeGstin(raw);
  if (gstin == null || gstin.isEmpty) return null;
  if (gstin.length < 15) return '${gstin.length}/15 characters';
  if (!isValidGstinFormat(gstin)) return 'Invalid GSTIN format';
  return 'Checking with GSTN…';
}