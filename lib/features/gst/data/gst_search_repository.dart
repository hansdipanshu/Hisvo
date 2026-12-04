import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/finagg_gst_config.dart';
import 'gst_taxpayer_details.dart';
import 'gst_validator.dart';

class GstSearchException implements Exception {
  GstSearchException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GstSearchRepository {
  GstSearchRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<GstTaxpayerDetails> searchGstin(String rawGstin) async {
    final gstin = normalizeGstin(rawGstin);
    if (gstin == null) {
      throw GstSearchException('Enter a GSTIN.');
    }
    final formatError = validateGstinInput(gstin);
    if (formatError != null) {
      throw GstSearchException(formatError);
    }

    Map<String, dynamic>? payload;
    try {
      payload = await _searchViaCloudFunction(gstin);
    } catch (_) {
      payload = null;
    }

    payload ??= await _searchViaDirectHttp(gstin);
    _assertSuccess(payload, gstin);

    final details = GstTaxpayerDetails.fromApiPayload(payload);
    if (details.gstin.isEmpty) {
      throw GstSearchException('GSTIN not found or inactive.');
    }
    return details;
  }

  Future<Map<String, dynamic>?> _searchViaCloudFunction(String gstin) async {
    final callable = FirebaseFunctions.instance.httpsCallable('searchGstin');
    final result = await callable.call({'gstin': gstin});
    final data = result.data;
    if (data is Map) {
      return Map<String, dynamic>.from(data as Map);
    }
    return null;
  }

  Future<Map<String, dynamic>> _searchViaDirectHttp(String gstin) async {
    if (FinaggGstConfig.apiKey.isEmpty) {
      throw GstSearchException(
        'GST lookup is not configured. Deploy Cloud Function searchGstin or set FINAGG_GST_API_KEY for sandbox builds.',
      );
    }

    final uri = FinaggGstConfig.searchGstinUri(gstin);
    final response = await _client
        .get(
          uri,
          headers: {'x-api-key': FinaggGstConfig.apiKey},
        )
        .timeout(const Duration(seconds: 25));

    final body = utf8.decode(response.bodyBytes);
    Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      throw GstSearchException('Unexpected response from GST service.');
    }

    if (response.statusCode >= 400) {
      final msg = _errorMessage(json) ?? 'GST search failed (${response.statusCode}).';
      throw GstSearchException(msg);
    }
    return json;
  }

  void _assertSuccess(Map<String, dynamic> json, String gstin) {
    final statusCd = json['status_cd']?.toString();
    if (statusCd == '0') {
      throw GstSearchException(_errorMessage(json) ?? 'GSTIN could not be verified.');
    }
    final data = json['data'];
    if (data is! Map || data.isEmpty) {
      throw GstSearchException('No taxpayer record for $gstin.');
    }
  }

  String? _errorMessage(Map<String, dynamic> json) {
    final err = json['error'];
    if (err is Map && err['message'] != null) {
      return err['message'].toString();
    }
    final desc = json['status_desc']?.toString();
    if (desc != null && desc.isNotEmpty && desc.toLowerCase() != 'success') {
      return desc;
    }
    return null;
  }
}