// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Provenderie La Grace';

  @override
  String headerDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navProducts => 'Products';

  @override
  String get navStock => 'Stock';

  @override
  String get navReports => 'Reports';

  @override
  String get navProfile => 'Profile';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get salesToday => 'Today\'s Sales';

  @override
  String get availableStock => 'Available Stock';

  @override
  String get activeProducts => 'Active References';

  @override
  String get criticalStockAlerts => 'Critical Stock Alerts';

  @override
  String get estimatedProfit => 'Estimated Profit';

  @override
  String get quickSale => 'Quick Counter Sale';

  @override
  String get restockAction => 'Restock Feed';

  @override
  String get viewReportsAction => 'View Reports';

  @override
  String lowStockBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products below critical threshold',
      one: '1 product below critical threshold',
    );
    return 'Warning: $_temp0';
  }

  @override
  String get cartTitle => 'Cart & Checkout';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptySubtitle =>
      'Select feeds from the catalog to start a sale.';

  @override
  String get totalToPay => 'TOTAL TO PAY';

  @override
  String get confirmSale => 'Confirm Sale';

  @override
  String confirmSaleWithAmount(String amount) {
    return 'Confirm sale ($amount)';
  }

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get totalWeight => 'Total Weight';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get cashTendered => 'Cash Tendered';

  @override
  String get changeDue => 'Change Due';

  @override
  String get cashPaymentCounter => 'Payment: Cash at counter';

  @override
  String get calculateChange => 'Calculate Change';

  @override
  String get recalculate => 'Recalculate';

  @override
  String get addMoreProducts => 'Add more products from catalog';

  @override
  String get saleSuccessTitle => 'Sale confirmed successfully!';

  @override
  String get saleSuccessSubtitle => 'Stock deducted & transaction recorded';

  @override
  String get printReceipt => 'Print';

  @override
  String get reprint => 'Reprint';

  @override
  String get receiptPrinted => 'Thermal receipt printed';

  @override
  String get receiptNotPrinted => 'Receipt not printed';

  @override
  String get printingProgress => 'Printing in progress...';

  @override
  String get receiptFormat58mm => 'ESC/POS 58mm format delivered';

  @override
  String get manualPrintRequired => 'Manual printing required';

  @override
  String get newSale => 'New Sale';

  @override
  String get close => 'Close';

  @override
  String get receivedLabel => 'Received';

  @override
  String itemsSummary(int count, String weight) {
    return '$count items ($weight KG)';
  }

  @override
  String get stockTitle => 'Stock In';

  @override
  String get selectFeed => 'Selected Feed';

  @override
  String get quantityKg => 'Quantity in KG';

  @override
  String get thresholdKg => 'Min Alert Threshold (KG)';

  @override
  String get currentStockLabel => 'Current Stock';

  @override
  String get addToStockButton => 'Add to Stock';

  @override
  String get newProductButton => 'New Product';

  @override
  String get feedName => 'Feed Name';

  @override
  String get unitPriceXaf => 'Unit Price (XAF/KG)';

  @override
  String get category => 'Category';

  @override
  String get filterAll => 'All';

  @override
  String get filterPoultry => 'Poultry';

  @override
  String get filterPig => 'Pig';

  @override
  String get filterRaw => 'Raw Materials';

  @override
  String get filterPremix => 'Premix & Concentrates';

  @override
  String restockSuccess(String quantity) {
    return '+$quantity KG added to inventory';
  }

  @override
  String get reportsTitle => 'Reports & Shifts';

  @override
  String get exportZTicket => 'Export Z-Ticket (Printable)';

  @override
  String get exportCsv => 'Export CSV (Excel)';

  @override
  String get shiftHistory => 'Cash Shifts History (Z-Reports)';

  @override
  String shiftReportNum(String number) {
    return 'Report #$number';
  }

  @override
  String get expectedCash => 'Theoretical Cash';

  @override
  String get countedCash => 'Counted Cash';

  @override
  String get cashDiscrepancy => 'Cash Discrepancy';

  @override
  String get balancedRegister => 'Balanced Register';

  @override
  String get surplus => 'Surplus';

  @override
  String get shortage => 'Shortage';

  @override
  String get auditTrail => 'Operations Audit Trail';

  @override
  String get accountSection => 'Account & Operator';

  @override
  String get settingsSection => 'Application Settings';

  @override
  String get appLanguage => 'Application Language';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String languageChangedToast(String lang) {
    return 'Language updated: $lang';
  }

  @override
  String get shiftClosure => 'Close Register (End of shift)';

  @override
  String get switchToManager => 'Switch to Manager mode';

  @override
  String get switchToCashier => 'Switch to Cashier mode';

  @override
  String get logOut => 'Log out';

  @override
  String get changeAvatar => 'Change Avatar';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get roleLabel => 'Role';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get managerPinPrompt =>
      'Enter the Manager PIN (1234) to unlock administrator functions.';

  @override
  String get notificationsTitle => 'Notifications & Alerts';

  @override
  String get notificationsSubtitle => 'Stock, Cloud & Connection Reminders';

  @override
  String get stockAlertHeader => 'Critical Stock Alert';

  @override
  String get allStockNormal =>
      'All stock levels are normal. No critical threshold reached.';

  @override
  String get cloudSyncHeader => 'Supabase Cloud Sync';

  @override
  String get cloudConnected => 'Connected to Supabase Cloud';

  @override
  String get cloudDisconnected => 'Local SQLite Mode (Offline)';

  @override
  String get cloudAutoSyncActive => 'Automatic background sync active';

  @override
  String get cloudOfflineNotice =>
      'Local SQLite storage active. Automatic sync on reconnect.';

  @override
  String lastSyncTime(String time) {
    return 'Last sync: $time';
  }

  @override
  String get syncNow => 'Sync Now';

  @override
  String get inactivityHeader => 'Connection Reminder (3 Days)';

  @override
  String inactivityWarning(int days) {
    return 'Alert: More than 3 days without connection ($days days)!';
  }

  @override
  String inactivityHealthy(int days) {
    return 'Regular connection: $days day(s) without connection';
  }

  @override
  String get inactivityWarningBody =>
      'Please connect your phone to the Internet to upload local SQLite sales data to Supabase Cloud and prevent data loss.';

  @override
  String get inactivityHealthyBody =>
      'The system will automatically alert you if your device goes 3 full days without connecting to the Internet.';

  @override
  String get manageAction => 'Manage';

  @override
  String get pricePerKg => 'PRICE PER KG';

  @override
  String addToCartButton(int kg, String price) {
    return 'Add $kg KG ($price)';
  }

  @override
  String cartPillButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in cart',
      one: '1 item in cart',
    );
    return '$_temp0';
  }

  @override
  String get productDescription => 'Product Description';

  @override
  String get nutritionalComposition => 'Nutritional Composition';

  @override
  String get usageInstructions => 'Directions & Dosage';

  @override
  String get unitKgSuffix => '/ KG';

  @override
  String get appVersion => 'Version';

  @override
  String get aboutApp => 'About the application';
}
