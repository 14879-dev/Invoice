class InvoiceItemModel {
  const InvoiceItemModel({
    required this.id,
    required this.invoiceId,
    required this.productId,
    required this.name,
    this.description = '',
    required this.quantity,
    required this.unitPrice,
    this.taxRate = 0.0,
    required this.total,
  });

  final String id;
  final String invoiceId;
  final String productId; // Can be empty if ad-hoc
  final String name;
  final String description;
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final double total;

  factory InvoiceItemModel.fromMap(Map<String, dynamic> m) => InvoiceItemModel(
        id: m['id'] as String,
        invoiceId: m['invoice_id'] as String,
        productId: m['product_id'] as String? ?? '',
        name: m['name'] as String,
        description: m['description'] as String? ?? '',
        quantity: (m['quantity'] as num).toDouble(),
        unitPrice: (m['unit_price'] as num).toDouble(),
        taxRate: (m['tax_rate'] as num?)?.toDouble() ?? 0.0,
        total: (m['total'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoice_id': invoiceId,
        'product_id': productId,
        'name': name,
        'description': description,
        'quantity': quantity,
        'unit_price': unitPrice,
        'tax_rate': taxRate,
        'total': total,
      };

  double get calculatedTotal {
    final subtotal = quantity * unitPrice;
    final tax = subtotal * (taxRate / 100);
    return subtotal + tax;
  }
}
