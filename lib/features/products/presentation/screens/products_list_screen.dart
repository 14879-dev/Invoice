import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../company/presentation/providers/company_provider.dart';
import '../providers/products_provider.dart';

class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({super.key});

  @override
  ConsumerState<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productsAsync = ref.watch(productsProvider);
    final company = ref.watch(companyProvider).valueOrNull;
    final symbol = company?.currencySymbol ?? '\$';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(title: 'Products & Services', showBack: false),
      body: AppGradientBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextFormField(
                onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: isDark ? AppColors.navySurface : AppColors.lightCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: isDark ? AppColors.glassBorder : AppColors.lightBorder),
                  ),
                ),
              ),
            ),
            Expanded(
              child: productsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (products) {
                  // Extract unique categories
                  final categories = products.map((p) => p.category).where((c) => c.isNotEmpty).toSet().toList()..sort();

                  var filtered = products.where((p) {
                    final matchesSearch = p.name.toLowerCase().contains(_searchQuery) ||
                                          p.sku.toLowerCase().contains(_searchQuery);
                    final matchesCategory = _selectedCategory == null || p.category == _selectedCategory;
                    return matchesSearch && matchesCategory;
                  }).toList();

                  return Column(
                    children: [
                      // Category Chips
                      if (categories.isNotEmpty)
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: categories.length + 1,
                            itemBuilder: (context, i) {
                              final isAll = i == 0;
                              final cat = isAll ? null : categories[i - 1];
                              final isSelected = _selectedCategory == cat;

                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(isAll ? 'All' : cat!),
                                  selected: isSelected,
                                  onSelected: (_) => setState(() => _selectedCategory = cat),
                                  selectedColor: AppColors.accentBlue,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      
                      Expanded(
                        child: filtered.isEmpty
                          ? EmptyStateWidget(
                              title: _searchQuery.isEmpty ? 'No Products Yet' : 'No matches found',
                              subtitle: _searchQuery.isEmpty ? 'Add your first product or service.' : 'Try a different search term.',
                              icon: Icons.inventory_2_outlined,
                              actionLabel: _searchQuery.isEmpty ? 'Add Product' : null,
                              action: _searchQuery.isEmpty ? () => context.push('/products/new') : null,
                            ).animate().fadeIn()
                          : RefreshIndicator(
                              onRefresh: () => ref.read(productsProvider.notifier).load(),
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, i) {
                                  final product = filtered[i];
                                  return _ProductCard(
                                    product: product,
                                    symbol: symbol,
                                    isDark: isDark,
                                    onEdit: () => context.push('/products/${product.id}/edit'),
                                    onDelete: () => _confirmDelete(context, ref, product.id),
                                  ).animate(delay: (i * 50).ms).fadeIn().slideY(begin: 0.1, end: 0);
                                },
                              ),
                            ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(productsProvider.notifier).deleteProduct(id);
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.symbol,
    required this.isDark,
    required this.onEdit,
    required this.onDelete,
  });
  
  final dynamic product;
  final String symbol;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      isDark: isDark,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.inventory_2_outlined, color: AppColors.amber),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(product.unitPrice, symbol: symbol),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.accentBlue),
                    ),
                  ],
                ),
                if (product.sku.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('SKU: ${product.sku}', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13)),
                ],
                if (product.category.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.navySurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Text(product.category, style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            onSelected: (val) {
              if (val == 'edit') onEdit();
              if (val == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.coral))),
            ],
          ),
        ],
      ),
    );
  }
}
