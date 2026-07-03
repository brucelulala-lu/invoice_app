class Invoice {
  final String? id;
  final String invoiceNumber;
  final DateTime invoiceDate;
  final String randomCode;
  final int salesAmount;
  final int totalAmount;
  final String? sellerTaxId;
  final String? sellerName;
  final String? categoryId;
  final String rawQrPayload;
  final String? note;
  final DateTime createdAt;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.randomCode,
    required this.salesAmount,
    required this.totalAmount,
    this.sellerTaxId,
    this.sellerName,
    this.categoryId,
    required this.rawQrPayload,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? invoiceDate;

  String get monthKey =>
      '${invoiceDate.year}-${invoiceDate.month.toString().padLeft(2, '0')}';

  Invoice copyWith({String? categoryId, String? sellerName, String? note}) {
    return Invoice(
      id: id,
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      randomCode: randomCode,
      salesAmount: salesAmount,
      totalAmount: totalAmount,
      sellerTaxId: sellerTaxId,
      sellerName: sellerName ?? this.sellerName,
      categoryId: categoryId ?? this.categoryId,
      rawQrPayload: rawQrPayload,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'invoice_number': invoiceNumber,
        'invoice_date': invoiceDate.toIso8601String(),
        'random_code': randomCode,
        'sales_amount': salesAmount,
        'total_amount': totalAmount,
        'seller_tax_id': sellerTaxId,
        'seller_name': sellerName,
        'category_id': categoryId,
        'raw_qr_payload': rawQrPayload,
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };

  factory Invoice.fromMap(Map<String, Object?> map) => Invoice(
        id: map['id'] as String?,
        invoiceNumber: map['invoice_number'] as String,
        invoiceDate: DateTime.parse(map['invoice_date'] as String),
        randomCode: map['random_code'] as String,
        salesAmount: map['sales_amount'] as int,
        totalAmount: map['total_amount'] as int,
        sellerTaxId: map['seller_tax_id'] as String?,
        sellerName: map['seller_name'] as String?,
        categoryId: map['category_id'] as String?,
        rawQrPayload: map['raw_qr_payload'] as String,
        note: map['note'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
