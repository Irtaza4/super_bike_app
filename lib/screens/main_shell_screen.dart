import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bike_model.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_icons.dart';
import 'home_screen.dart';
import 'see_all_bikes_screen.dart';
import 'specs_details_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  final Set<String> _favoriteIds = {'ninja-500-krt'};

  void _toggleFavorite(String bikeId) {
    setState(() {
      if (_favoriteIds.contains(bikeId)) {
        _favoriteIds.remove(bikeId);
      } else {
        _favoriteIds.add(bikeId);
      }
    });
  }

  void _openSpecs(BikeModel bike, {String? heroTag}) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 620),
        reverseTransitionDuration: const Duration(milliseconds: 480),
        pageBuilder: (context, animation, secondaryAnimation) =>
            SpecsDetailsScreen(
          bike: bike,
          heroTag: heroTag,
          initialIsFavorite: _favoriteIds.contains(bike.id),
          onFavoriteChanged: (isFav) {
            setState(() {
              if (isFav) {
                _favoriteIds.add(bike.id);
              } else {
                _favoriteIds.remove(bike.id);
              }
            });
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: fade,
            child: child,
          );
        },
      ),
    );
  }

  void _openSeeAll(String title, BikeCatalogFilter filter) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SeeAllBikesScreen(
          title: title,
          initialFilter: filter,
          favoriteIds: _favoriteIds,
          onToggleFavorite: _toggleFavorite,
          onOpenSpecs: (bike) =>
              _openSpecs(bike, heroTag: 'bike-catalog-${bike.id}'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                HomeScreen(
                  favoriteIds: _favoriteIds,
                  onToggleFavorite: _toggleFavorite,
                  onOpenSpecs: _openSpecs,
                  onOpenSeeAll: _openSeeAll,
                ),
                _FavoritesTab(
                  favoriteIds: _favoriteIds,
                  onToggleFavorite: _toggleFavorite,
                  onOpenSpecs: _openSpecs,
                ),
                const _PlaceholderTab(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Messages',
                  subtitle:
                      'Chat with New York GoFast dealers for test rides and quotes.',
                ),
                const _PlaceholderTab(
                  icon: Icons.person_outline_rounded,
                  title: 'Profile',
                  subtitle:
                      'Manage your saved bikes, showroom bookings, and rider preferences.',
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      iconType: NavIconType.home,
                      label: 'Home',
                      isSelected: _selectedIndex == 0,
                      onTap: () => setState(() => _selectedIndex = 0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      iconType: NavIconType.favorites,
                      label: 'Favorites',
                      isSelected: _selectedIndex == 1,
                      onTap: () => setState(() => _selectedIndex = 1),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      iconType: NavIconType.message,
                      label: 'Message',
                      isSelected: _selectedIndex == 2,
                      onTap: () => setState(() => _selectedIndex = 2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      iconType: NavIconType.profile,
                      label: 'Profile',
                      isSelected: _selectedIndex == 3,
                      onTap: () => setState(() => _selectedIndex = 3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final NavIconType iconType;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.iconType,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const inactiveInk = Color(0xFF4C4D59);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GoFastNavIcon(
              type: iconType,
              isSelected: isSelected,
              activeColor: AppColors.primaryBlue,
              inactiveColor: inactiveInk,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primaryBlue : inactiveInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  final Set<String> favoriteIds;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<BikeModel> onOpenSpecs;

  const _FavoritesTab({
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onOpenSpecs,
  });

  @override
  Widget build(BuildContext context) {
    final favBikes =
        mockBikes.where((bike) => favoriteIds.contains(bike.id)).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Favorites',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 16),
          if (favBikes.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Tap the heart icon on any superbike to save it here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: favBikes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final bike = favBikes[index];
                  return GestureDetector(
                    onTap: () => onOpenSpecs(bike),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            bike.imageAsset,
                            width: 96,
                            height: 68,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bike.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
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
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => onToggleFavorite(bike.id),
                            icon: const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.notificationDot,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _PlaceholderTab({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.secondaryText,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
