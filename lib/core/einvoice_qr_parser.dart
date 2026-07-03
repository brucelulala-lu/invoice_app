class EInvoiceQrData {
  final String invoiceNumber;
  final DateTime invoiceDate;
  final String randomCode;
  final int salesAmount;
  final int totalAmount;
  final String? buyerTaxId;
  final String? sellerTaxId;
  final String rawPayload;

  EInvoiceQrData({
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.randomCode,
    required this.salesAmount,
    required this.totalAmount,
    this.buyerTaxId,
    this.sellerTaxId,
    required this.rawPayload,
  });
}

class EInvoiceQrParseException implements Exception {
  final String message;
  EInvoiceQrParseException(this.message);
  @override
  String toString() => 'EInvoiceQrParseException: $message';
}

/// Parses the left QR code printed on a Taiwan unified invoice (統一發票).
/// Field layout follows the Ministry of Finance e-invoice QR spec, but the
/// exact offsets below have not yet been checked byte-for-byte against the
/// current official spec or real invoice samples — verify with real QR
/// fixtures before relying on this for production data.
class EInvoiceQrParser {
  static EInvoiceQrData parse(String raw) {
    final segments = raw.split(':');
    if (segments.isEmpty || segments[0].length < 21) {
      throw EInvoiceQrParseException('無法識別的發票 QR 格式');
    }

    final head = segments[0];
    final invoiceNumber = head.substring(0, 10);
    final dateCode = head.substring(10, 17);
    final randomCode = head.substring(17, 21);

    final invoiceDate = _parseRocDate(dateCode);

    if (segments.length < 5) {
      throw EInvoiceQrParseException('發票 QR 缺少金額或統編欄位');
    }

    final salesAmount = _parseHex(segments[1], '銷售額');
    final totalAmount = _parseHex(segments[2], '總計金額');
    final buyerTaxId = _nullIfBlank(segments[3]);
    final sellerTaxId = _nullIfBlank(segments[4]);

    return EInvoiceQrData(
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      randomCode: randomCode,
      salesAmount: salesAmount,
      totalAmount: totalAmount,
      buyerTaxId: buyerTaxId,
      sellerTaxId: sellerTaxId,
      rawPayload: raw,
    );
  }

  static String? _nullIfBlank(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || RegExp(r'^0+$').hasMatch(trimmed)) return null;
    return trimmed;
  }

  static DateTime _parseRocDate(String dateCode) {
    if (dateCode.length != 7) {
      throw EInvoiceQrParseException('發票日期欄位長度不正確: $dateCode');
    }
    try {
      final rocYear = int.parse(dateCode.substring(0, 3));
      final month = int.parse(dateCode.substring(3, 5));
      final day = int.parse(dateCode.substring(5, 7));
      return DateTime(rocYear + 1911, month, day);
    } on FormatException {
      throw EInvoiceQrParseException('發票日期欄位格式錯誤: $dateCode');
    }
  }

  static int _parseHex(String value, String fieldName) {
    try {
      return int.parse(value, radix: 16);
    } on FormatException {
      throw EInvoiceQrParseException('$fieldName 欄位格式錯誤: $value');
    }
  }
}
