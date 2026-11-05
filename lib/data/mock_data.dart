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
      description:
          'High-protein complete starter crumble formulated specifically for broiler chicks from day 1 to day 21. Promotes rapid early bone and organ development, robust flock immunity, and uniform growth.',
      composition:
          'Crude Protein: 21.5% • Crude Fat: 4.2% • Calcium: 1.05% • Phosphorus: 0.48% • Lysine: 1.25% • Metabolizable Energy: 3050 kcal/kg',
      instructions:
          'Distribute ad libitum during the first 3 weeks. Ensure continuous access to clean drinking water and maintain recommended brooder heating.',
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
      description:
          'Complete premium laying hen feed formulated for pullets from onset of lay through peak production (weeks 18 to 45). Ensures sustained egg laying persistence and thick, smooth eggshells.',
      composition:
          'Crude Protein: 17.5% • Calcium: 3.85% • Phosphorus: 0.45% • Lysine: 0.88% • Methionine: 0.44% • Metabolizable Energy: 2750 kcal/kg',
      instructions:
          'Distribute approx. 115g to 125g per laying bird daily. Avoid ration dilution with raw grains to preserve optimal mineral balance.',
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
      description:
          'Nutritionally balanced layer feed for hens past peak laying phase (week 45 onwards). Helps maintain healthy flock weight while providing targeted calcium for durable shells.',
      composition:
          'Crude Protein: 16.0% • Calcium: 4.10% • Phosphorus: 0.42% • Crude Fiber: 4.0% • Metabolizable Energy: 2700 kcal/kg',
      instructions:
          'Distribute 115g to 130g per hen per day. Supply ample clean drinking water at all times.',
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
      description:
          'Palatable pelleted dairy feed concentrate rich in fermentable carbohydrates and rumen bypass proteins. Stimulates milk yield, maintains body condition score, and supports postpartum recovery.',
      composition:
          'Crude Protein: 18.0% • Crude Fiber: 9.5% • Crude Fat: 3.8% • Calcium: 1.20% • Phosphorus: 0.60% • Magnesium: 0.35%',
      instructions:
          'Feed 3 to 6 KG per lactating cow daily according to milk production volume and forage quality. Supplement with high-grade pasture or hay.',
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
      description:
          'Top-tier dehulled solvent-extracted toasted soybean meal. The industry benchmark for amino acid balance in poultry, swine, and ruminant on-farm feed compounding.',
      composition:
          'Crude Protein: 48.0% • Crude Fiber: 3.2% • Moisture max: 12.0% • Urease Index < 0.05 • High Digestibility',
      instructions:
          'Blend into home-mixed rations at 15% to 30% inclusion rates depending on species and targeted growth phase.',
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
      description:
          'Complete balanced grower feed for pigs weighing 25 KG to 60 KG. Optimized digestible amino acid profile ensures lean carcass development and efficient feed conversion.',
      composition:
          'Crude Protein: 16.5% • Lysine: 0.95% • Crude Fiber: 4.5% • Calcium: 0.85% • Digestible Energy: 3200 kcal/kg',
      instructions:
          'Feed 1.5 KG to 2.2 KG per pig per day in dry or wet mash. Ensure fresh water is readily accessible.',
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
      description:
          'Essential micro-nutrient premix engineered for on-farm poultry feed mixing. Contains complete vitamin A/D3/E/B spectrum, trace minerals (Zn, Mn, Fe, Cu, Se), and phytase enzyme.',
      composition:
          'Vitamins A, D3, E, K3, B-Complex • Zinc, Manganese, Iron, Copper, Iodine, Selenium • Phytase Enzyme 500 FTU/g',
      instructions:
          'Incorporate at exactly 50 KG per metric ton (5%) of finished poultry feed. Mix thoroughly with grains and protein meals.',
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
      description:
          'High-grade steam-dried marine fish meal with 65% digestible protein. Rich in omega-3 fatty acids, natural methionine, and minerals for fast-growing livestock and young chicks.',
      composition:
          'Crude Protein: 65.0% • Crude Fat: 8.5% • Ash: 18.0% • Calcium: 5.5% • Phosphorus: 3.2% • Salt max: 2.5%',
      instructions:
          'Incorporate at 2% to 6% of total feed formulation for starter chick feeds and piglet weaning diets.',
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
