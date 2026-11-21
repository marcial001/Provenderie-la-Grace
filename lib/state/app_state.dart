import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../data/mock_data.dart';
import '../database/app_database.dart';
import '../models/app_toast.dart';
import '../models/app_user.dart';
import '../models/audit_entry.dart';
import '../models/cart_line.dart';
import '../models/cash_shift.dart';
import '../models/dashboard_metrics.dart';
import '../models/operator_profile.dart';
import '../models/product.dart';
import '../models/report_period.dart';
import '../models/revenue_point.dart';
import '../models/sale_record.dart';
import '../navigation/app_section.dart';
import '../services/connectivity_service.dart';
import '../services/supabase_service.dart';

/// Screen-level application state.
///
/// This is a direct translation of the logic the Figma wireframe keeps in its
/// root `App.tsx`: a product list, a POS cart, an audit log, toast feedback and
/// the visibility of the three modal dialogs. Everything the screens mutate
/// goes through here, so the behaviour (stock deduction, traceability,
/// overridable prices) is identical to the prototype.
///
/// Integrates offline-first SQLite persistence via [AppDatabase], mirroring the
/// relational schema designed for Supabase.
class AppState extends ChangeNotifier {
  /// Detects phone language on launch: English -> en, French or any other -> fr.
  static Locale detectDeviceLocale() {
    final String code =
        ui.PlatformDispatcher.instance.locale.languageCode.toLowerCase();
    if (code.startsWith('en')) {
      return const Locale('en');
    }
    return const Locale('fr');
  }

  AppState({
    List<Product>? products,
    List<AuditEntry>? auditLog,
    OperatorProfile? operator,
    List<CashShift>? cashShifts,
    List<AppUser>? users,
    AppDatabase? database,
    this._isAuthenticated = true,
    Locale? initialLocale,
  })  : _products = List<Product>.of(products ?? MockData.products),
        _auditLog = List<AuditEntry>.of(auditLog ?? MockData.auditLog),
        _operator = operator ?? MockData.operator,
        _db = database ?? AppDatabase.instance,
        _locale = initialLocale ?? detectDeviceLocale() {
    if (cashShifts != null) {
      _cashShifts.addAll(cashShifts);
    }
    if (users != null) {
      _users.addAll(users);
    } else {
      final DateTime now = DateTime.now();
      _users.addAll(<AppUser>[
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

  final AppDatabase _db;

  /// How long a toast stays on screen, matching the wireframe's 3.5 s.
  static const Duration toastDuration = Duration(milliseconds: 3500);

  // Baseline figures the wireframe hard-codes on the dashboard.
  static const int _salesDeltaPercent = 12;
  static const int _averageMarginPercent = 22;

  final List<Product> _products;
  final List<AuditEntry> _auditLog;
  final List<CashShift> _cashShifts = <CashShift>[];
  final List<AppUser> _users = <AppUser>[];
  CashShift? _activeShift;
  OperatorProfile _operator;
  bool _isAuthenticated;
  DateTime? _lastOnlineTime;
  Locale _locale;

  /// Active user locale (French or English).
  Locale get locale => _locale;

  /// Sets the application locale immediately without restart and persists it in SQLite.
  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
    unawaited(_db.setSetting('app_language', newLocale.languageCode));
  }

  final List<CartLine> _cart = <CartLine>[];

  AppSection _section = AppSection.home;
  ToastMessage? _toast;
  Timer? _toastTimer;

  bool _isAddStockOpen = false;
  String? _stockProductId;
  bool _isNewProductOpen = false;
  bool _isProfileOpen = false;
  bool _isSalesVisible = true;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  /// Registered users (Managers and Cashiers) for user management.
  List<AppUser> get users => List<AppUser>.unmodifiable(_users);

  /// Historical cash shift closures (Rapports Z).
  List<CashShift> get cashShifts => List<CashShift>.unmodifiable(_cashShifts);

  /// Active shift if one is opened.
  CashShift? get activeShift => _activeShift;
  // ---------------------------------------------------------------------------

  /// Whether the operator is currently signed in.
  bool get isAuthenticated => _isAuthenticated;

  /// Products currently held, in display order.
  List<Product> get products => List<Product>.unmodifiable(_products);

  /// Lines in the point-of-sale cart.
  List<CartLine> get cart => List<CartLine>.unmodifiable(_cart);

  /// Operations log, newest first.
  List<AuditEntry> get auditLog => List<AuditEntry>.unmodifiable(_auditLog);

  /// The signed-in operator.
  OperatorProfile get operator => _operator;

  /// Whether the current active operator has manager/admin permissions.
  bool get isAdmin => _operator.isAdmin;

  /// Whether the current operator is a frontline cashier.
  bool get isCashier => _operator.isCashier;

  /// Default Manager PIN for authorization.
  static const String defaultManagerPin = '1234';

  /// Verifies whether the provided PIN matches the Manager PIN.
  bool verifyManagerPin(String pin) {
    return pin.trim() == defaultManagerPin;
  }

  /// The currently selected bottom-navigation destination.
  AppSection get section => _section;

  /// Whether sensitive sales totals are visible or obscured with dots.
  bool get isSalesVisible => _isSalesVisible;

  /// Toggles whether sensitive sales totals are shown or obscured.
  void toggleSalesVisibility() {
    _isSalesVisible = !_isSalesVisible;
    notifyListeners();
  }

  /// The toast currently on screen, or null.
  ToastMessage? get toast => _toast;

  /// Products at or below their minimum threshold, most critical first.
  List<Product> get criticalProducts {
    final List<Product> critical = _products
        .where((Product product) => product.isCritical)
        .toList()
      ..sort((Product a, Product b) => a.stockKg.compareTo(b.stockKg));
    return critical;
  }

  /// Total feed held across every reference, in kilograms.
  double get totalStockKg =>
      _products.fold<double>(0, (double sum, Product p) => sum + p.stockKg);

  /// Number of references at or below their minimum threshold.
  int get criticalCount => criticalProducts.length;

  /// Timestamp of the last successful online sync.
  DateTime get lastOnlineTime => _lastOnlineTime ?? DateTime.now();

  /// Number of days elapsed since the last online connection/sync.
  int get daysSinceLastOnline {
    if (_lastOnlineTime == null) return 0;
    return DateTime.now().difference(_lastOnlineTime!).inDays;
  }

  /// True if 3 or more days have elapsed without going online.
  bool get hasInactivityWarning => daysSinceLastOnline >= 3;

  /// Total count of notifications: critical stock products + inactivity warning.
  int get notificationCount => criticalCount + (hasInactivityWarning ? 1 : 0);

  /// Allows unit tests to simulate elapsed days without going online.
  @visibleForTesting
  void setLastOnlineTimeForTesting(DateTime time) {
    _lastOnlineTime = time;
    notifyListeners();
  }

  /// Triggers a manual cloud sync with Supabase and updates last online timestamp.
  Future<void> forceCloudSync() async {
    if (SupabaseService.instance.isInitialized) {
      await _syncWithSupabase();
      _lastOnlineTime = DateTime.now();
      showToast('Synchronisation avec Supabase Cloud réussie.');
    } else {
      showToast('Connexion réseau indisponible. Mode local SQLite actif.');
    }
    notifyListeners();
  }

  /// Total sales amount recorded today in XAF, dynamically computed from real sales / audit logs today.
  int get salesTodayXaf {
    final DateTime now = DateTime.now();
    final int todaySalesSum = _auditLog
        .where((AuditEntry e) =>
            e.type == AuditActionType.sale &&
            e.timestamp.year == now.year &&
            e.timestamp.month == now.month &&
            e.timestamp.day == now.day &&
            e.totalXaf != null)
        .fold<int>(0, (int sum, AuditEntry e) => sum + e.totalXaf!);
    if (todaySalesSum > 0) {
      return todaySalesSum;
    }
    return _operator.salesTodayXaf;
  }

  /// Estimated profit today based on real sales (~22% gross margin).
  int get profitTodayXaf {
    final int sales = salesTodayXaf;
    if (sales > 0) {
      return (sales * (_averageMarginPercent / 100)).round();
    }
    return 0;
  }

  /// Headline figures for the dashboard cards.
  DashboardMetrics get metrics => DashboardMetrics(
        salesTodayXaf: salesTodayXaf,
        salesDeltaPercent: _salesDeltaPercent,
        totalStockKg: totalStockKg,
        activeReferences: _products.length,
        criticalCount: criticalCount,
        profitTodayXaf: profitTodayXaf,
        averageMarginPercent: _averageMarginPercent,
      );

  /// Number of distinct products in the cart.
  int get cartItemCount => _cart.length;

  /// Combined weight of everything in the cart, in kilograms.
  double get cartTotalKg =>
      _cart.fold<double>(0, (double sum, CartLine line) => sum + line.quantityKg);

  /// Amount payable for the current cart, in XAF.
  int get cartTotalXaf =>
      _cart.fold<int>(0, (int sum, CartLine line) => sum + line.totalXaf);

  /// Quantity of [product] already in the cart, or zero.
  double quantityInCart(Product product) {
    for (final CartLine line in _cart) {
      if (line.product.id == product.id) {
        return line.quantityKg;
      }
    }
    return 0;
  }

  // ---------------------------------------------------------------------------
  // Navigation and overlays
  // ---------------------------------------------------------------------------

  /// Switches the visible screen.
  void selectSection(AppSection next) {
    if (_section == next) {
      return;
    }
    _section = next;
    notifyListeners();
  }

  bool get isAddStockOpen => _isAddStockOpen;

  /// Product pre-selected in the add-stock dialog, if any.
  String? get stockProductId => _stockProductId;

  bool get isNewProductOpen => _isNewProductOpen;

  bool get isProfileOpen => _isProfileOpen;

  /// Opens the stock-entry dialog, optionally focused on one product.
  void openAddStock([String? productId]) {
    _stockProductId = productId ?? _products.first.id;
    _isAddStockOpen = true;
    notifyListeners();
  }

  void closeAddStock() {
    _isAddStockOpen = false;
    notifyListeners();
  }

  void openNewProduct() {
    _isNewProductOpen = true;
    notifyListeners();
  }

  void closeNewProduct() {
    _isNewProductOpen = false;
    notifyListeners();
  }

  void openProfile() {
    _isProfileOpen = true;
    notifyListeners();
  }

  void closeProfile() {
    _isProfileOpen = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Toast feedback
  // ---------------------------------------------------------------------------

  /// Shows a transient banner, replacing any banner already on screen.
  void showToast(String text, {ToastKind kind = ToastKind.success}) {
    _toast = ToastMessage(text: text, kind: kind);
    _toastTimer?.cancel();
    _toastTimer = Timer(toastDuration, dismissToast);
    notifyListeners();
  }

  /// Hides the banner immediately.
  void dismissToast() {
    if (_toast == null) {
      return;
    }
    _toastTimer?.cancel();
    _toastTimer = null;
    _toast = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Point of sale
  // ---------------------------------------------------------------------------

  /// Adds [quantityKg] of [product] to the cart, merging with an existing line.
  void addToCart(Product product, double quantityKg) {
    final int index =
        _cart.indexWhere((CartLine line) => line.product.id == product.id);
    if (index >= 0) {
      _cart[index] = _cart[index].copyWith(
        quantityKg: _cart[index].quantityKg + quantityKg,
      );
    } else {
      _cart.add(CartLine.fromProduct(product, quantityKg: quantityKg));
    }
    notifyListeners();
    showToast(
      '+${formatQuantity(quantityKg)} KG of "${product.name}" added to the cart',
    );
  }

  /// Adjusts a cart line by [deltaKg]; removes the line if it reaches zero.
  void updateCartQuantity(int index, double deltaKg) {
    if (index < 0 || index >= _cart.length) {
      return;
    }
    final double next = _cart[index].quantityKg + deltaKg;
    if (next <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantityKg: next);
    }
    notifyListeners();
  }

  /// Overrides the unit price of a cart line, logging the change for audit.
  void setCartPrice(int index, int unitPriceXaf) {
    if (index < 0 || index >= _cart.length || unitPriceXaf < 0) {
      return;
    }
    final CartLine line = _cart[index];
    if (line.unitPriceXaf == unitPriceXaf) {
      return;
    }
    _cart[index] = line.copyWith(unitPriceXaf: unitPriceXaf);
    if (unitPriceXaf != line.product.pricePerKgXaf) {
      _prependLog(
        action: 'Custom price set on ${line.product.name} '
            '($unitPriceXaf XAF/KG)',
        type: AuditActionType.priceOverride,
        totalXaf: _cart[index].totalXaf,
      );
    }
    notifyListeners();
  }

  /// Removes one line from the cart.
  void removeCartLine(int index) {
    if (index < 0 || index >= _cart.length) {
      return;
    }
    _cart.removeAt(index);
    notifyListeners();
  }

  /// Empties the cart.
  void clearCart() {
    if (_cart.isEmpty) {
      return;
    }
    _cart.clear();
    notifyListeners();
  }

  /// Asynchronously loads persistent products, audit logs, operator profile, and cash shifts from local SQLite.
  Future<void> initFromDatabase() async {
    try {
      final List<Product> dbProducts = await _db.loadProducts();
      final List<AuditEntry> dbLogs = await _db.loadAuditLogs();
      final OperatorProfile dbProfile = await _db.loadOperatorProfile();
      final List<CashShift> dbShifts = await _db.loadCashShifts();
      final List<AppUser> dbUsers = await _db.loadUsers();

      if (dbProducts.isNotEmpty) {
        _products
          ..clear()
          ..addAll(dbProducts);
      }
      if (dbLogs.isNotEmpty) {
        _auditLog
          ..clear()
          ..addAll(dbLogs);
      }
      _operator = dbProfile;
      if (dbShifts.isNotEmpty) {
        _cashShifts
          ..clear()
          ..addAll(dbShifts);
      }
      if (dbUsers.isNotEmpty) {
        _users
          ..clear()
          ..addAll(dbUsers);
      }

      final String? savedLang = await _db.getSetting('app_language');
      if (savedLang != null && (savedLang == 'fr' || savedLang == 'en')) {
        _locale = Locale(savedLang);
      }

      notifyListeners();

      // Automatic connectivity detection and automatic synchronization
      unawaited(
        ConnectivityService.instance.initialize(
          onStatusChanged: (bool isOnline) {
            if (_operator.isOnline != isOnline) {
              _operator = _operator.copyWith(isOnline: isOnline);
              unawaited(_db.saveOperatorProfile(_operator));
              notifyListeners();
            }
          },
          onAutoSyncTriggered: () async {
            if (SupabaseService.instance.isInitialized) {
              await _syncWithSupabase();
            }
          },
        ),
      );

      // Background cloud sync via Supabase (if connected)
      if (SupabaseService.instance.isInitialized) {
        unawaited(_syncWithSupabase());
      }
    } catch (e) {
      debugPrint('AppState initFromDatabase error: $e');
    }
  }

  /// Synchronizes catalog, shifts, and audit logs with Supabase cloud.
  Future<void> _syncWithSupabase() async {
    try {
      _lastOnlineTime = DateTime.now();
      final List<Product> cloudProducts =
          await SupabaseService.instance.fetchProducts();
      if (cloudProducts.isNotEmpty) {
        _products
          ..clear()
          ..addAll(cloudProducts);
        unawaited(_db.replaceProducts(cloudProducts));
        notifyListeners();
      }

      final List<CashShift> cloudShifts =
          await SupabaseService.instance.fetchCashShifts();
      if (cloudShifts.isNotEmpty) {
        _cashShifts
          ..clear()
          ..addAll(cloudShifts);
        for (final CashShift s in cloudShifts) {
          unawaited(_db.insertCashShift(s));
        }
        notifyListeners();
      }

      final List<AuditEntry> cloudLogs =
          await SupabaseService.instance.fetchAuditLogs();
      if (cloudLogs.isNotEmpty) {
        _auditLog
          ..clear()
          ..addAll(cloudLogs);
        unawaited(_db.replaceAuditLogs(cloudLogs));

      }
      notifyListeners();

      final List<SaleRecord> cloudSales =
          await SupabaseService.instance.fetchSales();
      if (cloudSales.isNotEmpty) {
        unawaited(_db.replaceSales(cloudSales));
      }

      final List<AppUser> cloudUsers =
          await SupabaseService.instance.fetchUsers();
      if (cloudUsers.isNotEmpty) {
        _users
          ..clear()
          ..addAll(cloudUsers);
        unawaited(_db.replaceUsers(cloudUsers));
        notifyListeners();
      }

      final DateTime now = DateTime.now();
      int todaySalesSum = _auditLog
          .where((AuditEntry e) =>
              e.type == AuditActionType.sale &&
              e.timestamp.year == now.year &&
              e.timestamp.month == now.month &&
              e.timestamp.day == now.day &&
              e.totalXaf != null)
          .fold<int>(0, (int sum, AuditEntry e) => sum + e.totalXaf!);

      if (todaySalesSum == 0 && cloudSales.isNotEmpty) {
        todaySalesSum = cloudSales
            .where((SaleRecord s) =>
                s.createdAt.year == now.year &&
                s.createdAt.month == now.month &&
                s.createdAt.day == now.day)
            .fold<int>(0, (int sum, SaleRecord s) => sum + s.totalAmountXaf);
      }

      _operator = _operator.copyWith(salesTodayXaf: todaySalesSum);
      unawaited(_db.saveOperatorProfile(_operator));
      notifyListeners();

      // Realtime listener for cross-terminal product & stock updates
      SupabaseService.instance.subscribeToProductChanges(
        onProductChanged: (Map<String, dynamic> row) {
          try {
            final Product updated = Product.fromMap(row);
            final int idx =
                _products.indexWhere((Product p) => p.id == updated.id);
            if (idx >= 0) {
              _products[idx] = updated;
            } else {
              _products.insert(0, updated);
            }
            unawaited(_db.saveProduct(updated));
            notifyListeners();
          } catch (e) {
            debugPrint('Realtime product parse error: $e');
          }
        },
      );

      // Realtime listener for cross-terminal new sales
      SupabaseService.instance.subscribeToSaleChanges(
        onSaleAdded: (Map<String, dynamic> row) {
          try {
            final int amount = (row['total_amount_xaf'] as num?)?.toInt() ?? 0;
            if (amount > 0) {
              _operator = _operator.copyWith(
                salesTodayXaf: _operator.salesTodayXaf + amount,
              );
              unawaited(_db.saveOperatorProfile(_operator));
              notifyListeners();
            }
          } catch (e) {
            debugPrint('Realtime sale parse error: $e');
          }
        },
      );

      // Realtime listener for cross-terminal audit trail
      SupabaseService.instance.subscribeToAuditLogChanges(
        onLogAdded: (Map<String, dynamic> row) {
          try {
            final AuditEntry entry = AuditEntry.fromMap(row);
            if (!_auditLog.any((AuditEntry e) => e.id == entry.id)) {
              _auditLog.insert(0, entry);
              unawaited(_db.insertAuditLog(entry));
              notifyListeners();
            }
          } catch (e) {
            debugPrint('Realtime audit log parse error: $e');
          }
        },
      );

      // Realtime listener for cross-terminal app operators
      SupabaseService.instance.subscribeToUserChanges(
        onUserChanged: (Map<String, dynamic> row) {
          try {
            final AppUser updated = AppUser.fromMap(row);
            final int idx =
                _users.indexWhere((AppUser u) => u.id == updated.id);
            if (idx >= 0) {
              _users[idx] = updated;
            } else {
              _users.add(updated);
            }
            unawaited(_db.saveUser(updated));
            notifyListeners();
          } catch (e) {
            debugPrint('Realtime user parse error: $e');
          }
        },
        onUserDeleted: (String deletedId) {
          _users.removeWhere((AppUser u) => u.id == deletedId);
          unawaited(_db.deleteUser(deletedId));
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('Supabase _syncWithSupabase error: $e');
    }
  }

  /// Completes the sale: deducts stock, writes an audit entry, clears the cart.
  ///
  /// Settlement is cash only — the shop trades over a local counter — so the
  /// sale is recorded without a payment method. Persists changes to SQLite.
  SaleRecord? confirmSale({int? cashGivenXaf, int? changeDueXaf}) {
    if (_cart.isEmpty) {
      return null;
    }

    final List<CartLine> sold = List<CartLine>.of(_cart);
    final int total = cartTotalXaf;
    final double soldKg = sold.fold<double>(
      0,
      (double sum, CartLine line) => sum + line.quantityKg,
    );

    for (final CartLine line in sold) {
      final int index =
          _products.indexWhere((Product p) => p.id == line.product.id);
      if (index < 0) {
        continue;
      }
      final Product product = _products[index];
      final double remaining = product.stockKg - line.quantityKg;
      final double newStock = remaining < 0 ? 0 : remaining;
      _products[index] = product.copyWith(stockKg: newStock);
      unawaited(_db.updateProductStock(product.id, newStock));
      unawaited(
        SupabaseService.instance.updateProductStock(product.id, newStock),
      );
    }

    final String summary = sold
        .map((CartLine line) =>
            '${formatQuantity(line.quantityKg)}kg ${line.product.name}')
        .join(', ');

    String logAction = 'POS sale - $summary';
    if (cashGivenXaf != null && changeDueXaf != null) {
      logAction += ' (Reçu: $cashGivenXaf XAF, Rendu: $changeDueXaf XAF)';
    }

    _prependLog(
      action: logAction,
      type: AuditActionType.sale,
      totalXaf: total,
      quantityKg: soldKg,
    );

    // Persist formal SaleRecord to SQLite
    final String saleId = 'sale-${DateTime.now().millisecondsSinceEpoch}';
    final String receiptNumber =
        'REC-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final SaleRecord sale = SaleRecord(
      id: saleId,
      receiptNumber: receiptNumber,
      cashierName: _operator.name,
      totalAmountXaf: total,
      cashTenderedXaf: cashGivenXaf ?? total,
      changeGivenXaf: changeDueXaf ?? 0,
      totalKg: soldKg,
      itemsCount: sold.length,
      createdAt: DateTime.now(),
      items: sold
          .map((CartLine l) => SaleItemRecord(
                id: 'item-${DateTime.now().microsecondsSinceEpoch}-${l.product.id}',
                saleId: saleId,
                productId: l.product.id,
                productName: l.product.name,
                quantityKg: l.quantityKg,
                unitPriceXaf: l.unitPriceXaf,
                lineTotalXaf: l.totalXaf,
              ))
          .toList(),
    );
    unawaited(_db.recordSale(sale));
    unawaited(SupabaseService.instance.recordSale(sale, sale.items));

    _cart.clear();
    notifyListeners();
    if (cashGivenXaf != null && changeDueXaf != null) {
      showToast(
        'Vente de $total XAF validée (Reçu: $cashGivenXaf XAF, Monnaie: $changeDueXaf XAF).',
      );
    } else {
      showToast('Vente de $total XAF validée avec succès.');
    }
    return sale;
  }

  /// Records a cash shift closure (clôture de caisse / Rapport Z), saves it to SQLite, and writes an audit log.
  void recordShiftClosure({
    required int declaredCashXaf,
    required int theoreticalSalesXaf,
    int openingFloatXaf = 0,
    String? notes,
  }) {
    final int expected = theoreticalSalesXaf + openingFloatXaf;
    final int discrepancy = declaredCashXaf - expected;
    final String status = discrepancy == 0
        ? 'Caisse équilibrée'
        : (discrepancy > 0
            ? 'Excédent: +$discrepancy XAF'
            : 'Déficit: $discrepancy XAF');

    final DateTime now = DateTime.now();
    final String shiftNum =
        'Z-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(_cashShifts.length + 1).toString().padLeft(3, '0')}';

    final int salesCount = _auditLog
        .where((AuditEntry e) => e.type == AuditActionType.sale)
        .length;

    final CashShift shift = CashShift(
      id: 'shift-${now.millisecondsSinceEpoch}',
      shiftNumber: shiftNum,
      cashierName: _operator.name,
      openedAt: _activeShift?.openedAt ?? now.subtract(const Duration(hours: 8)),
      closedAt: now,
      openingFloatXaf: openingFloatXaf,
      totalSalesCount: salesCount,
      totalSalesXaf: theoreticalSalesXaf,
      expectedCashXaf: expected,
      countedCashXaf: declaredCashXaf,
      discrepancyXaf: discrepancy,
      notes: notes,
      isClosed: true,
    );

    _cashShifts.insert(0, shift);
    unawaited(_db.insertCashShift(shift));
    unawaited(SupabaseService.instance.insertCashShift(shift));

    _prependLog(
      action: 'Clôture Rapport $shiftNum (${_operator.name}) - Déclaré: $declaredCashXaf XAF ($status)',
      type: AuditActionType.export,
      totalXaf: declaredCashXaf,
    );
    notifyListeners();
    showToast('Clôture $shiftNum enregistrée : $status');
  }

  /// Updates the operator role (e.g. switching between Manager and Cashier).
  void setRole(String newRole) {
    _operator = _operator.copyWith(role: newRole);
    unawaited(_db.saveOperatorProfile(_operator));
    notifyListeners();
    showToast('Rôle mis à jour : $newRole');
  }

  // ---------------------------------------------------------------------------
  // Stock management
  // ---------------------------------------------------------------------------

  /// Adds [quantityKg] to a product's stock and logs the movement.
  void addStock(String productId, double quantityKg) {
    if (quantityKg <= 0) {
      return;
    }
    final int index = _products.indexWhere((Product p) => p.id == productId);
    if (index < 0) {
      return;
    }
    final Product product = _products[index];
    final double newStock = product.stockKg + quantityKg;
    _products[index] = product.copyWith(stockKg: newStock);
    unawaited(_db.updateProductStock(productId, newStock));
    unawaited(SupabaseService.instance.updateProductStock(productId, newStock));

    _prependLog(
      action: 'Stock in on ${product.name} '
          '(+${formatQuantity(quantityKg)} KG)',
      type: AuditActionType.stockAdd,
    );

    notifyListeners();
    showToast('+${formatQuantity(quantityKg)} KG added to inventory');
  }

  /// Registers a newly created feed reference.
  void createProduct({
    required String name,
    required ProductCategory category,
    required int pricePerKgXaf,
    required double stockKg,
    int bagSizeKg = 50,
    double minThresholdKg = 100,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final Product created = Product(
      id: 'prod-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      category: category,
      stockKg: stockKg,
      minThresholdKg: minThresholdKg,
      pricePerKgXaf: pricePerKgXaf,
      bagSizeKg: bagSizeKg,
      code: _nextProductCode(),
      imageUrl: '',
    );
    _products.insert(0, created);
    unawaited(_db.saveProduct(created));
    unawaited(SupabaseService.instance.insertProduct(created));
    notifyListeners();
    showToast('Product "$trimmed" created');
  }

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  /// Selects a different avatar for the signed-in operator.
  void setAvatarIndex(int index) {
    _operator = _operator.copyWith(avatarIndex: index);
    unawaited(_db.saveOperatorProfile(_operator));
    notifyListeners();
  }

  /// Flips the operator's connection indicator.
  void toggleOnline() {
    _operator = _operator.copyWith(isOnline: !_operator.isOnline);
    unawaited(_db.saveOperatorProfile(_operator));
    notifyListeners();
  }

  /// Signs in the operator and navigates into the main application.
  void logIn({
    String? name,
    String? phone,
    String? role,
    int? avatarIndex,
  }) {
    if (name != null || phone != null || role != null || avatarIndex != null) {
      _operator = _operator.copyWith(
        name: name,
        phone: phone,
        role: role,
        avatarIndex: avatarIndex,
        isOnline: true,
      );
      unawaited(_db.saveOperatorProfile(_operator));
    }
    _isAuthenticated = true;
    notifyListeners();
    showToast('Welcome back, ${_operator.name}');
  }

  /// Logs the operator out and returns to the login screen.
  void requestLogOut() {
    _isAuthenticated = false;
    _isProfileOpen = false;
    notifyListeners();
    showToast('Operator ${_operator.name} signed out');
  }

  // ---------------------------------------------------------------------------
  // User Management (Admin / Manager CRUD)
  // ---------------------------------------------------------------------------

  /// Adds a new application operator (Manager or Cashier).
  Future<void> addUser(AppUser user) async {
    _users.add(user);
    unawaited(_db.saveUser(user));
    unawaited(SupabaseService.instance.upsertUser(user));
    notifyListeners();
    showToast('Utilisateur "${user.name}" ajouté avec succès');
  }

  /// Updates existing operator credentials, role, status or PIN.
  Future<void> updateUser(AppUser user) async {
    final int idx = _users.indexWhere((AppUser u) => u.id == user.id);
    if (idx >= 0) {
      _users[idx] = user;
      unawaited(_db.saveUser(user));
      unawaited(SupabaseService.instance.upsertUser(user));
      // If updating active operator's own profile, keep in sync
      if (_operator.name == user.name || user.id == 'usr-admin-1') {
        _operator = _operator.copyWith(
          name: user.name,
          phone: user.phone,
          role: user.role,
        );
        unawaited(_db.saveOperatorProfile(_operator));
      }
      notifyListeners();
      showToast('Utilisateur "${user.name}" mis à jour');
    }
  }

  /// Deletes an operator from the system.
  Future<void> deleteUser(String userId) async {
    final int idx = _users.indexWhere((AppUser u) => u.id == userId);
    if (idx >= 0) {
      final String name = _users[idx].name;
      _users.removeAt(idx);
      unawaited(_db.deleteUser(userId));
      unawaited(SupabaseService.instance.deleteUser(userId));
      notifyListeners();
      showToast('Utilisateur "$name" supprimé');
    }
  }

  /// Exports all business data (products, sales, shifts, users, logs) as a formatted JSON backup string.
  String exportDataBackup() {
    final Map<String, dynamic> backup = <String, dynamic>{
      'app': 'Provenderie La Grâce',
      'version': '1.0.0',
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'products': _products.map((Product p) => p.toMap()).toList(),
      'users': _users.map((AppUser u) => u.toMap()).toList(),
      'shifts': _cashShifts.map((CashShift s) => s.toMap()).toList(),
      'audit_logs': _auditLog.map((AuditEntry e) => e.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(backup);
  }

  // ---------------------------------------------------------------------------
  // Dynamic Reports & Analytics
  // ---------------------------------------------------------------------------

  /// Dynamically computes revenue points from real sales recorded in [_auditLog].
  ///
  /// Groups sales by time bucket according to the chosen [ReportPeriod].
  /// Falls back to baseline series if no sales have been recorded for the period.
  List<RevenuePoint> getRevenuePoints(ReportPeriod period) {
    final DateTime now = DateTime.now();

    switch (period) {
      case ReportPeriod.daily:
        final List<String> slots = <String>[
          '08:00',
          '10:00',
          '12:00',
          '14:00',
          '16:00',
          '18:00',
        ];
        final Map<String, int> revenueMap = <String, int>{
          for (final String s in slots) s: 0,
        };
        final Map<String, double> qtyMap = <String, double>{
          for (final String s in slots) s: 0.0,
        };

        final List<AuditEntry> todaySales = _auditLog
            .where((AuditEntry e) =>
                e.type == AuditActionType.sale &&
                e.timestamp.year == now.year &&
                e.timestamp.month == now.month &&
                e.timestamp.day == now.day)
            .toList();

        if (todaySales.isEmpty) {
          return MockData.revenue[ReportPeriod.daily] ?? const <RevenuePoint>[];
        }

        for (final AuditEntry entry in todaySales) {
          final int hour = entry.timestamp.hour;
          String targetSlot;
          if (hour < 9) {
            targetSlot = '08:00';
          } else if (hour < 11) {
            targetSlot = '10:00';
          } else if (hour < 13) {
            targetSlot = '12:00';
          } else if (hour < 15) {
            targetSlot = '14:00';
          } else if (hour < 17) {
            targetSlot = '16:00';
          } else {
            targetSlot = '18:00';
          }
          revenueMap[targetSlot] =
              (revenueMap[targetSlot] ?? 0) + (entry.totalXaf ?? 0);
          qtyMap[targetSlot] =
              (qtyMap[targetSlot] ?? 0.0) + (entry.quantityKg ?? 0.0);
        }

        return slots
            .map((String slot) => RevenuePoint(
                  label: slot,
                  revenueXaf: revenueMap[slot] ?? 0,
                  quantityKg: qtyMap[slot] ?? 0.0,
                ))
            .toList();

      case ReportPeriod.weekly:
        final List<String> weekdays = <String>[
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
          'Sun',
        ];
        final Map<int, int> revenueMap = <int, int>{
          for (int i = 1; i <= 7; i++) i: 0,
        };
        final Map<int, double> qtyMap = <int, double>{
          for (int i = 1; i <= 7; i++) i: 0.0,
        };

        final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
        final DateTime weekStart =
            DateTime(monday.year, monday.month, monday.day);
        final DateTime weekEnd = weekStart.add(const Duration(days: 7));

        final List<AuditEntry> weekSales = _auditLog
            .where((AuditEntry e) =>
                e.type == AuditActionType.sale &&
                !e.timestamp.isBefore(weekStart) &&
                e.timestamp.isBefore(weekEnd))
            .toList();

        if (weekSales.isEmpty) {
          return MockData.revenue[ReportPeriod.weekly] ??
              const <RevenuePoint>[];
        }

        for (final AuditEntry entry in weekSales) {
          final int day = entry.timestamp.weekday; // 1 = Mon, 7 = Sun
          revenueMap[day] =
              (revenueMap[day] ?? 0) + (entry.totalXaf ?? 0);
          qtyMap[day] = (qtyMap[day] ?? 0.0) + (entry.quantityKg ?? 0.0);
        }

        return List<RevenuePoint>.generate(
          7,
          (int i) => RevenuePoint(
            label: weekdays[i],
            revenueXaf: revenueMap[i + 1] ?? 0,
            quantityKg: qtyMap[i + 1] ?? 0.0,
          ),
        );

      case ReportPeriod.monthly:
        final List<String> weekLabels = <String>[
          'Week 1',
          'Week 2',
          'Week 3',
          'Week 4',
        ];
        final Map<int, int> revenueMap = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
        final Map<int, double> qtyMap = <int, double>{
          1: 0.0,
          2: 0.0,
          3: 0.0,
          4: 0.0,
        };

        final List<AuditEntry> monthSales = _auditLog
            .where((AuditEntry e) =>
                e.type == AuditActionType.sale &&
                e.timestamp.year == now.year &&
                e.timestamp.month == now.month)
            .toList();

        if (monthSales.isEmpty) {
          return MockData.revenue[ReportPeriod.monthly] ??
              const <RevenuePoint>[];
        }

        for (final AuditEntry entry in monthSales) {
          final int day = entry.timestamp.day;
          int weekIndex = ((day - 1) ~/ 7) + 1;
          if (weekIndex > 4) weekIndex = 4;
          revenueMap[weekIndex] =
              (revenueMap[weekIndex] ?? 0) + (entry.totalXaf ?? 0);
          qtyMap[weekIndex] =
              (qtyMap[weekIndex] ?? 0.0) + (entry.quantityKg ?? 0.0);
        }

        return List<RevenuePoint>.generate(
          4,
          (int i) => RevenuePoint(
            label: weekLabels[i],
            revenueXaf: revenueMap[i + 1] ?? 0,
            quantityKg: qtyMap[i + 1] ?? 0.0,
          ),
        );

      case ReportPeriod.yearly:
        final List<String> months = <String>[
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        final Map<int, int> revenueMap = <int, int>{
          for (int m = 1; m <= 12; m++) m: 0,
        };
        final Map<int, double> qtyMap = <int, double>{
          for (int m = 1; m <= 12; m++) m: 0.0,
        };

        final List<AuditEntry> yearSales = _auditLog
            .where((AuditEntry e) =>
                e.type == AuditActionType.sale &&
                e.timestamp.year == now.year)
            .toList();

        if (yearSales.isEmpty) {
          return MockData.revenue[ReportPeriod.yearly] ??
              const <RevenuePoint>[];
        }

        final int currentMonth = now.month;
        for (final AuditEntry entry in yearSales) {
          final int m = entry.timestamp.month;
          revenueMap[m] = (revenueMap[m] ?? 0) + (entry.totalXaf ?? 0);
          qtyMap[m] = (qtyMap[m] ?? 0.0) + (entry.quantityKg ?? 0.0);
        }

        final int displayCount = currentMonth < 6 ? 6 : currentMonth;
        return List<RevenuePoint>.generate(
          displayCount,
          (int i) => RevenuePoint(
            label: months[i],
            revenueXaf: revenueMap[i + 1] ?? 0,
            quantityKg: qtyMap[i + 1] ?? 0.0,
          ),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _prependLog({
    required String action,
    required AuditActionType type,
    int? totalXaf,
    double? quantityKg,
  }) {
    final AuditEntry entry = AuditEntry(
      id: 'log-${DateTime.now().microsecondsSinceEpoch}',
      timestamp: DateTime.now(),
      userName: _operator.name,
      action: action,
      type: type,
      totalXaf: totalXaf,
      quantityKg: quantityKg,
    );
    _auditLog.insert(0, entry);
    unawaited(_db.insertAuditLog(entry));
    unawaited(SupabaseService.instance.insertAuditLog(entry));
  }

  /// Sequential reference code for a product created in-session.
  String _nextProductCode() {
    final int number = 900 + _products.length;
    return 'FED-$number';
  }

  /// Allows tests to simulate phone connectivity changes (online / offline).
  @visibleForTesting
  void setOnlineStatusForTesting(bool isOnline) {
    _operator = _operator.copyWith(isOnline: isOnline);
    ConnectivityService.instance.setOnlineForTesting(isOnline);
    notifyListeners();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    ConnectivityService.instance.dispose();
    super.dispose();
  }
}

/// Formats a kilogram quantity without a trailing `.0`, e.g. `25` or `12.5`.
String formatQuantity(double kg) {
  if (kg == kg.roundToDouble()) {
    return kg.toInt().toString();
  }
  return kg.toStringAsFixed(1);
}
