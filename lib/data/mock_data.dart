import '../models/audit_entry.dart';
import '../models/operator_profile.dart';
import '../models/product.dart';
import '../models/report_period.dart';
import '../models/revenue_point.dart';

/// Static sample data used while the Firestore layer is not yet wired up.
///
/// Products, audit entries, operator and chart series are taken from the Figma
/// wireframe's `data.ts` so the app shows the same content the design does.
/// Shapes mirror the future Firestore documents, so swapping in live data later
/// is a drop-in change.
abstract final class MockData {
  /// Eight feed references spanning all five categories, two of them critical.
  static const List<Product> products = <Product>[
    Product(
      id: 'p1',
      name: 'Aliment Poulet Chair (Starter)',
      category: ProductCategory.poultryFeed,
      stockKg: 15,
      minThresholdKg: 50,
      pricePerKgXaf: 400,
      bagSizeKg: 50,
      code: 'PCH-001',
      imageUrl:
          'https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p2',
      name: 'Aliment Pondeuse Phase 1',
      category: ProductCategory.poultryFeed,
      stockKg: 450,
      minThresholdKg: 100,
      pricePerKgXaf: 350,
      bagSizeKg: 50,
      code: 'PON-102',
      imageUrl:
          'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p3',
      name: 'Aliment Pondeuse Finition',
      category: ProductCategory.poultryFeed,
      stockKg: 35,
      minThresholdKg: 60,
      pricePerKgXaf: 330,
      bagSizeKg: 50,
      code: 'PON-204',
      imageUrl:
          'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p4',
      name: 'Granulés Bovins Laitiers',
      category: ProductCategory.cattleFeed,
      stockKg: 820,
      minThresholdKg: 200,
      pricePerKgXaf: 290,
      bagSizeKg: 40,
      code: 'BOV-501',
      imageUrl:
          'https://images.unsplash.com/photo-1570042707222-799435b86fb2?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p5',
      name: 'Tourteau de Soja 48% Protéines',
      category: ProductCategory.concentrates,
      stockKg: 240,
      minThresholdKg: 80,
      pricePerKgXaf: 650,
      bagSizeKg: 50,
      code: 'CON-301',
      imageUrl:
          'https://images.unsplash.com/photo-1595855759920-8658239e7284?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p6',
      name: 'Aliment Porc Encroissance',
      category: ProductCategory.pigFeed,
      stockKg: 560,
      minThresholdKg: 100,
      pricePerKgXaf: 310,
      bagSizeKg: 50,
      code: 'POR-101',
      imageUrl:
          'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p7',
      name: 'Prémix Vitaminé Volailles 5%',
      category: ProductCategory.supplements,
      stockKg: 42,
      minThresholdKg: 50,
      pricePerKgXaf: 1250,
      bagSizeKg: 10,
      code: 'SUP-002',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&h=400&fit=crop&auto=format',
    ),
    Product(
      id: 'p8',
      name: 'Farine de Poisson 65%',
      category: ProductCategory.concentrates,
      stockKg: 180,
      minThresholdKg: 50,
      pricePerKgXaf: 950,
      bagSizeKg: 25,
      code: 'CON-405',
      imageUrl:
          'https://images.unsplash.com/photo-1534483509719-3feaee7c30da?w=400&h=400&fit=crop&auto=format',
    ),
  ];

  /// The signed-in operator. Content follows the client's own profile spec
  /// (name, role, phone, connection state); only the styling comes from the
  /// wireframe.
  static const OperatorProfile operator = OperatorProfile(
    name: 'M.c',
    role: 'Manager',
    phone: '656597174',
    avatarIndex: 0,
    isOnline: true,
    salesTodayXaf: 310000,
  );

  /// Opening state of the audit log, newest entry first.
  ///
  /// Not `const` because [DateTime] has no const constructor.
  static final List<AuditEntry> auditLog = <AuditEntry>[
    AuditEntry(
      id: 'log-101',
      timestamp: _todayAt14h28,
      userName: 'M.c',
      action: 'POS sale #XAF-4892 (250 KG Pondeuse Phase 1)',
      type: AuditActionType.sale,
      totalXaf: 87500,
      quantityKg: 250,
    ),
    AuditEntry(
      id: 'log-100',
      timestamp: _todayAt13h15,
      userName: 'M.c',
      action: 'Custom price set on Aliment Poulet Chair (390 XAF/KG)',
      type: AuditActionType.priceOverride,
      totalXaf: 39000,
    ),
    AuditEntry(
      id: 'log-099',
      timestamp: _todayAt11h02,
      userName: 'M.c',
      action: 'Stock in on Granulés Bovins Laitiers (+400 KG)',
      type: AuditActionType.stockAdd,
    ),
    AuditEntry(
      id: 'log-098',
      timestamp: _todayAt09h40,
      userName: 'M.c',
      action: 'POS sale #XAF-4891 (50 KG Tourteau de Soja)',
      type: AuditActionType.sale,
      totalXaf: 32500,
      quantityKg: 50,
    ),
    AuditEntry(
      id: 'log-097',
      timestamp: _todayAt08h30,
      userName: 'M.c',
      action: 'Shift start - till opened',
      type: AuditActionType.export,
    ),
  ];

  /// Revenue and volume series keyed by the selected reporting period.
  static const Map<ReportPeriod, List<RevenuePoint>> revenue =
      <ReportPeriod, List<RevenuePoint>>{
    ReportPeriod.daily: <RevenuePoint>[
      RevenuePoint(label: '08:00', revenueXaf: 45000, quantityKg: 120),
      RevenuePoint(label: '10:00', revenueXaf: 85000, quantityKg: 240),
      RevenuePoint(label: '12:00', revenueXaf: 140000, quantityKg: 390),
      RevenuePoint(label: '14:00', revenueXaf: 195000, quantityKg: 510),
      RevenuePoint(label: '16:00', revenueXaf: 275000, quantityKg: 720),
      RevenuePoint(label: '18:00', revenueXaf: 310000, quantityKg: 840),
    ],
    ReportPeriod.weekly: <RevenuePoint>[
      RevenuePoint(label: 'Mon', revenueXaf: 1450000, quantityKg: 4200),
      RevenuePoint(label: 'Tue', revenueXaf: 1820000, quantityKg: 5100),
      RevenuePoint(label: 'Wed', revenueXaf: 1290000, quantityKg: 3800),
      RevenuePoint(label: 'Thu', revenueXaf: 2100000, quantityKg: 6000),
      RevenuePoint(label: 'Fri', revenueXaf: 2650000, quantityKg: 7400),
      RevenuePoint(label: 'Sat', revenueXaf: 3150000, quantityKg: 8900),
      RevenuePoint(label: 'Sun', revenueXaf: 980000, quantityKg: 2800),
    ],
    ReportPeriod.monthly: <RevenuePoint>[
      RevenuePoint(label: 'Week 1', revenueXaf: 8500000, quantityKg: 24000),
      RevenuePoint(label: 'Week 2', revenueXaf: 10200000, quantityKg: 29000),
      RevenuePoint(label: 'Week 3', revenueXaf: 9400000, quantityKg: 27000),
      RevenuePoint(label: 'Week 4', revenueXaf: 11800000, quantityKg: 33500),
    ],
    ReportPeriod.yearly: <RevenuePoint>[
      RevenuePoint(label: 'Jan', revenueXaf: 34000000, quantityKg: 98000),
      RevenuePoint(label: 'Feb', revenueXaf: 38500000, quantityKg: 110000),
      RevenuePoint(label: 'Mar', revenueXaf: 41000000, quantityKg: 118000),
      RevenuePoint(label: 'Apr', revenueXaf: 39000000, quantityKg: 112000),
      RevenuePoint(label: 'May', revenueXaf: 44500000, quantityKg: 128000),
      RevenuePoint(label: 'Jun', revenueXaf: 48000000, quantityKg: 139000),
    ],
  };

  // Fixed opening timestamps keep the sample log stable in tests.
  static final DateTime _todayAt14h28 = DateTime(2026, 10, 3, 14, 28, 10);
  static final DateTime _todayAt13h15 = DateTime(2026, 10, 3, 13, 15, 44);
  static final DateTime _todayAt11h02 = DateTime(2026, 10, 3, 11, 2, 18);
  static final DateTime _todayAt09h40 = DateTime(2026, 10, 3, 9, 40, 5);
  static final DateTime _todayAt08h30 = DateTime(2026, 10, 3, 8, 30, 0);
}
