import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

// ─── Providers ────────────────────────────────────────────────────────────────

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(secureStorage: ref.watch(secureStorageProvider));
});

final localAuthProvider = Provider<LocalAuthentication>((ref) {
  return LocalAuthentication();
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(
    repository: ref.watch(authRepositoryProvider),
    localAuth: ref.watch(localAuthProvider),
  );
});

// ─── Auth Notifier ────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  AuthNotifier({
    required AuthRepository repository,
    required LocalAuthentication localAuth,
  })  : _repository = repository,
        _localAuth = localAuth,
        super(const AsyncValue.loading()) {
    _checkSession();
  }

  final AuthRepository _repository;
  final LocalAuthentication _localAuth;

  UserModel? get currentUser => state.valueOrNull;

  // ─── Session Check ─────────────────────────────────────────────────────

  Future<void> _checkSession() async {
    try {
      final user = await _repository.getSessionUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // ─── Register ──────────────────────────────────────────────────────────

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // ─── Login ─────────────────────────────────────────────────────────────

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.login(email: email, password: password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // ─── Biometric Login ───────────────────────────────────────────────────

  Future<bool> loginWithBiometric() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!isAvailable || !isDeviceSupported) return false;

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Use biometric to sign in to InvoiceFlow',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        final user = await _repository.getSessionUser();
        if (user != null) {
          state = AsyncValue.data(user);
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> canUseBiometric() async {
    try {
      final available = await _localAuth.canCheckBiometrics;
      final supported = await _localAuth.isDeviceSupported();
      final hasSavedSession = await _repository.hasSession();
      return available && supported && hasSavedSession;
    } catch (_) {
      return false;
    }
  }

  // ─── Logout ────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }

  // ─── Update Profile ────────────────────────────────────────────────────

  Future<void> updateProfile({required String name, required String phone}) async {
    final user = currentUser;
    if (user == null) throw Exception('Not logged in');
    final updated = await _repository.updateProfile(userId: user.id, name: name, phone: phone);
    state = AsyncValue.data(updated);
  }

  // ─── Update Password ───────────────────────────────────────────────────

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Not logged in');
    await _repository.updatePassword(
      userId: user.id,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  // ─── Delete Account ────────────────────────────────────────────────────

  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) return;
    await _repository.deleteAccount(user.id);
    state = const AsyncValue.data(null);
  }
}
