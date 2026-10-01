import '../models/audit_entry.dart';
import '../models/dashboard_metrics.dart';
import '../models/operator_profile.dart';
import '../models/product.dart';
import '../models/report_period.dart';
import '../models/revenue_point.dart';

/// Static sample data used while the Firestore layer is not yet wired up.
///
/// Shapes mirror the future Firestore documents so swapping in live data later
/// is a drop-in change.
abstract final class MockData {
  static const List<Product> products = <Product>[
    Product(
      id: 'p1',
      name: 'Aliment Pondeuse Phase 1',
      category: ProductCategory.poultryFeed,
      stockKg: 450,
      pricePerKgXaf: 350,
    ),
    Product(
      id: 'p2',
      name: 'Aliment Poulet Chair',
      category: ProductCategory.poultryFeed,
      stockKg: 15,
      pricePerKgXaf: 400,
    ),
    Product(
      id: 'p3',
      name: 'Aliment Pondeuse Phase 2',
      category: ProductCategory.poultryFeed,
      stockKg: 620,
      pricePerKgXaf: 365,
    ),
    Product(
      id: 'p4',
      name: 'Aliment Poulet de Chair Finition',
      category: ProductCategory.poultryFeed,
      stockKg: 38,
      pricePerKgXaf: 420,
    ),
    Product(
      id: 'p5',
      name: 'Tourteau de Coton',
      category: ProductCategory.concentrates,
      stockKg: 300,
      pricePerKgXaf: 225,
    ),
    Product(
      id: 'p6',
      name: 'Son de Ble',
      category: ProductCategory.concentrates,
      stockKg: 28,
      pricePerKgXaf: 180,
    ),
    Product(
      id: 'p7',
      name: 'Aliment Bovin Engraissement',
      category: ProductCategory.cattleFeed,
      stockKg: 780,
      pricePerKgXaf: 310,
    ),
    Product(
      id: 'p8',
      name: 'Aliment Bovin Laitier',
      category: ProductCategory.cattleFeed,
      stockKg: 240,
      pricePerKgXaf: 340,
    ),
    Product(
      id: 'p9',
      name: 'Complement Mineral Vache',
      category: ProductCategory.concentrates,
      stockKg: 44,
      pricePerKgXaf: 550,
    ),
    Product(
      id: 'p10',
      name: 'Aliment Porc Croissance',
      category: ProductCategory.cattleFeed,
      stockKg: 515,
      pricePerKgXaf: 300,
    ),
  ];

  /// Products below the minimum threshold, used by the dashboard alert banner.
  static List<Product> get lowStockProducts =>
      products.where((Product product) => product.isLowStock).toList();

  static DashboardMetrics get metrics => DashboardMetrics(
        salesTodayXaf: 412500,
        totalStockKg: products.fold<double>(
          0,
          (double sum, Product product) => sum + product.stockKg,
        ),
        lowStockCount: lowStockProducts.length,
        profitTodayXaf: 96400,
      );

  static const OperatorProfile operator = OperatorProfile(
    name: 'M.c',
    role: 'Manager',
    phone: '656597174',
    avatarIndex: 0,
    isOnline: true,
    salesTodayXaf: 412500,
  );

  static final List<AuditEntry> auditLog = <AuditEntry>[
    AuditEntry(
      timestamp: DateTime(2026, 10, 1, 11, 42),
      userName: 'M.c',
      action: 'Sale - 25 KG Aliment Pondeuse Phase 1',
      totalXaf: 8750,
    ),
    AuditEntry(
      timestamp: DateTime(2026, 10, 1, 11, 18),
      userName: 'M.c',
      action: 'Sale - 10 KG Aliment Bovin Laitier',
      totalXaf: 3400,
    ),
    AuditEntry(
      timestamp: DateTime(2026, 10, 1, 10, 55),
      userName: 'Awa N.',
      action: 'Stock in - 200 KG Son de Ble',
      totalXaf: 0,
    ),
    AuditEntry(
      timestamp: DateTime(2026, 10, 1, 10, 31),
      userName: 'Awa N.',
      action: 'Sale - 50 KG Tourteau de Coton',
      totalXaf: 11250,
    ),
    AuditEntry(
      timestamp: DateTime(2026, 10, 1, 9, 47),
      userName: 'M.c',
      action: 'Sale - 30 KG Aliment Porc Croissance',
      totalXaf: 9000,
    ),
  ];

  /// Revenue series keyed by the selected reporting period.
  static const Map<ReportPeriod, List<RevenuePoint>> revenue = <ReportPeriod, List<RevenuePoint>>{
    ReportPeriod.daily: <RevenuePoint>[
      RevenuePoint(label: 'Mon', amountXaf: 320000),
      RevenuePoint(label: 'Tue', amountXaf: 410000),
      RevenuePoint(label: 'Wed', amountXaf: 268000),
      RevenuePoint(label: 'Thu', amountXaf: 512000),
      RevenuePoint(label: 'Fri', amountXaf: 486000),
      RevenuePoint(label: 'Sat', amountXaf: 640000),
      RevenuePoint(label: 'Sun', amountXaf: 412500),
    ],
    ReportPeriod.weekly: <RevenuePoint>[
      RevenuePoint(label: 'Wk 1', amountXaf: 1850000),
      RevenuePoint(label: 'Wk 2', amountXaf: 2140000),
      RevenuePoint(label: 'Wk 3', amountXaf: 1760000),
      RevenuePoint(label: 'Wk 4', amountXaf: 2480000),
      RevenuePoint(label: 'Wk 5', amountXaf: 2210000),
    ],
    ReportPeriod.monthly: <RevenuePoint>[
      RevenuePoint(label: 'Jun', amountXaf: 7200000),
      RevenuePoint(label: 'Jul', amountXaf: 8100000),
      RevenuePoint(label: 'Aug', amountXaf: 6900000),
      RevenuePoint(label: 'Sep', amountXaf: 9400000),
      RevenuePoint(label: 'Oct', amountXaf: 5100000),
    ],
    ReportPeriod.yearly: <RevenuePoint>[
      RevenuePoint(label: '2023', amountXaf: 71000000),
      RevenuePoint(label: '2024', amountXaf: 88000000),
      RevenuePoint(label: '2025', amountXaf: 96000000),
      RevenuePoint(label: '2026', amountXaf: 74000000),
    ],
  };
}
