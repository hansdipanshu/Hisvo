import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class InvoiceFileActions {
  static String sanitizeFileName(String invoiceNumber) {
    final cleaned = invoiceNumber.replaceAll(RegExp(r'[^\w\-.]+'), '_');
    return 'HISVO_Invoice_$cleaned.pdf';
  }

  static Future<File> writePdf({
    required List<int> bytes,
    required String fileName,
    bool toDownloads = false,
  }) async {
    Directory dir;
    if (toDownloads) {
      dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    } else {
      dir = await getApplicationDocumentsDirectory();
    }
    final invoicesDir = Directory('${dir.path}/invoices');
    if (!await invoicesDir.exists()) {
      await invoicesDir.create(recursive: true);
    }
    final file = File('${invoicesDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<void> sharePdf({
    required File file,
    required String customerName,
    required String invoiceNumber,
    bool preferWhatsApp = false,
  }) async {
    final message = 'Invoice $invoiceNumber for $customerName — shared from HISVO';
    final xFile = XFile(
      file.path,
      mimeType: 'application/pdf',
      name: file.uri.pathSegments.last,
    );

    if (preferWhatsApp && !kIsWeb && Platform.isAndroid) {
      try {
        await Share.shareXFiles(
          [xFile],
          text: message,
          subject: 'Invoice $invoiceNumber',
        );
        return;
      } catch (_) {}
    }

    await Share.shareXFiles(
      [xFile],
      text: message,
      subject: 'Invoice $invoiceNumber',
    );
  }
}