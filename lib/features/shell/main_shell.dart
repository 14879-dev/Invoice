import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_container.dart';

/// Main shell — floating glass bottom nav + center FAB
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _tabs = [
    _TabItem(icon: Icons.home_rounded, label: 'Home', path: '/home'),
    _TabItem(icon: Icons.receipt_long_rounded, label: 'Invoices', path: '/invoices'),
    _TabItem(icon: Icons.people_alt_rounded, label: 'Clients', path: '/customers'),
    _TabItem(icon: Icons.bar_chart_rounded, label: 'Reports', path: '/reports'),
    _TabItem(icon: Icons.settings_rounded, label: 'Settings', path: '/settings'),
  ];

  void _onTabTap(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    context.go(_tabs[index].path);
  }

  void _onRouteChanged(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) {
        if (_selectedIndex != i) setState(() => _selectedIndex = i);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _onRouteChanged(context));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: widget.child,
      floatingActionButton: _GlassFAB(
        onTap: () => context.push('/invoices/new'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _GlassBottomNav(
        selectedIndex: _selectedIndex,
        tabs: _tabs,
        onTabTap: _onTabTap,
        isDark: isDark,
      ),
    );
  }
}

class _GlassBottomNav extends StatelessWidget {
  const _GlassBottomNav({
    required this.selectedIndex,
    required this.tabs,
    required this.onTabTap,
    required this.isDark,
  });

  final int selectedIndex;
  final List<_TabItem> tabs;
  final void Function(int) onTabTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomPadding),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: isDark
                  ? Colors.white.withOpacity(0.10)
                  : Colors.white.withOpacity(0.70),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.18)
                    : Colors.white.withOpacity(0.50),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // Left 2 tabs
                ...List.generate(2, (i) => _TabButton(
                  item: tabs[i],
                  isSelected: selectedIndex == i,
                  onTap: () => onTabTap(i),
                  isDark: isDark,
                )),
                // Center space for FAB
                const Expanded(child: SizedBox()),
                // Right 2 tabs
                ...List.generate(2, (i) => _TabButton(
                  item: tabs[i + 3],
                  isSelected: selectedIndex == i + 3,
                  onTap: () => onTabTap(i + 3),
                  isDark: isDark,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  final _TabItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppColors.accentBlue;
    final unselectedColor = isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: isSelected ? 44 : 0,
              height: isSelected ? 32 : 0,
              decoration: isSelected
                  ? BoxDecoration(
                      color: AppColors.accentBlueLight,
                      borderRadius: BorderRadius.circular(10),
                    )
                  : null,
              child: Icon(
                item.icon,
                color: isSelected ? primaryColor : unselectedColor,
                size: 20,
              ),
            ),
            if (!isSelected) Icon(item.icon, color: unselectedColor, size: 20),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? primaryColor : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassFAB extends StatelessWidget {
  const _GlassFAB({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.accentGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.5),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(duration: 3000.ms, color: Colors.white.withOpacity(0.15)),
    );
  }
}

class _TabItem {
  const _TabItem({required this.icon, required this.label, required this.path});
  final IconData icon;
  final String label;
  final String path;
}
