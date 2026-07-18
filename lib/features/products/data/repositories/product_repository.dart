import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../models/product_model.dart';

class ProductRepository {
  final _uuid = const Uuid();

  Future<List<ProductModel>> getProducts(String userId) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'products',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );
    return results.map((m) => ProductModel.fromMap(m)).toList();
  }

  Future<ProductModel?> getProduct(String id) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return ProductModel.fromMap(results.first);
  }

  Future<ProductModel> createProduct({
    required String userId,
    required String name,
    String sku = '',
    String description = '',
    required double unitPrice,
    double taxRate = 0.0,
    String category = '',
  }) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now().toIso8601String();
    
    final product = ProductModel(
      id: _uuid.v4(),
      userId: userId,
      name: name,
      sku: sku,
      description: description,
      unitPrice: unitPrice,
      taxRate: taxRate,
      category: category,
      createdAt: now,
      updatedAt: now,
    );

    await db.insert('products', product.toMap());
    return product;
  }

  Future<void> updateProduct(ProductModel product) async {
    final db = await DatabaseHelper.instance.database;
    final updated = product.copyWith(updatedAt: DateTime.now().toIso8601String());
    await db.update(
      'products',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
