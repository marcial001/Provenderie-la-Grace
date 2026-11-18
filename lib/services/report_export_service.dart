import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/audit_entry.dart';
import '../models/cash_shift.dart';
import '../models/product.dart';
import '../state/app_state.dart';
import '../utils/currency.dart';

/// Service generating formal CSV and text Z-Report files for export and archiving.
class ReportExportService {
  ReportExportService._();

  /// Generates a structured CSV file for daily closing (Rapport Z) compatible with Excel.
  static Future<File> generateZReportCsv({
    required AppState state,
    CashShift? shift,
  }) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final DateTime now = DateTime.now();
    final String dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final String filePath = '${directory.path}/Rapport_Z_$dateStr.csv';

    final StringBuffer buffer = StringBuffer();

    // 1. En-tête commercial
    buffer.writeln('PROVENDERIE LA GRÂCE - RAPPORT Z DE CLÔTURE DE CAISSE');
    buffer.writeln('Date et Heure d\'export,${now.toIso8601String()}');
    buffer.writeln('Opérateur / Caissier,${state.operator.name}');
    buffer.writeln('Rôle,${state.operator.role}');
    buffer.writeln('');

    // 2. Synthèse de Réconciliation des Espèces (Cash Reconciliation)
    buffer.writeln('--- SYNTHÈSE DE CLÔTURE DE CAISSE ---');
    if (shift != null) {
      buffer.writeln('Numéro de Rapport Z,${shift.shiftNumber}');
      buffer.writeln('Ouverture de caisse,${shift.openedAt.toIso8601String()}');
      buffer.writeln('Fermeture de caisse,${shift.closedAt?.toIso8601String() ?? "En cours"}');
      buffer.writeln('Fond de caisse initial (XAF),${shift.openingFloatXaf}');
      buffer.writeln('Nombre total de ventes,${shift.totalSalesCount}');
      buffer.writeln('Chiffre d\'affaires espèces (XAF),${shift.totalSalesXaf}');
      buffer.writeln('Total théorique attendu (XAF),${shift.expectedCashXaf}');
      buffer.writeln('Espèces physiques comptées (XAF),${shift.countedCashXaf}');
      buffer.writeln('Écart de caisse (XAF),${shift.discrepancyXaf}');
      buffer.writeln('Statut de caisse,${shift.status.label}');
      if (shift.notes != null && shift.notes!.isNotEmpty) {
        buffer.writeln('Notes / Justification,"${shift.notes}"');
      }
    } else {
      final List<AuditEntry> sales = state.auditLog
          .where((AuditEntry e) => e.type == AuditActionType.sale)
          .toList();
      final int totalSalesXaf = sales.fold<int>(
        0,
        (int sum, AuditEntry e) => sum + (e.totalXaf ?? 0),
      );
      buffer.writeln('Chiffre d\'affaires actuel (XAF),$totalSalesXaf');
      buffer.writeln('Nombre de ventes,$sales.length');
      buffer.writeln('Statut,Lecture X intermédiaire (Non clôturé)');
    }
    buffer.writeln('');

    // 3. État des Stocks Magasin
    buffer.writeln('--- ÉTAT DES STOCKS RESTANTS EN MAGASIN ---');
    buffer.writeln('Code,Désignation,Catégorie,Stock Restant (KG),Sacs (50 KG),Prix Unitaire (FCFA/KG),Valeur Stock (FCFA),Alerte');
    for (final Product p in state.products) {
      final double bags = p.stockKg / p.bagSizeKg;
      final int valuation = (p.stockKg * p.pricePerKgXaf).toInt();
      final String alert = p.isCritical ? 'CRITIQUE' : 'NORMAL';
      buffer.writeln('${p.code},"${p.name}","${p.category.label}",${p.stockKg},$bags,${p.pricePerKgXaf},$valuation,$alert');
    }
    buffer.writeln('');

    // 4. Journal d'Audit & Ventes du jour
    buffer.writeln('--- JOURNAL DES TRANSACTIONS & AUDIT ---');
    buffer.writeln('ID,Date,Opérateur,Action,Type,Montant (XAF),Quantité (KG)');
    for (final AuditEntry entry in state.auditLog) {
      buffer.writeln(
        '${entry.id},${entry.timestamp.toIso8601String()},"${entry.userName}","${entry.action.replaceAll('"', '""')}","${entry.type.label}",${entry.totalXaf ?? 0},${entry.quantityKg ?? 0}',
      );
    }

    final File file = File(filePath);
    await file.writeAsString(buffer.toString(), flush: true);
    return file;
  }

  /// Generates a human-readable summary text file (printable Z-ticket).
  static Future<File> generateZReportTextTicket({
    required AppState state,
    CashShift? shift,
  }) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final DateTime now = DateTime.now();
    final String dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final String filePath = '${directory.path}/Ticket_Z_$dateStr.txt';

    final StringBuffer buffer = StringBuffer();
    buffer.writeln('========================================');
    buffer.writeln('         PROVENDERIE LA GRÂCE          ');
    buffer.writeln('  Aliments de bétail, volailles & porcs ');
    buffer.writeln('        Tél : (+237) 656 59 71 74       ');
    buffer.writeln('  Vente au détail (KG) & sacs (50 KG)   ');
    buffer.writeln('========================================');
    buffer.writeln('RAPPORT Z DE CLÔTURE DE CAISSE');
    buffer.writeln('Date : ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}');
    buffer.writeln('Opérateur : ${state.operator.name} (${state.operator.role})');
    if (shift != null) {
      buffer.writeln('Rapport N° : ${shift.shiftNumber}');
      buffer.writeln('----------------------------------------');
      buffer.writeln('RÉCONCILIATION ESPÈCES');
      buffer.writeln('Fond de caisse initial : ${formatAmount(shift.openingFloatXaf)} XAF');
      buffer.writeln('Nb transactions ventes : ${shift.totalSalesCount}');
      buffer.writeln('Total ventes espèces   : ${formatAmount(shift.totalSalesXaf)} XAF');
      buffer.writeln('Total attendu en caisse: ${formatAmount(shift.expectedCashXaf)} XAF');
      buffer.writeln('Montant physique compté: ${formatAmount(shift.countedCashXaf)} XAF');
      buffer.writeln('----------------------------------------');
      buffer.writeln('ÉCART DE CAISSE        : ${formatAmount(shift.discrepancyXaf)} XAF');
      buffer.writeln('STATUT                 : ${shift.status.label.toUpperCase()}');
      if (shift.notes != null && shift.notes!.isNotEmpty) {
        buffer.writeln('Note : ${shift.notes}');
      }
    }
    buffer.writeln('----------------------------------------');
    buffer.writeln('STOCKS RESTANTS (TOP CRITIQUES)');
    for (final Product p in state.criticalProducts) {
      buffer.writeln('! ${p.name.padRight(16)} : ${formatQuantity(p.stockKg)} KG / seuil ${formatQuantity(p.minThresholdKg)} KG');
    }
    buffer.writeln('========================================');
    buffer.writeln('    Certifié conforme - Fin de relève   ');
    buffer.writeln('========================================');

    final File file = File(filePath);
    await file.writeAsString(buffer.toString(), flush: true);
    return file;
  }
}
