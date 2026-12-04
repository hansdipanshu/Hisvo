/// FinAGG GSP GST API configuration.
///
/// Production keys should live on Firebase Cloud Functions (`searchGstin`).
/// For local/sandbox only, pass:
/// `--dart-define=FINAGG_GST_API_KEY=...`
/// `--dart-define=FINAGG_GST_SANDBOX=true`
class FinaggGstConfig {
  const FinaggGstConfig._();

  static const apiKey = String.fromEnvironment('FINAGG_GST_API_KEY', defaultValue: '');

  static const useSandbox = bool.fromEnvironment('FINAGG_GST_SANDBOX', defaultValue: true);

  static const finaggVersion = 'fin-v1';
  static const gspVersion = 'v1.1';

  static String get host => useSandbox ? 'https://sandbox-gsp.finagg.in' : 'https://gsp.finagg.in';

  static Uri searchGstinUri(String gstin) {
    return Uri.parse('$host/basic/gstn/$finaggVersion/commonapi/$gspVersion/search').replace(
      queryParameters: {
        'action': 'SEARCHGSTIN',
        'gstin': gstin,
      },
    );
  }
}