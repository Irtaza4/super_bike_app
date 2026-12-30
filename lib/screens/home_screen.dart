import 'package:flutter/material.dart';
import '../models/bike_model.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_motion_effects.dart';
import 'see_all_bikes_screen.dart';

class HomeScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final int reservationCount;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<BikeModel> onOpenSpecs;
  final void Function(String title, BikeCatalogFilter filter) onOpenSeeAll;
  final VoidCallback onOpenGarage;

  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.reservationCount,
    required this.onToggleFavorite,
    required this.onOpenSpecs,
    required this.onOpenSeeAll,
    required this.onOpenGarage,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _headerAnim;
  late final Animation<double> _popularHeaderAnim;
  late final Animation<double> _popularCardsAnim;
  late final Animation<double> _newModelsHeaderAnim;
  late final Animation<double> _newModelsCardsAnim;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    );

    _headerAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    _popularHeaderAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.12, 0.54, curve: Curves.easeOutCubic),
    );
    _popularCardsAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.20, 0.72, curve: Curves.easeOutQuart),
    );
    _newModelsHeaderAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.36, 0.78, curve: Curves.easeOutCubic),
    );
    _newModelsCardsAnim = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.46, 1.0, curve: Curves.easeOutCubic),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final popularBikes = mockBikes.where((b) => b.isPopular).toList();
    final newModels = mockBikes.where((b) => b.isNewModel).toList();

    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, _) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Location + Notification/Garage Bell
              Opacity(
                opacity: _headerAnim.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1.0 - _headerAnim.value) * -14),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: AppColors.darkText,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Location',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  'New York',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Notification / Reservations button
                        GestureDetector(
                          onTap: widget.reservationCount > 0
                              ? widget.onOpenGarage
                              : () => widget.onOpenSpecs(featuredHeroBike),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(
                                  Icons.notifications_none_rounded,
                                  color: AppColors.darkText,
                                  size: 22,
                                ),
                                Positioned(
                                  top: 11,
                                  right: 12,
                                  child: Container(
                                    width: widget.reservationCount > 0 ? 9 : 7,
                                    height: widget.reservationCount > 0 ? 9 : 7,
                                    decoration: BoxDecoration(
                                      color: widget.reservationCount > 0
                                          ? AppColors.primaryBlue
                                          : AppColors.notificationDot,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Section 1: Most popular
              Opacity(
                opacity: _popularHeaderAnim.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset((1.0 - _popularHeaderAnim.value) * 20, 0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Most popular',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                            letterSpacing: -0.3,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => widget.onOpenSeeAll(
                            'Most popular',
                            BikeCatalogFilter.popular,
                          ),
                          child: const Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Horizontal carousel of popular bikes (glides in smoothly from right)
              Opacity(
                opacity: _popularCardsAnim.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset((1.0 - _popularCardsAnim.value) * 44, 0),
                  child: SizedBox(
                    height: 248,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: popularBikes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final bike = popularBikes[index];
                        final isFav = widget.favoriteIds.contains(bike.id);
                        return _PopularBikeCard(
                          bike: bike,
                          isFavorite: isFav,
                          onToggleFavorite: () =>
                              widget.onToggleFavorite(bike.id),
                          onTap: () => widget.onOpenSpecs(bike),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Section 2: New models
              Opacity(
                opacity: _newModelsHeaderAnim.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1.0 - _newModelsHeaderAnim.value) * 16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'New models',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                            letterSpacing: -0.3,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => widget.onOpenSeeAll(
                            'New models',
                            BikeCatalogFilter.newModels,
                          ),
                          child: const Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Vertical list of new model cards (stagger smoothly upward)
              Opacity(
                opacity: _newModelsCardsAnim.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1.0 - _newModelsCardsAnim.value) * 28),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: newModels.map((bike) {
                        final isFav = widget.favoriteIds.contains(bike.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _NewModelBikeCard(
                            bike: bike,
                            isFavorite: isFav,
                            onToggleFavorite: () =>
                                widget.onToggleFavorite(bike.id),
                            onTap: () => widget.onOpenSpecs(bike),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TactileCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TactileCard({required this.child, required this.onTap});

  @override
  State<_TactileCard> createState() => _TactileCardState();
}

class _TactileCardState extends State<_TactileCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _PopularBikeCard extends StatelessWidget {
  final BikeModel bike;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _PopularBikeCard({
    required this.bike,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TactileCard(
      onTap: onTap,
      child: Container(
        width: 226,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bike image + Top-right heart button
            SizedBox(
              height: 122,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, right: 6),
                      child: Hero(
                        tag: 'bike-${bike.id}',
                        flightShuttleBuilder: bikeHeroFlightShuttle,
                        child: Image.asset(
                          bike.imageAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: _MiniHeartButton(
                      isFavorite: isFavorite,
                      onTap: onToggleFavorite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // MSRP + Rating row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    bike.msrpLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.starYellow,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      bike.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              bike.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
                letterSpacing: -0.2,
              ),
            ),
            const Spacer(),
            const Row(
              children: [
                Flexible(
                  child: Text(
                    'View Specs & Details',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: AppColors.darkText,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NewModelBikeCard extends StatelessWidget {
  final BikeModel bike;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _NewModelBikeCard({
    required this.bike,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TactileCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 108,
              height: 82,
              child: Hero(
                tag: 'bike-${bike.id}',
                flightShuttleBuilder: bikeHeroFlightShuttle,
                child: Image.asset(
                  bike.imageAsset,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          bike.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.starYellow,
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            bike.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bike.msrpLabel,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'View Specs & Details',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: AppColors.darkText,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _MiniHeartButton(
                        isFavorite: isFavorite,
                        onTap: onToggleFavorite,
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

class _MiniHeartButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _MiniHeartButton({
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FC),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.subtleBorder,
          ),
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 16,
          color: isFavorite ? AppColors.notificationDot : AppColors.darkText,
        ),
      ),
    );
  }
}
