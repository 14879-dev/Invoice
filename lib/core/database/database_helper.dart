import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Central SQLite database manager for InvoiceFlow.
/// Uses parameterized queries exclusively — no string concatenation.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static const int _version = 1;
  static const String _dbName = 'invoiceflow.db';

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _version,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.transaction((txn) async {
      // ── Users ────────────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          phone TEXT,
          password_hash TEXT NOT NULL,
          salt TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      // ── Company Profile ──────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE company_profile (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          business_name TEXT,
          owner_name TEXT,
          logo_path TEXT,
          address TEXT,
          phone TEXT,
          email TEXT,
          website TEXT,
          tax_number TEXT,
          currency TEXT DEFAULT 'USD',
          currency_symbol TEXT DEFAULT '\$',
          signature_path TEXT,
          terms_conditions TEXT,
          invoice_prefix TEXT DEFAULT 'INV',
          invoice_padding INTEGER DEFAULT 4,
          next_invoice_number INTEGER DEFAULT 1,
          default_tax_rate REAL DEFAULT 0.0,
          default_tax_name TEXT DEFAULT 'Tax',
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
      ''');

      // ── Customers ─────────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE customers (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          name TEXT NOT NULL,
          company TEXT,
          phone TEXT,
          email TEXT,
          address TEXT,
          tax_number TEXT,
          notes TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
      ''');

      // ── Products/Services ─────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE products (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          name TEXT NOT NULL,
          sku TEXT,
          description TEXT,
          unit_price REAL NOT NULL DEFAULT 0.0,
          tax_rate REAL DEFAULT 0.0,
          category TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
      ''');

      // ── Invoices ──────────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE invoices (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          customer_id TEXT,
          invoice_number TEXT NOT NULL,
          document_type TEXT NOT NULL DEFAULT 'invoice',
          status TEXT NOT NULL DEFAULT 'draft',
          issue_date TEXT NOT NULL,
          due_date TEXT,
          subtotal REAL NOT NULL DEFAULT 0.0,
          discount_type TEXT DEFAULT 'percentage',
          discount_value REAL DEFAULT 0.0,
          tax_total REAL DEFAULT 0.0,
          shipping REAL DEFAULT 0.0,
          grand_total REAL NOT NULL DEFAULT 0.0,
          notes TEXT,
          terms TEXT,
          currency TEXT DEFAULT 'USD',
          currency_symbol TEXT DEFAULT '\$',
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
          FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
        )
      ''');

      // ── Invoice Items ─────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE invoice_items (
          id TEXT PRIMARY KEY,
          invoice_id TEXT NOT NULL,
          product_id TEXT,
          name TEXT NOT NULL,
          description TEXT,
          quantity REAL NOT NULL DEFAULT 1.0,
          unit_price REAL NOT NULL DEFAULT 0.0,
          discount_type TEXT DEFAULT 'percentage',
          discount_value REAL DEFAULT 0.0,
          tax_rate REAL DEFAULT 0.0,
          line_total REAL NOT NULL DEFAULT 0.0,
          sort_order INTEGER DEFAULT 0,
          FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
        )
      ''');

      // ── Payments ──────────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE payments (
          id TEXT PRIMARY KEY,
          invoice_id TEXT NOT NULL,
          amount REAL NOT NULL,
          payment_date TEXT NOT NULL,
          method TEXT DEFAULT 'cash',
          notes TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
        )
      ''');

      // ── Settings ──────────────────────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE settings (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          key TEXT NOT NULL,
          value TEXT,
          UNIQUE(user_id, key),
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
      ''');

      // ── Indexes for performance ──────────────────────────────────────────
      await txn.execute('CREATE INDEX idx_invoices_user ON invoices(user_id)');
      await txn.execute('CREATE INDEX idx_invoices_customer ON invoices(customer_id)');
      await txn.execute('CREATE INDEX idx_invoices_status ON invoices(status)');
      await txn.execute('CREATE INDEX idx_invoices_date ON invoices(issue_date)');
      await txn.execute('CREATE INDEX idx_customers_user ON customers(user_id)');
      await txn.execute('CREATE INDEX idx_products_user ON products(user_id)');
      await txn.execute('CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoice_id)');
      await txn.execute('CREATE INDEX idx_payments_invoice ON payments(invoice_id)');
      await txn.execute('CREATE INDEX idx_settings_user ON settings(user_id)');
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migration logic goes here
  }

  /// Wipe all data for a user (account deletion flow).
  Future<void> deleteAllUserData(String userId) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
