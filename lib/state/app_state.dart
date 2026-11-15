import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/app_toast.dart';
import '../models/audit_entry.dart';
import '../models/cart_line.dart';
import '../models/dashboard_metrics.dart';
import '../models/operator_profile.dart';
import '../models/product.dart';
import '../navigation/app_section.dart';

/// Screen-level application state.
///
/// This is a direct translation of the logic the Figma wireframe keeps in its
/// root `App.tsx`: a product list, a POS cart, an audit log, toast feedback and
/// the visibility of the three modal dialogs. Everything the screens mutate
/// goes through here, so the behaviour (stock deduction, traceability,
/// overridable prices) is identical to the prototype.
///
/// No third-party state package is used — the class is a plain
/// [ChangeNotifier] consumed through `AppStateScope`.
class AppState extends ChangeNotifier {
  AppState({
    List<Product>? products,
    List<AuditEntry>? auditLog,
    OperatorProfile? operator,
    this._isAuthenticated = true,
  })  : _products = List<Product>.of(products ?? MockData.products),
        _auditLog = List<AuditEntry>.of(auditLog ?? MockData.auditLog),
        _operator = operator ?? MockData.operator;

  /// How long a toast stays on screen, matching the wireframe's 3.5 s.
  static const Duration toastDuration = Duration(milliseconds: 3500);

  // Baseline figures the wireframe hard-codes on the dashboard.
  static const int _salesDeltaPercent = 12;
  static const int _profitTodayXaf = 68200;
  static const int _averageMarginPercent = 22;

  final List<Product> _products;
  final List<AuditEntry> _auditLog;
  OperatorProfile _operator;
  bool _isAuthenticated;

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

  /// Headline figures for the dashboard cards.
  DashboardMetrics get metrics => DashboardMetrics(
        salesTodayXaf: _operator.salesTodayXaf,
        salesDeltaPercent: _salesDeltaPercent,
        totalStockKg: totalStockKg,
        activeReferences: _products.length,
        criticalCount: criticalCount,
        profitTodayXaf: _profitTodayXaf,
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

  /// Completes the sale: deducts stock, writes an audit entry, clears the cart.
  ///
  /// Settlement is cash only — the shop trades over a local counter — so the
  /// sale is recorded without a payment method.
  void confirmSale({int? cashGivenXaf, int? changeDueXaf}) {
    if (_cart.isEmpty) {
      return;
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
      _products[index] = product.copyWith(
        stockKg: remaining < 0 ? 0 : remaining,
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

    _cart.clear();
    notifyListeners();
    if (cashGivenXaf != null && changeDueXaf != null) {
      showToast(
        'Vente de $total XAF validée (Reçu: $cashGivenXaf XAF, Monnaie: $changeDueXaf XAF).',
      );
    } else {
      showToast('Sale of $total XAF confirmed. Receipt sent to printer.');
    }
  }

  /// Records a cash shift closure (clôture de caisse) and writes an audit log.
  void recordShiftClosure({
    required int declaredCashXaf,
    required int theoreticalSalesXaf,
  }) {
    final int discrepancy = declaredCashXaf - theoreticalSalesXaf;
    final String status = discrepancy == 0
        ? 'Caisse équilibrée'
        : (discrepancy > 0
            ? 'Excédent: +$discrepancy XAF'
            : 'Déficit: $discrepancy XAF');

    _prependLog(
      action: 'Clôture de caisse (${_operator.name}) - Déclaré: $declaredCashXaf XAF ($status)',
      type: AuditActionType.export,
      totalXaf: declaredCashXaf,
    );
    notifyListeners();
    showToast('Clôture de caisse enregistrée : $status');
  }

  /// Updates the operator role (e.g. switching between Manager and Cashier).
  void setRole(String newRole) {
    _operator = _operator.copyWith(role: newRole);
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
    _products[index] = product.copyWith(stockKg: product.stockKg + quantityKg);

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
    notifyListeners();
    showToast('Product "$trimmed" created');
  }

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  /// Selects a different avatar for the signed-in operator.
  void setAvatarIndex(int index) {
    _operator = _operator.copyWith(avatarIndex: index);
    notifyListeners();
  }

  /// Flips the operator's connection indicator.
  void toggleOnline() {
    _operator = _operator.copyWith(isOnline: !_operator.isOnline);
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
  // Internals
  // ---------------------------------------------------------------------------

  void _prependLog({
    required String action,
    required AuditActionType type,
    int? totalXaf,
    double? quantityKg,
  }) {
    _auditLog.insert(
      0,
      AuditEntry(
        id: 'log-${DateTime.now().microsecondsSinceEpoch}',
        timestamp: DateTime.now(),
        userName: _operator.name,
        action: action,
        type: type,
        totalXaf: totalXaf,
        quantityKg: quantityKg,
      ),
    );
  }

  /// Sequential reference code for a product created in-session.
  String _nextProductCode() {
    final int number = 900 + _products.length;
    return 'FED-$number';
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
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
