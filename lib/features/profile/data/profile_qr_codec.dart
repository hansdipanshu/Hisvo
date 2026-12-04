import 'dart:convert';

/// Encodes/decodes HISVO profile QR payloads.
class ProfileQrCodec {
  const ProfileQrCodec._();

  static String encode(String uid) => 'hisvo://profile/$uid';

  static String? parseUid(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    if (text.startsWith('hisvo://profile/')) {
      final rest = text.substring('hisvo://profile/'.length);
      final uid = rest.split(RegExp(r'[?#/]')).first.trim();
      return uid.isEmpty ? null : uid;
    }

    final uri = Uri.tryParse(text);
    if (uri != null &&
        uri.scheme.toLowerCase() == 'hisvo' &&
        uri.host.toLowerCase() == 'profile' &&
        uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }

    try {
      final decoded = jsonDecode(text);
      if (decoded is Map && decoded['uid'] is String) {
        return decoded['uid'] as String;
      }
    } catch (_) {}

    return null;
  }
}