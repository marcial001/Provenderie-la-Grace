import os
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.units import cm
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import (
    SimpleDocTemplate,
    Paragraph,
    Spacer,
    Table,
    TableStyle,
    KeepTogether,
    HRFlowable,
)
from reportlab.pdfgen import canvas

class NumberedCanvas(canvas.Canvas):
    """Two-pass canvas to dynamically compute total pages."""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._saved_page_states = []

    def showPage(self):
        self._saved_page_states.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        num_pages = len(self._saved_page_states)
        for state in self._saved_page_states:
            self.__dict__.update(state)
            self.draw_page_decorations(num_pages)
            super().showPage()
        super().save()

    def draw_page_decorations(self, page_count):
        self.saveState()
        self.setFont("Helvetica", 8)
        self.setFillColor(colors.HexColor("#64748B"))
        
        # Header (pages > 1)
        if self._pageNumber > 1:
            self.drawString(
                1.8 * cm, 28.5 * cm,
                "Provenderie La Grâce — Matrice des Fonctionnalités & Responsabilités (Admin vs. Caissier)"
            )
            self.setStrokeColor(colors.HexColor("#CBD5E1"))
            self.setLineWidth(0.5)
            self.line(1.8 * cm, 28.3 * cm, 19.2 * cm, 28.3 * cm)

        # Footer
        page_text = f"Page {self._pageNumber} sur {page_count}"
        self.drawRightString(19.2 * cm, 1.2 * cm, page_text)
        self.drawString(
            1.8 * cm, 1.2 * cm,
            "Document Confidentiel d'Exploitation POS • Provenderie La Grâce"
        )
        self.setStrokeColor(colors.HexColor("#CBD5E1"))
        self.setLineWidth(0.5)
        self.line(1.8 * cm, 1.5 * cm, 19.2 * cm, 1.5 * cm)
        self.restoreState()

def generate_pdf():
    pdf_path = os.path.abspath(
        r"c:\Users\M.c\Documents\Side projects\Provenderie la grace\SPECIFICATION_FONCTIONNELLE_ADMIN_CAISSIER.pdf"
    )

    doc = SimpleDocTemplate(
        pdf_path,
        pagesize=A4,
        leftMargin=1.8 * cm,
        rightMargin=1.8 * cm,
        topMargin=2.0 * cm,
        bottomMargin=2.0 * cm,
    )

    styles = getSampleStyleSheet()

    # Custom styles
    primary_color = colors.HexColor("#14532D")    # Forest Green
    secondary_color = colors.HexColor("#15803D")  # Green
    accent_color = colors.HexColor("#D97706")     # Amber
    dark_text = colors.HexColor("#0F172A")        # Slate 900
    muted_text = colors.HexColor("#475569")       # Slate 600
    card_bg = colors.HexColor("#F8FAFC")          # Slate 50
    border_color = colors.HexColor("#E2E8F0")     # Slate 200

    title_style = ParagraphStyle(
        "DocTitle",
        parent=styles["Normal"],
        fontName="Helvetica-Bold",
        fontSize=20,
        leading=24,
        textColor=primary_color,
        alignment=0,
    )

    subtitle_style = ParagraphStyle(
        "DocSubtitle",
        parent=styles["Normal"],
        fontName="Helvetica",
        fontSize=11,
        leading=15,
        textColor=muted_text,
    )

    h1_style = ParagraphStyle(
        "Heading1_Custom",
        parent=styles["Normal"],
        fontName="Helvetica-Bold",
        fontSize=13,
        leading=17,
        textColor=primary_color,
        spaceBefore=14,
        spaceAfter=6,
        keepWithNext=True,
    )

    h2_style = ParagraphStyle(
        "Heading2_Custom",
        parent=styles["Normal"],
        fontName="Helvetica-Bold",
        fontSize=10.5,
        leading=14,
        textColor=secondary_color,
        spaceBefore=8,
        spaceAfter=4,
        keepWithNext=True,
    )

    body_style = ParagraphStyle(
        "Body_Custom",
        parent=styles["Normal"],
        fontName="Helvetica",
        fontSize=9,
        leading=13,
        textColor=dark_text,
    )

    body_bold = ParagraphStyle(
        "BodyBold_Custom",
        parent=body_style,
        fontName="Helvetica-Bold",
    )

    callout_style = ParagraphStyle(
        "Callout_Custom",
        parent=styles["Normal"],
        fontName="Helvetica-Oblique",
        fontSize=8.5,
        leading=12,
        textColor=colors.HexColor("#1E293B"),
    )

    table_header_style = ParagraphStyle(
        "TableHeader",
        parent=styles["Normal"],
        fontName="Helvetica-Bold",
        fontSize=8.5,
        leading=11,
        textColor=colors.white,
        alignment=1,
    )

    table_cell_style = ParagraphStyle(
        "TableCell",
        parent=styles["Normal"],
        fontName="Helvetica",
        fontSize=8,
        leading=11,
        textColor=dark_text,
    )

    story = []

    # Title block
    story.append(Paragraph("PROVENDERIE LA GRÂCE", title_style))
    story.append(Spacer(1, 3))
    story.append(Paragraph(
        "Système de Caisse (POS) & Gestion de Stock en Espèces — Spécification & Matrice des Responsabilités",
        subtitle_style
    ))
    story.append(Spacer(1, 4))
    story.append(Paragraph(
        "<b>Document d'architecture opérationnelle :</b> Séparation des rôles Administrateur / Gérant vs. Caissier, "
        "contrôle mutuel des flux de stock et justification ergonomique de chaque fonctionnalité.",
        ParagraphStyle("Meta", parent=body_style, fontSize=8, textColor=muted_text)
    ))
    story.append(Spacer(1, 8))
    story.append(HRFlowable(width="100%", thickness=1.5, color=primary_color, spaceBefore=0, spaceAfter=10))

    # 1. Contexte & Principes directeurs
    story.append(Paragraph("1. Contexte Métier & Principes Directeurs de Conception", h1_style))
    story.append(Paragraph(
        "La <b>Provenderie La Grâce</b> est une exploitation commerciale de provende animale (aliments complets et matières premières "
        "en vrac : maïs, soja, concentrés, tourteaux d'arachide et palmiste, son, farine de poisson, coquilles, prémix). "
        "L'établissement fonctionne <b>exclusivement en espèces liquides (strict cash-only)</b> sans cartes bancaires ni monnaie électronique.",
        body_style
    ))
    story.append(Spacer(1, 6))

    # Box: Les 3 piliers
    piliers_data = [
        [
            Paragraph("<b>Pilier 1 : Prévention des fuites de caisse</b>", body_bold),
            Paragraph("<b>Pilier 2 : Protection de l'intégrité du stock</b>", body_bold),
            Paragraph("<b>Pilier 3 : Contrôle Mutuel (Dual Control)</b>", body_bold),
        ],
        [
            Paragraph("La monnaie physique est vulnérable au vol et aux erreurs de rendu. Chaque franc encaissé doit correspondre à une pesée enregistrée.", body_style),
            Paragraph("Les aliments sont sujets aux pertes physiques (avaries, rongeurs, coulage) et aux fraudes (détournement de sacs, entrées fictives).", body_style),
            Paragraph("Le caissier n'est pas seulement supervisé : il doit auditer les entrées déclarées par le gérant pour ne pas porter le chapeau d'erreurs en amont.", body_style),
        ]
    ]
    t_piliers = Table(piliers_data, colWidths=[5.6 * cm, 5.6 * cm, 5.6 * cm])
    t_piliers.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), card_bg),
        ('BOX', (0, 0), (-1, -1), 1, border_color),
        ('INNERGRID', (0, 0), (-1, -1), 0.5, border_color),
        ('PADDING', (0, 0), (-1, -1), 6),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
    ]))
    story.append(t_piliers)
    story.append(Spacer(1, 10))

    # 2. Matrice comparative complète
    story.append(Paragraph("2. Matrice Fonctionnelle Comparative : Gérant vs. Caissier", h1_style))
    story.append(Paragraph(
        "Ce tableau récapitule les habilitations accordées à chaque profil au sein de l'application mobile Flutter.",
        body_style
    ))
    story.append(Spacer(1, 6))

    matrice_data = [
        [
            Paragraph("Module / Écran", table_header_style),
            Paragraph("Rôle Caissier (Guichetier)", table_header_style),
            Paragraph("Rôle Administrateur (Gérant)", table_header_style),
            Paragraph("Objectif de Sécurité & Règle Métier", table_header_style),
        ],
        [
            Paragraph("<b>Catalogue Produits</b><br/><i>(Products)</i>", table_cell_style),
            Paragraph("• Consultation des prix au kg<br/>• Sélecteur de quantité rapide (+/- 5 kg ou saisie directe)<br/>• Ajout immédiat au panier", table_cell_style),
            Paragraph("• Modification des prix au kg<br/>• Création de nouvelles références<br/>• Définition des sacs (50 kg)", table_cell_style),
            Paragraph("<b>Intégrité des tarifs :</b> Le caissier ne peut pas solder ou brader un produit arbitrairement. Seul le gérant adapte les prix selon le cours des matières premières.", table_cell_style),
        ],
        [
            Paragraph("<b>Caisse & Panier</b><br/><i>(Cart / POS)</i>", table_cell_style),
            Paragraph("• Encaissement espèces comptoir<br/>• <b>Calculateur de monnaie pop-up</b><br/>• Suggestions billets CFA auto<br/>• Validation du ticket de vente", table_cell_style),
            Paragraph("• Supervision des ventes<br/>• Annulation / void exceptionnel<br/>• Remises commerciales agréées", table_cell_style),
            Paragraph("<b>Vitesse & Zéro Erreur :</b> Le calculateur de monnaie supprime les erreurs de calcul mental en heure d'affluence. L'impossibilité d'annuler une vente empêche le détournement de cash.", table_cell_style),
        ],
        [
            Paragraph("<b>Stock Magasin</b><br/><i>(Stock)</i>", table_cell_style),
            Paragraph("• <b>Mode Consultation seule</b><br/>• Visibilité des kg et sacs restants<br/>• Bouton réapprovisionnement verrouillé (exige PIN Gérant)", table_cell_style),
            Paragraph("• Réapprovisionnement direct (+ kg)<br/>• Saisie des pertes / avaries<br/>• Ajustement des seuils critiques", table_cell_style),
            Paragraph("<b>Protection du stock :</b> Le caissier sait ce qui est disponible pour servir les clients, mais ne peut pas 'créer' ou 'gonfler' du stock pour masquer un coulage.", table_cell_style),
        ],
        [
            Paragraph("<b>Journal & Rapports</b><br/><i>(Reports)</i>", table_cell_style),
            Paragraph("• <b>Journal de Caisse</b> : espèces encaissées et tickets du shift<br/>• <b>Audit des Entrées Stock Gérant</b> : traçabilité des livraisons déclarées<br/>• <i>(Bloc de blocage retiré)</i>", table_cell_style),
            Paragraph("• Graphiques de CA et volumes<br/>• <b>Marges et bénéfices en FCFA</b><br/>• Exports Excel (.xlsx) et PDF<br/>• Piste d'audit générale système", table_cell_style),
        Paragraph("<b>Contrôle Mutuel & Confidentialité :</b> Les marges bénéficiaires restent confidentielles pour la direction. Le caissier audite les réapprovisionnements du gérant pour vérifier le physique.", table_cell_style),
        ],
        [
            Paragraph("<b>Profil & Clôture</b><br/><i>(Profile)</i>", table_cell_style),
            Paragraph("• <b>Clôture de caisse (Fin de shift)</b><br/>• Comptage à l'aveugle du tiroir<br/>• Calcul écart (excédent/déficit)<br/>• Bascule vers Gérant (PIN 1234)", table_cell_style),
            Paragraph("• Validation des écarts constatés<br/>• Gestion des comptes caissiers<br/>• Bascule rapide vers mode Caissier", table_cell_style),
            Paragraph("<b>Responsabilisation quotidienne :</b> La clôture de caisse fige les montants déclarés dans l'audit. Le gérant constate les écarts le soir même lors de la relève.", table_cell_style),
        ],
        [
            Paragraph("<b>Tableau de Bord</b><br/><i>(Home)</i>", table_cell_style),
            Paragraph("• Ventes du jour personnelles<br/>• Stock global et alertes critiques<br/>• Nombre de tickets traités<br/>• <i>(Marges et profits masqués)</i>", table_cell_style),
            Paragraph("• Ventes globales magasin<br/>• Stock global et alertes critiques<br/>• <b>Bénéfice estimé & Marge %</b><br/>• Raccourcis gérance directs", table_cell_style),
            Paragraph("<b>Ergonomie ciblée :</b> Le caissier se concentre sur l'efficacité de son guichet sans être distrait ou informé de données financières stratégiques.", table_cell_style),
        ],
    ]

    t_matrice = Table(matrice_data, colWidths=[3.2 * cm, 4.4 * cm, 4.4 * cm, 5.4 * cm])
    t_matrice.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), primary_color),
        ('ALIGN', (0, 0), (-1, -1), 'LEFT'),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
        ('GRID', (0, 0), (-1, -1), 0.5, border_color),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, card_bg]),
        ('PADDING', (0, 0), (-1, -1), 5),
    ]))
    story.append(t_matrice)
    story.append(Spacer(1, 12))

    # 3. Focus Détaillé & Argumentation
    story.append(Paragraph("3. Argumentation Approfondie des Fonctionnalités Clés", h1_style))

    # 3.1 Calculateur de monnaie
    story.append(Paragraph("3.1 Le Calculateur de Monnaie Pop-up sur la Caisse (Cart / POS)", h2_style))
    story.append(Paragraph(
        "<b>Description :</b> Une icône calculatrice dédiée est intégrée dans le bloc « Total à payer » de la caisse. "
        "Son activation ouvre un bloc carré compact permettant de taper le montant remis par l'acheteur en FCFA "
        "ou de choisir parmi des boutons de billets courants de la zone CEMAC (500, 1 000, 2 000, 5 000, 10 000 et 20 000 FCFA). "
        "L'application calcule immédiatement la <b>Monnaie à rendre</b> avec validation visuelle verte ou alerte rouge si le montant est insuffisant.",
        body_style
    ))
    story.append(Spacer(1, 3))
    story.append(Paragraph(
        "<b>Justification Métier :</b><br/>"
        "• <i>Élimination des erreurs de caisse :</i> Dans une provenderie, les clients achètent souvent des quantités fractionnées (ex : 12.5 kg à 200 FCFA/kg = 2 500 FCFA). En période de forte affluence matinale, les erreurs de calcul mental sont la cause n°1 de perte financière.<br/>"
        "• <i>Traçabilité du ticket :</i> Le montant reçu et la monnaie restituée sont inscrits dans le journal d'audit et sur le reçu imprimé, coupant court à toute contestation ultérieure du client.<br/>"
        "• <i>Ergonomie tactile :</i> Les boutons prédéfinis de billets accélèrent la transaction de plus de 40% par rapport à une saisie clavier classique.",
        callout_style
    ))
    story.append(Spacer(1, 8))

    # 3.2 Contrôle mutuel des entrées de stock
    story.append(Paragraph("3.2 L'Audit Transparent des Entrées de Stock Gérant par le Caissier", h2_style))
    story.append(Paragraph(
        "<b>Description :</b> L'écran des rapports du caissier n'affiche plus de message de verrouillage intimidant, "
        "mais intègre un volet d'audit intitulé <b>« Audit des entrées de stock & Gérant »</b>. "
        "Ce volet liste en temps réel tous les réapprovisionnements (produit, date, heure, quantité en kg ajoutée) et modifications tarifaires opérés par le gérant.",
        body_style
    ))
    story.append(Spacer(1, 3))
    story.append(Paragraph(
        "<b>Justification Métier (Le Contrôle Mutuel / Dual Control) :</b><br/>"
        "• <i>Protection contre les stocks fictifs :</i> Si le gérant déclare dans le logiciel l'arrivée d'une livraison de 1 000 kg de maïs alors que le fournisseur n'en a physiquement déchargé que 800 kg dans l'entrepôt, le caissier — qui a la garde des stocks au quotidien — se retrouverait en déficit injustifié de 200 kg lors de l'inventaire physique.<br/>"
        "• <i>Vérification croisée à la livraison :</i> Le caissier consulte immédiatement sur son terminal le réapprovisionnement saisi par le gérant et peut vérifier la concordance avec les sacs réellement présents en rayon.<br/>"
        "• <i>Détection des erreurs de saisie :</i> Si le gérant se trompe de référence (ex : inscrire 500 kg de Soja au lieu de 500 kg d'Arachide), le caissier le repère immédiatement et prévient la gérance avant que les ventes ne commencent.",
        callout_style
    ))
    story.append(Spacer(1, 8))

    # 3.3 Protection des marges et du réapprovisionnement
    story.append(Paragraph("3.3 Confidentialité des Marges & Protection du Réapprovisionnement par PIN", h2_style))
    story.append(Paragraph(
        "<b>Description :</b> Les graphiques financiers globaux, le chiffre d'affaires consolidé et surtout le <b>Bénéfice estimé et le taux de marge moyen (%)</b> "
        "sont strictement invisibles pour le profil Caissier. De même, sur l'écran des stocks, l'action « Réapprovisionner » est marquée d'un cadenas et déclenche une demande de Code PIN Gérant (1234).",
        body_style
    ))
    story.append(Spacer(1, 3))
    story.append(Paragraph(
        "<b>Justification Métier :</b><br/>"
        "• <i>Protection du secret d'affaires :</i> Les marges réalisées sur les matières premières agricoles fluctuent selon les négociations d'achat en gros du propriétaire. Ces marges n'ont pas à être divulguées au personnel de guichet.<br/>"
        "• <i>Anti-dissimulation de pertes :</i> Si un caissier pouvait ajouter du stock sans validation, il pourrait facilement combler un trou physique ou un sac percé/volé en rajoutant artificiellement 50 kg dans le système.",
        callout_style
    ))
    story.append(Spacer(1, 8))

    # 3.4 Clôture de caisse en aveugle
    story.append(Paragraph("3.4 Clôture de Caisse en Fin de Shift (Blind Cash Count)", h2_style))
    story.append(Paragraph(
        "<b>Description :</b> À la fin de sa journée de travail, le caissier clique sur « Clôture de Caisse » depuis son profil. "
        "Il saisit physiquement le montant d'espèces compté dans le tiroir-caisse. Le système compare alors ce montant avec le total des ventes théoriques "
        "et génère un rapport horodaté consignant l'écart (caisse équilibrée, excédent ou déficit) dans le grand livre d'audit.",
        body_style
    ))
    story.append(Spacer(1, 3))
    story.append(Paragraph(
        "<b>Justification Métier :</b><br/>"
        "• <i>Comptage rigoureux :</i> Le caissier est tenu de recompter ses billets et pièces sans influence. L'écart est tracé de façon immuable, garantissant une saine gestion comptable et évitant les contestations lors de la relève.",
        callout_style
    ))
    story.append(Spacer(1, 10))

    # 4. Tableau récapitulatif des flux
    story.append(Paragraph("4. Schéma Synthétique des Flux Quotidiens", h1_style))
    flux_data = [
        [
            Paragraph("Étape", table_header_style),
            Paragraph("Acteur Responsable", table_header_style),
            Paragraph("Opération Réalisée", table_header_style),
            Paragraph("Mécanisme de Contrôle", table_header_style),
        ],
        [
            Paragraph("1. Début de journée", table_cell_style),
            Paragraph("Caissier / Gérant", table_cell_style),
            Paragraph("Connexion au terminal (Code PIN ou profil caissier).", table_cell_style),
            Paragraph("Ouverture de session consignée dans l'audit trail.", table_cell_style),
        ],
        [
            Paragraph("2. Réception livraison", table_cell_style),
            Paragraph("Gérant (Admin)", table_cell_style),
            Paragraph("Enregistre le réapprovisionnement (+ kg) sur l'écran Stock.", table_cell_style),
            Paragraph("Le caissier voit immédiatement l'entrée dans son journal d'audit pour contrôler le déchargement physique.", table_cell_style),
        ],
        [
            Paragraph("3. Ventes au comptoir", table_cell_style),
            Paragraph("Caissier", table_cell_style),
            Paragraph("Pèse le feed, ajoute au panier, saisit le cash reçu dans le calculateur de monnaie.", table_cell_style),
            Paragraph("Déduction automatique du stock en kg. Monnaie calculée avec zéro erreur.", table_cell_style),
        ],
        [
            Paragraph("4. Fin de journée", table_cell_style),
            Paragraph("Caissier & Gérant", table_cell_style),
            Paragraph("Clôture de caisse : comptage physique des billets et rapprochement.", table_cell_style),
            Paragraph("Constat d'écart (0 FCFA, excédent ou déficit) certifié dans l'audit.", table_cell_style),
        ],
    ]
    t_flux = Table(flux_data, colWidths=[2.8 * cm, 3.2 * cm, 5.8 * cm, 5.6 * cm])
    t_flux.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), secondary_color),
        ('ALIGN', (0, 0), (-1, -1), 'LEFT'),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
        ('GRID', (0, 0), (-1, -1), 0.5, border_color),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, card_bg]),
        ('PADDING', (0, 0), (-1, -1), 5),
    ]))
    story.append(t_flux)
    story.append(Spacer(1, 14))

    # Conclusion & Validation
    story.append(Paragraph(
        "<b>Conclusion :</b> Cette organisation logicielle et fonctionnelle assure une imperméabilité totale entre la gouvernance financière stratégique "
        "(dévolue au gérant) et la rapidité d'exécution au comptoir (dévolue au caissier), tout en garantissant une transparence bilatérale "
        "sur les flux de stocks physiques essentiels à la viabilité d'une provenderie.",
        ParagraphStyle("Conclusion", parent=body_style, fontName="Helvetica-Oblique", textColor=primary_color)
    ))

    doc.build(story, canvasmaker=NumberedCanvas)
    print(f"PDF successfully generated at: {pdf_path}")

if __name__ == "__main__":
    generate_pdf()
