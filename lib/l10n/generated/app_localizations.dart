import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Provenderie La Grâce'**
  String get appName;

  /// No description provided for @headerDate.
  ///
  /// In fr, this message translates to:
  /// **'{day} {month} {year}'**
  String headerDate(int day, String month, int year);

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get navProducts;

  /// No description provided for @navStock.
  ///
  /// In fr, this message translates to:
  /// **'Stocks'**
  String get navStock;

  /// No description provided for @navReports.
  ///
  /// In fr, this message translates to:
  /// **'Rapports'**
  String get navReports;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @dashboardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de Bord'**
  String get dashboardTitle;

  /// No description provided for @salesToday.
  ///
  /// In fr, this message translates to:
  /// **'Ventes du jour'**
  String get salesToday;

  /// No description provided for @availableStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible'**
  String get availableStock;

  /// No description provided for @activeProducts.
  ///
  /// In fr, this message translates to:
  /// **'Références actives'**
  String get activeProducts;

  /// No description provided for @criticalStockAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes stock critique'**
  String get criticalStockAlerts;

  /// No description provided for @estimatedProfit.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice estimé'**
  String get estimatedProfit;

  /// No description provided for @quickSale.
  ///
  /// In fr, this message translates to:
  /// **'Vente rapide au comptoir'**
  String get quickSale;

  /// No description provided for @restockAction.
  ///
  /// In fr, this message translates to:
  /// **'Entrée de stock'**
  String get restockAction;

  /// No description provided for @viewReportsAction.
  ///
  /// In fr, this message translates to:
  /// **'Consulter les rapports'**
  String get viewReportsAction;

  /// No description provided for @lowStockBanner.
  ///
  /// In fr, this message translates to:
  /// **'Attention : {count, plural, =1{1 produit sous le seuil critique} other{{count} produits sous le seuil critique}}'**
  String lowStockBanner(int count);

  /// No description provided for @cartTitle.
  ///
  /// In fr, this message translates to:
  /// **'Panier & Caisse'**
  String get cartTitle;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier est vide'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez des aliments dans le catalogue pour démarrer une vente.'**
  String get cartEmptySubtitle;

  /// No description provided for @totalToPay.
  ///
  /// In fr, this message translates to:
  /// **'TOTAL À PAYER'**
  String get totalToPay;

  /// No description provided for @confirmSale.
  ///
  /// In fr, this message translates to:
  /// **'Valider la vente'**
  String get confirmSale;

  /// No description provided for @confirmSaleWithAmount.
  ///
  /// In fr, this message translates to:
  /// **'Valider vente ({amount})'**
  String confirmSaleWithAmount(String amount);

  /// No description provided for @clearCart.
  ///
  /// In fr, this message translates to:
  /// **'Vider le panier'**
  String get clearCart;

  /// No description provided for @totalWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids total'**
  String get totalWeight;

  /// No description provided for @subtotal.
  ///
  /// In fr, this message translates to:
  /// **'Sous-total'**
  String get subtotal;

  /// No description provided for @cashTendered.
  ///
  /// In fr, this message translates to:
  /// **'Espèces reçues'**
  String get cashTendered;

  /// No description provided for @changeDue.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie à rendre'**
  String get changeDue;

  /// No description provided for @cashPaymentCounter.
  ///
  /// In fr, this message translates to:
  /// **'Paiement : Espèces au comptoir'**
  String get cashPaymentCounter;

  /// No description provided for @calculateChange.
  ///
  /// In fr, this message translates to:
  /// **'Calculer monnaie'**
  String get calculateChange;

  /// No description provided for @recalculate.
  ///
  /// In fr, this message translates to:
  /// **'Re-calculer'**
  String get recalculate;

  /// No description provided for @addMoreProducts.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter d\'autres produits du catalogue'**
  String get addMoreProducts;

  /// No description provided for @saleSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vente confirmée avec succès !'**
  String get saleSuccessTitle;

  /// No description provided for @saleSuccessSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Stock déduit & transaction enregistrée'**
  String get saleSuccessSubtitle;

  /// No description provided for @printReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get printReceipt;

  /// No description provided for @reprint.
  ///
  /// In fr, this message translates to:
  /// **'Réimprimer'**
  String get reprint;

  /// No description provided for @receiptPrinted.
  ///
  /// In fr, this message translates to:
  /// **'Reçu thermique imprimé'**
  String get receiptPrinted;

  /// No description provided for @receiptNotPrinted.
  ///
  /// In fr, this message translates to:
  /// **'Reçu non imprimé'**
  String get receiptNotPrinted;

  /// No description provided for @printingProgress.
  ///
  /// In fr, this message translates to:
  /// **'Impression en cours...'**
  String get printingProgress;

  /// No description provided for @receiptFormat58mm.
  ///
  /// In fr, this message translates to:
  /// **'Format ESC/POS 58mm délivré'**
  String get receiptFormat58mm;

  /// No description provided for @manualPrintRequired.
  ///
  /// In fr, this message translates to:
  /// **'Impression manuelle requise'**
  String get manualPrintRequired;

  /// No description provided for @newSale.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle vente'**
  String get newSale;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @receivedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get receivedLabel;

  /// No description provided for @itemsSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count} art. ({weight} KG)'**
  String itemsSummary(int count, String weight);

  /// No description provided for @stockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrée de stock'**
  String get stockTitle;

  /// No description provided for @selectFeed.
  ///
  /// In fr, this message translates to:
  /// **'Aliment sélectionné'**
  String get selectFeed;

  /// No description provided for @quantityKg.
  ///
  /// In fr, this message translates to:
  /// **'Quantité en KG'**
  String get quantityKg;

  /// No description provided for @thresholdKg.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte min (KG)'**
  String get thresholdKg;

  /// No description provided for @currentStockLabel.
  ///
  /// In fr, this message translates to:
  /// **'Stock actuel'**
  String get currentStockLabel;

  /// No description provided for @addToStockButton.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au stock'**
  String get addToStockButton;

  /// No description provided for @newProductButton.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get newProductButton;

  /// No description provided for @feedName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'aliment'**
  String get feedName;

  /// No description provided for @unitPriceXaf.
  ///
  /// In fr, this message translates to:
  /// **'Prix unitaire (XAF/KG)'**
  String get unitPriceXaf;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filterAll;

  /// No description provided for @filterPoultry.
  ///
  /// In fr, this message translates to:
  /// **'Volaille'**
  String get filterPoultry;

  /// No description provided for @filterPig.
  ///
  /// In fr, this message translates to:
  /// **'Porc'**
  String get filterPig;

  /// No description provided for @filterRaw.
  ///
  /// In fr, this message translates to:
  /// **'Matières Premières'**
  String get filterRaw;

  /// No description provided for @filterPremix.
  ///
  /// In fr, this message translates to:
  /// **'Prémix & Concentrés'**
  String get filterPremix;

  /// No description provided for @restockSuccess.
  ///
  /// In fr, this message translates to:
  /// **'+{quantity} KG ajoutés au stock'**
  String restockSuccess(String quantity);

  /// No description provided for @reportsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rapports & Clôtures'**
  String get reportsTitle;

  /// No description provided for @exportZTicket.
  ///
  /// In fr, this message translates to:
  /// **'Exporter Ticket Z (Imprimable)'**
  String get exportZTicket;

  /// No description provided for @exportCsv.
  ///
  /// In fr, this message translates to:
  /// **'Exporter CSV (Excel)'**
  String get exportCsv;

  /// No description provided for @shiftHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des clôtures de caisse (Rapports Z)'**
  String get shiftHistory;

  /// No description provided for @shiftReportNum.
  ///
  /// In fr, this message translates to:
  /// **'Rapport N° {number}'**
  String shiftReportNum(String number);

  /// No description provided for @expectedCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces théoriques'**
  String get expectedCash;

  /// No description provided for @countedCash.
  ///
  /// In fr, this message translates to:
  /// **'Espèces comptées'**
  String get countedCash;

  /// No description provided for @cashDiscrepancy.
  ///
  /// In fr, this message translates to:
  /// **'Écart de caisse'**
  String get cashDiscrepancy;

  /// No description provided for @balancedRegister.
  ///
  /// In fr, this message translates to:
  /// **'Caisse équilibrée'**
  String get balancedRegister;

  /// No description provided for @surplus.
  ///
  /// In fr, this message translates to:
  /// **'Excédent'**
  String get surplus;

  /// No description provided for @shortage.
  ///
  /// In fr, this message translates to:
  /// **'Déficit'**
  String get shortage;

  /// No description provided for @auditTrail.
  ///
  /// In fr, this message translates to:
  /// **'Journal d\'audit des opérations'**
  String get auditTrail;

  /// No description provided for @accountSection.
  ///
  /// In fr, this message translates to:
  /// **'Compte & Opérateur'**
  String get accountSection;

  /// No description provided for @settingsSection.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres de l\'application'**
  String get settingsSection;

  /// No description provided for @appLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'application'**
  String get appLanguage;

  /// No description provided for @french.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @english.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @languageChangedToast.
  ///
  /// In fr, this message translates to:
  /// **'Langue mise à jour : {lang}'**
  String languageChangedToast(String lang);

  /// No description provided for @shiftClosure.
  ///
  /// In fr, this message translates to:
  /// **'Clôture de Caisse (Fin de shift)'**
  String get shiftClosure;

  /// No description provided for @switchToManager.
  ///
  /// In fr, this message translates to:
  /// **'Passer en mode Gérant'**
  String get switchToManager;

  /// No description provided for @switchToCashier.
  ///
  /// In fr, this message translates to:
  /// **'Basculer en mode Caissier'**
  String get switchToCashier;

  /// No description provided for @logOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logOut;

  /// No description provided for @changeAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'avatar'**
  String get changeAvatar;

  /// No description provided for @statusOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors-ligne'**
  String get statusOffline;

  /// No description provided for @roleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get roleLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneLabel;

  /// No description provided for @managerPinPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code PIN Gérant (1234) pour activer les fonctions administrateur.'**
  String get managerPinPrompt;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications & Alertes'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Stocks, Cloud & Rappels de connexion'**
  String get notificationsSubtitle;

  /// No description provided for @stockAlertHeader.
  ///
  /// In fr, this message translates to:
  /// **'Alerte Stock Critique'**
  String get stockAlertHeader;

  /// No description provided for @allStockNormal.
  ///
  /// In fr, this message translates to:
  /// **'Tous les stocks sont normaux. Aucun seuil critique atteint.'**
  String get allStockNormal;

  /// No description provided for @cloudSyncHeader.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation Cloud Supabase'**
  String get cloudSyncHeader;

  /// No description provided for @cloudConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecté à Supabase Cloud'**
  String get cloudConnected;

  /// No description provided for @cloudDisconnected.
  ///
  /// In fr, this message translates to:
  /// **'Mode local SQLite (Hors-ligne)'**
  String get cloudDisconnected;

  /// No description provided for @cloudAutoSyncActive.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation automatique active en arrière-plan'**
  String get cloudAutoSyncActive;

  /// No description provided for @cloudOfflineNotice.
  ///
  /// In fr, this message translates to:
  /// **'Stockage local SQLite actif. Synchronisation automatique dès reconnexion.'**
  String get cloudOfflineNotice;

  /// No description provided for @lastSyncTime.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchro : {time}'**
  String lastSyncTime(String time);

  /// No description provided for @syncNow.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser'**
  String get syncNow;

  /// No description provided for @inactivityHeader.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de Connexion (3 Jours)'**
  String get inactivityHeader;

  /// No description provided for @inactivityWarning.
  ///
  /// In fr, this message translates to:
  /// **'Alerte : Plus de 3 jours sans connexion ({days} jours) !'**
  String inactivityWarning(int days);

  /// No description provided for @inactivityHealthy.
  ///
  /// In fr, this message translates to:
  /// **'Connexion régulière : {days} jour(s) sans connexion'**
  String inactivityHealthy(int days);

  /// No description provided for @inactivityWarningBody.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez connecter votre téléphone à Internet afin de téléverser les données de ventes locales SQLite vers Supabase Cloud pour éviter toute perte.'**
  String get inactivityWarningBody;

  /// No description provided for @inactivityHealthyBody.
  ///
  /// In fr, this message translates to:
  /// **'Le système vous alertera automatiquement si votre terminal passe 3 jours complets sans se connecter à Internet.'**
  String get inactivityHealthyBody;

  /// No description provided for @manageAction.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get manageAction;

  /// No description provided for @pricePerKg.
  ///
  /// In fr, this message translates to:
  /// **'PRIX AU KG'**
  String get pricePerKg;

  /// No description provided for @addToCartButton.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {kg} KG ({price})'**
  String addToCartButton(int kg, String price);

  /// No description provided for @cartPillButton.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 article au panier} other{{count} articles au panier}}'**
  String cartPillButton(int count);

  /// No description provided for @productDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description du produit'**
  String get productDescription;

  /// No description provided for @nutritionalComposition.
  ///
  /// In fr, this message translates to:
  /// **'Composition nutritionnelle'**
  String get nutritionalComposition;

  /// No description provided for @usageInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Mode d\'emploi & Posologie'**
  String get usageInstructions;

  /// No description provided for @unitKgSuffix.
  ///
  /// In fr, this message translates to:
  /// **'/ KG'**
  String get unitKgSuffix;

  /// No description provided for @appVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get appVersion;

  /// No description provided for @aboutApp.
  ///
  /// In fr, this message translates to:
  /// **'À propos de l\'application'**
  String get aboutApp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
