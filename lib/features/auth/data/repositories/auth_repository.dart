import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../models/user_model.dart';

/// Auth repository — handles user registration, login, and session management.
/// Passwords are hashed with SHA-256 + unique salt; stored securely.
/// All SQL queries use parameterized form to prevent injection.
class AuthRepository {
  AuthRepository({
    required FlutterSecureStorage secureStorage,
  }) : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;
  final _uuid = const Uuid();
  static const _sessionKey = 'session_user_id';
  static const _saltPrefix = 'salt_';

  // ─── Registration ─────────────────────────────────────────────────────────

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;

    // Check duplicate email
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw AuthException('An account with this email already exists.');
    }

    final userId = _uuid.v4();
    final salt = _uuid.v4().replaceAll('-', '');
    final hash = _hashPassword(password, salt);
    final now = DateTime.now().toIso8601String();

    final user = UserModel(
      id: userId,
      name: name.trim(),
      email: email.toLowerCase().trim(),
      phone: phone.trim(),
      passwordHash: hash,
      salt: salt,
      createdAt: now,
      updatedAt: now,
    );

    await db.insert('users', user.toMap());

    // Store salt in secure storage
    await _secureStorage.write(key: '$_saltPrefix$userId', value: salt);

    // Create default company profile & settings
    await _createDefaults(db, userId, now);

    return user;
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );

    if (results.isEmpty) {
      throw AuthException('No account found with this email.');
    }

    final user = UserModel.fromMap(results.first);
    final expectedHash = _hashPassword(password, user.salt);

    if (expectedHash != user.passwordHash) {
      throw AuthException('Incorrect password. Please try again.');
    }

    // Persist session
    await _secureStorage.write(key: _sessionKey, value: user.id);

    return user;
  }

  // ─── Session ──────────────────────────────────────────────────────────────

  Future<UserModel?> getSessionUser() async {
    final userId = await _secureStorage.read(key: _sessionKey);
    if (userId == null) return null;

    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    return results.isEmpty ? null : UserModel.fromMap(results.first);
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _sessionKey);
  }

  Future<bool> hasSession() async {
    final userId = await _secureStorage.read(key: _sessionKey);
    return userId != null;
  }

  // ─── Profile Update ──────────────────────────────────────────────────────

  Future<UserModel> updateProfile({
    required String userId,
    required String name,
    required String phone,
  }) async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'users',
      {'name': name.trim(), 'phone': phone.trim(), 'updated_at': now},
      where: 'id = ?',
      whereArgs: [userId],
    );
    final results = await db.query('users', where: 'id = ?', whereArgs: [userId], limit: 1);
    return UserModel.fromMap(results.first);
  }

  // ─── Password Update ─────────────────────────────────────────────────────

  Future<void> updatePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (results.isEmpty) throw AuthException('User not found.');
    final user = UserModel.fromMap(results.first);

    final currentHash = _hashPassword(currentPassword, user.salt);
    if (currentHash != user.passwordHash) {
      throw AuthException('Current password is incorrect.');
    }

    final newSalt = _uuid.v4().replaceAll('-', '');
    final newHash = _hashPassword(newPassword, newSalt);
    final now = DateTime.now().toIso8601String();

    await db.update(
      'users',
      {'password_hash': newHash, 'salt': newSalt, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [userId],
    );

    await _secureStorage.write(key: '$_saltPrefix$userId', value: newSalt);
  }

  // ─── Account Deletion ────────────────────────────────────────────────────

  Future<void> deleteAccount(String userId) async {
    await DatabaseHelper.instance.deleteAllUserData(userId);
    await _secureStorage.delete(key: _sessionKey);
    await _secureStorage.delete(key: '$_saltPrefix$userId');
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  Future<void> _createDefaults(dynamic db, String userId, String now) async {
    final profileId = _uuid.v4();
    await db.insert('company_profile', {
      'id': profileId,
      'user_id': userId,
      'currency': 'USD',
      'currency_symbol': '\$',
      'invoice_prefix': 'INV',
      'invoice_padding': 4,
      'next_invoice_number': 1,
      'default_tax_rate': 0.0,
      'default_tax_name': 'Tax',
      'created_at': now,
      'updated_at': now,
    });

    // Default settings
    final defaultSettings = {
      'theme': 'dark',
      'language': 'en',
      'notifications_enabled': 'true',
      'biometric_enabled': 'false',
      'inactivity_timeout': '300',
      'app_lock_enabled': 'false',
    };

    for (final entry in defaultSettings.entries) {
      await db.insert('settings', {
        'id': _uuid.v4(),
        'user_id': userId,
        'key': entry.key,
        'value': entry.value,
      });
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
