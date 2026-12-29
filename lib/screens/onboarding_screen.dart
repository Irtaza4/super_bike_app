import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bike_model.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_motion_effects.dart';
import '../widgets/gofast_logo.dart';
import 'main_shell_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _replayWinkController;
  late final AnimationController _exitController;

  bool _isExiting = false;

  // Logo animations
  late final Animation<double> _iconMorph;
  late final Animation<double> _introWink;
  late final Animation<double> _textReveal;
  late final Animation<double> _textShimmer;

  // Bike drive-in & suspension settle animations
  late final Animation<double> _bikeDrive;
  late final Animation<double> _brakeDive;

  // Bike forward launch exit animations
  late final Animation<double> _bikeLaunch;
  late final Animation<double> _uiFadeOut;

  // Bottom content staggered animations
  late final Animation<double> _headlineAnim;
  late final Animation<double> _subtitleAnim;
  late final Animation<double> _buttonAnim;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );

    _replayWinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );

    // 1. Eyes appear & wink first, then morph into the GoFast helmet icon
    _introWink = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.08, 0.42, curve: Curves.easeInOut),
    );
    _iconMorph = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.24, 0.54, curve: Curves.easeOutBack),
    );
    _textReveal = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.62, curve: Curves.easeOutCubic),
    );
    _textShimmer = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.42, 0.84, curve: Curves.easeInOut),
    );

    // 2. Superbike drives in from the left with spinning wheels + brake dive settle
    _bikeDrive = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.14, 0.78, curve: Curves.easeOutQuart),
    );
    _brakeDive = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.64, 0.90, curve: Curves.easeInOut),
    );

    // 3. Staggered text & CTA button
    _headlineAnim = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.58, 0.86, curve: Curves.easeOutCubic),
    );
    _subtitleAnim = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.66, 0.92, curve: Curves.easeOutCubic),
    );
    _buttonAnim = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.72, 1.00, curve: Curves.easeOutBack),
    );

    // 4. Exit launch: bike accelerates forward off-screen right into Home
    _bikeLaunch = CurvedAnimation(
      parent: _exitController,
      curve: const Interval(0.08, 1.0, curve: Curves.easeInCubic),
    );
    _uiFadeOut = CurvedAnimation(
      parent: _exitController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
    );

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _replayWinkController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  void _triggerWinkReplay() {
    if (_isExiting || _replayWinkController.isAnimating) return;
    _replayWinkController.forward(from: 0.0);
  }

  void _replayFullEntrance() {
    if (_isExiting) return;
    _introController.forward(from: 0.0);
  }

  Future<void> _onGetStartedPressed() async {
    if (_isExiting) return;
    setState(() => _isExiting = true);

    await _exitController.forward(from: 0.0);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const MainShellScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.16, 0.0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF3E3BF7),
                AppColors.primaryBlue,
                AppColors.primaryBlueDeep,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _introController,
                  _replayWinkController,
                  _exitController,
                ]),
                builder: (context, _) {
                  // Combine intro wink with optional tap-to-wink replay
                  final activeWink = _replayWinkController.isAnimating
                      ? _replayWinkController.value
                      : _introWink.value;

                  final drive = _bikeDrive.value;
                  final launch = _bikeLaunch.value;
                  final exitFade = 1.0 - _uiFadeOut.value;

                  // Horizontal motion: enters from left, then launches forward to the right on Get Started
                  final enterOffsetX = (1.0 - drive) * -(screenWidth + 140);
                  final launchOffsetX = launch * (screenWidth + 180);
                  final bikeOffsetX = _isExiting ? launchOffsetX : enterOffsetX;

                  // Wheel spin opacity & angle for both entry drive-in and forward exit launch
                  final double wheelSpinOpacity;
                  final double wheelAngle;
                  if (_isExiting) {
                    wheelSpinOpacity =
                        math.pow(_exitController.value, 0.45).toDouble().clamp(0.0, 1.0);
                    wheelAngle = _exitController.value * math.pi * 14.0;
                  } else {
                    wheelSpinOpacity = drive > 0.01 && drive < 0.995
                        ? math.pow(1.0 - drive, 0.7).toDouble().clamp(0.0, 1.0)
                        : 0.0;
                    wheelAngle = drive * math.pi * 12.0;
                  }

                  // Suspension pitch: nose-down brake dive on stop, slight nose-up wheelie on launch
                  final brakeTilt =
                      math.sin(_brakeDive.value * math.pi) * 0.032;
                  final launchTilt =
                      -math.sin(_exitController.value * math.pi) * 0.052;
                  final activeTilt = _isExiting ? launchTilt : brakeTilt;

                  return Column(
                    children: [
                      const SizedBox(height: 44),
                      // Animated GoFast Logo (wink -> morph -> text reveal + shimmer)
                      Opacity(
                        opacity: exitFade.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, -14 * _uiFadeOut.value),
                          child: GoFastLogo(
                            iconHeight: 34,
                            fontSize: 28,
                            iconMorphProgress:
                                _iconMorph.value.clamp(0.0, 1.0),
                            winkProgress: activeWink,
                            textRevealProgress: _textReveal.value,
                            shimmerProgress: _replayWinkController.isAnimating
                                ? _replayWinkController.value
                                : _textShimmer.value,
                            onTap: _triggerWinkReplay,
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Hero superbike driving in from left and launching forward on Get Started
                      GestureDetector(
                        onTap: _replayFullEntrance,
                        child: SizedBox(
                          height: 240,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              // Aerodynamic speed lines trailing behind the bike
                              if (wheelSpinOpacity > 0.02)
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: SpeedLinesPainter(
                                      progress: _isExiting
                                          ? (0.35 + launch * 0.85)
                                          : drive,
                                      opacity: wheelSpinOpacity * 0.62,
                                    ),
                                  ),
                                ),
                              // Bike + Ground Shadow + Spinning Wheel Overlays moving together
                              Transform.translate(
                                offset: Offset(bikeOffsetX, 0),
                                child: Transform.rotate(
                                  angle: activeTilt,
                                  alignment: _isExiting
                                      ? const Alignment(-0.55, 0.55)
                                      : const Alignment(0.35, 0.65),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Ground shadow beneath the tires
                                      Positioned(
                                        bottom: 18,
                                        child: Container(
                                          width: 245,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(100),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.34),
                                                blurRadius: 28,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Aspect-locked bike + spinning wheels so wheel overlays align dead-center
                                      SizedBox(
                                        height: 222,
                                        child: AspectRatio(
                                          aspectRatio: 737 / 500,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Image.asset(
                                                featuredHeroBike.imageAsset,
                                                fit: BoxFit.contain,
                                              ),
                                              if (wheelSpinOpacity > 0.01)
                                                CustomPaint(
                                                  painter:
                                                      SpinningWheelsPainter(
                                                    angle: wheelAngle,
                                                    opacity: wheelSpinOpacity,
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
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Staggered Headline
                      Opacity(
                        opacity:
                            (_headlineAnim.value * exitFade).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            (1.0 - _headlineAnim.value) * 24 +
                                _uiFadeOut.value * 16,
                          ),
                          child: const Text(
                            'Find your dream\nmotorbike right now',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              height: 1.22,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Staggered Subtitle
                      Opacity(
                        opacity:
                            (_subtitleAnim.value * exitFade).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            (1.0 - _subtitleAnim.value) * 18 +
                                _uiFadeOut.value * 14,
                          ),
                          child: Text(
                            'Sign up or login to see what happening near you',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w400,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      // Staggered Get Started Button
                      Opacity(
                        opacity: (_buttonAnim.value * exitFade).clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            (1.0 - _buttonAnim.value) * 20 +
                                _uiFadeOut.value * 18,
                          ),
                          child: Transform.scale(
                            scale: 0.94 + 0.06 * _buttonAnim.value,
                            child: SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                onPressed: _onGetStartedPressed,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.darkText,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
