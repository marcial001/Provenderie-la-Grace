import React from 'react';
import { TrendingUp, Package, AlertTriangle, Coins, Plus, ShoppingBag, FileSpreadsheet, AlertOctagon, ArrowRight } from 'lucide-react';
import { Product } from '../data';

interface DashboardProps {
  products: Product[];
  onNewSale: () => void;
  onAddStock: (productId?: string) => void;
  onGenerateReport: () => void;
  onGoToInventory: () => void;
}

export const DashboardScreen: React.FC<DashboardProps> = ({
  products,
  onNewSale,
  onAddStock,
  onGenerateReport,
  onGoToInventory,
}) => {
  // Calculations
  const lowStockItems = products.filter((p) => p.stockKg <= p.minThresholdKg);
  const totalStockKg = products.reduce((acc, p) => acc + p.stockKg, 0);
  
  // Mock daily stats
  const totalSalesTodayXAF = 310000;
  const todayProfitXAF = 68200;

  return (
    <div className="p-4 space-y-4 pb-6">
      {/* 2x2 Grid Key Metrics */}
      <div className="grid grid-cols-2 gap-3">
        {/* Total Sales */}
        <div className="bg-white p-3.5 rounded-2xl border border-slate-200/80 shadow-sm flex flex-col justify-between relative overflow-hidden">
          <div className="flex items-center justify-between mb-1">
            <span className="text-[11px] font-semibold text-slate-500 uppercase tracking-wider">
              Ventes du Jour
            </span>
            <div className="p-1.5 rounded-lg bg-emerald-50 text-[#1B4D3E]">
              <TrendingUp className="w-4 h-4" />
            </div>
          </div>
          <div>
            <div className="text-base font-extrabold text-slate-900 font-mono">
              {totalSalesTodayXAF.toLocaleString('fr-FR')} <span className="text-xs text-[#1B4D3E]">FCFA</span>
            </div>
            <p className="text-[10px] text-emerald-600 font-medium mt-0.5 flex items-center gap-0.5">
              <span>↑ +12%</span> vs hier
            </p>
          </div>
        </div>

        {/* Total Stock */}
        <div className="bg-white p-3.5 rounded-2xl border border-slate-200/80 shadow-sm flex flex-col justify-between relative overflow-hidden">
          <div className="flex items-center justify-between mb-1">
            <span className="text-[11px] font-semibold text-slate-500 uppercase tracking-wider">
              Stock Total
            </span>
            <div className="p-1.5 rounded-lg bg-blue-50 text-blue-700">
              <Package className="w-4 h-4" />
            </div>
          </div>
          <div>
            <div className="text-base font-extrabold text-slate-900 font-mono">
              {totalStockKg.toLocaleString('fr-FR')} <span className="text-xs text-blue-600">KG</span>
            </div>
            <p className="text-[10px] text-slate-500 font-medium mt-0.5">
              {products.length} références actifs
            </p>
          </div>
        </div>

        {/* Low Stock Items */}
        <div 
          onClick={onGoToInventory}
          className="bg-white p-3.5 rounded-2xl border border-red-200 shadow-sm flex flex-col justify-between relative overflow-hidden cursor-pointer hover:bg-red-50/20 transition"
        >
          <div className="flex items-center justify-between mb-1">
            <span className="text-[11px] font-semibold text-slate-500 uppercase tracking-wider">
              Stock Critique
            </span>
            <div className="p-1.5 rounded-lg bg-red-100 text-[#EF4444]">
              <AlertTriangle className="w-4 h-4" />
            </div>
          </div>
          <div>
            <div className="flex items-baseline gap-1.5">
              <span className="text-xl font-extrabold text-[#EF4444] font-mono">
                {lowStockItems.length}
              </span>
              <span className="text-[11px] font-bold text-red-600 bg-red-100 px-1.5 py-0.5 rounded-full">
                Articles
              </span>
            </div>
            <p className="text-[10px] text-red-600 font-medium mt-0.5 flex items-center justify-between">
              <span>Seuil minimum atteint</span>
              <ArrowRight className="w-3 h-3 text-red-500" />
            </p>
          </div>
        </div>

        {/* Today's Profit */}
        <div className="bg-white p-3.5 rounded-2xl border border-slate-200/80 shadow-sm flex flex-col justify-between relative overflow-hidden">
          <div className="flex items-center justify-between mb-1">
            <span className="text-[11px] font-semibold text-slate-500 uppercase tracking-wider">
              Bénéfice Estimé
            </span>
            <div className="p-1.5 rounded-lg bg-amber-50 text-[#F59E0B]">
              <Coins className="w-4 h-4" />
            </div>
          </div>
          <div>
            <div className="text-base font-extrabold text-slate-900 font-mono">
              {todayProfitXAF.toLocaleString('fr-FR')} <span className="text-xs text-amber-600">FCFA</span>
            </div>
            <p className="text-[10px] text-amber-700 font-medium mt-0.5">
              Marge moyenne: 22%
            </p>
          </div>
        </div>
      </div>

      {/* Alert Section Banner (Red highlighted for items below threshold) */}
      {lowStockItems.length > 0 && (
        <div className="bg-gradient-to-r from-[#EF4444] to-red-600 text-white rounded-2xl p-3.5 shadow-md relative overflow-hidden border border-red-700">
          <div className="flex items-start space-x-2.5">
            <div className="p-1.5 bg-white/20 rounded-xl backdrop-blur-sm shrink-0 mt-0.5">
              <AlertOctagon className="w-5 h-5 text-white animate-bounce" />
            </div>
            <div className="flex-1">
              <div className="flex items-center justify-between">
                <h3 className="text-xs font-bold uppercase tracking-wider text-red-100">
                  Alerte Stock Critique!
                </h3>
                <span className="text-[10px] bg-white text-red-700 font-extrabold px-1.5 py-0.5 rounded-md">
                  RÉAPPROVISIONNER
                </span>
              </div>

              <div className="mt-1.5 space-y-1">
                {lowStockItems.slice(0, 2).map((item) => (
                  <div
                    key={item.id}
                    className="flex items-center justify-between bg-black/15 px-2.5 py-1 rounded-lg text-xs font-semibold text-white border border-white/10"
                  >
                    <span className="truncate max-w-[190px]">{item.name}</span>
                    <span className="font-mono bg-white/20 text-white px-1.5 py-0.5 rounded text-[11px] font-bold shrink-0">
                      Reste {item.stockKg} KG !
                    </span>
                  </div>
                ))}
              </div>

              {lowStockItems.length > 2 && (
                <p className="text-[10px] text-red-100 font-medium mt-1">
                  + {lowStockItems.length - 2} autres produits en alerte stock
                </p>
              )}
            </div>
          </div>
        </div>
      )}

      {/* Quick Action Buttons */}
      <div>
        <h2 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-2 px-1">
          Actions Rapides
        </h2>
        <div className="grid grid-cols-3 gap-2.5">
          <button
            onClick={onNewSale}
            className="bg-[#1B4D3E] hover:bg-[#12372B] active:scale-95 text-white p-3 rounded-2xl shadow-sm flex flex-col items-center justify-center text-center transition border border-emerald-800"
          >
            <div className="w-8 h-8 rounded-full bg-white/15 flex items-center justify-center mb-1.5">
              <ShoppingBag className="w-4 h-4 text-amber-300" />
            </div>
            <span className="text-xs font-bold">Nouvelle Vente</span>
            <span className="text-[9px] text-emerald-200 mt-0.5">(POS +)</span>
          </button>

          <button
            onClick={() => onAddStock()}
            className="bg-white hover:bg-slate-50 active:scale-95 text-slate-800 p-3 rounded-2xl shadow-sm flex flex-col items-center justify-center text-center transition border border-slate-200"
          >
            <div className="w-8 h-8 rounded-full bg-emerald-100 flex items-center justify-center mb-1.5 text-[#1B4D3E]">
              <Plus className="w-4 h-4" />
            </div>
            <span className="text-xs font-bold text-slate-900">Ajouter Stock</span>
            <span className="text-[9px] text-slate-500 mt-0.5">(Entrée +)</span>
          </button>

          <button
            onClick={onGenerateReport}
            className="bg-white hover:bg-slate-50 active:scale-95 text-slate-800 p-3 rounded-2xl shadow-sm flex flex-col items-center justify-center text-center transition border border-slate-200"
          >
            <div className="w-8 h-8 rounded-full bg-amber-100 flex items-center justify-center mb-1.5 text-amber-700">
              <FileSpreadsheet className="w-4 h-4" />
            </div>
            <span className="text-xs font-bold text-slate-900">Générer Rapport</span>
            <span className="text-[9px] text-slate-500 mt-0.5">(Export PDF)</span>
          </button>
        </div>
      </div>

      {/* Quick Top Selling Feed Products Preview */}
      <div className="bg-white rounded-2xl p-3.5 border border-slate-200 shadow-sm space-y-2.5">
        <div className="flex items-center justify-between">
          <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider">
            Aperçu Rapide du Stock
          </h3>
          <button
            onClick={onGoToInventory}
            className="text-[11px] font-bold text-[#1B4D3E] hover:underline flex items-center gap-0.5"
          >
            Voir tout ({products.length}) <ArrowRight className="w-3 h-3" />
          </button>
        </div>

        <div className="divide-y divide-slate-100">
          {products.slice(0, 4).map((product) => {
            const isCritical = product.stockKg <= product.minThresholdKg;
            return (
              <div key={product.id} className="py-2 flex items-center justify-between">
                <div className="flex items-center space-x-2.5">
                  <img
                    src={product.image}
                    alt={product.name}
                    className="w-9 h-9 rounded-xl object-cover border border-slate-200"
                  />
                  <div>
                    <h4 className="text-xs font-bold text-slate-900 leading-tight">
                      {product.name}
                    </h4>
                    <span className="text-[10px] text-slate-500 font-mono">
                      {product.defaultPriceXAF} FCFA / KG
                    </span>
                  </div>
                </div>

                <div className="text-right">
                  <span
                    className={`inline-block text-[11px] font-bold px-2 py-0.5 rounded-full font-mono ${
                      isCritical
                        ? 'bg-red-100 text-[#EF4444] border border-red-200'
                        : 'bg-emerald-100 text-[#1B4D3E]'
                    }`}
                  >
                    {product.stockKg} KG
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};
