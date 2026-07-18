import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../company/presentation/providers/company_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../invoices/presentation/providers/invoices_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _timeRange = 'This Month'; // This Month, Last Month, This Year, All Time

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final company = ref.watch(companyProvider).valueOrNull;
    final symbol = company?.currencySymbol ?? '\$';
    
    // For a real app we would query the database with date filters based on _timeRange.
    // Here we use the dashboard stats and invoices provider to simulate reports.
    final statsAsync = ref.watch(dashboardStatsProvider);
    final invoices = ref.watch(invoicesProvider).valueOrNull ?? [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(title: 'Reports & Analytics', showBack: false),
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.refresh(dashboardStatsProvider.future);
            ref.refresh(invoicesProvider.notifier).load();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Filter
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildTimeFilter('This Month', isDark),
                    _buildTimeFilter('Last Month', isDark),
                    _buildTimeFilter('This Year', isDark),
                    _buildTimeFilter('All Time', isDark),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              statsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (stats) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Cards
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryCard(
                              title: 'Total Revenue',
                              value: stats.totalRevenue,
                              symbol: symbol,
                              color: AppColors.mintGreen,
                              isDark: isDark,
                              icon: Icons.trending_up,
                            ).animate().fadeIn().slideX(begin: -0.1),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _SummaryCard(
                              title: 'Pending',
                              value: stats.pendingAmount,
                              symbol: symbol,
                              color: AppColors.amber,
                              isDark: isDark,
                              icon: Icons.pending_actions,
                            ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      Text('Invoice Status Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                      const SizedBox(height: 16),
                      GlassContainer(
                        isDark: isDark,
                        child: Column(
                          children: [
                            _buildStatusRow('Paid', invoices.where((i) => i.status == 'paid').length, invoices.length, AppColors.mintGreen),
                            const SizedBox(height: 12),
                            _buildStatusRow('Pending', invoices.where((i) => i.status == 'pending' || i.status == 'sent').length, invoices.length, AppColors.amber),
                            const SizedBox(height: 12),
                            _buildStatusRow('Overdue', invoices.where((i) => i.status == 'overdue').length, invoices.length, AppColors.coral),
                            const SizedBox(height: 12),
                            _buildStatusRow('Draft', invoices.where((i) => i.status == 'draft').length, invoices.length, AppColors.textSecondaryDark),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),
                      const SizedBox(height: 24),
                      
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exporting CSV...')));
                              },
                              icon: const Icon(Icons.download_rounded),
                              label: const Text('Export CSV'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? AppColors.navySurface : AppColors.lightCard,
                                foregroundColor: AppColors.accentBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF Report...')));
                              },
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('Export PDF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? AppColors.navySurface : AppColors.lightCard,
                                foregroundColor: AppColors.coral,
                              ),
                            ),
                          ),
                        ],
                      ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),
                      
                      const SizedBox(height: 100),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeFilter(String label, bool isDark) {
    final isSelected = _timeRange == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _timeRange = label),
        selectedColor: AppColors.accentBlue,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, int count, int total, Color color) {
    final pct = total == 0 ? 0.0 : count / total;
    return Row(
      children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        const SizedBox(width: 16),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(width: 40, child: Text('$count', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.symbol,
    required this.color,
    required this.isDark,
    required this.icon,
  });
  
  final String title;
  final double value;
  final String symbol;
  final Color color;
  final bool isDark;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      isDark: isDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.formatCompact(value, symbol: symbol),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.textPrimaryLight),
          ),
        ],
      ),
    );
  }
}
