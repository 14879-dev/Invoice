class ProductModel {
  const ProductModel({
    required this.id,
    required this.userId,
    required this.name,
    this.sku = '',
    this.description = '',
    required this.unitPrice,
    this.taxRate = 0.0,
    this.category = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String sku;
  final String description;
  final double unitPrice;
  final double taxRate;
  final String category;
  final String createdAt;
  final String updatedAt;

  factory ProductModel.fromMap(Map<String, dynamic> m) => ProductModel(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        name: m['name'] as String,
        sku: m['sku'] as String? ?? '',
        description: m['description'] as String? ?? '',
        unitPrice: (m['unit_price'] as num).toDouble(),
        taxRate: (m['tax_rate'] as num?)?.toDouble() ?? 0.0,
        category: m['category'] as String? ?? '',
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'sku': sku,
        'description': description,
        'unit_price': unitPrice,
        'tax_rate': taxRate,
        'category': category,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  ProductModel copyWith({
    String? name,
    String? sku,
    String? description,
    double? unitPrice,
    double? taxRate,
    String? category,
    String? updatedAt,
  }) {
    return ProductModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      description: description ?? this.description,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      category: category ?? this.category,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
