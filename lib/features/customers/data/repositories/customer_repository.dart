import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final _uuid = const Uuid();

  Future<List<CustomerModel>> getCustomers(String userId) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'customers',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );
    return results.map((m) => CustomerModel.fromMap(m)).toList();
  }

  Future<CustomerModel?> getCustomer(String id) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return CustomerModel.fromMap(results.first);
  }

  Future<CustomerModel> createCustomer({
    required String userId,
    required String name,
    String company = '',
    String phone = '',
    String email = '',
    String address = '',
    String taxNumber = '',
    String notes = '',
  }) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now().toIso8601String();
    
    final customer = CustomerModel(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      company: company,
      phone: phone,
      email: email,
      address: address,
      taxNumber: taxNumber,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );

    await db.insert('customers', customer.toMap());
    return customer;
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    final db = await DatabaseHelper.instance.database;
    final updated = customer.copyWith(updatedAt: DateTime.now().toIso8601String());
    await db.update(
      'customers',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<void> deleteCustomer(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }
}
