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
  /// Neuf références de provenderie avec tarifs en FCFA/kg.
  static const List<Product> products = <Product>[
    Product(
      id: 'p1',
      name: 'Maïs',
      category: ProductCategory.poultryFeed,
      stockKg: 1500,
      minThresholdKg: 250,
      pricePerKgXaf: 200,
      bagSizeKg: 50,
      code: 'MAIS-01',
      imageUrl:
          'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=400&h=400&fit=crop&auto=format',
      description:
          'Maïs grain jaune concassé et nettoyé de premier choix. Base énergétique indispensable pour la provende de volailles, porcs et bétail.',
      composition:
          'Énergie Métabolisable : 3350 kcal/kg • Amidon : 65.0% • Protéines brutes : 8.5% • Matières grasses : 3.8% • Fibres : 2.2%',
      instructions:
          'Incorporer entre 45% et 65% selon la phase d\'élevage (démarrage, croissance, finition ou ponte). Conserver au sec à l\'abri des rongeurs.',
    ),
    Product(
      id: 'p2',
      name: 'Soja',
      category: ProductCategory.concentrates,
      stockKg: 850,
      minThresholdKg: 150,
      pricePerKgXaf: 200,
      bagSizeKg: 50,
      code: 'SOJA-02',
      imageUrl:
          'https://images.unsplash.com/photo-1595855759920-8658239e7284?w=400&h=400&fit=crop&auto=format',
      description:
          'Tourteau de soja cuit et désactivé de haute qualité. La référence incontournable en protéines digestibles et acides aminés essentiels pour l\'élevage.',
      composition:
          'Protéines brutes : 46.0% • Lysine : 2.85% • Méthionine : 0.65% • Matières grasses : 2.0% • Cellulose brute : 4.5%',
      instructions:
          'Doser entre 15% et 28% dans la formulation des aliments volailles et porcelets pour garantir une croissance musculaire rapide.',
    ),
    Product(
      id: 'p3',
      name: 'Concentré',
      category: ProductCategory.concentrates,
      stockKg: 450,
      minThresholdKg: 100,
      pricePerKgXaf: 750,
      bagSizeKg: 50,
      code: 'CONC-03',
      imageUrl:
          'https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?w=400&h=400&fit=crop&auto=format',
      description:
          'Concentré professionnel équilibré pour formulation à la ferme. Apporte les protéines nobles, minéraux et vitamines clés pour compléter le maïs.',
      composition:
          'Protéines brutes : 40.0% • Calcium : 5.8% • Phosphore disponible : 2.2% • Vitamines A, D3, E • Oligo-éléments renforcés',
      instructions:
          'Mélanger à hauteur de 5% à 10% avec du maïs concassé et des tourteaux selon le guide de rationnement fourni.',
    ),
    Product(
      id: 'p4',
      name: 'Arachide',
      category: ProductCategory.concentrates,
      stockKg: 600,
      minThresholdKg: 100,
      pricePerKgXaf: 350,
      bagSizeKg: 50,
      code: 'ARAC-04',
      imageUrl:
          'https://images.unsplash.com/photo-1567894340315-735d7c361db0?w=400&h=400&fit=crop&auto=format',
      description:
          'Tourteau d\'arachide pressé riche en protéines végétales et en énergie résiduelle. Très appétant pour les porcs et les pondeuses.',
      composition:
          'Protéines brutes : 45.0% • Matières grasses : 6.5% • Fibres brutes : 5.5% • Énergie Métabolisable : 2800 kcal/kg',
      instructions:
          'Taux d\'incorporation recommandé : 8% à 15% dans la ration globale. Veiller à un stockage bien ventilé et sans humidité.',
    ),
    Product(
      id: 'p5',
      name: 'Palmiste',
      category: ProductCategory.cattleFeed,
      stockKg: 1200,
      minThresholdKg: 200,
      pricePerKgXaf: 100,
      bagSizeKg: 50,
      code: 'PALM-05',
      imageUrl:
          'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=400&h=400&fit=crop&auto=format',
      description:
          'Tourteau de palmiste riche en cellulose digestible et résidus d\'huile. Matière première très économique pour l\'engraissement des bovins et porcs.',
      composition:
          'Protéines brutes : 16.5% • Matières grasses : 7.0% • Fibres brutes : 15.0% • Énergie : 2200 kcal/kg',
      instructions:
          'Distribuer en mélange jusqu\'à 20% pour les porcs en finition et jusqu\'à 30% pour les rations bovines avec fourrage.',
    ),
    Product(
      id: 'p6',
      name: 'Son',
      category: ProductCategory.pigFeed,
      stockKg: 800,
      minThresholdKg: 150,
      pricePerKgXaf: 100,
      bagSizeKg: 50,
      code: 'SON-06',
      imageUrl:
          'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400&h=400&fit=crop&auto=format',
      description:
          'Son de blé et de maïs fin. Améliore la digestibilité, le transit intestinal et régule l\'énergie des formulations porcines et bovines.',
      composition:
          'Protéines brutes : 14.0% • Fibres brutes : 9.5% • Phosphore total : 0.95% • Digestibilité élevée',
      instructions:
          'À incorporer entre 10% et 20% dans les formules porcs charcutiers et truies gestantes.',
    ),
    Product(
      id: 'p7',
      name: 'Coquille',
      category: ProductCategory.supplements,
      stockKg: 700,
      minThresholdKg: 100,
      pricePerKgXaf: 100,
      bagSizeKg: 50,
      code: 'COQ-07',
      imageUrl:
          'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=400&h=400&fit=crop&auto=format',
      description:
          'Coquilles marines broyées et calibrées. Source de calcium naturel hautement assimilable pour la calcification osseuse et la coquille des œufs.',
      composition:
          'Calcium élémentaire : 38.0% • Carbonate de Calcium (CaCO3) : 95.0% • Humidité < 1.5%',
      instructions:
          'Indispensable pour poules pondeuses : 7% à 9% dans la ration journalière dès l\'entrée en ponte.',
    ),
    Product(
      id: 'p8',
      name: 'Poisson',
      category: ProductCategory.concentrates,
      stockKg: 35,
      minThresholdKg: 50,
      pricePerKgXaf: 400,
      bagSizeKg: 50,
      code: 'POIS-08',
      imageUrl:
          'https://images.unsplash.com/photo-1534483509719-3feaee7c30da?w=400&h=400&fit=crop&auto=format',
      description:
          'Farine de poisson séchée et moulue. Riche en protéines de haute valeur biologique, acides aminés soufrés et acides gras essentiels.',
      composition:
          'Protéines brutes : 62.0% • Matières grasses : 8.0% • Calcium : 5.0% • Phosphore : 3.0% • Sel max : 2.5%',
      instructions:
          'Doser entre 2% et 5% dans les aliments démarrage poussins et porcelets pour booster l\'immunité et l\'ossature.',
    ),
    Product(
      id: 'p9',
      name: 'Prémix',
      category: ProductCategory.supplements,
      stockKg: 15,
      minThresholdKg: 25,
      pricePerKgXaf: 2000,
      bagSizeKg: 25,
      code: 'PREM-09',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&h=400&fit=crop&auto=format',
      description:
          'Prémélange minéral et vitaminique complet (CMV). Couvre 100% des besoins en oligo-éléments, vitamines et stimulateurs enzymatiques.',
      composition:
          'Vitamines A, D3, E, K3, complexe B • Fer, Cuivre, Zinc, Manganèse, Iode, Sélénium • Phytase 500 FTU/g',
      instructions:
          'Homogénéiser à raison de 2.5% (25 kg par tonne) dans la provende finie avec pré-mélange préalable dans le maïs.',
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
      action: 'POS sale #XAF-4892 (250 KG Maïs)',
      type: AuditActionType.sale,
      totalXaf: 50000,
      quantityKg: 250,
    ),
    AuditEntry(
      id: 'log-100',
      timestamp: _todayAt13h15,
      userName: 'M.c',
      action: 'Custom price set on Soja (210 XAF/KG)',
      type: AuditActionType.priceOverride,
      totalXaf: 42000,
    ),
    AuditEntry(
      id: 'log-099',
      timestamp: _todayAt11h02,
      userName: 'M.c',
      action: 'Stock in on Concentré (+200 KG)',
      type: AuditActionType.stockAdd,
    ),
    AuditEntry(
      id: 'log-098',
      timestamp: _todayAt09h40,
      userName: 'M.c',
      action: 'POS sale #XAF-4891 (50 KG Arachide)',
      type: AuditActionType.sale,
      totalXaf: 17500,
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
