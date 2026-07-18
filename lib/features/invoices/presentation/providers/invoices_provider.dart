import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/invoice_model.dart';
import '../../data/repositories/invoice_repository.dart';
import '../../../company/presentation/providers/company_provider.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository();
});

final invoicesProvider =
    StateNotifierProvider<InvoicesNotifier, AsyncValue<List<InvoiceModel>>>((ref) {
  return InvoicesNotifier(ref);
});

class InvoicesNotifier extends StateNotifier<AsyncValue<List<InvoiceModel>>> {
  InvoicesNotifier(this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  final Ref _ref;

  Future<void> load() async {
    final user = _ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      state = const AsyncValue.data([]);
      return;
    }
    
    try {
      final repo = _ref.read(invoiceRepositoryProvider);
      final invoices = await repo.getInvoices(user.id);
      state = AsyncValue.data(invoices);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<InvoiceModel> saveInvoice(InvoiceModel invoice, {bool isNew = true}) async {
    final repo = _ref.read(invoiceRepositoryProvider);
    late InvoiceModel saved;
    if (isNew) {
      saved = await repo.createInvoice(invoice);
      await _ref.read(companyProvider.notifier).incrementInvoiceNumber();
    } else {
      await repo.updateInvoice(invoice);
      saved = invoice;
    }
    await load();
    return saved;
  }

  Future<void> updateStatus(String id, String status) async {
    final repo = _ref.read(invoiceRepositoryProvider);
    await repo.updateStatus(id, status);
    await load();
  }

  Future<void> deleteInvoice(String id) async {
    final repo = _ref.read(invoiceRepositoryProvider);
    await repo.deleteInvoice(id);
    await load();
  }
}

// Provider for a single invoice by id
final invoiceProvider = FutureProvider.family<InvoiceModel?, String>((ref, id) async {
  final repo = ref.watch(invoiceRepositoryProvider);
  return repo.getInvoice(id);
});
