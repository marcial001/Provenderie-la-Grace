import React from 'react';
import { Home, Package, ShoppingCart, BarChart3, User } from 'lucide-react';

export type NavTab = 'dashboard' | 'inventory' | 'pos' | 'reports' | 'profile';

interface NavbarProps {
  activeTab: NavTab;
  setActiveTab: (tab: NavTab) => void;
  cartCount: number;
}

export const Navbar: React.FC<NavbarProps> = ({ activeTab, setActiveTab, cartCount }) => {
  const navItems = [
    { id: 'dashboard' as NavTab, label: 'Accueil', icon: Home },
    { id: 'inventory' as NavTab, label: 'Stocks', icon: Package },
    { id: 'pos' as NavTab, label: 'Caisse', icon: ShoppingCart, badge: cartCount },
    { id: 'reports' as NavTab, label: 'Rapports', icon: BarChart3 },
    { id: 'profile' as NavTab, label: 'Profil', icon: User },
  ];

  return (
    <div className="bg-white border-t border-slate-200 px-2 py-1.5 flex justify-around items-center shrink-0 z-30 shadow-lg">
      {navItems.map((item) => {
        const Icon = item.icon;
        const isActive = activeTab === item.id;
        return (
          <button
            key={item.id}
            onClick={() => setActiveTab(item.id)}
            className={`flex flex-col items-center justify-center py-1 px-2 rounded-xl transition-all duration-150 relative ${
              isActive
                ? 'text-[#1B4D3E] font-bold scale-105'
                : 'text-slate-500 hover:text-slate-800 font-medium'
            }`}
          >
            <div className="relative">
              <Icon className={`w-5 h-5 ${isActive ? 'stroke-[2.5px]' : 'stroke-[1.8px]'}`} />
              {item.badge !== undefined && item.badge > 0 && (
                <span className="absolute -top-1.5 -right-2 bg-[#EF4444] text-white text-[10px] font-bold rounded-full w-4 h-4 flex items-center justify-center animate-pulse">
                  {item.badge}
                </span>
              )}
            </div>
            <span className="text-[10px] mt-0.5 tracking-tight">{item.label}</span>
            {isActive && (
              <span className="w-1.5 h-1.5 bg-[#1B4D3E] rounded-full mt-0.5"></span>
            )}
          </button>
        );
      })}
    </div>
  );
};
