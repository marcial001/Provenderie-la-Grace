import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';
import '../models/audit_entry.dart';
import '../models/cash_shift.dart';
import '../models/product.dart';
import '../models/sale_record.dart';

/// Service interfacing the Flutter application with the Supabase Cloud backend.
///
/// Provides CRUD operations, data synchronization, and Realtime event subscriptions
/// for products, sales, audit trails, and cash register shifts.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  static const String supabaseUrl = 'https://wpsuqsmbqwcpcfhsprjl.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_PBt0AW_rg8MAh9jLp1lVXA_eiAuXQ4F';

  bool _isInitialized = false;

  /// True if the Supabase client was successfully initialized.
  bool get isInitialized => _isInitialized;

  /// Underlying Supabase client.
  SupabaseClient? get client =>
      _isInitialized ? Supabase.instance.client : null;

  /// Initializes Supabase connection safely.
  /// Does not throw if network is absent or during unit testing.
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
      instance._isInitialized = true;
      debugPrint('Supabase successfully initialized.');
    } catch (e) {
      debugPrint('Supabase.initialize caught: $e. Operating in offline/local mode.');
      instance._isInitialized = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Products
  // ---------------------------------------------------------------------------

  /// Fetches products from Supabase `products` table.
  Future<List<Product>> fetchProducts() async {
    if (!_isInitialized) return <Product>[];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('products')
          .select()
          .not('description', 'like', '%[ARCHIVED%')
          .order('name');
      return response
          .map((dynamic item) => Product.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchProducts error: $e');
      return <Product>[];
    }
  }

  /// Updates product stock in the Supabase cloud table.
  Future<void> updateProductStock(String productId, double newStockKg) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client
          .from('products')
          .update(<String, dynamic>{
            'stock_kg': newStockKg,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', productId);
    } catch (e) {
      debugPrint('Supabase updateProductStock error: $e');
    }
  }

  /// Inserts a new product into the Supabase catalog.
  Future<void> insertProduct(Product product) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client.from('products').upsert(product.toMap());
    } catch (e) {
      debugPrint('Supabase insertProduct error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Sales & Sale Items
  // ---------------------------------------------------------------------------

  /// Records a completed sale and its line items to Supabase.
  Future<void> recordSale(SaleRecord sale, List<SaleItemRecord> items) async {
    if (!_isInitialized) return;
    try {
      // 1. Insert parent sale record
      await Supabase.instance.client.from('sales').insert(sale.toMap());

      // 2. Insert child sale items
      if (items.isNotEmpty) {
        final List<Map<String, dynamic>> itemsPayload =
            items.map((SaleItemRecord i) => i.toMap()).toList();
        await Supabase.instance.client.from('sale_items').insert(itemsPayload);
      }
    } catch (e) {
      debugPrint('Supabase recordSale error: $e');
    }
  }

  /// Fetches sales from Supabase `sales` table.
  Future<List<SaleRecord>> fetchSales() async {
    if (!_isInitialized) return <SaleRecord>[];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('sales')
          .select()
          .order('created_at', ascending: false);
      return response
          .map((dynamic item) => SaleRecord.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchSales error: $e');
      return <SaleRecord>[];
    }
  }

  // ---------------------------------------------------------------------------
  // Cash Shifts (Rapports Z)
  // ---------------------------------------------------------------------------

  /// Archives a cashier cash shift closure (Rapport Z) into Supabase.
  Future<void> insertCashShift(CashShift shift) async {
    if (!_isInitialized) return;
    try {
      final Map<String, dynamic> map = shift.toMap();
      // Ensure boolean is stored as native bool for PostgreSQL
      map['is_closed'] = shift.isClosed;
      await Supabase.instance.client.from('cash_shifts').insert(map);
    } catch (e) {
      debugPrint('Supabase insertCashShift error: $e');
    }
  }

  /// Fetches historical cash shifts from Supabase.
  Future<List<CashShift>> fetchCashShifts() async {
    if (!_isInitialized) return <CashShift>[];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('cash_shifts')
          .select()
          .order('closed_at', ascending: false);
      return response
          .map((dynamic item) => CashShift.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchCashShifts error: $e');
      return <CashShift>[];
    }
  }

  // ---------------------------------------------------------------------------
  // Audit Logs
  // ---------------------------------------------------------------------------

  /// Writes an operation record to the Supabase audit trail.
  Future<void> insertAuditLog(AuditEntry entry) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client.from('audit_logs').insert(entry.toMap());
    } catch (e) {
      debugPrint('Supabase insertAuditLog error: $e');
    }
  }

  /// Fetches recent audit logs from Supabase.
  Future<List<AuditEntry>> fetchAuditLogs() async {
    if (!_isInitialized) return <AuditEntry>[];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('audit_logs')
          .select()
          .order('timestamp', ascending: false)
          .limit(50);
      return response
          .map((dynamic item) => AuditEntry.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchAuditLogs error: $e');
      return <AuditEntry>[];
    }
  }

  // ---------------------------------------------------------------------------
  // Realtime Subscriptions
  // ---------------------------------------------------------------------------

  /// Subscribes to realtime updates on products so multiple terminals stay in sync.
  RealtimeChannel? subscribeToProductChanges({
    required void Function(Map<String, dynamic> payload) onProductChanged,
  }) {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client
          .channel('public:products')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'products',
            callback: (PostgresChangePayload payload) {
              onProductChanged(payload.newRecord);
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('Supabase subscribeToProductChanges error: $e');
      return null;
    }
  }

  /// Subscribes to realtime updates on sales.
  RealtimeChannel? subscribeToSaleChanges({
    required void Function(Map<String, dynamic> payload) onSaleAdded,
  }) {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client
          .channel('public:sales')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'sales',
            callback: (PostgresChangePayload payload) {
              onSaleAdded(payload.newRecord);
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('Supabase subscribeToSaleChanges error: $e');
      return null;
    }
  }

  /// Subscribes to realtime updates on audit logs.
  RealtimeChannel? subscribeToAuditLogChanges({
    required void Function(Map<String, dynamic> payload) onLogAdded,
  }) {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client
          .channel('public:audit_logs')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'audit_logs',
            callback: (PostgresChangePayload payload) {
              onLogAdded(payload.newRecord);
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('Supabase subscribeToAuditLogChanges error: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // App Users (Managers & Cashiers)
  // ---------------------------------------------------------------------------

  /// Fetches application operators from the Supabase `app_users` cloud table.
  Future<List<AppUser>> fetchUsers() async {
    if (!_isInitialized) return <AppUser>[];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('app_users')
          .select()
          .order('created_at', ascending: true);
      return response
          .map((dynamic item) => AppUser.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Supabase fetchUsers error: $e');
      return <AppUser>[];
    }
  }

  /// Inserts or updates an operator record in the cloud `app_users` table.
  Future<void> upsertUser(AppUser user) async {
    if (!_isInitialized) return;
    try {
      final Map<String, dynamic> payload = user.toMap();
      // Ensure boolean is true/false for PostgreSQL
      payload['is_active'] = user.isActive;
      await Supabase.instance.client.from('app_users').upsert(payload);
    } catch (e) {
      debugPrint('Supabase upsertUser error: $e');
    }
  }

  /// Deletes an operator record from the cloud `app_users` table.
  Future<void> deleteUser(String userId) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client
          .from('app_users')
          .delete()
          .eq('id', userId);
    } catch (e) {
      debugPrint('Supabase deleteUser error: $e');
    }
  }

  /// Subscribes to realtime updates on operators (app_users).
  RealtimeChannel? subscribeToUserChanges({
    required void Function(Map<String, dynamic> payload) onUserChanged,
    required void Function(String userId) onUserDeleted,
  }) {
    if (!_isInitialized) return null;
    try {
      return Supabase.instance.client
          .channel('public:app_users')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'app_users',
            callback: (PostgresChangePayload payload) {
              if (payload.eventType == PostgresChangeEvent.delete) {
                final dynamic oldId = payload.oldRecord['id'];
                if (oldId is String) {
                  onUserDeleted(oldId);
                }
              } else if (payload.newRecord.isNotEmpty) {
                onUserChanged(payload.newRecord);
              }
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('Supabase subscribeToUserChanges error: $e');
      return null;
    }
  }
}
