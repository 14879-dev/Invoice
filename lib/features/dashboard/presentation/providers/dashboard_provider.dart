import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_helper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class DashboardStats {
  const DashboardStats({
    required this.totalRevenue,
    required this.totalInvoices,
    required this.totalCustomers,
    required this.totalProducts,
    required this.pendingAmount,
    required this.paidAmount,
    required this.overdueCount,
    required this.recentActivity,
    required this.monthlySales,
  });

  final double totalRevenue;
  final int totalInvoices;
  final int totalCustomers;
  final int totalProducts;
  final double pendingAmount;
  final double paidAmount;
  final int overdueCount;
  final List<Map<String, dynamic>> recentActivity;
  final List<double> monthlySales; // last 6 months

  static const empty = DashboardStats(
    totalRevenue: 0,
    totalInvoices: 0,
    totalCustomers: 0,
    totalProducts: 0,
    pendingAmount: 0,
    paidAmount: 0,
    overdueCount: 0,
    recentActivity: [],
    monthlySales: [],
  );
}

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return DashboardStats.empty;

  final db = await DatabaseHelper.instance.database;
  final uid = user.id;

  // Aggregates
  final invoiceAgg = await db.rawQuery('''
    SELECT
      COUNT(*) as total,
      SUM(CASE WHEN status = 'paid' THEN grand_total ELSE 0 END) as paid_total,
      SUM(CASE WHEN status IN ('sent','pending') THEN grand_total ELSE 0 END) as pending_total,
      COUNT(CASE WHEN status = 'overdue' THEN 1 END) as overdue_count
    FROM invoices WHERE user_id = ?
  ''', [uid]);

  final customers = await db.rawQuery(
      'SELECT COUNT(*) as count FROM customers WHERE user_id = ?', [uid]);
  final products = await db.rawQuery(
      'SELECT COUNT(*) as count FROM products WHERE user_id = ?', [uid]);

  // Recent 10 invoices as activity feed
  final recent = await db.rawQuery('''
    SELECT i.id, i.invoice_number, i.grand_total, i.status, i.issue_date, i.currency_symbol,
           c.name as customer_name
    FROM invoices i
    LEFT JOIN customers c ON c.id = i.customer_id
    WHERE i.user_id = ?
    ORDER BY i.created_at DESC LIMIT 10
  ''', [uid]);

  // Monthly sales — last 6 months
  final monthly = await db.rawQuery('''
    SELECT strftime('%Y-%m', issue_date) as month,
           SUM(grand_total) as total
    FROM invoices
    WHERE user_id = ? AND status = 'paid'
    GROUP BY month
    ORDER BY month DESC LIMIT 6
  ''', [uid]);

  final monthlySales = List<double>.generate(6, (i) {
    if (i >= monthly.length) return 0.0;
    return (monthly[i]['total'] as num?)?.toDouble() ?? 0.0;
  }).reversed.toList();

  final agg = invoiceAgg.first;
  return DashboardStats(
    totalRevenue: (agg['paid_total'] as num?)?.toDouble() ?? 0,
    totalInvoices: (agg['total'] as num?)?.toInt() ?? 0,
    totalCustomers: (customers.first['count'] as num?)?.toInt() ?? 0,
    totalProducts: (products.first['count'] as num?)?.toInt() ?? 0,
    pendingAmount: (agg['pending_total'] as num?)?.toDouble() ?? 0,
    paidAmount: (agg['paid_total'] as num?)?.toDouble() ?? 0,
    overdueCount: (agg['overdue_count'] as num?)?.toInt() ?? 0,
    recentActivity: recent,
    monthlySales: monthlySales,
  );
});
