import React, { useState } from 'react';
import { Product } from '../data';
import { Plus, X, PackagePlus, Scale, Banknote } from 'lucide-react';

interface ModalsProps {
  // Add Stock Modal
  isAddStockOpen: boolean;
  onCloseAddStock: () => void;
  products: Product[];
  selectedProductIdForStock: string;
  onConfirmAddStock: (productId: string, quantityKg: number) => void;

  // New Product Modal
  isNewProductOpen: boolean;
  onCloseNewProduct: () => void;
  onConfirmNewProduct: (newProd: Partial<Product>) => void;

  // Profile Modal
  isProfileOpen: boolean;
  onCloseProfile: () => void;
}

export const ModalsContainer: React.FC<ModalsProps> = ({
  isAddStockOpen,
  onCloseAddStock,
  products,
  selectedProductIdForStock,
  onConfirmAddStock,
  isNewProductOpen,
  onCloseNewProduct,
  onConfirmNewProduct,
  isProfileOpen,
  onCloseProfile,
}) => {
  // Stock state
  const [stockProdId, setStockProdId] = useState(selectedProductIdForStock || products[0]?.id || '');
  const [addKg, setAddKg] = useState<number>(100);

  // New Product State
  const [prodName, setProdName] = useState('');
  const [prodCategory, setProdCategory] = useState<Product['category']>('Poultry Feed');
  const [prodPrice, setProdPrice] = useState<number>(350);
  const [prodInitialKg, setProdInitialKg] = useState<number>(500);

  const handleStockSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (stockProdId && addKg > 0) {
      onConfirmAddStock(stockProdId, addKg);
      onCloseAddStock();
    }
  };

  const handleNewProdSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (prodName) {
      onConfirmNewProduct({
        name: prodName,
        category: prodCategory,
        defaultPriceXAF: prodPrice,
        stockKg: prodInitialKg,
        minThresholdKg: 100,
        bagSizeKg: 50,
        code: `FED-${Math.floor(100 + Math.random() * 900)}`,
        image:
          'https://images.unsplash.com/photo-1516467508483-a7212febe31a?w=400&h=400&fit=crop&auto=format',
      });
      onCloseNewProduct();
      setProdName('');
    }
  };

  return (
    <>
      {/* ADD STOCK MODAL */}
      {isAddStockOpen && (
        <div className="fixed inset-0 bg-slate-900/70 backdrop-blur-xs z-50 flex items-center justify-center p-4 animate-in fade-in">
          <div className="bg-white rounded-3xl max-w-sm w-full p-4 shadow-2xl space-y-4 border border-slate-200">
            <div className="flex items-center justify-between border-b border-slate-100 pb-2.5">
              <div className="flex items-center space-x-2 text-[#1B4D3E]">
                <PackagePlus className="w-5 h-5" />
                <h3 className="text-sm font-extrabold uppercase tracking-wider">
                  Entrée de Stock (+ KG)
                </h3>
              </div>
              <button
                onClick={onCloseAddStock}
                className="p-1 rounded-full text-slate-400 hover:bg-slate-100"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <form onSubmit={handleStockSubmit} className="space-y-3">
              <div>
                <label className="text-[11px] font-bold text-slate-700 block mb-1">
                  Produit à Réapprovisionner:
                </label>
                <select
                  value={stockProdId || selectedProductIdForStock}
                  onChange={(e) => setStockProdId(e.target.value)}
                  className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2.5 text-xs font-bold text-slate-900 focus:outline-none focus:border-[#1B4D3E]"
                >
                  {products.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.name} ({p.stockKg} KG dispo)
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label className="text-[11px] font-bold text-slate-700 block mb-1">
                  Quantité à Ajouter (en KG):
                </label>
                <div className="flex items-center space-x-2">
                  <input
                    type="number"
                    min="1"
                    value={addKg}
                    onChange={(e) => setAddKg(Number(e.target.value))}
                    className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2.5 text-sm font-bold font-mono text-slate-900 focus:outline-none focus:border-[#1B4D3E]"
                  />
                  <span className="text-xs font-bold text-slate-500 font-mono">KG</span>
                </div>
              </div>

              {/* Quick Add presets */}
              <div className="flex space-x-1 pt-1">
                {[50, 100, 250, 500].map((preset) => (
                  <button
                    type="button"
                    key={preset}
                    onClick={() => setAddKg(preset)}
                    className="flex-1 bg-slate-100 hover:bg-slate-200 text-slate-700 font-mono font-bold text-[10px] py-1 rounded-lg"
                  >
                    +{preset}kg
                  </button>
                ))}
              </div>

              <div className="pt-2 flex space-x-2">
                <button
                  type="button"
                  onClick={onCloseAddStock}
                  className="flex-1 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold py-2.5 rounded-xl text-xs"
                >
                  Annuler
                </button>
                <button
                  type="submit"
                  className="flex-1 bg-[#1B4D3E] hover:bg-[#12372B] text-white font-bold py-2.5 rounded-xl text-xs shadow-md"
                >
                  Valider Ajout
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* NEW PRODUCT MODAL */}
      {isNewProductOpen && (
        <div className="fixed inset-0 bg-slate-900/70 backdrop-blur-xs z-50 flex items-center justify-center p-4 animate-in fade-in">
          <div className="bg-white rounded-3xl max-w-sm w-full p-4 shadow-2xl space-y-4 border border-slate-200">
            <div className="flex items-center justify-between border-b border-slate-100 pb-2.5">
              <div className="flex items-center space-x-2 text-[#1B4D3E]">
                <Plus className="w-5 h-5 text-amber-500" />
                <h3 className="text-sm font-extrabold uppercase tracking-wider">
                  Nouveau Produit d'Alimentation
                </h3>
              </div>
              <button
                onClick={onCloseNewProduct}
                className="p-1 rounded-full text-slate-400 hover:bg-slate-100"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <form onSubmit={handleNewProdSubmit} className="space-y-3">
              <div>
                <label className="text-[11px] font-bold text-slate-700 block mb-1">
                  Nom de l'Aliment:
                </label>
                <input
                  type="text"
                  required
                  placeholder="Ex: Aliment Porcelet Démarrage"
                  value={prodName}
                  onChange={(e) => setProdName(e.target.value)}
                  className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2.5 text-xs font-bold text-slate-900 focus:outline-none focus:border-[#1B4D3E]"
                />
              </div>

              <div>
                <label className="text-[11px] font-bold text-slate-700 block mb-1">
                  Catégorie:
                </label>
                <select
                  value={prodCategory}
                  onChange={(e) => setProdCategory(e.target.value as any)}
                  className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2.5 text-xs font-bold text-slate-900 focus:outline-none focus:border-[#1B4D3E]"
                >
                  <option value="Poultry Feed">Volaille (Poulet/Pondeuse)</option>
                  <option value="Cattle Feed">Bovins / Ruminants</option>
                  <option value="Pig Feed">Porcins</option>
                  <option value="Concentrates">Concentrés & Tourteaux</option>
                  <option value="Supplements">Prémix & Compléments</option>
                </select>
              </div>

              <div className="grid grid-cols-2 gap-2">
                <div>
                  <label className="text-[11px] font-bold text-slate-700 block mb-1">
                    Prix Unitaire (XAF/KG):
                  </label>
                  <input
                    type="number"
                    value={prodPrice}
                    onChange={(e) => setProdPrice(Number(e.target.value))}
                    className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2 text-xs font-mono font-bold text-slate-900"
                  />
                </div>
                <div>
                  <label className="text-[11px] font-bold text-slate-700 block mb-1">
                    Stock Initial (KG):
                  </label>
                  <input
                    type="number"
                    value={prodInitialKg}
                    onChange={(e) => setProdInitialKg(Number(e.target.value))}
                    className="w-full bg-slate-50 border border-slate-300 rounded-xl p-2 text-xs font-mono font-bold text-slate-900"
                  />
                </div>
              </div>

              <div className="pt-2 flex space-x-2">
                <button
                  type="button"
                  onClick={onCloseNewProduct}
                  className="flex-1 bg-slate-100 text-slate-700 font-bold py-2.5 rounded-xl text-xs"
                >
                  Annuler
                </button>
                <button
                  type="submit"
                  className="flex-1 bg-[#1B4D3E] text-white font-bold py-2.5 rounded-xl text-xs shadow-md"
                >
                  Créer Produit
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* OPERATOR PROFILE MODAL */}
      {isProfileOpen && (
        <div className="fixed inset-0 bg-slate-900/70 backdrop-blur-xs z-50 flex items-center justify-center p-4 animate-in fade-in">
          <div className="bg-white rounded-3xl max-w-sm w-full p-4 shadow-2xl space-y-4 border border-slate-200">
            <div className="flex items-center justify-between border-b border-slate-100 pb-2">
              <h3 className="text-xs font-extrabold text-slate-800 uppercase tracking-wider">
                Profil Opérateur
              </h3>
              <button
                onClick={onCloseProfile}
                className="p-1 rounded-full text-slate-400 hover:bg-slate-100"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="text-center space-y-2">
              <img
                src="https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&h=150&fit=crop&auto=format"
                alt="Jean-Luc"
                className="w-20 h-20 rounded-full mx-auto object-cover border-4 border-[#1B4D3E] shadow-md"
              />
              <div>
                <h4 className="text-base font-extrabold text-slate-900">Jean-Luc M.</h4>
                <p className="text-xs text-[#1B4D3E] font-bold">Caissier Principal</p>
                <p className="text-[10px] text-slate-500 font-medium mt-0.5">
                  Provenderie La Grâce - Agence Principale
                </p>
              </div>
            </div>

            <div className="bg-slate-50 p-3 rounded-2xl border border-slate-200 space-y-2 text-xs">
              <div className="flex justify-between">
                <span className="text-slate-500">Statut Caisse:</span>
                <span className="font-bold text-emerald-700 bg-emerald-100 px-2 py-0.5 rounded-full">
                  Ouverte
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Heure Prise Service:</span>
                <span className="font-bold font-mono">07:30</span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Devise Principale:</span>
                <span className="font-bold font-mono text-[#1B4D3E]">XAF (FCFA)</span>
              </div>
            </div>

            <button
              onClick={onCloseProfile}
              className="w-full bg-slate-900 text-white font-bold py-2.5 rounded-xl text-xs"
            >
              Fermer
            </button>
          </div>
        </div>
      )}
    </>
  );
};
