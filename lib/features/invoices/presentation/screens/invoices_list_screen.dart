import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/invoices_provider.dart';

class InvoicesListScreen extends ConsumerStatefulWidget {
  const InvoicesListScreen({super.key});

  @override
  ConsumerState<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends ConsumerState<InvoicesListScreen> {
  String _searchQuery = '';
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final invoicesAsync = ref.watch(invoicesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(title: 'Invoices', showBack: false),
      body: AppGradientBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextFormField(
                onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search by invoice # or customer...',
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
            
            // Status filters
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip(null, 'All', isDark),
                  _buildFilterChip('draft', 'Draft', isDark),
                  _buildFilterChip('pending', 'Pending', isDark),
                  _buildFilterChip('paid', 'Paid', isDark),
                  _buildFilterChip('overdue', 'Overdue', isDark),
                ],
              ),
            ),
            
            Expanded(
              child: invoicesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (invoices) {
                  final filtered = invoices.where((i) {
                    final q = _searchQuery;
                    final matchesSearch = i.invoiceNumber.toLowerCase().contains(q) ||
                                          (i.customerName?.toLowerCase().contains(q) ?? false);
                    final matchesStatus = _statusFilter == null || i.status == _statusFilter;
                    return matchesSearch && matchesStatus;
                  }).toList();

                  if (filtered.isEmpty) {
                    return EmptyStateWidget(
                      title: _searchQuery.isEmpty && _statusFilter == null ? 'No Invoices Yet' : 'No matches found',
                      subtitle: _searchQuery.isEmpty && _statusFilter == null ? 'Create your first invoice to get started.' : 'Try adjusting your filters.',
                      icon: Icons.receipt_long_outlined,
                      actionLabel: _searchQuery.isEmpty && _statusFilter == null ? 'Create Invoice' : null,
                      action: _searchQuery.isEmpty && _statusFilter == null ? () => context.push('/invoices/new') : null,
                    ).animate().fadeIn();
                  }

                  return RefreshIndicator(
                    onRefresh: () => ref.read(invoicesProvider.notifier).load(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final invoice = filtered[i];
                        return _InvoiceCard(invoice: invoice, isDark: isDark)
                            .animate(delay: (i * 50).ms).fadeIn().slideY(begin: 0.1, end: 0);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String? status, String label, bool isDark) {
    final isSelected = _statusFilter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _statusFilter = status),
        selectedColor: AppColors.accentBlue,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
        ),
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.isDark});
  final dynamic invoice;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return TappableGlassContainer(
      isDark: isDark,
      padding: const EdgeInsets.all(16),
      onTap: () => context.push('/invoices/${invoice.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                invoice.customerName ?? 'Unknown Customer',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Text(
                CurrencyFormatter.format(invoice.grandTotal, symbol: invoice.currencySymbol),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: invoice.status == 'paid' 
                      ? (isDark ? AppColors.mintGreen : Color.lerp(AppColors.mintGreen, Colors.black, 0.45)) 
                      : (isDark ? Colors.white : AppColors.textPrimaryLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(invoice.invoiceNumber, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text('Due: ${DateFormatter.formatForDisplay(invoice.dueDate)}', style: TextStyle(color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight, fontSize: 12)),
                ],
              ),
              StatusPill(status: invoice.status),
            ],
          ),
        ],
      ),
    );
  }
}
