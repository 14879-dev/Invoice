import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/customers/presentation/screens/add_edit_customer_screen.dart';
import '../../features/customers/presentation/screens/customer_detail_screen.dart';
import '../../features/customers/presentation/screens/customers_list_screen.dart';
import '../../features/invoices/presentation/screens/create_invoice_screen.dart';
import '../../features/invoices/presentation/screens/invoice_detail_screen.dart';
import '../../features/invoices/presentation/screens/invoices_list_screen.dart';
import '../../features/products/presentation/screens/add_edit_product_screen.dart';
import '../../features/products/presentation/screens/products_list_screen.dart';
import '../../features/company/presentation/screens/company_profile_screen.dart';
import '../../features/invoices/presentation/screens/pdf_preview_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../theme/app_colors.dart';

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this.ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    debugLogDiagnostics: false,
    redirect: (context, state) async {
      final authState = ref.read(authStateProvider);
      final location = state.matchedLocation;

      final prefs = await SharedPreferences.getInstance();
      final onboardingDone = prefs.getBool('onboarding_done') ?? false;

      if (!onboardingDone && location != '/onboarding') return '/onboarding';

      final isLoading = authState.isLoading;
      final isLoggedIn = authState.valueOrNull != null;

      if (isLoading) {
        if (_isAuthOnlyRoute(location)) return null;
        return '/splash';
      }

      if (location == '/splash') {
        return isLoggedIn ? '/home' : '/login';
      }

      if (!isLoggedIn && !_isPublicRoute(location)) return '/login';
      if (isLoggedIn && _isAuthOnlyRoute(location)) return '/home';

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const _SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, __) => _fadePage(const DashboardScreen()),
          ),
          GoRoute(
            path: '/invoices',
            pageBuilder: (_, __) => _fadePage(const InvoicesListScreen()),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const CreateInvoiceScreen()),
              GoRoute(
                path: ':id',
                builder: (_, s) => InvoiceDetailScreen(invoiceId: s.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, s) => CreateInvoiceScreen(invoiceId: s.pathParameters['id']),
                  ),
                  GoRoute(
                    path: 'pdf',
                    builder: (_, s) => PdfPreviewScreen(invoiceId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/customers',
            pageBuilder: (_, __) => _fadePage(const CustomersListScreen()),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const AddEditCustomerScreen()),
              GoRoute(
                path: ':id',
                builder: (_, s) => CustomerDetailScreen(customerId: s.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, s) => AddEditCustomerScreen(customerId: s.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/products',
            pageBuilder: (_, __) => _fadePage(const ProductsListScreen()),
            routes: [
              GoRoute(path: 'new', builder: (_, __) => const AddEditProductScreen()),
              GoRoute(
                path: ':id/edit',
                builder: (_, s) => AddEditProductScreen(productId: s.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (_, __) => _fadePage(const ReportsScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (_, __) => _fadePage(const SettingsScreen()),
            routes: [
              GoRoute(path: 'company', builder: (_, __) => const CompanyProfileScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});

bool _isPublicRoute(String loc) =>
    loc == '/login' || loc == '/register' || loc == '/forgot-password' ||
    loc == '/onboarding' || loc == '/splash';

bool _isAuthOnlyRoute(String loc) =>
    loc == '/login' || loc == '/register' || loc == '/forgot-password';

CustomTransitionPage<void> _fadePage(Widget child) {
  return CustomTransitionPage(
    child: child,
    transitionsBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
    transitionDuration: const Duration(milliseconds: 220),
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.navyGradient),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AppLogo(),
              SizedBox(height: 24),
              SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(color: AppColors.accentBlue, strokeWidth: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72, height: 72,
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.accentBlue.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 36),
    );
  }
}
