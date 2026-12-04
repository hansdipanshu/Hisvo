import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/features/gst/data/gst_taxpayer_details.dart';

void main() {
  test('parses FinAGG success envelope', () {
    final details = GstTaxpayerDetails.fromApiPayload({
      'status_cd': '200',
      'data': {
        'gstin': '07AAAAA0000A1Z5',
        'legalName': 'Example Entity',
        'state': 'Delhi',
        'regDate': '01-07-2017',
        'sts': 'Active',
      },
    });

    expect(details.gstin, '07AAAAA0000A1Z5');
    expect(details.legalName, 'Example Entity');
    expect(details.isActive, isTrue);
  });
}