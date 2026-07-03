import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_app/core/einvoice_qr_parser.dart';

void main() {
  group('EInvoiceQrParser', () {
    // head = invoiceNumber(10) + rocDateCode(7) + randomCode(4) = 21 chars
    // "AB12345678" + "1130615" (ROC 113/06/15) + "1234"
    const validHead = 'AB1234567811306151234';

    test('parses a well-formed sample payload', () {
      // Synthetic sample built from the assumed field layout — not a real
      // scanned invoice. Replace with real fixtures once collected.
      const sample = '$validHead:0000F400:000186A0::12345678';
      final data = EInvoiceQrParser.parse(sample);

      expect(data.invoiceNumber, 'AB12345678');
      expect(data.invoiceDate, DateTime(2024, 6, 15));
      expect(data.randomCode, '1234');
      expect(data.salesAmount, 0x0000F400);
      expect(data.totalAmount, 0x000186A0);
      expect(data.buyerTaxId, null);
      expect(data.sellerTaxId, '12345678');
    });

    test('throws on payload that is too short', () {
      expect(() => EInvoiceQrParser.parse('bad-data'),
          throwsA(isA<EInvoiceQrParseException>()));
    });

    test('throws on invalid date code', () {
      const badHead = 'AB12345678113061X1234'; // 'X' inside the date code
      const sample = '$badHead:0000F400:000186A0::12345678';
      expect(() => EInvoiceQrParser.parse(sample),
          throwsA(isA<EInvoiceQrParseException>()));
    });
  });
}
