import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(authStateProvider).valueOrNull;
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const GlassAppBar(title: 'Settings', showBack: false),
      body: AppGradientBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── User Profile Card ──────────────────────────────────────────
            GestureDetector(
              onTap: () => _showProfileSheet(context, ref, isDark),
              child: GlassContainer(
                isDark: isDark,
                child: Row(
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: const BoxDecoration(
                        gradient: AppColors.accentGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'U',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.name ?? 'User Name', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                          const SizedBox(height: 4),
                          Text(user?.email ?? 'email@example.com', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                          if (user?.phone.isNotEmpty == true) ...[
                            const SizedBox(height: 2),
                            Text(user!.phone, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                          ],
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.accentBlue.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${settings.currencySymbol} ${settings.currency}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.accentBlue, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.edit_rounded, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Business Settings ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text('BUSINESS', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.2)),
            ),
            GlassContainer(
              isDark: isDark,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.business_outlined,
                    title: 'Company Profile',
                    subtitle: 'Name, logo, contact, signature',
                    onTap: () => context.push('/settings/company'),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Preferences ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Text('PREFERENCES', style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.2)),
            ),
            GlassContainer(
              isDark: isDark,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  // Theme selector
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.accentBlueLight, borderRadius: BorderRadius.circular(10)),
                      child: Icon(
                        settings.themeMode == ThemeMode.dark ? Icons.dark_mode_rounded : settings.themeMode == ThemeMode.light ? Icons.light_mode_rounded : Icons.brightness_auto_rounded,
                        color: AppColors.accentBlue, size: 20,
                      ),
                    ),
                    title: Text('Theme', style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                    subtitle: Text(
                      settings.themeMode == ThemeMode.dark ? 'Dark' : settings.themeMode == ThemeMode.light ? 'Light' : 'System',
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                    trailing: _ThemeSegmentedButton(current: settings.themeMode, isDark: isDark),
                    onTap: null,
                  ),
                  const Divider(height: 1),
                  // Biometric toggle
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.accentBlueLight, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.fingerprint, color: AppColors.accentBlue, size: 20),
                    ),
                    title: Text('Biometric Login', style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                    subtitle: Text('Use fingerprint or face to unlock', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                    value: settings.biometricEnabled,
                    activeColor: AppColors.accentBlue,
                    onChanged: (val) => _toggleBiometric(context, ref, val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Logout ────────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, ref),
                icon: const Icon(Icons.logout_rounded, color: AppColors.coral),
                label: const Text('Log Out', style: TextStyle(color: AppColors.coral)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.coral),
                  backgroundColor: AppColors.coral.withOpacity(0.1),
                ),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  // ── Profile Bottom Sheet ───────────────────────────────────────────────────

  void _showProfileSheet(BuildContext context, WidgetRef ref, bool isDark) {
    final user = ref.read(authStateProvider).valueOrNull;
    final settings = ref.read(appSettingsProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProfileBottomSheet(
        user: user,
        settings: settings,
        isDark: isDark,
        onCurrencyTap: () {
          Navigator.pop(ctx);
          _showCurrencyPicker(context, ref, isDark);
        },
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, WidgetRef ref, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CurrencyPickerSheet(isDark: isDark, ref: ref),
    );
  }

  Future<void> _toggleBiometric(BuildContext context, WidgetRef ref, bool enable) async {
    if (enable) {
      try {
        final localAuth = LocalAuthentication();
        final canCheck = await localAuth.canCheckBiometrics;
        final isSupported = await localAuth.isDeviceSupported();
        if (!canCheck || !isSupported) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Biometric not available on this device')),
            );
          }
          return;
        }
        final authenticated = await localAuth.authenticate(
          localizedReason: 'Confirm your identity to enable biometric login',
          options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
        );
        if (authenticated) {
          await ref.read(appSettingsProvider.notifier).setBiometric(true);
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not enable biometric login')),
          );
        }
      }
    } else {
      await ref.read(appSettingsProvider.notifier).setBiometric(false);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(authStateProvider.notifier).logout();
    }
  }
}

// ── Profile Bottom Sheet Widget ────────────────────────────────────────────────

class _ProfileBottomSheet extends StatelessWidget {
  const _ProfileBottomSheet({
    required this.user,
    required this.settings,
    required this.isDark,
    required this.onCurrencyTap,
  });

  final dynamic user;
  final AppSettings settings;
  final bool isDark;
  final VoidCallback onCurrencyTap;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.navyMid : Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(gradient: AppColors.accentGradient, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  (user?.name.isNotEmpty == true) ? user!.name[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _InfoRow(icon: Icons.person_rounded, label: 'Name', value: user?.name ?? '—', isDark: isDark),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.email_rounded, label: 'Email', value: user?.email ?? '—', isDark: isDark),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: (user?.phone?.isNotEmpty == true) ? user!.phone : '—', isDark: isDark),
          const SizedBox(height: 20),
          // Currency row
          GestureDetector(
            onTap: onCurrencyTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.currency_exchange_rounded, color: AppColors.accentBlue, size: 20),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Currency', style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                      Text('${settings.currencySymbol}  ${settings.currency}', style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, required this.isDark});
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.accentBlue),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
            Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
          ],
        ),
      ],
    );
  }
}

// ── Currency Picker Sheet ──────────────────────────────────────────────────────

class _CurrencyPickerSheet extends StatelessWidget {
  const _CurrencyPickerSheet({required this.isDark, required this.ref});
  final bool isDark;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final settings = ref.read(appSettingsProvider);
    final bg = isDark ? AppColors.navyMid : Colors.white;
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('Select Currency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
          const SizedBox(height: 8),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: kCurrencies.length,
              itemBuilder: (context, i) {
                final c = kCurrencies[i];
                final isSelected = c['code'] == settings.currency;
                return ListTile(
                  leading: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accentBlue.withOpacity(0.15) : (isDark ? AppColors.navyCard : AppColors.lightCard),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(c['symbol']!, style: TextStyle(fontWeight: FontWeight.w700, color: isSelected ? AppColors.accentBlue : (isDark ? Colors.white : AppColors.textPrimaryLight))),
                    ),
                  ),
                  title: Text(c['name']!, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
                  subtitle: Text(c['code']!, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                  trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.accentBlue) : null,
                  onTap: () async {
                    await ref.read(appSettingsProvider.notifier).setCurrency(c['code']!, c['symbol']!);
                    if (context.mounted) Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Theme Segmented Button ─────────────────────────────────────────────────────

class _ThemeSegmentedButton extends ConsumerWidget {
  const _ThemeSegmentedButton({required this.current, required this.isDark});
  final ThemeMode current;
  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ThemeBtn(icon: Icons.light_mode_rounded, mode: ThemeMode.light, current: current, ref: ref),
        const SizedBox(width: 4),
        _ThemeBtn(icon: Icons.brightness_auto_rounded, mode: ThemeMode.system, current: current, ref: ref),
        const SizedBox(width: 4),
        _ThemeBtn(icon: Icons.dark_mode_rounded, mode: ThemeMode.dark, current: current, ref: ref),
      ],
    );
  }
}

class _ThemeBtn extends StatelessWidget {
  const _ThemeBtn({required this.icon, required this.mode, required this.current, required this.ref});
  final IconData icon;
  final ThemeMode mode;
  final ThemeMode current;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final isActive = current == mode;
    return GestureDetector(
      onTap: () => ref.read(appSettingsProvider.notifier).setThemeMode(mode),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accentBlue : AppColors.accentBlueLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: isActive ? Colors.white : AppColors.accentBlue),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.accentBlueLight, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.accentBlue, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.textPrimaryLight)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
      trailing: Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight),
      onTap: onTap,
    );
  }
}
