class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.userId,
    required this.name,
    this.company = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.taxNumber = '',
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String company;
  final String phone;
  final String email;
  final String address;
  final String taxNumber;
  final String notes;
  final String createdAt;
  final String updatedAt;

  factory CustomerModel.fromMap(Map<String, dynamic> m) => CustomerModel(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        name: m['name'] as String,
        company: m['company'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        email: m['email'] as String? ?? '',
        address: m['address'] as String? ?? '',
        taxNumber: m['tax_number'] as String? ?? '',
        notes: m['notes'] as String? ?? '',
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'company': company,
        'phone': phone,
        'email': email,
        'address': address,
        'tax_number': taxNumber,
        'notes': notes,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  CustomerModel copyWith({
    String? name,
    String? company,
    String? phone,
    String? email,
    String? address,
    String? taxNumber,
    String? notes,
    String? updatedAt,
  }) {
    return CustomerModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      company: company ?? this.company,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      taxNumber: taxNumber ?? this.taxNumber,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
