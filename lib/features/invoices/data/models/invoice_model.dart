import 'invoice_item_model.dart';

class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.userId,
    required this.customerId,
    required this.invoiceNumber,
    required this.issueDate,
    required this.dueDate,
    this.status = 'draft',
    required this.subtotal,
    this.taxTotal = 0.0,
    this.discount = 0.0,
    required this.grandTotal,
    this.notes = '',
    this.terms = '',
    this.currency = 'USD',
    this.currencySymbol = '\$',
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
    this.customerName,
  });

  final String id;
  final String userId;
  final String customerId;
  final String invoiceNumber;
  final String issueDate;
  final String dueDate;
  final String status; // draft, sent, paid, overdue
  final double subtotal;
  final double taxTotal;
  final double discount;
  final double grandTotal;
  final String notes;
  final String terms;
  final String currency;
  final String currencySymbol;
  final String createdAt;
  final String updatedAt;
  
  // Relations
  final List<InvoiceItemModel> items;
  final String? customerName;

  factory InvoiceModel.fromMap(Map<String, dynamic> m, {List<InvoiceItemModel>? items, String? customerName}) => InvoiceModel(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        customerId: m['customer_id'] as String,
        invoiceNumber: m['invoice_number'] as String,
        issueDate: m['issue_date'] as String,
        dueDate: m['due_date'] as String,
        status: m['status'] as String? ?? 'draft',
        subtotal: (m['subtotal'] as num).toDouble(),
        taxTotal: (m['tax_total'] as num?)?.toDouble() ?? 0.0,
        discount: (m['discount'] as num?)?.toDouble() ?? 0.0,
        grandTotal: (m['grand_total'] as num).toDouble(),
        notes: m['notes'] as String? ?? '',
        terms: m['terms'] as String? ?? '',
        currency: m['currency'] as String? ?? 'USD',
        currencySymbol: m['currency_symbol'] as String? ?? '\$',
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
        items: items ?? [],
        customerName: customerName ?? m['customer_name'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'customer_id': customerId,
        'invoice_number': invoiceNumber,
        'issue_date': issueDate,
        'due_date': dueDate,
        'status': status,
        'subtotal': subtotal,
        'tax_total': taxTotal,
        'discount': discount,
        'grand_total': grandTotal,
        'notes': notes,
        'terms': terms,
        'currency': currency,
        'currency_symbol': currencySymbol,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  InvoiceModel copyWith({
    String? customerId,
    String? invoiceNumber,
    String? issueDate,
    String? dueDate,
    String? status,
    double? subtotal,
    double? taxTotal,
    double? discount,
    double? grandTotal,
    String? notes,
    String? terms,
    String? currency,
    String? currencySymbol,
    String? updatedAt,
    List<InvoiceItemModel>? items,
    String? customerName,
  }) {
    return InvoiceModel(
      id: id,
      userId: userId,
      customerId: customerId ?? this.customerId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      subtotal: subtotal ?? this.subtotal,
      taxTotal: taxTotal ?? this.taxTotal,
      discount: discount ?? this.discount,
      grandTotal: grandTotal ?? this.grandTotal,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      customerName: customerName ?? this.customerName,
    );
  }
}
