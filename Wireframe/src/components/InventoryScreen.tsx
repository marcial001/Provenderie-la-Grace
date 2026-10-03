import React, { useState } from 'react';
import { Search, Plus, Filter, AlertCircle, ShoppingBag, CheckCircle2 } from 'lucide-react';
import { Product } from '../data';

interface InventoryProps {
  products: Product[];
  onAddToCart: (product: Product, quantityKg: number) => void;
  onAddStock: (productId: string) => void;
  onOpenNewProductModal: () => void;
}

export const InventoryScreen: React.FC<InventoryProps> = ({
  products,
  onAddToCart,
  onAddStock,
  onOpenNewProductModal,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<string>('All');

  const categories = [
    'All',
    'Poultry Feed',
    'Cattle Feed',
    'Pig Feed',
    'Concentrates',
    'Supplements',
  ];

  const filteredProducts = products.filter((p) => {
    const matchesCategory =
      selectedCategory === 'All' || p.category === selectedCategory;
    const matchesSearch =
      p.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      p.code.toLowerCase().includes(searchQuery.toLowerCase());
    return matchesCategory && matchesSearch;
  });

  return (
    <div className="p-4 space-y-3 pb-8">
      {/* Search and Add Header */}
      <div className="flex items-center space-x-2">
        <div className="relative flex-1">
          <Search className="w-4 h-4 absolute left-3 top-3 text-slate-400" />
          <input
            type="text"
            placeholder="Chercher aliment, code..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full bg-white border border-slate-200 rounded-xl pl-9 pr-3 py-2 text-xs text-slate-900 focus:outline-none focus:border-[#1B4D3E] shadow-sm font-medium"
          />
          {searchQuery && (
            <button
              onClick={() => setSearchQuery('')}
              className="absolute right-3 top-2.5 text-xs text-slate-400 font-bold hover:text-slate-600"
            >
              ✕
            </button>
          )}
        </div>

        <button
          onClick={onOpenNewProductModal}
          className="bg-[#1B4D3E] hover:bg-[#12372B] text-white p-2.5 rounded-xl shadow-sm flex items-center justify-center space-x-1 shrink-0 active:scale-95 transition"
          title="Ajouter Nouveau Produit"
        >
          <Plus className="w-4 h-4 text-amber-300" />
          <span className="text-xs font-bold hidden sm:inline">Créer</span>
        </button>
      </div>

      {/* Category Filter Chips */}
      <div className="flex items-center space-x-1.5 overflow-x-auto pb-1 custom-scrollbar -mx-4 px-4">
        <Filter className="w-3.5 h-3.5 text-slate-400 shrink-0 mr-0.5" />
        {categories.map((cat) => {
          const isSelected = selectedCategory === cat;
          const displayLabel = cat === 'All' ? 'Tous' : cat;
          return (
            <button
              key={cat}
              onClick={() => setSelectedCategory(cat)}
              className={`px-3 py-1.5 rounded-full text-[11px] font-bold shrink-0 transition-all ${
                isSelected
                  ? 'bg-[#1B4D3E] text-white shadow-sm'
                  : 'bg-white border border-slate-200 text-slate-600 hover:bg-slate-50'
              }`}
            >
              {displayLabel}
            </button>
          );
        })}
      </div>

      {/* Stock Summary Header */}
      <div className="flex items-center justify-between text-xs text-slate-500 font-medium px-1">
        <span>{filteredProducts.length} produit(s) trouvé(s)</span>
        <span className="text-red-500 font-bold flex items-center gap-1">
          <span className="w-2 h-2 rounded-full bg-red-500 animate-pulse"></span>
          Critique: &lt; 50 KG
        </span>
      </div>

      {/* Product List Cards */}
      <div className="space-y-3">
        {filteredProducts.map((product) => {
          const isCritical = product.stockKg < 50;
          return (
            <div
              key={product.id}
              className={`bg-white rounded-2xl p-3.5 border transition-all shadow-sm relative overflow-hidden ${
                isCritical
                  ? 'border-[#EF4444] bg-red-50/10 shadow-red-100/50'
                  : 'border-slate-200/90 hover:border-emerald-300'
              }`}
            >
              {/* Top Banner highlight for Critical item */}
              {isCritical && (
                <div className="bg-[#EF4444] text-white text-[10px] font-extrabold uppercase px-2.5 py-0.5 rounded-br-lg absolute top-0 left-0 flex items-center space-x-1">
                  <AlertCircle className="w-3 h-3" />
                  <span>STOCK CRITIQUE (&lt; 50 KG)</span>
                </div>
              )}

              <div className={`flex space-x-3 ${isCritical ? 'mt-3' : ''}`}>
                {/* Product Thumbnail Image */}
                <div className="relative shrink-0">
                  <img
                    src={product.image}
                    alt={product.name}
                    className="w-20 h-20 rounded-xl object-cover border border-slate-200 shadow-inner"
                  />
                  <span className="absolute bottom-1 right-1 bg-slate-900/80 text-white text-[9px] font-mono font-bold px-1 rounded">
                    {product.code}
                  </span>
                </div>

                {/* Main Details */}
                <div className="flex-1 flex flex-col justify-between min-w-0">
                  <div>
                    <div className="flex items-start justify-between">
                      <h3 className="text-xs font-extrabold text-slate-900 leading-snug line-clamp-2">
                        {product.name}
                      </h3>
                    </div>
                    <span className="text-[10px] text-slate-500 font-medium block mt-0.5">
                      Sacs de {product.bagSizeKg} KG • {product.category}
                    </span>
                  </div>

                  {/* Stock & Price Badges */}
                  <div className="flex items-center justify-between mt-2 pt-2 border-t border-slate-100">
                    <div>
                      <span className="text-[10px] text-slate-400 font-semibold block">Prix par KG</span>
                      <span className="text-sm font-extrabold text-slate-900 font-mono">
                        {product.defaultPriceXAF}{' '}
                        <span className="text-[10px] text-slate-500 font-normal">XAF / KG</span>
                      </span>
                    </div>

                    <div className="text-right">
                      <span className="text-[10px] text-slate-400 font-semibold block">Disponible</span>
                      <span
                        className={`inline-flex items-center gap-1 text-xs font-mono font-extrabold px-2 py-0.5 rounded-full ${
                          isCritical
                            ? 'bg-red-100 text-[#EF4444] border border-red-200'
                            : 'bg-emerald-100 text-[#1B4D3E] border border-emerald-200'
                        }`}
                      >
                        {isCritical ? (
                          <AlertCircle className="w-3 h-3 text-[#EF4444]" />
                        ) : (
                          <CheckCircle2 className="w-3 h-3 text-[#1B4D3E]" />
                        )}
                        {product.stockKg} KG
                      </span>
                    </div>
                  </div>
                </div>
              </div>

              {/* Action bar on card bottom */}
              <div className="mt-3 pt-2.5 border-t border-slate-100 flex items-center justify-between space-x-2">
                <button
                  onClick={() => onAddStock(product.id)}
                  className="flex-1 bg-slate-100 hover:bg-slate-200 text-slate-700 font-bold py-1.5 px-3 rounded-xl text-xs flex items-center justify-center space-x-1 transition active:scale-95"
                >
                  <Plus className="w-3.5 h-3.5 text-[#1B4D3E]" />
                  <span>Réappro. Stock</span>
                </button>

                <button
                  onClick={() => onAddToCart(product, 25)}
                  className="flex-1 bg-[#1B4D3E] hover:bg-[#12372B] text-white font-bold py-1.5 px-3 rounded-xl text-xs flex items-center justify-center space-x-1 shadow-sm transition active:scale-95"
                >
                  <ShoppingBag className="w-3.5 h-3.5 text-amber-300" />
                  <span>+ Vendre POS (25 KG)</span>
                </button>
              </div>
            </div>
          );
        })}

        {filteredProducts.length === 0 && (
          <div className="bg-white rounded-2xl p-8 text-center border border-slate-200">
            <p className="text-sm font-bold text-slate-700">Aucun produit trouvé</p>
            <p className="text-xs text-slate-400 mt-1">
              Essayez un autre mot-clé ou modifiez les filtres de catégorie.
            </p>
          </div>
        )}
      </div>
    </div>
  );
};
