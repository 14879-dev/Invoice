import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository();
});

final customersProvider =
    StateNotifierProvider<CustomersNotifier, AsyncValue<List<CustomerModel>>>((ref) {
  return CustomersNotifier(ref);
});

class CustomersNotifier extends StateNotifier<AsyncValue<List<CustomerModel>>> {
  CustomersNotifier(this._ref) : super(const AsyncValue.loading()) {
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
      final repo = _ref.read(customerRepositoryProvider);
      final customers = await repo.getCustomers(user.id);
      state = AsyncValue.data(customers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addCustomer({
    required String name,
    String company = '',
    String phone = '',
    String email = '',
    String address = '',
    String taxNumber = '',
    String notes = '',
  }) async {
    final user = _ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('No user found');

    final repo = _ref.read(customerRepositoryProvider);
    await repo.createCustomer(
      userId: user.id,
      name: name,
      company: company,
      phone: phone,
      email: email,
      address: address,
      taxNumber: taxNumber,
      notes: notes,
    );
    await load();
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    final repo = _ref.read(customerRepositoryProvider);
    await repo.updateCustomer(customer);
    await load();
  }

  Future<void> deleteCustomer(String id) async {
    final repo = _ref.read(customerRepositoryProvider);
    await repo.deleteCustomer(id);
    await load();
  }
}

// Provider for a single customer by id
final customerProvider = FutureProvider.family<CustomerModel?, String>((ref, id) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomer(id);
});
