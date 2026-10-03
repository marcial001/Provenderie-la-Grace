import React, { useState } from 'react';
import { Product, CartItem } from '../data';
import { Plus, Minus, Edit2, Trash2, CheckCircle, CreditCard, Smartphone, Banknote, Printer, ShoppingBag, ArrowRight } from 'lucide-react';

interface POSProps {
  products: Product[];
  cart: CartItem[];
  setCart: React.Dispatch<React.SetStateAction<CartItem[]>>;
  onConfirmSale: (paymentMethod: string, totalAmount: number, items: CartItem[]) => void;
}

export const POSScreen: React.FC<POSProps> = ({
  products,
  cart,
  setCart,
  onConfirmSale,
}) => {
  const [paymentMethod, setPaymentMethod] = useState<'Cash' | 'Mobile Money' | 'Credit'>('Cash');
  const [editingPriceIndex, setEditingPriceIndex] = useState<number | null>(null);
  const [tempCustomPrice, setTempCustomPrice] = useState<string>('');
  const [quickAddKg, setTempQuickAddKg] = useState<number>(25);

  // Quick category selection in POS
  const [selectedCat, setSelectedCat] = useState<string>('All');
  const filteredProducts = products.filter(
    (p) => selectedCat === 'All' || p.category === selectedCat
  );

  // Cart operations
  const handleAddToCart = (product: Product, kg: number = 25) => {
    setCart((prev) => {
      const existing = prev.find((item) => item.product.id === product.id);
      if (existing) {
        return prev.map((item) =>
          item.product.id === product.id
            ? { ...item, quantityKg: item.quantityKg + kg }
            : item
        );
      }
      return [
        ...prev,
        { product, quantityKg: kg, customPriceXAF: product.defaultPriceXAF },
      ];
    });
  };

  const updateQuantity = (index: number, delta: number) => {
    setCart((prev) => {
      const updated = [...prev];
      const current = updated[index];
      const newQty = current.quantityKg + delta;
      if (newQty <= 0) {
        return updated.filter((_, i) => i !== index);
      }
      updated[index] = { ...current, quantityKg: newQty };
      return updated;
    });
  };

  const handleStartEditPrice = (index: number, currentPrice: number) => {
    setEditingPriceIndex(index);
    setTempCustomPrice(currentPrice.toString());
  };

  const handleSaveCustomPrice = (index: number) => {
    const val = parseFloat(tempCustomPrice);
    if (!isNaN(val) && val >= 0) {
      setCart((prev) => {
        const updated = [...prev];
        updated[index] = { ...updated[index], customPriceXAF: val };
        return updated;
      });
    }
    setEditingPriceIndex(null);
  };

  const handleRemoveCartItem = (index: number) => {
    setCart((prev) => prev.filter((_, i) => i !== index));
  };

  // Calculations
  const totalCartXAF = cart.reduce(
    (sum, item) => sum + item.quantityKg * item.customPriceXAF,
    0
  );
  const totalWeightKg = cart.reduce((sum, item) => sum + item.quantityKg, 0);

  return (
    <div className="p-3 space-y-4 pb-12">
      {/* Quick Quantity Selector Toggle */}
      <div className="bg-white p-2.5 rounded-2xl border border-slate-200 shadow-sm flex items-center justify-between">
        <span className="text-xs font-bold text-slate-700 flex items-center gap-1">
          <ShoppingBag className="w-4 h-4 text-[#1B4D3E]" /> Pas d'ajout rapide (KG):
        </span>
        <div className="flex space-x-1">
          {[10, 25, 50, 100].map((kg) => (
            <button
              key={kg}
              onClick={() => setTempQuickAddKg(kg)}
              className={`px-2.5 py-1 rounded-lg text-xs font-mono font-bold transition ${
                quickAddKg === kg
                  ? 'bg-[#1B4D3E] text-white shadow-sm'
                  : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
              }`}
            >
              +{kg} KG
            </button>
          ))}
        </div>
      </div>

      {/* Product Selection List / Grid */}
      <div className="space-y-2">
        <div className="flex items-center justify-between px-1">
          <h2 className="text-xs font-bold uppercase tracking-wider text-slate-500">
            Sélectionner les Produits
          </h2>
          <span className="text-[11px] text-slate-400 font-mono">
            {filteredProducts.length} articles
          </span>
        </div>

        {/* Category Pills */}
        <div className="flex space-x-1.5 overflow-x-auto pb-1 custom-scrollbar">
          {['All', 'Poultry Feed', 'Cattle Feed', 'Pig Feed', 'Concentrates'].map(
            (cat) => (
              <button
                key={cat}
                onClick={() => setSelectedCat(cat)}
                className={`px-2.5 py-1 rounded-full text-[10px] font-bold shrink-0 transition ${
                  selectedCat === cat
                    ? 'bg-slate-800 text-white'
                    : 'bg-white border border-slate-200 text-slate-600'
                }`}
              >
                {cat === 'All' ? 'Tous' : cat}
              </button>
            )
          )}
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 max-h-[260px] overflow-y-auto custom-scrollbar p-0.5">
          {filteredProducts.map((product) => {
            const inCart = cart.find((i) => i.product.id === product.id);
            return (
              <div
                key={product.id}
                className="bg-white p-2.5 rounded-xl border border-slate-200 shadow-sm flex items-center justify-between space-x-2 hover:border-emerald-400 transition"
              >
                <div className="flex items-center space-x-2 min-w-0">
                  <img
                    src={product.image}
                    alt={product.name}
                    className="w-10 h-10 rounded-lg object-cover border border-slate-200 shrink-0"
                  />
                  <div className="min-w-0">
                    <p className="text-xs font-bold text-slate-900 leading-tight truncate">
                      {product.name}
                    </p>
                    <p className="text-[10px] text-slate-500 font-mono">
                      {product.defaultPriceXAF} XAF / KG •{' '}
                      <span
                        className={
                          product.stockKg < 50
                            ? 'text-red-500 font-bold'
                            : 'text-emerald-700'
                        }
                      >
                        {product.stockKg} KG rest.
                      </span>
                    </p>
                  </div>
                </div>

                <button
                  onClick={() => handleAddToCart(product, quickAddKg)}
                  className="bg-[#1B4D3E] hover:bg-[#12372B] active:scale-90 text-white p-2 rounded-xl text-xs font-bold shrink-0 flex items-center space-x-1 shadow-sm transition"
                >
                  <Plus className="w-3.5 h-3.5 text-amber-300" />
                  <span className="font-mono text-[11px]">+{quickAddKg}kg</span>
                </button>
              </div>
            );
          })}
        </div>
      </div>

      {/* Shopping Cart Drawer / Summary Section */}
      <div className="bg-white rounded-2xl border-2 border-[#1B4D3E] shadow-md p-3.5 space-y-3">
        <div className="flex items-center justify-between border-b border-slate-100 pb-2">
          <div className="flex items-center space-x-2">
            <div className="p-1.5 bg-emerald-100 rounded-lg text-[#1B4D3E]">
              <ShoppingBag className="w-4 h-4" />
            </div>
            <div>
              <h3 className="text-xs font-extrabold text-slate-900 uppercase tracking-wider">
                Panier de Vente ({cart.length} articles)
              </h3>
              <p className="text-[10px] text-slate-500 font-mono">
                Poids Total: <span className="font-bold text-slate-800">{totalWeightKg} KG</span>
              </p>
            </div>
          </div>

          {cart.length > 0 && (
            <button
              onClick={() => setCart([])}
              className="text-[10px] text-red-500 hover:underline font-bold"
            >
              Vider le panier
            </button>
          )}
        </div>

        {/* Selected Cart Items List */}
        {cart.length === 0 ? (
          <div className="text-center py-6 bg-slate-50 rounded-xl border border-dashed border-slate-200">
            <ShoppingBag className="w-8 h-8 text-slate-300 mx-auto mb-1" />
            <p className="text-xs font-bold text-slate-500">Le panier est vide</p>
            <p className="text-[10px] text-slate-400">
              Cliquez sur un produit ci-dessus pour l'ajouter à la vente.
            </p>
          </div>
        ) : (
          <div className="space-y-2.5 max-h-[300px] overflow-y-auto custom-scrollbar pr-1">
            {cart.map((item, index) => {
              const itemTotal = item.quantityKg * item.customPriceXAF;
              const isPriceOverridden =
                item.customPriceXAF !== item.product.defaultPriceXAF;

              return (
                <div
                  key={`${item.product.id}-${index}`}
                  className="bg-slate-50 p-2.5 rounded-xl border border-slate-200 space-y-2"
                >
                  <div className="flex items-start justify-between">
                    <div className="min-w-0 pr-2">
                      <h4 className="text-xs font-bold text-slate-900 leading-snug">
                        {item.product.name}
                      </h4>
                      <p className="text-[10px] text-slate-500 font-mono">
                        Code: {item.product.code}
                      </p>
                    </div>

                    <button
                      onClick={() => handleRemoveCartItem(index)}
                      className="text-slate-400 hover:text-red-500 transition p-1"
                      title="Supprimer"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                    </button>
                  </div>

                  {/* Quantity Controls & Price Input Field with EDIT Icon */}
                  <div className="flex items-center justify-between gap-2 pt-1 border-t border-slate-200/60">
                    {/* (- / +) Quantity controls in KG */}
                    <div className="flex items-center bg-white border border-slate-300 rounded-lg shadow-sm">
                      <button
                        onClick={() => updateQuantity(index, -5)}
                        className="p-1 hover:bg-slate-100 text-slate-700 transition"
                        title="-5 KG"
                      >
                        <Minus className="w-3.5 h-3.5" />
                      </button>
                      <span className="px-2 text-xs font-extrabold text-slate-900 font-mono min-w-[50px] text-center">
                        {item.quantityKg} KG
                      </span>
                      <button
                        onClick={() => updateQuantity(index, 5)}
                        className="p-1 hover:bg-slate-100 text-slate-700 transition"
                        title="+5 KG"
                      >
                        <Plus className="w-3.5 h-3.5" />
                      </button>
                    </div>

                    {/* Customizable Unit Price Field with Edit Icon */}
                    <div className="flex items-center space-x-1">
                      {editingPriceIndex === index ? (
                        <div className="flex items-center space-x-1 bg-white border border-[#1B4D3E] p-0.5 rounded-lg shadow-sm">
                          <input
                            type="number"
                            value={tempCustomPrice}
                            onChange={(e) => setTempCustomPrice(e.target.value)}
                            className="w-16 px-1 text-xs font-bold text-slate-900 font-mono focus:outline-none"
                            autoFocus
                          />
                          <span className="text-[9px] font-bold text-slate-500">FCFA</span>
                          <button
                            onClick={() => handleSaveCustomPrice(index)}
                            className="bg-[#1B4D3E] text-white p-1 rounded hover:bg-emerald-800"
                          >
                            <CheckCircle className="w-3 h-3" />
                          </button>
                        </div>
                      ) : (
                        <button
                          onClick={() =>
                            handleStartEditPrice(index, item.customPriceXAF)
                          }
                          className={`flex items-center space-x-1 px-2 py-1 rounded-lg text-xs font-mono font-bold transition border ${
                            isPriceOverridden
                              ? 'bg-amber-100 text-amber-900 border-amber-300'
                              : 'bg-white text-slate-800 border-slate-300 hover:border-slate-400'
                          }`}
                          title="Modifier le prix de vente"
                        >
                          <span>{item.customPriceXAF} XAF/KG</span>
                          <Edit2 className="w-3 h-3 text-[#F59E0B]" />
                        </button>
                      )}
                    </div>
                  </div>

                  {/* Subtotal line */}
                  <div className="flex justify-between items-center text-xs font-mono font-bold text-slate-800 pt-0.5">
                    <span className="text-[10px] text-slate-500 font-sans font-normal">
                      Sous-total ({item.quantityKg} KG × {item.customPriceXAF} XAF)
                    </span>
                    <span className="text-[#1B4D3E]">
                      {itemTotal.toLocaleString('fr-FR')} XAF
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        )}

        {/* Total Calculation Auto-updates */}
        <div className="bg-[#1B4D3E] text-white p-3 rounded-xl shadow-inner space-y-1">
          <div className="flex justify-between items-center text-xs text-emerald-200">
            <span>Nombre d'articles:</span>
            <span className="font-mono font-bold">{cart.length}</span>
          </div>
          <div className="flex justify-between items-center text-xs text-emerald-200">
            <span>Poids Total à livrer:</span>
            <span className="font-mono font-bold text-amber-300">{totalWeightKg} KG</span>
          </div>
          <div className="flex justify-between items-baseline pt-1.5 border-t border-emerald-700/80">
            <span className="text-xs font-extrabold uppercase tracking-wider text-emerald-100">
              Total à Payer:
            </span>
            <span className="text-xl font-black font-mono text-amber-300">
              {totalCartXAF.toLocaleString('fr-FR')} <span className="text-xs text-white">XAF</span>
            </span>
          </div>
        </div>

        {/* Payment Options (Selectable Radio Buttons) */}
        <div className="space-y-1.5">
          <label className="text-[11px] font-bold text-slate-700 uppercase tracking-wider block">
            Mode de Paiement:
          </label>
          <div className="grid grid-cols-3 gap-2">
            {[
              { id: 'Cash', label: 'Espèces', icon: Banknote },
              { id: 'Mobile Money', label: 'Mobile (MTN/Orange)', icon: Smartphone },
              { id: 'Credit', label: 'Crédit / Dette', icon: CreditCard },
            ].map((method) => {
              const Icon = method.icon;
              const isSelected = paymentMethod === method.id;
              return (
                <button
                  key={method.id}
                  type="button"
                  onClick={() => setPaymentMethod(method.id as any)}
                  className={`p-2 rounded-xl border flex flex-col items-center justify-center text-center transition ${
                    isSelected
                      ? 'bg-emerald-50 border-[#1B4D3E] text-[#1B4D3E] font-bold shadow-sm'
                      : 'bg-white border-slate-200 text-slate-600 hover:bg-slate-50'
                  }`}
                >
                  <Icon className="w-4 h-4 mb-1" />
                  <span className="text-[10px] leading-tight">{method.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Action Button: Large full-width primary green button "Confirm Sale & Print Receipt" */}
        <button
          disabled={cart.length === 0}
          onClick={() => onConfirmSale(paymentMethod, totalCartXAF, cart)}
          className={`w-full py-3 px-4 rounded-xl text-xs font-extrabold uppercase tracking-wider flex items-center justify-center space-x-2 shadow-lg transition active:scale-95 ${
            cart.length > 0
              ? 'bg-[#1B4D3E] hover:bg-[#12372B] text-white cursor-pointer border border-emerald-800'
              : 'bg-slate-200 text-slate-400 cursor-not-allowed'
          }`}
        >
          <Printer className="w-4 h-4 text-amber-300" />
          <span>Valider Vente & Imprimer Reçu</span>
          <ArrowRight className="w-4 h-4 text-amber-300" />
        </button>
      </div>
    </div>
  );
};
