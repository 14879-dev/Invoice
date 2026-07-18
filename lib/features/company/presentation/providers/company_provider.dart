import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_helper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/company_model.dart';

final companyProvider =
    StateNotifierProvider<CompanyNotifier, AsyncValue<CompanyModel?>>((ref) {
  return CompanyNotifier(ref);
});

class CompanyNotifier extends StateNotifier<AsyncValue<CompanyModel?>> {
  CompanyNotifier(this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  final Ref _ref;

  Future<void> load() async {
    final user = _ref.read(authStateProvider).valueOrNull;
    if (user == null) { state = const AsyncValue.data(null); return; }
    try {
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query('company_profile',
          where: 'user_id = ?', whereArgs: [user.id], limit: 1);
      state = AsyncValue.data(
          rows.isEmpty ? null : CompanyModel.fromMap(rows.first));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> save(CompanyModel company) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final updated = company.copyWith(updatedAt: DateTime.now().toIso8601String());
      final exists = await db.query('company_profile',
          where: 'id = ?', whereArgs: [company.id], limit: 1);
      if (exists.isEmpty) {
        await db.insert('company_profile', updated.toMap());
      } else {
        await db.update('company_profile', updated.toMap(),
            where: 'id = ?', whereArgs: [company.id]);
      }
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> incrementInvoiceNumber() async {
    final company = state.valueOrNull;
    if (company == null) return;
    final updated = company.copyWith(nextInvoiceNumber: company.nextInvoiceNumber + 1);
    await save(updated);
  }
}
