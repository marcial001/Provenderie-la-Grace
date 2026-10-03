import React, { useState } from 'react';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
  CartesianGrid,
} from 'recharts';
import {
  FileText,
  FileSpreadsheet,
  Calendar,
  History,
  TrendingUp,
  Download,
  ShieldAlert,
  Search,
} from 'lucide-react';
import { SALES_CHART_DATA, AuditLog } from '../data';

interface ReportsProps {
  auditLogs: AuditLog[];
  onExportPDF: () => void;
  onExportExcel: () => void;
}

export const ReportsScreen: React.FC<ReportsProps> = ({
  auditLogs,
  onExportPDF,
  onExportExcel,
}) => {
  const [dateRange, setDateRange] = useState<'Daily' | 'Weekly' | 'Monthly' | 'Yearly'>('Weekly');
  const [logFilter, setLogFilter] = useState<string>('');

  const chartData = SALES_CHART_DATA[dateRange];

  // Calculate total period revenue
  const totalPeriodRevenue = chartData.reduce((acc, curr) => acc + curr.revenue, 0);
  const totalPeriodVolume = chartData.reduce((acc, curr) => acc + curr.quantity, 0);

  const filteredLogs = auditLogs.filter(
    (log) =>
      log.user.toLowerCase().includes(logFilter.toLowerCase()) ||
      log.action.toLowerCase().includes(logFilter.toLowerCase())
  );

  return (
    <div className="p-4 space-y-4 pb-12">
      {/* Date Range Selector Tabs */}
      <div className="bg-white p-1 rounded-2xl border border-slate-200 shadow-sm flex justify-between items-center">
        {(['Daily', 'Weekly', 'Monthly', 'Yearly'] as const).map((tab) => {
          const labels = {
            Daily: 'Jour',
            Weekly: 'Semaine',
            Monthly: 'Mois',
            Yearly: 'Année',
          };
          const isActive = dateRange === tab;
          return (
            <button
              key={tab}
              onClick={() => setDateRange(tab)}
              className={`flex-1 py-2 rounded-xl text-xs font-bold transition text-center ${
                isActive
                  ? 'bg-[#1B4D3E] text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              {labels[tab]}
            </button>
          );
        })}
      </div>

      {/* Summary KPI for Selected Period */}
      <div className="bg-gradient-to-r from-[#1B4D3E] to-emerald-900 text-white rounded-2xl p-4 shadow-md space-y-2">
        <div className="flex items-center justify-between text-xs text-emerald-200">
          <span className="flex items-center gap-1 font-semibold uppercase tracking-wider">
            <Calendar className="w-3.5 h-3.5 text-amber-300" /> Période: {dateRange}
          </span>
          <span className="bg-emerald-800/80 text-amber-300 px-2 py-0.5 rounded-full text-[10px] font-bold font-mono">
            Direct POS
          </span>
        </div>

        <div className="flex items-baseline justify-between pt-1">
          <div>
            <p className="text-[10px] text-emerald-200 uppercase font-semibold">Chiffre d'Affaires</p>
            <p className="text-xl font-extrabold font-mono text-white">
              {totalPeriodRevenue.toLocaleString('fr-FR')}{' '}
              <span className="text-xs text-amber-300">XAF</span>
            </p>
          </div>

          <div className="text-right">
            <p className="text-[10px] text-emerald-200 uppercase font-semibold">Volume Vendu</p>
            <p className="text-base font-bold font-mono text-amber-300">
              {totalPeriodVolume.toLocaleString('fr-FR')} <span className="text-xs text-white">KG</span>
            </p>
          </div>
        </div>
      </div>

      {/* Sales Chart: Bar chart showing revenue trends in XAF over time */}
      <div className="bg-white p-3.5 rounded-2xl border border-slate-200 shadow-sm space-y-3">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider flex items-center gap-1">
              <TrendingUp className="w-4 h-4 text-[#1B4D3E]" /> Tendance des Ventes (XAF)
            </h3>
            <p className="text-[10px] text-slate-400">Évolution des revenus par période</p>
          </div>
        </div>

        <div className="h-48 w-full pt-2">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={chartData} margin={{ top: 10, right: 0, left: -20, bottom: 0 }}>
              <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#E2E8F0" />
              <XAxis
                dataKey="label"
                tick={{ fontSize: 10, fill: '#64748B' }}
                axisLine={false}
                tickLine={false}
              />
              <YAxis
                tick={{ fontSize: 9, fill: '#64748B' }}
                axisLine={false}
                tickLine={false}
                tickFormatter={(val) => `${val / 1000}k`}
              />
              <Tooltip
                formatter={(value: any) => [`${Number(value).toLocaleString('fr-FR')} XAF`, 'Revenu']}
                contentStyle={{
                  backgroundColor: '#0F172A',
                  borderRadius: '12px',
                  color: '#fff',
                  fontSize: '11px',
                  border: 'none',
                }}
              />
              <Bar dataKey="revenue" fill="#1B4D3E" radius={[6, 6, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Action Export Buttons */}
      <div className="grid grid-cols-2 gap-2.5">
        {/* "Export PDF Report" button with PDF icon */}
        <button
          onClick={onExportPDF}
          className="bg-white hover:bg-slate-50 border border-slate-200 p-3 rounded-2xl shadow-sm flex items-center space-x-2.5 transition text-left active:scale-95"
        >
          <div className="p-2 bg-red-100 text-[#EF4444] rounded-xl shrink-0">
            <FileText className="w-5 h-5" />
          </div>
          <div>
            <span className="text-xs font-bold text-slate-900 block leading-tight">
              Exporter PDF
            </span>
            <span className="text-[10px] text-slate-500 font-medium">Rapport Imprimable</span>
          </div>
        </button>

        {/* "Export Excel (.xlsx)" button with Excel icon */}
        <button
          onClick={onExportExcel}
          className="bg-white hover:bg-slate-50 border border-slate-200 p-3 rounded-2xl shadow-sm flex items-center space-x-2.5 transition text-left active:scale-95"
        >
          <div className="p-2 bg-emerald-100 text-[#1B4D3E] rounded-xl shrink-0">
            <FileSpreadsheet className="w-5 h-5" />
          </div>
          <div>
            <span className="text-xs font-bold text-slate-900 block leading-tight">
              Exporter Excel (.xlsx)
            </span>
            <span className="text-[10px] text-slate-500 font-medium">Données Brutes</span>
          </div>
        </button>
      </div>

      {/* Audit Log Preview */}
      <div className="bg-white p-3.5 rounded-2xl border border-slate-200 shadow-sm space-y-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-2">
            <History className="w-4 h-4 text-[#1B4D3E]" />
            <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider">
              Journal d'Açtions & Traçabilité
            </h3>
          </div>
          <span className="text-[10px] bg-slate-100 text-slate-600 px-2 py-0.5 rounded-full font-bold">
            Audit En Direct
          </span>
        </div>

        {/* Search inside Audit logs */}
        <div className="relative">
          <Search className="w-3.5 h-3.5 absolute left-2.5 top-2.5 text-slate-400" />
          <input
            type="text"
            placeholder="Filtrer journal par caissier ou action..."
            value={logFilter}
            onChange={(e) => setLogFilter(e.target.value)}
            className="w-full bg-slate-50 border border-slate-200 rounded-xl pl-8 pr-3 py-1.5 text-xs text-slate-900 focus:outline-none focus:border-[#1B4D3E]"
          />
        </div>

        {/* Compact List of Transaction Logs */}
        <div className="space-y-2 max-h-[220px] overflow-y-auto custom-scrollbar pr-1 divide-y divide-slate-100">
          {filteredLogs.map((log) => (
            <div key={log.id} className="pt-2 first:pt-0 flex items-start justify-between">
              <div className="min-w-0 pr-2">
                <div className="flex items-center space-x-1.5">
                  <span className="text-[10px] font-mono text-slate-400 font-bold">
                    [{log.timestamp}]
                  </span>
                  <span className="text-[11px] font-bold text-slate-800 truncate">
                    {log.user}
                  </span>
                </div>
                <p className="text-[11px] text-slate-600 mt-0.5 leading-snug">
                  {log.action}
                </p>
              </div>

              {log.totalXAF !== undefined && (
                <div className="text-right shrink-0">
                  <span className="text-xs font-mono font-extrabold text-[#1B4D3E]">
                    +{log.totalXAF.toLocaleString('fr-FR')} XAF
                  </span>
                </div>
              )}
            </div>
          ))}

          {filteredLogs.length === 0 && (
            <p className="text-xs text-slate-400 text-center py-4">
              Aucun journal trouvé.
            </p>
          )}
        </div>
      </div>
    </div>
  );
};
