import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── App Settings State ───────────────────────────────────────────────────────

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.biometricEnabled = false,
    this.currency = 'USD',
    this.currencySymbol = '\$',
  });

  final ThemeMode themeMode;
  final bool biometricEnabled;
  final String currency;
  final String currencySymbol;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? biometricEnabled,
    String? currency,
    String? currencySymbol,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier();
});

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  static const _keyTheme = 'app_theme_mode';
  static const _keyBiometric = 'biometric_enabled';
  static const _keyCurrency = 'app_currency';
  static const _keyCurrencySymbol = 'app_currency_symbol';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_keyTheme) ?? 'system';
    final biometric = prefs.getBool(_keyBiometric) ?? false;
    final currency = prefs.getString(_keyCurrency) ?? 'USD';
    final symbol = prefs.getString(_keyCurrencySymbol) ?? '\$';

    state = AppSettings(
      themeMode: _parseTheme(themeStr),
      biometricEnabled: biometric,
      currency: currency,
      currencySymbol: symbol,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, _themeToString(mode));
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setBiometric(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometric, value);
    state = state.copyWith(biometricEnabled: value);
  }

  Future<void> setCurrency(String currency, String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrency, currency);
    await prefs.setString(_keyCurrencySymbol, symbol);
    state = state.copyWith(currency: currency, currencySymbol: symbol);
  }

  static ThemeMode _parseTheme(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeToString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }
}

// Currency options list
const List<Map<String, String>> kCurrencies = [
  {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
  {'code': 'PKR', 'symbol': '₨', 'name': 'Pakistani Rupee'},
  {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
  {'code': 'GBP', 'symbol': '£', 'name': 'British Pound'},
  {'code': 'AED', 'symbol': 'AED', 'name': 'UAE Dirham'},
  {'code': 'SAR', 'symbol': 'SR', 'name': 'Saudi Riyal'},
  {'code': 'INR', 'symbol': '₹', 'name': 'Indian Rupee'},
  {'code': 'CAD', 'symbol': 'CA\$', 'name': 'Canadian Dollar'},
  {'code': 'AUD', 'symbol': 'A\$', 'name': 'Australian Dollar'},
  {'code': 'JPY', 'symbol': '¥', 'name': 'Japanese Yen'},
  {'code': 'CNY', 'symbol': '¥', 'name': 'Chinese Yuan'},
  {'code': 'TRY', 'symbol': '₺', 'name': 'Turkish Lira'},
];
