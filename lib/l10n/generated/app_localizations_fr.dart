// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Provenderie La Grâce';

  @override
  String headerDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navProducts => 'Produits';

  @override
  String get navStock => 'Stocks';

  @override
  String get navReports => 'Rapports';

  @override
  String get navProfile => 'Profil';

  @override
  String get dashboardTitle => 'Tableau de Bord';

  @override
  String get salesToday => 'Ventes du jour';

  @override
  String get availableStock => 'Stock disponible';

  @override
  String get activeProducts => 'Références actives';

  @override
  String get criticalStockAlerts => 'Alertes stock critique';

  @override
  String get estimatedProfit => 'Bénéfice estimé';

  @override
  String get quickSale => 'Vente rapide au comptoir';

  @override
  String get restockAction => 'Entrée de stock';

  @override
  String get viewReportsAction => 'Consulter les rapports';

  @override
  String lowStockBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits sous le seuil critique',
      one: '1 produit sous le seuil critique',
    );
    return 'Attention : $_temp0';
  }

  @override
  String get cartTitle => 'Panier & Caisse';

  @override
  String get cartEmptyTitle => 'Votre panier est vide';

  @override
  String get cartEmptySubtitle =>
      'Sélectionnez des aliments dans le catalogue pour démarrer une vente.';

  @override
  String get totalToPay => 'TOTAL À PAYER';

  @override
  String get confirmSale => 'Valider la vente';

  @override
  String confirmSaleWithAmount(String amount) {
    return 'Valider vente ($amount)';
  }

  @override
  String get clearCart => 'Vider le panier';

  @override
  String get totalWeight => 'Poids total';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get cashTendered => 'Espèces reçues';

  @override
  String get changeDue => 'Monnaie à rendre';

  @override
  String get cashPaymentCounter => 'Paiement : Espèces au comptoir';

  @override
  String get calculateChange => 'Calculer monnaie';

  @override
  String get recalculate => 'Re-calculer';

  @override
  String get addMoreProducts => 'Ajouter d\'autres produits du catalogue';

  @override
  String get saleSuccessTitle => 'Vente confirmée avec succès !';

  @override
  String get saleSuccessSubtitle => 'Stock déduit & transaction enregistrée';

  @override
  String get printReceipt => 'Imprimer';

  @override
  String get reprint => 'Réimprimer';

  @override
  String get receiptPrinted => 'Reçu thermique imprimé';

  @override
  String get receiptNotPrinted => 'Reçu non imprimé';

  @override
  String get printingProgress => 'Impression en cours...';

  @override
  String get receiptFormat58mm => 'Format ESC/POS 58mm délivré';

  @override
  String get manualPrintRequired => 'Impression manuelle requise';

  @override
  String get newSale => 'Nouvelle vente';

  @override
  String get close => 'Fermer';

  @override
  String get receivedLabel => 'Reçu';

  @override
  String itemsSummary(int count, String weight) {
    return '$count art. ($weight KG)';
  }

  @override
  String get stockTitle => 'Entrée de stock';

  @override
  String get selectFeed => 'Aliment sélectionné';

  @override
  String get quantityKg => 'Quantité en KG';

  @override
  String get thresholdKg => 'Seuil d\'alerte min (KG)';

  @override
  String get currentStockLabel => 'Stock actuel';

  @override
  String get addToStockButton => 'Ajouter au stock';

  @override
  String get newProductButton => 'Nouveau produit';

  @override
  String get feedName => 'Nom de l\'aliment';

  @override
  String get unitPriceXaf => 'Prix unitaire (XAF/KG)';

  @override
  String get category => 'Catégorie';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterPoultry => 'Volaille';

  @override
  String get filterPig => 'Porc';

  @override
  String get filterRaw => 'Matières Premières';

  @override
  String get filterPremix => 'Prémix & Concentrés';

  @override
  String restockSuccess(String quantity) {
    return '+$quantity KG ajoutés au stock';
  }

  @override
  String get reportsTitle => 'Rapports & Clôtures';

  @override
  String get exportZTicket => 'Exporter Ticket Z (Imprimable)';

  @override
  String get exportCsv => 'Exporter CSV (Excel)';

  @override
  String get shiftHistory => 'Historique des clôtures de caisse (Rapports Z)';

  @override
  String shiftReportNum(String number) {
    return 'Rapport N° $number';
  }

  @override
  String get expectedCash => 'Espèces théoriques';

  @override
  String get countedCash => 'Espèces comptées';

  @override
  String get cashDiscrepancy => 'Écart de caisse';

  @override
  String get balancedRegister => 'Caisse équilibrée';

  @override
  String get surplus => 'Excédent';

  @override
  String get shortage => 'Déficit';

  @override
  String get auditTrail => 'Journal d\'audit des opérations';

  @override
  String get accountSection => 'Compte & Opérateur';

  @override
  String get settingsSection => 'Paramètres de l\'application';

  @override
  String get appLanguage => 'Langue de l\'application';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String languageChangedToast(String lang) {
    return 'Langue mise à jour : $lang';
  }

  @override
  String get shiftClosure => 'Clôture de Caisse (Fin de shift)';

  @override
  String get switchToManager => 'Passer en mode Gérant';

  @override
  String get switchToCashier => 'Basculer en mode Caissier';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get changeAvatar => 'Changer d\'avatar';

  @override
  String get statusOnline => 'En ligne';

  @override
  String get statusOffline => 'Hors-ligne';

  @override
  String get roleLabel => 'Rôle';

  @override
  String get phoneLabel => 'Téléphone';

  @override
  String get managerPinPrompt =>
      'Entrez le code PIN Gérant (1234) pour activer les fonctions administrateur.';

  @override
  String get notificationsTitle => 'Notifications & Alertes';

  @override
  String get notificationsSubtitle => 'Stocks, Cloud & Rappels de connexion';

  @override
  String get stockAlertHeader => 'Alerte Stock Critique';

  @override
  String get allStockNormal =>
      'Tous les stocks sont normaux. Aucun seuil critique atteint.';

  @override
  String get cloudSyncHeader => 'Synchronisation Cloud Supabase';

  @override
  String get cloudConnected => 'Connecté à Supabase Cloud';

  @override
  String get cloudDisconnected => 'Mode local SQLite (Hors-ligne)';

  @override
  String get cloudAutoSyncActive =>
      'Synchronisation automatique active en arrière-plan';

  @override
  String get cloudOfflineNotice =>
      'Stockage local SQLite actif. Synchronisation automatique dès reconnexion.';

  @override
  String lastSyncTime(String time) {
    return 'Dernière synchro : $time';
  }

  @override
  String get syncNow => 'Synchroniser';

  @override
  String get inactivityHeader => 'Rappel de Connexion (3 Jours)';

  @override
  String inactivityWarning(int days) {
    return 'Alerte : Plus de 3 jours sans connexion ($days jours) !';
  }

  @override
  String inactivityHealthy(int days) {
    return 'Connexion régulière : $days jour(s) sans connexion';
  }

  @override
  String get inactivityWarningBody =>
      'Veuillez connecter votre téléphone à Internet afin de téléverser les données de ventes locales SQLite vers Supabase Cloud pour éviter toute perte.';

  @override
  String get inactivityHealthyBody =>
      'Le système vous alertera automatiquement si votre terminal passe 3 jours complets sans se connecter à Internet.';

  @override
  String get manageAction => 'Gérer';

  @override
  String get pricePerKg => 'PRIX AU KG';

  @override
  String addToCartButton(int kg, String price) {
    return 'Ajouter $kg KG ($price)';
  }

  @override
  String cartPillButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles au panier',
      one: '1 article au panier',
    );
    return '$_temp0';
  }

  @override
  String get productDescription => 'Description du produit';

  @override
  String get nutritionalComposition => 'Composition nutritionnelle';

  @override
  String get usageInstructions => 'Mode d\'emploi & Posologie';

  @override
  String get unitKgSuffix => '/ KG';

  @override
  String get appVersion => 'Version';

  @override
  String get aboutApp => 'À propos de l\'application';
}
