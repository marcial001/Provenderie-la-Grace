import React from 'react';
import { Calendar, ShieldCheck, Bell } from 'lucide-react';
import { CURRENT_OPERATOR } from '../data';

interface HeaderProps {
  onOpenProfile: () => void;
  lowStockCount: number;
  onNavigateLowStock: () => void;
}

export const Header: React.FC<HeaderProps> = ({
  onOpenProfile,
  lowStockCount,
  onNavigateLowStock,
}) => {
  const currentDateFormatted = new Date().toLocaleDateString('fr-FR', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });

  return (
    <header className="bg-[#1B4D3E] text-white px-4 pt-3 pb-3 shadow-md shrink-0 flex flex-col gap-2 relative z-20">
      {/* Top row with Brand and Operator profile */}
      <div className="flex items-center justify-between">
        <div className="flex items-center space-x-2.5">
          <div className="w-9 h-9 rounded-lg bg-amber-400/20 border border-amber-400/30 flex items-center justify-center text-amber-300 font-extrabold text-lg shadow-inner">
            🌾
          </div>
          <div>
            <h1 className="text-base font-extrabold tracking-tight text-white leading-tight">
              Provenderie La Grâce
            </h1>
            <div className="flex items-center text-[11px] text-emerald-200/90 gap-1 font-medium">
              <Calendar className="w-3 h-3 text-amber-300" />
              <span className="capitalize">{currentDateFormatted}</span>
            </div>
          </div>
        </div>

        <div className="flex items-center space-x-2">
          {/* Notification bell for low stock */}
          <button
            onClick={onNavigateLowStock}
            className="relative p-2 rounded-lg bg-emerald-800/60 hover:bg-emerald-800 transition text-amber-300 border border-emerald-700/60"
            title="Alerte Stock"
          >
            <Bell className="w-4 h-4" />
            {lowStockCount > 0 && (
              <span className="absolute -top-1 -right-1 bg-[#EF4444] text-white text-[9px] font-bold w-4 h-4 rounded-full flex items-center justify-center border border-[#1B4D3E]">
                {lowStockCount}
              </span>
            )}
          </button>

          {/* Cashier Avatar */}
          <button
            onClick={onOpenProfile}
            className="flex items-center space-x-1.5 bg-emerald-800/80 hover:bg-emerald-700/80 p-1 pr-2 rounded-full border border-emerald-600/50 transition text-left"
          >
            <img
              src={CURRENT_OPERATOR.avatar}
              alt={CURRENT_OPERATOR.name}
              className="w-7 h-7 rounded-full object-cover border border-amber-400/60"
            />
            <div className="hidden sm:block">
              <p className="text-[11px] font-bold text-white leading-none">
                {CURRENT_OPERATOR.name}
              </p>
              <p className="text-[9px] text-emerald-200 leading-none mt-0.5">Caissier</p>
            </div>
            <ShieldCheck className="w-3.5 h-3.5 text-amber-300" />
          </button>
        </div>
      </div>
    </header>
  );
};
