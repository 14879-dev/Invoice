import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../models/invoice_item_model.dart';
import '../models/invoice_model.dart';

class InvoiceRepository {
  final _uuid = const Uuid();

  Future<List<InvoiceModel>> getInvoices(String userId) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.rawQuery('''
      SELECT i.*, c.name as customer_name
      FROM invoices i
      LEFT JOIN customers c ON c.id = i.customer_id
      WHERE i.user_id = ?
      ORDER BY i.created_at DESC
    ''', [userId]);
    
    return results.map((m) => InvoiceModel.fromMap(m)).toList();
  }

  Future<InvoiceModel?> getInvoice(String id) async {
    final db = await DatabaseHelper.instance.database;
    
    final invResults = await db.rawQuery('''
      SELECT i.*, c.name as customer_name
      FROM invoices i
      LEFT JOIN customers c ON c.id = i.customer_id
      WHERE i.id = ?
    ''', [id]);
    
    if (invResults.isEmpty) return null;
    
    final itemResults = await db.query('invoice_items', where: 'invoice_id = ?', whereArgs: [id]);
    final items = itemResults.map((m) => InvoiceItemModel.fromMap(m)).toList();
    
    return InvoiceModel.fromMap(invResults.first, items: items);
  }

  Future<InvoiceModel> createInvoice(InvoiceModel invoice) async {
    final db = await DatabaseHelper.instance.database;
    final id = invoice.id.isEmpty ? _uuid.v4() : invoice.id;
    final now = DateTime.now().toIso8601String();
    
    final newInv = InvoiceModel(
      id: id,
      userId: invoice.userId,
      customerId: invoice.customerId,
      invoiceNumber: invoice.invoiceNumber,
      issueDate: invoice.issueDate,
      dueDate: invoice.dueDate,
      status: invoice.status,
      subtotal: invoice.subtotal,
      taxTotal: invoice.taxTotal,
      discount: invoice.discount,
      grandTotal: invoice.grandTotal,
      notes: invoice.notes,
      terms: invoice.terms,
      currency: invoice.currency,
      currencySymbol: invoice.currencySymbol,
      createdAt: now,
      updatedAt: now,
      items: invoice.items,
      customerName: invoice.customerName,
    );
    
    await db.transaction((txn) async {
      await txn.insert('invoices', newInv.toMap());
      
      for (final item in invoice.items) {
        final newItem = InvoiceItemModel(
          id: item.id.isEmpty ? _uuid.v4() : item.id,
          invoiceId: id,
          productId: item.productId,
          name: item.name,
          description: item.description,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          taxRate: item.taxRate,
          total: item.total,
        );
        await txn.insert('invoice_items', newItem.toMap());
      }
    });
    
    return (await getInvoice(id)) ?? newInv;
  }

  Future<void> updateInvoice(InvoiceModel invoice) async {
    final db = await DatabaseHelper.instance.database;
    final updated = invoice.copyWith(updatedAt: DateTime.now().toIso8601String());
    
    await db.transaction((txn) async {
      await txn.update('invoices', updated.toMap(), where: 'id = ?', whereArgs: [invoice.id]);
      
      // Overwrite items
      await txn.delete('invoice_items', where: 'invoice_id = ?', whereArgs: [invoice.id]);
      for (final item in invoice.items) {
        final newItem = InvoiceItemModel(
          id: item.id.isEmpty ? _uuid.v4() : item.id,
          invoiceId: invoice.id,
          productId: item.productId,
          name: item.name,
          description: item.description,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          taxRate: item.taxRate,
          total: item.total,
        );
        await txn.insert('invoice_items', newItem.toMap());
      }
    });
  }

  Future<void> updateStatus(String id, String status) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('invoices', {
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteInvoice(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.transaction((txn) async {
      await txn.delete('invoice_items', where: 'invoice_id = ?', whereArgs: [id]);
      await txn.delete('invoices', where: 'id = ?', whereArgs: [id]);
    });
  }
}
