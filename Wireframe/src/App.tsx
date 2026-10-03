import React, { useState } from 'react';
import { Header } from './components/Header';
import { Navbar, NavTab } from './components/Navbar';
import { DashboardScreen } from './components/DashboardScreen';
import { InventoryScreen } from './components/InventoryScreen';
import { POSScreen } from './components/POSScreen';
import { ReportsScreen } from './components/ReportsScreen';
import { ModalsContainer } from './components/ModalsContainer';
import {
  INITIAL_PRODUCTS,
  INITIAL_AUDIT_LOGS,
  Product,
  CartItem,
  AuditLog,
} from './data';
import { CheckCircle2, AlertTriangle, X } from 'lucide-react';

export default function App() {
  const [activeTab, setActiveTab] = useState<NavTab>('dashboard');
  const [products, setProducts] = useState<Product[]>(INITIAL_PRODUCTS);
  const [cart, setCart] = useState<CartItem[]>([]);
  const [auditLogs, setAuditLogs] = useState<AuditLog[]>(INITIAL_AUDIT_LOGS);

  // Modals visibility state
  const [isAddStockOpen, setIsAddStockOpen] = useState(false);
  const [selectedStockProdId, setSelectedStockProdId] = useState('');
  const [isNewProductOpen, setIsNewProductOpen] = useState(false);
  const [isProfileOpen, setIsProfileOpen] = useState(false);

  // Toast feedback state
  const [toastMessage, setToastMessage] = useState<{
    text: string;
    type: 'success' | 'alert';
  } | null>(null);

  const showToast = (text: string, type: 'success' | 'alert' = 'success') => {
    setToastMessage({ text, type });
    setTimeout(() => setToastMessage(null), 3500);
  };

  // Handler: Add to Cart from Inventory or Quick Action
  const handleAddToCart = (product: Product, quantityKg: number) => {
    setCart((prev) => {
      const existing = prev.find((item) => item.product.id === product.id);
      if (existing) {
        return prev.map((item) =>
          item.product.id === product.id
            ? { ...item, quantityKg: item.quantityKg + quantityKg }
            : item
        );
      }
      return [
        ...prev,
        {
          product,
          quantityKg,
          customPriceXAF: product.defaultPriceXAF,
        },
      ];
    });

    showToast(
      `+${quantityKg} KG de "${product.name}" ajouté au panier POS!`,
      'success'
    );
  };

  // Handler: Confirm POS Sale
  const handleConfirmSale = (
    paymentMethod: string,
    totalAmount: number,
    saleItems: CartItem[]
  ) => {
    // Deduct stock for sold items
    setProducts((prev) =>
      prev.map((prod) => {
        const itemSold = saleItems.find((i) => i.product.id === prod.id);
        if (itemSold) {
          const newStock = Math.max(0, prod.stockKg - itemSold.quantityKg);
          return { ...prod, stockKg: newStock };
        }
        return prod;
      })
    );

    // Add Audit Log
    const newLog: AuditLog = {
      id: `log-${Date.now()}`,
      timestamp: new Date().toLocaleTimeString('fr-FR', {
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
      }),
      user: 'Jean-Luc (Caissier)',
      action: `Vente ${paymentMethod} (${saleItems
        .map((i) => `${i.quantityKg}kg ${i.product.name}`)
        .join(', ')})`,
      totalXAF: totalAmount,
      type: 'sale',
    };
    setAuditLogs((prev) => [newLog, ...prev]);

    // Clear cart
    setCart([]);

    showToast(
      `Vente de ${totalAmount.toLocaleString(
        'fr-FR'
      )} XAF validée! Reçu imprimé.`,
      'success'
    );
  };

  // Handler: Confirm Add Stock
  const handleConfirmAddStock = (productId: string, addKg: number) => {
    setProducts((prev) =>
      prev.map((prod) =>
        prod.id === productId
          ? { ...prod, stockKg: prod.stockKg + addKg }
          : prod
      )
    );

    const prod = products.find((p) => p.id === productId);

    // Audit log
    const newLog: AuditLog = {
      id: `log-${Date.now()}`,
      timestamp: new Date().toLocaleTimeString('fr-FR', {
        hour: '2-digit',
        minute: '2-digit',
      }),
      user: 'M. Tagne (Gérant)',
      action: `Réapprovisionnement +${addKg} KG sur "${prod?.name || 'Produit'}"`,
      type: 'stock_add',
    };
    setAuditLogs((prev) => [newLog, ...prev]);

    showToast(`+${addKg} KG ajoutés à l'inventaire!`, 'success');
  };

  // Handler: Create New Product
  const handleConfirmNewProduct = (newProdData: Partial<Product>) => {
    const created: Product = {
      id: `prod-${Date.now()}`,
      name: newProdData.name || 'Aliment Spécial',
      category: newProdData.category || 'Poultry Feed',
      stockKg: newProdData.stockKg || 100,
      minThresholdKg: newProdData.minThresholdKg || 50,
      defaultPriceXAF: newProdData.defaultPriceXAF || 400,
      bagSizeKg: newProdData.bagSizeKg || 50,
      code: newProdData.code || 'FEED-00',
      image: newProdData.image || 'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format',
    };

    setProducts((prev) => [created, ...prev]);
    showToast(`Produit "${created.name}" créé avec succès!`, 'success');
  };

  const lowStockCount = products.filter(
    (p) => p.stockKg <= p.minThresholdKg
  ).length;

  return (
    <div className="min-h-screen bg-slate-900 flex items-center justify-center p-0 sm:p-4 font-sans antialiased select-none">
      {/* Target Device Container: Exact Mobile Frame (390 x 844 px feel) */}
      <div className="w-full max-w-[390px] h-screen sm:h-[844px] bg-[#F8FAFC] sm:rounded-[40px] shadow-2xl overflow-hidden flex flex-col relative border-0 sm:border-8 sm:border-slate-800">
        
        {/* Top iOS/Android Status Bar Simulation */}
        <div className="bg-[#1B4D3E] text-white px-5 pt-2 pb-1 flex justify-between items-center text-[10px] font-mono tracking-wider shrink-0 z-30 opacity-90">
          <span>09:41</span>
          <div className="w-16 h-3 bg-black/30 rounded-full mx-auto hidden sm:block"></div>
          <div className="flex items-center space-x-1">
            <span>5G</span>
            <span>100%</span>
          </div>
        </div>

        {/* Global Header */}
        <Header
          onOpenProfile={() => setIsProfileOpen(true)}
          lowStockCount={lowStockCount}
          onNavigateLowStock={() => setActiveTab('inventory')}
        />

        {/* Dynamic Toast Feedback Overlay */}
        {toastMessage && (
          <div className="absolute top-16 left-3 right-3 z-50 animate-in slide-in-from-top duration-300">
            <div
              className={`p-3 rounded-2xl shadow-xl flex items-center justify-between text-xs font-bold border text-white ${
                toastMessage.type === 'success'
                  ? 'bg-[#1B4D3E] border-emerald-600'
                  : 'bg-[#EF4444] border-red-700'
              }`}
            >
              <div className="flex items-center space-x-2">
                {toastMessage.type === 'success' ? (
                  <CheckCircle2 className="w-4 h-4 text-amber-300 shrink-0" />
                ) : (
                  <AlertTriangle className="w-4 h-4 text-white shrink-0" />
                )}
                <span>{toastMessage.text}</span>
              </div>
              <button
                onClick={() => setToastMessage(null)}
                className="p-1 hover:bg-white/20 rounded-full"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        )}

        {/* Main Scrollable Content Area */}
        <main className="flex-1 overflow-y-auto custom-scrollbar relative">
          {activeTab === 'dashboard' && (
            <DashboardScreen
              products={products}
              onNewSale={() => setActiveTab('pos')}
              onAddStock={(id) => {
                setSelectedStockProdId(id || '');
                setIsAddStockOpen(true);
              }}
              onGenerateReport={() => setActiveTab('reports')}
              onGoToInventory={() => setActiveTab('inventory')}
            />
          )}

          {activeTab === 'inventory' && (
            <InventoryScreen
              products={products}
              onAddToCart={handleAddToCart}
              onAddStock={(id) => {
                setSelectedStockProdId(id);
                setIsAddStockOpen(true);
              }}
              onOpenNewProductModal={() => setIsNewProductOpen(true)}
            />
          )}

          {activeTab === 'pos' && (
            <POSScreen
              products={products}
              cart={cart}
              setCart={setCart}
              onConfirmSale={handleConfirmSale}
            />
          )}

          {activeTab === 'reports' && (
            <ReportsScreen
              auditLogs={auditLogs}
              onExportPDF={() =>
                showToast('Rapport PDF généré & téléchargé!', 'success')
              }
              onExportExcel={() =>
                showToast('Export Excel (.xlsx) généré!', 'success')
              }
            />
          )}

          {activeTab === 'profile' && (
            <div className="p-4 space-y-4">
              <div className="bg-white p-4 rounded-3xl text-center shadow-sm border border-slate-200 space-y-3">
                <img
                  src="https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&h=150&fit=crop&auto=format"
                  alt="Jean-Luc"
                  className="w-20 h-20 rounded-full mx-auto object-cover border-4 border-[#1B4D3E]"
                />
                <div>
                  <h2 className="text-base font-extrabold text-slate-900">
                    Jean-Luc M.
                  </h2>
                  <p className="text-xs text-[#1B4D3E] font-bold">
                    Caissier & Gestionnaire de Stock
                  </p>
                </div>
              </div>

              <div className="bg-white rounded-3xl p-4 border border-slate-200 space-y-2 text-xs">
                <h3 className="font-extrabold uppercase text-slate-500 text-[10px] tracking-wider mb-2">
                  Paramètres de l'Application
                </h3>
                <div className="flex justify-between py-2 border-b border-slate-100">
                  <span className="font-medium text-slate-700">Devise Principale</span>
                  <span className="font-mono font-bold text-[#1B4D3E]">XAF (FCFA)</span>
                </div>
                <div className="flex justify-between py-2 border-b border-slate-100">
                  <span className="font-medium text-slate-700">Unité de Stock</span>
                  <span className="font-mono font-bold text-[#1B4D3E]">Kilogrammes (KG)</span>
                </div>
                <div className="flex justify-between py-2 border-b border-slate-100">
                  <span className="font-medium text-slate-700">Imprimante Ticket</span>
                  <span className="font-bold text-emerald-600">Connectée (POS-80)</span>
                </div>
              </div>
            </div>
          )}
        </main>

        {/* Bottom Navigation Bar */}
        <Navbar
          activeTab={activeTab}
          setActiveTab={setActiveTab}
          cartCount={cart.length}
        />

        {/* Global Modals (Add Stock, New Product, Profile) */}
        <ModalsContainer
          isAddStockOpen={isAddStockOpen}
          onCloseAddStock={() => setIsAddStockOpen(false)}
          products={products}
          selectedProductIdForStock={selectedStockProdId}
          onConfirmAddStock={handleConfirmAddStock}
          isNewProductOpen={isNewProductOpen}
          onCloseNewProduct={() => setIsNewProductOpen(false)}
          onConfirmNewProduct={handleConfirmNewProduct}
          isProfileOpen={isProfileOpen}
          onCloseProfile={() => setIsProfileOpen(false)}
        />
      </div>
    </div>
  );
}
