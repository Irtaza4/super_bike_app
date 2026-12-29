import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bike_model.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_motion_effects.dart';

class SpecsDetailsScreen extends StatefulWidget {
  final BikeModel bike;
  final bool initialIsFavorite;
  final ValueChanged<bool>? onFavoriteChanged;
  final String? heroTag;

  const SpecsDetailsScreen({
    super.key,
    required this.bike,
    this.initialIsFavorite = false,
    this.onFavoriteChanged,
    this.heroTag,
  });

  @override
  State<SpecsDetailsScreen> createState() => _SpecsDetailsScreenState();
}

class _SpecsDetailsScreenState extends State<SpecsDetailsScreen> {
  late bool _isFavorite;
  late int _selectedColorIndex;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialIsFavorite;
    // Start on the bike's original unmodified studio finish
    final originalIndex =
        widget.bike.colorOptions.indexWhere((c) => c.isOriginal);
    _selectedColorIndex = originalIndex >= 0 ? originalIndex : 1;
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onFavoriteChanged?.call(_isFavorite);
  }

  void _showBuyNowSheet() {
    final selectedColor = widget.bike.colorOptions[_selectedColorIndex];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.primaryBlue,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Reserve ${widget.bike.name}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Finish: ${selectedColor.name} • ${widget.bike.formattedPrice} MSRP\nReady for pickup at New York GoFast Showroom.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.secondaryText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Reservation confirmed for ${widget.bike.name}!',
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.primaryBlue,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Confirm Reservation',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    final selectedOption = widget.bike.colorOptions[_selectedColorIndex];
    final targetTintColor = selectedOption.isOriginal
        ? Colors.transparent
        : selectedOption.color.withValues(alpha: selectedOption.tintStrength);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.lavenderTop,
        body: Column(
          children: [
            // Top showcase section on soft lavender background
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Text(
                      'Specs & Details',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                        letterSpacing: -0.2,
                      ),
                    ),
                    _CircleIconButton(
                      icon: _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: _isFavorite
                          ? AppColors.notificationDot
                          : AppColors.darkText,
                      onTap: _toggleFavorite,
                    ),
                  ],
                ),
              ),
            ),
            // Bike hero image
            Expanded(
              flex: 42,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: 22,
                      child: Container(
                        width: 245,
                        height: 22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 24,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Same bike, smooth paint-color shift without swapping the motorcycle model
                    Hero(
                      tag: widget.heroTag ?? 'bike-${widget.bike.id}',
                      flightShuttleBuilder: bikeHeroFlightShuttle,
                      child: TweenAnimationBuilder<Color?>(
                        duration: const Duration(milliseconds: 340),
                        curve: Curves.easeInOut,
                        tween: ColorTween(end: targetTintColor),
                        builder: (context, animatedColor, child) {
                          if (animatedColor == null ||
                              animatedColor.a < 0.01) {
                            return child!;
                          }
                          return ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              animatedColor,
                              BlendMode.color,
                            ),
                            child: child,
                          );
                        },
                        child: Image.asset(
                          widget.bike.imageAsset,
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom rounded white sheet — glides up smoothly as the bike lands
            Expanded(
              flex: 58,
              child: Builder(
                builder: (context) {
                  final routeAnim = ModalRoute.of(context)?.animation;
                  final sheet = Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.offWhiteSheet,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                    ),
                    child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title + Rating Row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.bike.name,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.darkText,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          widget.bike.subtitle,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: AppColors.secondaryText,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: AppColors.starYellow,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.bike.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Color Swatches Row
                              Row(
                                children: List.generate(
                                  widget.bike.colorOptions.length,
                                  (index) {
                                    final option =
                                        widget.bike.colorOptions[index];
                                    final isSelected =
                                        index == _selectedColorIndex;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedColorIndex = index;
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        margin:
                                            const EdgeInsets.only(right: 12),
                                        width: 32,
                                        height: 32,
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.primaryBlue
                                                    .withValues(alpha: 0.45)
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: option.color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Specifications',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkText,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 14),
                              // 3 Specification Cards
                              Row(
                                children: [
                                  Expanded(
                                    child: _SpecCard(
                                      icon: const Icon(
                                        Icons.bolt_rounded,
                                        color: AppColors.primaryBlue,
                                        size: 26,
                                      ),
                                      label: 'Engine',
                                      value: widget.bike.engine,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SpecCard(
                                      icon: const _WeightIcon(),
                                      label: 'Weight',
                                      value: widget.bike.weight,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SpecCard(
                                      icon: const Icon(
                                        Icons.speed_rounded,
                                        color: AppColors.primaryBlue,
                                        size: 25,
                                      ),
                                      label: 'Max speed',
                                      value: widget.bike.maxSpeed,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Bottom Price + Buy Now CTA Row
                      SafeArea(
                        top: false,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 42,
                              child: Container(
                                height: 58,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.subtleBorder,
                                  ),
                                ),
                                child: Text(
                                  widget.bike.formattedPrice,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 58,
                              child: SizedBox(
                                height: 58,
                                child: ElevatedButton(
                                  onPressed: _showBuyNowSheet,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    'Buy Now',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );

                  if (routeAnim == null) return sheet;
                  final sheetCurve = CurvedAnimation(
                    parent: routeAnim,
                    curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic),
                  );
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.22),
                      end: Offset.zero,
                    ).animate(sheetCurve),
                    child: FadeTransition(
                      opacity: sheetCurve,
                      child: sheet,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    this.iconColor = AppColors.darkText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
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
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  final Widget icon;
  final String label;
  final String value;

  const _SpecCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 28, child: Center(child: icon)),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom icon matching the blue segmented weight/cylinder glyph in the Dribbble shot.
class _WeightIcon extends StatelessWidget {
  const _WeightIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 22),
      painter: _WeightIconPainter(),
    );
  }
}

class _WeightIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryBlue
      ..style = PaintingStyle.fill;

    // Center tall rounded block
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.28, 0, size.width * 0.44, size.height),
        const Radius.circular(4),
      ),
      paint,
    );
    // Left side weight bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.06,
          size.height * 0.18,
          size.width * 0.14,
          size.height * 0.64,
        ),
        const Radius.circular(3),
      ),
      paint,
    );
    // Right side weight bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.80,
          size.height * 0.18,
          size.width * 0.14,
          size.height * 0.64,
        ),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
