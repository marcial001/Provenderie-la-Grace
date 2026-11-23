import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../models/audit_entry.dart';
import '../models/cash_shift.dart';
import '../models/operator_profile.dart';
import '../models/product.dart';
import '../models/sale_record.dart';

/// Database service providing offline-first local SQLite persistence.
///
/// Schema matches PostgreSQL / Supabase for seamless upcoming backend migration.
/// Handles seeding, migrations, and automatic in-memory fallback for test environments.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;
  bool _useInMemoryFallback = false;

  // In-memory cache fallback used when native SQLite bindings are unavailable (e.g. unit tests)
  final List<Product> _fallbackProducts = <Product>[];
  final List<AuditEntry> _fallbackAuditLogs = <AuditEntry>[];
  final List<SaleRecord> _fallbackSales = <SaleRecord>[];
  final List<CashShift> _fallbackShifts = <CashShift>[];
  final List<AppUser> _fallbackUsers = <AppUser>[];
  final Map<String, String> _fallbackSettings = <String, String>{};
  OperatorProfile? _fallbackProfile;

  /// Returns the active SQLite database instance, opening it if not already opened.
  Future<Database?> get database async {
    if (_useInMemoryFallback) return null;
    if (_db != null && _db!.isOpen) return _db;

    try {
      final String dbPath = await getDatabasesPath();
      final String path = p.join(dbPath, 'provenderie_la_grace.db');

      _db = await openDatabase(
        path,
        version: 7,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
      return _db;
    } catch (e) {
      debugPrint('SQLite openDatabase failed: $e. Using in-memory fallback.');
      _useInMemoryFallback = true;
      _seedFallbackData();
      return null;
    }
  }

  /// Configures the database to run in-memory for testing.
  @visibleForTesting
  void enableInMemoryFallbackForTesting() {
    _useInMemoryFallback = true;
    _seedFallbackData();
  }

  void _seedFallbackData() {
    if (_fallbackProducts.isEmpty) {
      _fallbackProducts.addAll(MockData.products);
    }
    _fallbackProfile ??= MockData.operator.copyWith(salesTodayXaf: 0);
    if (_fallbackUsers.isEmpty) {
      final DateTime now = DateTime.now();
      _fallbackUsers.addAll(<AppUser>[
        AppUser(
          id: 'usr-admin-1',
          name: 'M.c',
          role: 'Manager',
          phone: '+237 670 000 001',
          pin: '1234',
          isActive: true,
          avatarIndex: 0,
          createdAt: now,
        ),
        AppUser(
          id: 'usr-cashier-1',
          name: 'Caissier 1',
          role: 'Cashier',
          phone: '+237 670 000 002',
          pin: '0000',
          isActive: true,
          avatarIndex: 1,
          createdAt: now,
        ),
      ]);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Purge legacy mock logs and products so Supabase live data takes over seamlessly
      await db.delete('audit_logs');
      await db.delete('products');
      await db.update(
        'operator_profile',
        <String, dynamic>{'sales_today_xaf': 0},
      );
    }
    if (oldVersion < 3) {
      // Re-seed products table with the 9 official products
      await db.delete('products');
      for (final Product p in MockData.products) {
        await db.insert(
          'products',
          p.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS app_users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          role TEXT NOT NULL,
          phone TEXT NOT NULL,
          pin TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          avatar_index INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');
      final List<Map<String, dynamic>> existing = await db.query('app_users');
      if (existing.isEmpty) {
        final DateTime now = DateTime.now();
        await db.insert(
          'app_users',
          AppUser(
            id: 'usr-admin-1',
            name: 'M.c',
            role: 'Manager',
            phone: '+237 670 000 001',
            pin: '1234',
            isActive: true,
            avatarIndex: 0,
            createdAt: now,
          ).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await db.insert(
          'app_users',
          AppUser(
            id: 'usr-cashier-1',
            name: 'Caissier 1',
            role: 'Cashier',
            phone: '+237 670 000 002',
            pin: '0000',
            isActive: true,
            avatarIndex: 1,
            createdAt: now,
          ).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
    if (oldVersion < 7) {
      // Re-link all products to bundled compressed local assets
      for (final Product p in MockData.products) {
        await db.update(
          'products',
          <String, dynamic>{'image_url': p.imageUrl},
          where: 'id = ?',
          whereArgs: <dynamic>[p.id],
        );
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Products table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        stock_kg REAL NOT NULL,
        min_threshold_kg REAL NOT NULL,
        price_per_kg_xaf INTEGER NOT NULL,
        bag_size_kg INTEGER NOT NULL,
        code TEXT NOT NULL,
        image_url TEXT NOT NULL,
        description TEXT,
        composition TEXT,
        instructions TEXT
      )
    ''');

    // 2. Sales table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id TEXT PRIMARY KEY,
        receipt_number TEXT NOT NULL,
        cashier_name TEXT NOT NULL,
        total_amount_xaf INTEGER NOT NULL,
        cash_tendered_xaf INTEGER NOT NULL,
        change_given_xaf INTEGER NOT NULL,
        total_kg REAL NOT NULL,
        items_count INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // 3. Sale Items table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id TEXT PRIMARY KEY,
        sale_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        quantity_kg REAL NOT NULL,
        unit_price_xaf INTEGER NOT NULL,
        line_total_xaf INTEGER NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales (id) ON DELETE CASCADE
      )
    ''');

    // 4. Audit Log table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS audit_logs (
        id TEXT PRIMARY KEY,
        timestamp TEXT NOT NULL,
        user_name TEXT NOT NULL,
        action TEXT NOT NULL,
        type TEXT NOT NULL,
        total_xaf INTEGER,
        quantity_kg REAL
      )
    ''');

    // 5. Cash Shifts table (Z-reports & Cash reconciliation)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cash_shifts (
        id TEXT PRIMARY KEY,
        shift_number TEXT NOT NULL,
        cashier_name TEXT NOT NULL,
        opened_at TEXT NOT NULL,
        closed_at TEXT,
        opening_float_xaf INTEGER NOT NULL,
        total_sales_count INTEGER NOT NULL,
        total_sales_xaf INTEGER NOT NULL,
        expected_cash_xaf INTEGER NOT NULL,
        counted_cash_xaf INTEGER NOT NULL,
        discrepancy_xaf INTEGER NOT NULL,
        notes TEXT,
        is_closed INTEGER NOT NULL
      )
    ''');

    // 6. Operator Profile table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS operator_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT NOT NULL,
        avatar_index INTEGER NOT NULL,
        is_online INTEGER NOT NULL,
        sales_today_xaf INTEGER NOT NULL
      )
    ''');

    // Seed initial data
    for (final Product p in MockData.products) {
      await db.insert(
        'products',
        p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // 7. App Settings table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.insert(
      'operator_profile',
      <String, dynamic>{
        'id': 1,
        ...MockData.operator.copyWith(salesTodayXaf: 0).toMap(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // 8. App Users table (Manager/Cashier CRUD)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT NOT NULL,
        pin TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        avatar_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    final DateTime now = DateTime.now();
    await db.insert(
      'app_users',
      AppUser(
        id: 'usr-admin-1',
        name: 'M.c',
        role: 'Manager',
        phone: '+237 670 000 001',
        pin: '1234',
        isActive: true,
        avatarIndex: 0,
        createdAt: now,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.insert(
      'app_users',
      AppUser(
        id: 'usr-cashier-1',
        name: 'Caissier 1',
        role: 'Cashier',
        phone: '+237 670 000 002',
        pin: '0000',
        isActive: true,
        avatarIndex: 1,
        createdAt: now,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // Settings & Preferences Persistence
  // ---------------------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final Database? db = await database;
    if (db == null) {
      return _fallbackSettings[key];
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: <dynamic>[key],
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackSettings[key] = value;
      return;
    }
    await db.insert(
      'app_settings',
      <String, dynamic>{'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // Products Persistence
  // ---------------------------------------------------------------------------

  Future<List<Product>> loadProducts() async {
    final Database? db = await database;
    if (db == null) {
      return List<Product>.of(_fallbackProducts);
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'products',
      orderBy: 'name ASC',
    );

    if (rows.isEmpty) {
      // Seed if empty
      for (final Product p in MockData.products) {
        await db.insert('products', p.toMap());
      }
      return List<Product>.of(MockData.products);
    }

    return rows.map(Product.fromMap).toList();
  }

  Future<void> saveProduct(Product product) async {
    final Database? db = await database;
    if (db == null) {
      final int idx =
          _fallbackProducts.indexWhere((Product p) => p.id == product.id);
      if (idx >= 0) {
        _fallbackProducts[idx] = product;
      } else {
        _fallbackProducts.add(product);
      }
      return;
    }

    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProductStock(String productId, double newStockKg) async {
    final Database? db = await database;
    if (db == null) {
      final int idx =
          _fallbackProducts.indexWhere((Product p) => p.id == productId);
      if (idx >= 0) {
        _fallbackProducts[idx] =
            _fallbackProducts[idx].copyWith(stockKg: newStockKg);
      }
      return;
    }

    await db.update(
      'products',
      <String, dynamic>{'stock_kg': newStockKg},
      where: 'id = ?',
      whereArgs: <dynamic>[productId],
    );
  }

  // ---------------------------------------------------------------------------
  // Sales & Receipts Persistence
  // ---------------------------------------------------------------------------

  Future<void> recordSale(SaleRecord sale) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackSales.insert(0, sale);
      return;
    }

    await db.transaction((Transaction txn) async {
      await txn.insert(
        'sales',
        sale.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final SaleItemRecord item in sale.items) {
        await txn.insert(
          'sale_items',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<SaleRecord>> loadSales() async {
    final Database? db = await database;
    if (db == null) {
      return List<SaleRecord>.of(_fallbackSales);
    }

    final List<Map<String, dynamic>> saleRows = await db.query(
      'sales',
      orderBy: 'created_at DESC',
    );

    final List<SaleRecord> sales = <SaleRecord>[];
    for (final Map<String, dynamic> row in saleRows) {
      final String saleId = row['id'] as String;
      final List<Map<String, dynamic>> itemRows = await db.query(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: <dynamic>[saleId],
      );
      final List<SaleItemRecord> items =
          itemRows.map(SaleItemRecord.fromMap).toList();
      sales.add(SaleRecord.fromMap(row, items));
    }

    return sales;
  }

  /// Replaces local sales cache with cloud sales fetched from Supabase.
  Future<void> replaceSales(List<SaleRecord> sales) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackSales
        ..clear()
        ..addAll(sales);
      return;
    }

    await db.transaction((Transaction txn) async {
      await txn.delete('sale_items');
      await txn.delete('sales');
      for (final SaleRecord sale in sales) {
        await txn.insert(
          'sales',
          sale.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        for (final SaleItemRecord item in sale.items) {
          await txn.insert(
            'sale_items',
            item.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Audit Logs Persistence
  // ---------------------------------------------------------------------------

  Future<List<AuditEntry>> loadAuditLogs() async {
    final Database? db = await database;
    if (db == null) {
      return List<AuditEntry>.of(_fallbackAuditLogs);
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'audit_logs',
      orderBy: 'timestamp DESC',
    );

    if (rows.isEmpty) {
      for (final AuditEntry a in MockData.auditLog) {
        await db.insert('audit_logs', a.toMap());
      }
      return List<AuditEntry>.of(MockData.auditLog);
    }

    return rows.map(AuditEntry.fromMap).toList();
  }

  Future<void> insertAuditLog(AuditEntry entry) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackAuditLogs.insert(0, entry);
      return;
    }

    await db.insert(
      'audit_logs',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // Cash Shifts Persistence (Milestone 3: Daily Reconciliation & Z-Reports)
  // ---------------------------------------------------------------------------

  Future<List<CashShift>> loadCashShifts() async {
    final Database? db = await database;
    if (db == null) {
      return List<CashShift>.of(_fallbackShifts);
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'cash_shifts',
      orderBy: 'opened_at DESC',
    );

    return rows.map(CashShift.fromMap).toList();
  }

  Future<void> insertCashShift(CashShift shift) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackShifts.insert(0, shift);
      return;
    }

    await db.insert(
      'cash_shifts',
      shift.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // Operator Profile Persistence
  // ---------------------------------------------------------------------------

  Future<OperatorProfile> loadOperatorProfile() async {
    final Database? db = await database;
    if (db == null) {
      return _fallbackProfile ?? MockData.operator;
    }

    final List<Map<String, dynamic>> rows = await db.query(
      'operator_profile',
      where: 'id = 1',
    );

    if (rows.isEmpty) {
      await db.insert(
        'operator_profile',
        <String, dynamic>{
          'id': 1,
          ...MockData.operator.toMap(),
        },
      );
      return MockData.operator;
    }

    return OperatorProfile.fromMap(rows.first);
  }

  Future<void> saveOperatorProfile(OperatorProfile profile) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackProfile = profile;
      return;
    }

    await db.insert(
      'operator_profile',
      <String, dynamic>{
        'id': 1,
        ...profile.toMap(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Replaces local products cache with latest cloud catalog.
  Future<void> replaceProducts(List<Product> products) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackProducts
        ..clear()
        ..addAll(products);
      return;
    }
    await db.transaction((Transaction txn) async {
      await txn.delete('products');
      for (final Product p in products) {
        await txn.insert('products', p.toMap());
      }
    });
  }

  /// Replaces local audit logs cache with latest cloud logs.
  Future<void> replaceAuditLogs(List<AuditEntry> logs) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackAuditLogs
        ..clear()
        ..addAll(logs);
      return;
    }
    await db.transaction((Transaction txn) async {
      await txn.delete('audit_logs');
      for (final AuditEntry l in logs) {
        await txn.insert('audit_logs', l.toMap());
      }
    });
  }

  // ---------------------------------------------------------------------------
  // App Users Persistence (Manager/Cashier CRUD)
  // ---------------------------------------------------------------------------

  Future<List<AppUser>> loadUsers() async {
    final Database? db = await database;
    if (db == null) {
      return List<AppUser>.of(_fallbackUsers);
    }
    final List<Map<String, dynamic>> rows = await db.query(
      'app_users',
      orderBy: 'created_at ASC',
    );
    if (rows.isEmpty) {
      _seedFallbackData();
      for (final AppUser u in _fallbackUsers) {
        await db.insert('app_users', u.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
      return List<AppUser>.of(_fallbackUsers);
    }
    return rows.map((Map<String, dynamic> m) => AppUser.fromMap(m)).toList();
  }

  Future<void> saveUser(AppUser user) async {
    final Database? db = await database;
    if (db == null) {
      final int idx = _fallbackUsers.indexWhere((AppUser u) => u.id == user.id);
      if (idx >= 0) {
        _fallbackUsers[idx] = user;
      } else {
        _fallbackUsers.add(user);
      }
      return;
    }
    await db.insert(
      'app_users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteUser(String userId) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackUsers.removeWhere((AppUser u) => u.id == userId);
      return;
    }
    await db.delete(
      'app_users',
      where: 'id = ?',
      whereArgs: <dynamic>[userId],
    );
  }

  /// Replaces local users cache with latest cloud users from Supabase.
  Future<void> replaceUsers(List<AppUser> users) async {
    final Database? db = await database;
    if (db == null) {
      _fallbackUsers
        ..clear()
        ..addAll(users);
      return;
    }
    await db.transaction((Transaction txn) async {
      await txn.delete('app_users');
      for (final AppUser u in users) {
        await txn.insert('app_users', u.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
