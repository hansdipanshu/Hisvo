import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/invoice_models.dart';

const _invoiceStyleKey = 'hisvo_invoice_style_v1';

final invoiceStyleProvider =
    StateNotifierProvider<InvoiceStyleNotifier, InvoiceStyleSettings>((ref) {
  return InvoiceStyleNotifier();
});

class InvoiceStyleNotifier extends StateNotifier<InvoiceStyleSettings> {
  InvoiceStyleNotifier() : super(const InvoiceStyleSettings()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_invoiceStyleKey);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      state = InvoiceStyleSettings.fromJson(map);
    } catch (_) {}
  }

  Future<void> update(InvoiceStyleSettings next) async {
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_invoiceStyleKey, jsonEncode(next.toJson()));
  }

  Future<void> patch(InvoiceStyleSettings Function(InvoiceStyleSettings) fn) async {
    await update(fn(state));
  }
}