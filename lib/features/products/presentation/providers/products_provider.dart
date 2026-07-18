import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

final productsProvider =
    StateNotifierProvider<ProductsNotifier, AsyncValue<List<ProductModel>>>((ref) {
  return ProductsNotifier(ref);
});

class ProductsNotifier extends StateNotifier<AsyncValue<List<ProductModel>>> {
  ProductsNotifier(this._ref) : super(const AsyncValue.loading()) {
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
      final repo = _ref.read(productRepositoryProvider);
      final products = await repo.getProducts(user.id);
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addProduct({
    required String name,
    String sku = '',
    String description = '',
    required double unitPrice,
    double taxRate = 0.0,
    String category = '',
  }) async {
    final user = _ref.read(authStateProvider).valueOrNull;
    if (user == null) throw Exception('No user found');

    final repo = _ref.read(productRepositoryProvider);
    await repo.createProduct(
      userId: user.id,
      name: name,
      sku: sku,
      description: description,
      unitPrice: unitPrice,
      taxRate: taxRate,
      category: category,
    );
    await load();
  }

  Future<void> updateProduct(ProductModel product) async {
    final repo = _ref.read(productRepositoryProvider);
    await repo.updateProduct(product);
    await load();
  }

  Future<void> deleteProduct(String id) async {
    final repo = _ref.read(productRepositoryProvider);
    await repo.deleteProduct(id);
    await load();
  }
}

// Provider for a single product by id
final productProvider = FutureProvider.family<ProductModel?, String>((ref, id) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getProduct(id);
});
