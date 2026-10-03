export interface Product {
  id: string;
  name: string;
  category: 'Poultry Feed' | 'Cattle Feed' | 'Pig Feed' | 'Concentrates' | 'Supplements';
  stockKg: number;
  minThresholdKg: number;
  defaultPriceXAF: number;
  image: string;
  code: string;
  bagSizeKg: number;
}

export interface CartItem {
  product: Product;
  quantityKg: number;
  customPriceXAF: number; // Cashier can override unit price per KG
}

export interface AuditLog {
  id: string;
  timestamp: string;
  user: string;
  action: string;
  totalXAF?: number;
  type: 'sale' | 'stock_add' | 'price_override' | 'export';
}

export interface Operator {
  name: string;
  role: string;
  shift: string;
  avatar: string;
}

export const INITIAL_PRODUCTS: Product[] = [
  {
    id: 'p1',
    name: 'Aliment Poulet Chair (Starter)',
    category: 'Poultry Feed',
    stockKg: 15, // CRITICAL LOW
    minThresholdKg: 50,
    defaultPriceXAF: 400,
    bagSizeKg: 50,
    code: 'PCH-001',
    image: 'https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p2',
    name: 'Aliment Pondeuse Phase 1',
    category: 'Poultry Feed',
    stockKg: 450,
    minThresholdKg: 100,
    defaultPriceXAF: 350,
    bagSizeKg: 50,
    code: 'PON-102',
    image: 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p3',
    name: 'Aliment Pondeuse Finition',
    category: 'Poultry Feed',
    stockKg: 35, // CRITICAL LOW
    minThresholdKg: 60,
    defaultPriceXAF: 330,
    bagSizeKg: 50,
    code: 'PON-204',
    image: 'https://images.unsplash.com/photo-1500595046743-cd271d694d30?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p4',
    name: 'Granulés Bovins Laitiers',
    category: 'Cattle Feed',
    stockKg: 820,
    minThresholdKg: 200,
    defaultPriceXAF: 290,
    bagSizeKg: 40,
    code: 'BOV-501',
    image: 'https://images.unsplash.com/photo-1570042707222-799435b86fb2?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p5',
    name: 'Tourteau de Soja 48% Protéines',
    category: 'Concentrates',
    stockKg: 240,
    minThresholdKg: 80,
    defaultPriceXAF: 650,
    bagSizeKg: 50,
    code: 'CON-301',
    image: 'https://images.unsplash.com/photo-1595855759920-8658239e7284?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p6',
    name: 'Aliment Porc Encroissance',
    category: 'Pig Feed',
    stockKg: 560,
    minThresholdKg: 100,
    defaultPriceXAF: 310,
    bagSizeKg: 50,
    code: 'POR-101',
    image: 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p7',
    name: 'Prémix Vitaminé Volailles 5%',
    category: 'Supplements',
    stockKg: 42, // LOW
    minThresholdKg: 50,
    defaultPriceXAF: 1250,
    bagSizeKg: 10,
    code: 'SUP-002',
    image: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&h=400&fit=crop&auto=format'
  },
  {
    id: 'p8',
    name: 'Farine de Poisson 65%',
    category: 'Concentrates',
    stockKg: 180,
    minThresholdKg: 50,
    defaultPriceXAF: 950,
    bagSizeKg: 25,
    code: 'CON-405',
    image: 'https://images.unsplash.com/photo-1534483509719-3feaee7c30da?w=400&h=400&fit=crop&auto=format'
  }
];

export const INITIAL_AUDIT_LOGS: AuditLog[] = [
  {
    id: 'log-101',
    timestamp: '14:28:10',
    user: 'Jean-Luc (Caissier)',
    action: 'Vente POS #XAF-4892 (250 KG Pondeuse)',
    totalXAF: 87500,
    type: 'sale'
  },
  {
    id: 'log-100',
    timestamp: '13:15:44',
    user: 'Jean-Luc (Caissier)',
    action: 'Prix personnalisé ajusté sur Aliment Poulet (390 XAF/KG)',
    totalXAF: 39000,
    type: 'price_override'
  },
  {
    id: 'log-099',
    timestamp: '11:02:18',
    user: 'M. Tagne (Gérant)',
    action: 'Réapprovisionnement Bovins (+400 KG)',
    type: 'stock_add'
  },
  {
    id: 'log-098',
    timestamp: '09:40:05',
    user: 'Jean-Luc (Caissier)',
    action: 'Vente POS #XAF-4891 (50 KG Tourteau)',
    totalXAF: 32500,
    type: 'sale'
  },
  {
    id: 'log-097',
    timestamp: '08:30:00',
    user: 'Jean-Luc (Caissier)',
    action: 'Prise de service - Ouverture caisse',
    type: 'export'
  }
];

export const CURRENT_OPERATOR: Operator = {
  name: 'Jean-Luc M.',
  role: 'Caissier Principal',
  shift: 'Equipe du Matin (07h00 - 15h00)',
  avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&h=150&fit=crop&auto=format'
};

export const SALES_CHART_DATA = {
  Daily: [
    { label: '08:00', revenue: 45000, quantity: 120 },
    { label: '10:00', revenue: 85000, quantity: 240 },
    { label: '12:00', revenue: 140000, quantity: 390 },
    { label: '14:00', revenue: 195000, quantity: 510 },
    { label: '16:00', revenue: 275000, quantity: 720 },
    { label: '18:00', revenue: 310000, quantity: 840 }
  ],
  Weekly: [
    { label: 'Lun', revenue: 1450000, quantity: 4200 },
    { label: 'Mar', revenue: 1820000, quantity: 5100 },
    { label: 'Mer', revenue: 1290000, quantity: 3800 },
    { label: 'Jeu', revenue: 2100000, quantity: 6000 },
    { label: 'Ven', revenue: 2650000, quantity: 7400 },
    { label: 'Sam', revenue: 3150000, quantity: 8900 },
    { label: 'Dim', revenue: 980000, quantity: 2800 }
  ],
  Monthly: [
    { label: 'Sem 1', revenue: 8500000, quantity: 24000 },
    { label: 'Sem 2', revenue: 10200000, quantity: 29000 },
    { label: 'Sem 3', revenue: 9400000, quantity: 27000 },
    { label: 'Sem 4', revenue: 11800000, quantity: 33500 }
  ],
  Yearly: [
    { label: 'Jan', revenue: 34000000, quantity: 98000 },
    { label: 'Fév', revenue: 38500000, quantity: 110000 },
    { label: 'Mar', revenue: 41000000, quantity: 118000 },
    { label: 'Avr', revenue: 39000000, quantity: 112000 },
    { label: 'Mai', revenue: 44500000, quantity: 128000 },
    { label: 'Juin', revenue: 48000000, quantity: 139000 }
  ]
};
