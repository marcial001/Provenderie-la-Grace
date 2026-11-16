import 'dart:async';

import 'package:flutter/material.dart';

import '../../../navigation/app_section.dart';
import '../../../state/app_state.dart';
import '../../../state/app_state_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../pos/pos_screen.dart';

/// 4-slide Hero section carousel for the Provenderie La Grâce homepage.
///
/// Features smooth slide transitions, pagination dots indicator, mobile-friendly
/// touch swipe support, and actionable shortcuts directly into catalog, cash
/// checkout, and store inventory.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoSlideTimer;

  static const List<_HeroSlideData> _slides = <_HeroSlideData>[
    _HeroSlideData(
      badge: 'POINT DE VENTE & GESTION',
      title: 'Provenderie La Grâce',
      description:
          'Plateforme de caisse et de gestion d\'aliments d\'élevage 100% en espèces liquides.',
      actionLabel: 'Découvrir',
      actionIcon: Icons.arrow_forward,
      icon: Icons.storefront_rounded,
      imagePath: 'assets/images/hero/hero_welcome.jpg',
      gradientColors: <Color>[Color(0xFF14532D), Color(0xFF1B4D3E)],
      targetSection: AppSection.inventory,
    ),
    _HeroSlideData(
      badge: 'CATALOGUE & VENTE AU KG',
      title: '9 Aliments Disponibles',
      description:
          'Maïs, Soja, Concentrés & Tourteaux avec pesée et vente rapide au kilogramme.',
      actionLabel: 'Nos produits',
      actionIcon: Icons.grid_view_rounded,
      icon: Icons.inventory_2_rounded,
      imagePath: 'assets/images/hero/hero_catalog.jpg',
      gradientColors: <Color>[Color(0xFF1B4D3E), Color(0xFF047857)],
      targetSection: AppSection.inventory,
    ),
    _HeroSlideData(
      badge: 'CAISSE SANS ERREUR',
      title: 'Calculateur de Monnaie',
      description:
          'Calcul instantané du rendu monnaie avec coupures CFA de 500 à 20 000 FCFA.',
      actionLabel: 'Ouvrir la caisse',
      actionIcon: Icons.calculate_rounded,
      icon: Icons.payments_rounded,
      imagePath: 'assets/images/hero/hero_pos.jpg',
      gradientColors: <Color>[Color(0xFF1E3A2F), Color(0xFF285244)],
      opensPosCart: true,
    ),
    _HeroSlideData(
      badge: 'STOCK & TRAÇABILITÉ',
      title: 'Suivi des Stocks Magasin',
      description:
          'Contrôle des sacs de 50 kg, alertes de rupture et audit des réceptions gérant.',
      actionLabel: 'Gérer le stock',
      actionIcon: Icons.warehouse_rounded,
      icon: Icons.warehouse_rounded,
      imagePath: 'assets/images/hero/hero_stock.jpg',
      gradientColors: <Color>[Color(0xFF134E4A), Color(0xFF0F3D39)],
      targetSection: AppSection.stock,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final int nextPage = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _handlePageChanged(int page) {
    setState(() => _currentPage = page);
  }

  void _goToSlide(int page) {
    _autoSlideTimer?.cancel();
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    _startAutoSlide();
  }

  void _handleSlideAction(BuildContext context, AppState state, _HeroSlideData slide) {
    if (slide.opensPosCart) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => const PosScreen(),
        ),
      );
    } else if (slide.targetSection != null) {
      state.selectSection(slide.targetSection!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return Column(
      children: <Widget>[
        // Carousel Viewport
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: _handlePageChanged,
            itemCount: _slides.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              final _HeroSlideData slide = _slides[index];
              return _HeroSlideCard(
                slide: slide,
                onTap: () => _handleSlideAction(context, state, slide),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Pagination Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(_slides.length, (int index) {
            final bool isActive = _currentPage == index;
            return GestureDetector(
              onTap: () => _goToSlide(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 6,
                width: isActive ? 22 : 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HeroSlideData {
  const _HeroSlideData({
    required this.badge,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionIcon,
    required this.icon,
    required this.gradientColors,
    this.imagePath,
    this.targetSection,
    this.opensPosCart = false,
  });

  final String badge;
  final String title;
  final String description;
  final String actionLabel;
  final IconData actionIcon;
  final IconData icon;
  final String? imagePath;
  final List<Color> gradientColors;
  final AppSection? targetSection;
  final bool opensPosCart;
}

class _HeroSlideCard extends StatelessWidget {
  const _HeroSlideCard({
    required this.slide,
    required this.onTap,
  });

  final _HeroSlideData slide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        gradient: LinearGradient(
          colors: slide.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1F0F172A),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardBorder,
        child: Stack(
          children: <Widget>[
            // Photographic background image (lightweight bundled asset)
            if (slide.imagePath != null)
              Positioned.fill(
                child: Image.asset(
                  slide.imagePath!,
                  fit: BoxFit.cover,
                  errorBuilder: (
                    BuildContext _,
                    Object _,
                    StackTrace? _,
                  ) =>
                      const SizedBox.shrink(),
                ),
              ),

            // Gradient scrim overlay ensuring high contrast and brand tinting
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      slide.gradientColors.first.withValues(alpha: 0.90),
                      slide.gradientColors.last.withValues(alpha: 0.82),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),

            // Subtle watermark icon background
            Positioned(
              right: -14,
              bottom: -18,
              child: Icon(
                slide.icon,
                size: 110,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),

            // Content padding
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Top Row: Tag badge + Watermark Icon pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentBright.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.accentBright.withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            slide.badge,
                            style: const TextStyle(
                              color: AppColors.accentBright,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          slide.icon,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  // Middle Content: Title and short description
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        slide.title,
                        style: AppText.itemTitle.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        slide.description,
                        style: AppText.captionSmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),

                  // Bottom Action Button
                  Row(
                    children: <Widget>[
                      InkWell(
                        onTap: onTap,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x24000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                slide.actionLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                slide.actionIcon,
                                size: 12,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
