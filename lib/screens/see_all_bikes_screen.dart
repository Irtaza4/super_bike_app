import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bike_model.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_motion_effects.dart';

enum BikeCatalogFilter { all, popular, newModels }

class SeeAllBikesScreen extends StatefulWidget {
  final String title;
  final BikeCatalogFilter initialFilter;
  final Set<String> favoriteIds;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<BikeModel> onOpenSpecs;

  const SeeAllBikesScreen({
    super.key,
    required this.title,
    required this.initialFilter,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onOpenSpecs,
  });

  @override
  State<SeeAllBikesScreen> createState() => _SeeAllBikesScreenState();
}

class _SeeAllBikesScreenState extends State<SeeAllBikesScreen> {
  late BikeCatalogFilter _activeFilter;
  late Set<String> _localFavorites;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _activeFilter = widget.initialFilter;
    _localFavorites = Set<String>.from(widget.favoriteIds);
  }

  void _handleToggleFavorite(String bikeId) {
    setState(() {
      if (_localFavorites.contains(bikeId)) {
        _localFavorites.remove(bikeId);
      } else {
        _localFavorites.add(bikeId);
      }
    });
    widget.onToggleFavorite(bikeId);
  }

  List<BikeModel> get _filteredBikes {
    return allCatalogBikes.where((bike) {
      final matchesFilter = switch (_activeFilter) {
        BikeCatalogFilter.all => true,
        BikeCatalogFilter.popular => bike.isPopular,
        BikeCatalogFilter.newModels => bike.isNewModel,
      };
      if (!matchesFilter) return false;
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return bike.name.toLowerCase().contains(q) ||
          bike.engine.toLowerCase().contains(q) ||
          bike.formattedPrice.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bikes = _filteredBikes;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.45, 1.0],
              colors: [
                AppColors.lavenderTop,
                AppColors.lavenderMid,
                AppColors.warmBottom,
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${bikes.length} bikes',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.darkText,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search Ninja models, engine cc...',
                        hintStyle: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.secondaryText,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: AppColors.secondaryText,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Filter Chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _FilterPill(
                        label: 'All Models',
                        isSelected: _activeFilter == BikeCatalogFilter.all,
                        onTap: () => setState(
                          () => _activeFilter = BikeCatalogFilter.all,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _FilterPill(
                        label: 'Most popular',
                        isSelected: _activeFilter == BikeCatalogFilter.popular,
                        onTap: () => setState(
                          () => _activeFilter = BikeCatalogFilter.popular,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _FilterPill(
                        label: 'New models',
                        isSelected:
                            _activeFilter == BikeCatalogFilter.newModels,
                        onTap: () => setState(
                          () => _activeFilter = BikeCatalogFilter.newModels,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Catalog List
                Expanded(
                  child: bikes.isEmpty
                      ? const Center(
                          child: Text(
                            'No bikes match your search.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                          itemCount: bikes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final bike = bikes[index];
                            final isFav = _localFavorites.contains(bike.id);
                            return _CatalogBikeCard(
                              bike: bike,
                              isFavorite: isFav,
                              onToggleFavorite: () =>
                                  _handleToggleFavorite(bike.id),
                              onTap: () => widget.onOpenSpecs(bike),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.darkText,
          ),
        ),
      ),
    );
  }
}

class _CatalogBikeCard extends StatelessWidget {
  final BikeModel bike;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const _CatalogBikeCard({
    required this.bike,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 112,
              height: 84,
              child: Hero(
                tag: 'bike-catalog-${bike.id}',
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
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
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
                  const SizedBox(height: 4),
                  Text(
                    '${bike.msrpLabel} • ${bike.engine}',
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
                      GestureDetector(
                        onTap: onToggleFavorite,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FC),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.subtleBorder),
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: isFavorite
                                ? AppColors.notificationDot
                                : AppColors.darkText,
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
