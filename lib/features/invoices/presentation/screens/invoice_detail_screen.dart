import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../providers/invoices_provider.dart';

class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoiceAsync = ref.watch(invoiceProvider(invoiceId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: 'Invoice Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () {
              context.push('/invoices/$invoiceId/pdf');
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) {
              if (val == 'edit') {
                context.push('/invoices/$invoiceId/edit').then((_) => ref.refresh(invoiceProvider(invoiceId)));
              } else if (val == 'mark_paid') {
                ref.read(invoicesProvider.notifier).updateStatus(invoiceId, 'paid')
                  .then((_) => ref.refresh(invoiceProvider(invoiceId)));
              } else if (val == 'mark_sent') {
                ref.read(invoicesProvider.notifier).updateStatus(invoiceId, 'sent')
                  .then((_) => ref.refresh(invoiceProvider(invoiceId)));
              } else if (val == 'delete') {
                _confirmDelete(context, ref);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit Invoice')),
              const PopupMenuItem(value: 'mark_sent', child: Text('Mark as Sent')),
              const PopupMenuItem(value: 'mark_paid', child: Text('Mark as Paid')),
              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.coral))),
            ],
          ),
        ],
      ),
      body: AppGradientBackground(
        child: invoiceAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (invoice) {
            if (invoice == null) return const Center(child: Text('Invoice not found'));
            final symbol = invoice.currencySymbol;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassContainer(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Amount Due', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(invoice.grandTotal, symbol: symbol),
                                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.accentBlue),
                                ),
                              ],
                            ),
                            StatusPill(status: invoice.status),
                          ],
                        ),
                        const Divider(height: 32),
                        _DetailRow(label: 'Invoice No.', value: invoice.invoiceNumber),
                        _DetailRow(label: 'Customer', value: invoice.customerName ?? 'Unknown'),
                        _DetailRow(label: 'Issue Date', value: DateFormatter.formatForDisplay(invoice.issueDate)),
                        _DetailRow(label: 'Due Date', value: DateFormatter.formatForDisplay(invoice.dueDate)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text('Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                  const SizedBox(height: 8),
                  
                  GlassContainer(
                    isDark: isDark,
                    padding: const EdgeInsets.all(0),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: invoice.items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final item = invoice.items[i];
                        return ListTile(
                          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${item.quantity} x ${CurrencyFormatter.format(item.unitPrice, symbol: symbol)}'),
                          trailing: Text(
                            CurrencyFormatter.format(item.quantity * item.unitPrice, symbol: symbol),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  GlassContainer(
                    isDark: isDark,
                    child: Column(
                      children: [
                        _SummaryRow(label: 'Subtotal', value: invoice.subtotal, symbol: symbol),
                        const SizedBox(height: 8),
                        _SummaryRow(label: 'Tax', value: invoice.taxTotal, symbol: symbol),
                        if (invoice.discount > 0) ...[
                          const SizedBox(height: 8),
                          _SummaryRow(label: 'Discount', value: -invoice.discount, symbol: symbol, color: AppColors.mintGreen),
                        ],
                        const Divider(height: 24),
                        _SummaryRow(label: 'Grand Total', value: invoice.grandTotal, symbol: symbol, isTotal: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  if (invoice.notes.isNotEmpty)
                    GlassContainer(
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                          const SizedBox(height: 8),
                          Text(invoice.notes),
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 100),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: const Text('Are you sure you want to delete this invoice?'),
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
      await ref.read(invoicesProvider.notifier).deleteInvoice(invoiceId);
      if (context.mounted) context.pop();
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label, 
    required this.value, 
    required this.symbol,
    this.isTotal = false,
    this.color,
  });
  final String label;
  final double value;
  final String symbol;
  final bool isTotal;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? null : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          CurrencyFormatter.format(value, symbol: symbol),
          style: TextStyle(
            color: color ?? (isTotal ? AppColors.accentBlue : null),
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
