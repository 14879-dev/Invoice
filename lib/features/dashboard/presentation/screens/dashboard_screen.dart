import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final statsAsync = ref.watch(dashboardStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(appSettingsProvider);
    final symbol = settings.currencySymbol;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          color: AppColors.accentBlue,
          backgroundColor: isDark ? AppColors.navyCard : Colors.white,
          onRefresh: () => ref.refresh(dashboardStatsProvider.future),
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 0,
                floating: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                shadowColor: Colors.transparent,
                scrolledUnderElevation: 0,
                elevation: 0,
                forceElevated: false,
                title: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_greeting()},',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                        Text(
                          user?.name.split(' ').first ?? 'User',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => context.push('/settings'),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            (user?.name.isNotEmpty == true)
                                ? user!.name[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                automaticallyImplyLeading: false,
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    statsAsync.when(
                      loading: () => _SkeletonDashboard(),
                      error: (e, _) => Center(
                        child: Text('Error loading dashboard: $e',
                            style: const TextStyle(color: AppColors.coral)),
                      ),
                      data: (stats) => _DashboardContent(stats: stats, isDark: isDark, symbol: symbol),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.stats, required this.isDark, required this.symbol});
  final DashboardStats stats;
  final bool isDark;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        // Revenue card
        _RevenueCard(stats: stats, isDark: isDark, symbol: symbol),
        const SizedBox(height: 16),
        // Quick actions
        _QuickActions(),
        const SizedBox(height: 20),
        // Stat tiles row
        _StatTilesRow(stats: stats, isDark: isDark),
        const SizedBox(height: 20),
        // Mini chart
        if (stats.monthlySales.isNotEmpty && stats.monthlySales.any((v) => v > 0))
          _MiniChartCard(monthlySales: stats.monthlySales, isDark: isDark),
        const SizedBox(height: 20),
        // Recent activity
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text('Recent Activity',
                  style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              GestureDetector(
                onTap: () => context.go('/invoices'),
                child: const Text('See all',
                    style: TextStyle(
                        color: AppColors.accentBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        if (stats.recentActivity.isEmpty)
          const EmptyStateWidget(
            title: 'No invoices yet',
            subtitle: 'Create your first invoice to see activity here',
            icon: Icons.receipt_long_outlined,
          )
        else
          ...stats.recentActivity.asMap().entries.map((entry) =>
              _ActivityItem(item: entry.value, isDark: isDark, symbol: symbol)),
      ],
    );
  }
}

class _RevenueCard extends StatelessWidget {
  const _RevenueCard({required this.stats, required this.isDark, required this.symbol});
  final DashboardStats stats;
  final bool isDark;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(24),
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Total Revenue',
                  style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mintGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up_rounded,
                        color: AppColors.mintGreen, size: 14),
                    SizedBox(width: 4),
                    Text('Paid', style: TextStyle(color: AppColors.mintGreen, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedCounter(
            value: stats.totalRevenue,
            prefix: symbol,
            decimals: 2,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textPrimaryLight,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MiniStat(
                label: 'Pending',
                value: CurrencyFormatter.formatCompact(stats.pendingAmount, symbol: symbol),
                color: AppColors.amber,
                isDark: isDark,
              ),
              const SizedBox(width: 24),
              _MiniStat(
                label: 'Overdue',
                value: '${stats.overdueCount}',
                color: AppColors.coral,
                isDark: isDark,
              ),
              const SizedBox(width: 24),
              _MiniStat(
                label: 'Invoices',
                value: '${stats.totalInvoices}',
                color: AppColors.accentBlue,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.color, required this.isDark});
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: TextStyle(
                color: isDark ? color : Color.lerp(color, Colors.black, 0.45), 
                fontSize: 16, 
                fontWeight: FontWeight.w700)),
        Text(label,
            style: TextStyle(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                fontSize: 11)),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GlassIconChip(
          icon: Icons.add_circle_outline_rounded,
          label: 'Invoice',
          onTap: () => context.push('/invoices/new'),
          iconColor: AppColors.accentBlue,
        ),
        GlassIconChip(
          icon: Icons.person_add_alt_1_rounded,
          label: 'Customer',
          onTap: () => context.push('/customers/new'),
          iconColor: AppColors.mintGreen,
        ),
        GlassIconChip(
          icon: Icons.inventory_2_outlined,
          label: 'Product',
          onTap: () => context.push('/products/new'),
          iconColor: AppColors.amber,
        ),
        GlassIconChip(
          icon: Icons.bar_chart_rounded,
          label: 'Reports',
          onTap: () => context.go('/reports'),
          iconColor: AppColors.coral,
        ),
      ],
    );
  }
}

class _StatTilesRow extends StatelessWidget {
  const _StatTilesRow({required this.stats, required this.isDark});
  final DashboardStats stats;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Customers',
            value: '${stats.totalCustomers}',
            icon: Icons.people_alt_rounded,
            color: AppColors.mintGreen,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            label: 'Products',
            value: '${stats.totalProducts}',
            icon: Icons.inventory_2_rounded,
            color: AppColors.amber,
            isDark: isDark,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      isDark: isDark,
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 20, fontWeight: FontWeight.w700)),
              Text(label,
                  style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniChartCard extends StatelessWidget {
  const _MiniChartCard({required this.monthlySales, required this.isDark});
  final List<double> monthlySales;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final spots = monthlySales.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
    final maxY = monthlySales.reduce((a, b) => a > b ? a : b);

    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(20),
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Trend',
              style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 15, fontWeight: FontWeight.w600)),
          Text('Last 6 months',
              style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 5,
                minY: 0,
                maxY: maxY * 1.2,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [AppColors.accentBlue, AppColors.mintGreen],
                    ),
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.accentBlue.withOpacity(0.25),
                          AppColors.accentBlue.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.item, required this.isDark, required this.symbol});
  final Map<String, dynamic> item;
  final bool isDark;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final status = item['status'] as String? ?? 'draft';
    final amount = (item['grand_total'] as num?)?.toDouble() ?? 0;
    final invoiceSymbol = item['currency_symbol'] as String? ?? symbol;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        isDark: isDark,
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.accentBlueLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.receipt_outlined, color: AppColors.accentBlue, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['customer_name'] as String? ?? 'Customer',
                    style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item['invoice_number'] as String? ?? '',
                    style: TextStyle(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(amount, symbol: invoiceSymbol),
                  style: TextStyle(
                    color: status == 'paid' 
                        ? (isDark ? AppColors.mintGreen : Color.lerp(AppColors.mintGreen, Colors.black, 0.45)) 
                        : (isDark ? Colors.white : AppColors.textPrimaryLight),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                StatusPill(status: status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        ShimmerBox(width: double.infinity, height: 160, borderRadius: 24),
        const SizedBox(height: 16),
        ShimmerBox(width: double.infinity, height: 80, borderRadius: 18),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: ShimmerBox(width: double.infinity, height: 80, borderRadius: 18)),
            const SizedBox(width: 12),
            Expanded(child: ShimmerBox(width: double.infinity, height: 80, borderRadius: 18)),
          ],
        ),
        const SizedBox(height: 16),
        ShimmerBox(width: double.infinity, height: 140, borderRadius: 20),
      ],
    );
  }
}
