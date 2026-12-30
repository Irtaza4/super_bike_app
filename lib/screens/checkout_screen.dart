import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bike_model.dart';
import '../models/reservation_model.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_motion_effects.dart';
import 'reservation_receipt_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final BikeModel bike;
  final BikeColorOption colorOption;
  final String activeAssetPath;
  final ValueChanged<ReservationModel> onReservationConfirmed;
  final VoidCallback onNavigateToGarage;

  const CheckoutScreen({
    super.key,
    required this.bike,
    required this.colorOption,
    required this.activeAssetPath,
    required this.onReservationConfirmed,
    required this.onNavigateToGarage,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  int _deliveryIndex = 0; // 0 = Showroom Pickup, 1 = White-Glove Delivery
  int _scheduleIndex = 0;
  int _paymentIndex = 0;
  bool _isConfirming = false;

  late final AnimationController _dispatchController;
  late final Animation<double> _bikeZoomOut;
  late final Animation<double> _formFadeOut;

  static const _deliveryModes = ['Showroom Pickup', 'White-Glove Delivery'];
  static const _schedules = ['Tomorrow', 'In 3 Days', 'This Weekend'];
  static const _payments = [
    (label: 'Apple Pay', sub: 'Instant Touch / Face ID', icon: Icons.apple),
    (
      label: 'Visa •••• 4242',
      sub: 'Expires 08/28',
      icon: Icons.credit_card_rounded,
    ),
    (
      label: 'GoFast Finance',
      sub: '0% APR for 12 months',
      icon: Icons.account_balance_wallet_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _dispatchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _bikeZoomOut = CurvedAnimation(
      parent: _dispatchController,
      curve: const Interval(0.08, 1.0, curve: Curves.easeInCubic),
    );
    _formFadeOut = CurvedAnimation(
      parent: _dispatchController,
      curve: const Interval(0.0, 0.70, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _dispatchController.dispose();
    super.dispose();
  }

  Future<void> _confirmReservation() async {
    if (_isConfirming) return;
    setState(() => _isConfirming = true);

    // 1. Play animated bike launch ("booked & heading out!")
    await _dispatchController.forward(from: 0.0);
    if (!mounted) return;

    final now = DateTime.now();
    final refSuffix = (1000 + (now.millisecondsSinceEpoch % 8999)).toString();
    final reservation = ReservationModel(
      referenceCode: '#GF-${now.year}-$refSuffix',
      bike: widget.bike,
      colorOption: widget.colorOption,
      bikeAssetPath: widget.activeAssetPath,
      deliveryMode: _deliveryModes[_deliveryIndex],
      scheduleLabel: _schedules[_scheduleIndex],
      paymentMethod: _payments[_paymentIndex].label,
      depositAmount: 500,
      createdAt: now,
    );

    widget.onReservationConfirmed(reservation);

    // 2. Transition smoothly into the sleek ticket-style Receipt screen
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (receiptContext, _, _) => ReservationReceiptScreen(
          reservation: reservation,
          onDoneToHome: () {
            Navigator.of(receiptContext).popUntil((route) => route.isFirst);
          },
          onViewGarage: () {
            Navigator.of(receiptContext).popUntil((route) => route.isFirst);
            widget.onNavigateToGarage();
          },
        ),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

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
            child: AnimatedBuilder(
              animation: _dispatchController,
              builder: (context, _) {
                final zoom = _bikeZoomOut.value;
                final fade = 1.0 - _formFadeOut.value;
                final bikeOffsetX = zoom * (screenWidth + 160);
                final wheelSpinOpacity = _isConfirming
                    ? math
                        .pow(_dispatchController.value, 0.4)
                        .toDouble()
                        .clamp(0.0, 1.0)
                    : 0.0;
                final wheelAngle = _dispatchController.value * math.pi * 14.0;
                final launchTilt =
                    -math.sin(_dispatchController.value * math.pi) * 0.055;

                return Column(
                  children: [
                    // Header
                    Opacity(
                      opacity: fade.clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: _isConfirming
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 46,
                                  height: 46,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 20,
                                    color: AppColors.darkText,
                                  ),
                                ),
                              ),
                            ),
                            const Text(
                              'Checkout',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            const SizedBox(width: 46),
                          ],
                        ),
                      ),
                    ),

                    // Scrollable Body
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bike Showcase Card — bike zooms off-screen when confirmed!
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withValues(alpha: fade.clamp(0.0, 1.0)),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: 0.04 * fade.clamp(0.0, 1.0),
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 132,
                                    width: double.infinity,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        if (wheelSpinOpacity > 0.02)
                                          Positioned.fill(
                                            child: CustomPaint(
                                              painter: SpeedLinesPainter(
                                                progress: 0.3 + zoom * 0.85,
                                                opacity:
                                                    wheelSpinOpacity * 0.55,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                          ),
                                        Transform.translate(
                                          offset: Offset(bikeOffsetX, 0),
                                          child: Transform.rotate(
                                            angle: launchTilt,
                                            alignment:
                                                const Alignment(-0.5, 0.6),
                                            child: AspectRatio(
                                              aspectRatio: 737 / 500,
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  Image.asset(
                                                    widget.activeAssetPath,
                                                    fit: BoxFit.contain,
                                                  ),
                                                  if (wheelSpinOpacity > 0.02)
                                                    CustomPaint(
                                                      painter:
                                                          SpinningWheelsPainter(
                                                        angle: wheelAngle,
                                                        opacity:
                                                            wheelSpinOpacity,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Opacity(
                                    opacity: fade.clamp(0.0, 1.0),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  widget.bike.name,
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.darkText,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Row(
                                                  children: [
                                                    Container(
                                                      width: 10,
                                                      height: 10,
                                                      decoration: BoxDecoration(
                                                        color: widget
                                                            .colorOption.color,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Text(
                                                        '${widget.colorOption.name} • ${widget.bike.engine}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 12.5,
                                                          color: AppColors
                                                              .secondaryText,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            widget.bike.formattedPrice,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primaryBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Remaining Checkout Form fades cleanly as bike launches
                            Opacity(
                              opacity: fade.clamp(0.0, 1.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Fulfillment',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: List.generate(
                                      _deliveryModes.length,
                                      (i) {
                                        final selected = _deliveryIndex == i;
                                        return Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(
                                              () => _deliveryIndex = i,
                                            ),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              margin: EdgeInsets.only(
                                                right: i == 0 ? 10 : 0,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 13,
                                                horizontal: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? AppColors.primaryBlue
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    i == 0
                                                        ? Icons
                                                            .storefront_rounded
                                                        : Icons
                                                            .local_shipping_outlined,
                                                    size: 18,
                                                    color: selected
                                                        ? Colors.white
                                                        : AppColors.darkText,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Text(
                                                      _deliveryModes[i],
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: selected
                                                            ? Colors.white
                                                            : AppColors
                                                                .darkText,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: List.generate(
                                      _schedules.length,
                                      (i) {
                                        final selected = _scheduleIndex == i;
                                        return Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(
                                              () => _scheduleIndex = i,
                                            ),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 180,
                                              ),
                                              margin: EdgeInsets.only(
                                                right: i < 2 ? 8 : 0,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                              ),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: selected
                                                      ? AppColors.primaryBlue
                                                      : Colors.transparent,
                                                  width: 1.6,
                                                ),
                                              ),
                                              child: Text(
                                                _schedules[i],
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: selected
                                                      ? AppColors.primaryBlue
                                                      : AppColors.darkText,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Payment Method',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Column(
                                    children: List.generate(
                                      _payments.length,
                                      (i) {
                                        final item = _payments[i];
                                        final selected = _paymentIndex == i;
                                        return GestureDetector(
                                          onTap: () =>
                                              setState(() => _paymentIndex = i),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            margin: const EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: selected
                                                    ? AppColors.primaryBlue
                                                    : Colors.transparent,
                                                width: 1.6,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 38,
                                                  height: 38,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.lavenderTop
                                                        .withValues(alpha: 0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    item.icon,
                                                    size: 20,
                                                    color:
                                                        AppColors.primaryBlue,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        item.label,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .darkText,
                                                        ),
                                                      ),
                                                      Text(
                                                        item.sub,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .secondaryText,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Icon(
                                                  selected
                                                      ? Icons
                                                          .radio_button_checked_rounded
                                                      : Icons
                                                          .radio_button_off_rounded,
                                                  color: selected
                                                      ? AppColors.primaryBlue
                                                      : AppColors.secondaryText,
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Summary card
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Column(
                                      children: [
                                        _SummaryRow(
                                          label: 'Vehicle MSRP',
                                          value: widget.bike.formattedPrice,
                                        ),
                                        const SizedBox(height: 8),
                                        const _SummaryRow(
                                          label: 'Dealer Prep & Setup',
                                          value: 'Included',
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          child: Divider(
                                            height: 1,
                                            color: AppColors.subtleBorder,
                                          ),
                                        ),
                                        const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Refundable Deposit Due Today',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Text(
                                              '\$500',
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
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
                          ],
                        ),
                      ),
                    ),

                    // Bottom Confirm Reservation Button
                    Opacity(
                      opacity: fade.clamp(0.0, 1.0),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                        child: SafeArea(
                          top: false,
                          child: SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed:
                                  _isConfirming ? null : _confirmReservation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Confirm Reservation • \$500',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.darkText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
