class CompanyModel {
  const CompanyModel({
    required this.id,
    required this.userId,
    this.businessName = '',
    this.ownerName = '',
    this.logoPath,
    this.address = '',
    this.phone = '',
    this.email = '',
    this.website = '',
    this.taxNumber = '',
    this.currency = 'USD',
    this.currencySymbol = '\$',
    this.signaturePath,
    this.termsConditions = '',
    this.invoicePrefix = 'INV',
    this.invoicePadding = 4,
    this.nextInvoiceNumber = 1,
    this.defaultTaxRate = 0.0,
    this.defaultTaxName = 'Tax',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String businessName;
  final String ownerName;
  final String? logoPath;
  final String address;
  final String phone;
  final String email;
  final String website;
  final String taxNumber;
  final String currency;
  final String currencySymbol;
  final String? signaturePath;
  final String termsConditions;
  final String invoicePrefix;
  final int invoicePadding;
  final int nextInvoiceNumber;
  final double defaultTaxRate;
  final String defaultTaxName;
  final String createdAt;
  final String updatedAt;

  factory CompanyModel.fromMap(Map<String, dynamic> m) => CompanyModel(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        businessName: m['business_name'] as String? ?? '',
        ownerName: m['owner_name'] as String? ?? '',
        logoPath: m['logo_path'] as String?,
        address: m['address'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        email: m['email'] as String? ?? '',
        website: m['website'] as String? ?? '',
        taxNumber: m['tax_number'] as String? ?? '',
        currency: m['currency'] as String? ?? 'USD',
        currencySymbol: m['currency_symbol'] as String? ?? '\$',
        signaturePath: m['signature_path'] as String?,
        termsConditions: m['terms_conditions'] as String? ?? '',
        invoicePrefix: m['invoice_prefix'] as String? ?? 'INV',
        invoicePadding: (m['invoice_padding'] as num?)?.toInt() ?? 4,
        nextInvoiceNumber: (m['next_invoice_number'] as num?)?.toInt() ?? 1,
        defaultTaxRate: (m['default_tax_rate'] as num?)?.toDouble() ?? 0.0,
        defaultTaxName: m['default_tax_name'] as String? ?? 'Tax',
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'business_name': businessName,
        'owner_name': ownerName,
        'logo_path': logoPath,
        'address': address,
        'phone': phone,
        'email': email,
        'website': website,
        'tax_number': taxNumber,
        'currency': currency,
        'currency_symbol': currencySymbol,
        'signature_path': signaturePath,
        'terms_conditions': termsConditions,
        'invoice_prefix': invoicePrefix,
        'invoice_padding': invoicePadding,
        'next_invoice_number': nextInvoiceNumber,
        'default_tax_rate': defaultTaxRate,
        'default_tax_name': defaultTaxName,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  CompanyModel copyWith({
    String? businessName, String? ownerName, String? logoPath,
    String? address, String? phone, String? email, String? website,
    String? taxNumber, String? currency, String? currencySymbol,
    String? signaturePath, String? termsConditions, String? invoicePrefix,
    int? invoicePadding, int? nextInvoiceNumber, double? defaultTaxRate,
    String? defaultTaxName, String? updatedAt,
  }) => CompanyModel(
        id: id, userId: userId, createdAt: createdAt,
        businessName: businessName ?? this.businessName,
        ownerName: ownerName ?? this.ownerName,
        logoPath: logoPath ?? this.logoPath,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        website: website ?? this.website,
        taxNumber: taxNumber ?? this.taxNumber,
        currency: currency ?? this.currency,
        currencySymbol: currencySymbol ?? this.currencySymbol,
        signaturePath: signaturePath ?? this.signaturePath,
        termsConditions: termsConditions ?? this.termsConditions,
        invoicePrefix: invoicePrefix ?? this.invoicePrefix,
        invoicePadding: invoicePadding ?? this.invoicePadding,
        nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
        defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
        defaultTaxName: defaultTaxName ?? this.defaultTaxName,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  String get formattedNextNumber {
    final num = nextInvoiceNumber.toString().padLeft(invoicePadding, '0');
    return '$invoicePrefix-$num';
  }
}
