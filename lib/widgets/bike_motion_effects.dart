import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Shared Hero flight shuttle that gives the bike real driving motion
/// (rolling wheels, slight lean/wheelie tilt, and trailing wind streaks)
/// as it transitions between Home cards and Specs & Details.
Widget bikeHeroFlightShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final Hero toHero = toHeroContext.widget as Hero;
  final isPush = flightDirection == HeroFlightDirection.push;

  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = animation.value;
      // Peaks in the middle of the flight, 0 at start and landing
      final motionPeak = math.sin(t * math.pi).clamp(0.0, 1.0);

      // Subtle launch pitch during flight (nose slightly up on push, gentle brake tilt on pop)
      final tilt = (isPush ? -0.065 : 0.05) * motionPeak;

      // Slight horizontal surge forward during the middle of flight
      final surgeX = (isPush ? 12.0 : -10.0) * motionPeak;

      // Rapid wheel rotation throughout flight
      final wheelAngle = t * math.pi * 10.0 * (isPush ? 1.0 : -1.0);

      return Transform.translate(
        offset: Offset(surgeX, -6.0 * motionPeak),
        child: Transform.rotate(
          angle: tilt,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              if (motionPeak > 0.04)
                Positioned.fill(
                  child: CustomPaint(
                    painter: SpeedLinesPainter(
                      progress: t,
                      opacity: motionPeak * 0.55,
                      color: const Color(0xFF3B38F6),
                    ),
                  ),
                ),
              child!,
              if (motionPeak > 0.04)
                Positioned.fill(
                  child: CustomPaint(
                    painter: SpinningWheelsPainter(
                      angle: wheelAngle,
                      opacity: motionPeak * 0.85,
                      rearCenter: const Offset(0.165, 0.70),
                      frontCenter: const Offset(0.83, 0.73),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
    child: toHero.child,
  );
}

/// Draws rotating metallic spoke streaks and subtle rim highlights
/// aligned to the 3/4 perspective rear and front wheels of our superbike assets.
class SpinningWheelsPainter extends CustomPainter {
  final double angle;
  final double opacity;
  final Offset rearCenter;
  final Offset frontCenter;

  const SpinningWheelsPainter({
    required this.angle,
    required this.opacity,
    this.rearCenter = const Offset(0.145, 0.685),
    this.frontCenter = const Offset(0.835, 0.735),
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Rear wheel (left)
    _drawWheelSpin(
      canvas: canvas,
      center: Offset(size.width * rearCenter.dx, size.height * rearCenter.dy),
      rx: size.width * 0.086,
      ry: size.height * 0.142,
      spokeCount: 5,
    );

    // Front wheel (right)
    _drawWheelSpin(
      canvas: canvas,
      center:
          Offset(size.width * frontCenter.dx, size.height * frontCenter.dy),
      rx: size.width * 0.114,
      ry: size.height * 0.180,
      spokeCount: 6,
    );
  }

  void _drawWheelSpin({
    required Canvas canvas,
    required Offset center,
    required double rx,
    required double ry,
    required int spokeCount,
  }) {
    if (rx <= 0 || ry <= 0) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1.0, ry / rx);

    // Soft dark motion-blur rim ring
    final blurRing = Paint()
      ..color = Colors.black.withValues(alpha: 0.22 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.32;
    canvas.drawCircle(Offset.zero, rx * 0.72, blurRing);

    // Spinning metallic spoke streaks
    final spokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.56 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.12
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < spokeCount; i++) {
      final a = angle + (i * 2 * math.pi / spokeCount);
      final inner = Offset(math.cos(a) * rx * 0.22, math.sin(a) * rx * 0.22);
      final outer = Offset(math.cos(a) * rx * 0.78, math.sin(a) * rx * 0.78);
      canvas.drawLine(inner, outer, spokePaint);
    }

    // Subtle rotating rim accent arcs
    final rimArcPaint = Paint()
      ..color = const Color(0xFF4CE038).withValues(alpha: 0.50 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.07
      ..strokeCap = StrokeCap.round;
    final arcRect = Rect.fromCircle(center: Offset.zero, radius: rx * 0.88);
    canvas.drawArc(arcRect, angle, 0.9, false, rimArcPaint);
    canvas.drawArc(arcRect, angle + math.pi, 0.9, false, rimArcPaint);

    // Center hub highlight
    canvas.drawCircle(
      Offset.zero,
      rx * 0.15,
      Paint()..color = Colors.white.withValues(alpha: 0.42 * opacity),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SpinningWheelsPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.opacity != opacity;
  }
}

/// Sleek horizontal wind/speed streaks behind a moving superbike.
class SpeedLinesPainter extends CustomPainter {
  final double progress;
  final double opacity;
  final Color color;

  const SpeedLinesPainter({
    required this.progress,
    required this.opacity,
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final lines = [
      (y: 0.28, len: 86.0, shift: 0.0, stroke: 2.2),
      (y: 0.46, len: 120.0, shift: 0.12, stroke: 2.6),
      (y: 0.62, len: 74.0, shift: 0.06, stroke: 1.8),
      (y: 0.78, len: 105.0, shift: 0.18, stroke: 2.0),
    ];

    for (final line in lines) {
      final y = size.height * line.y;
      final endX = size.width * (0.15 + progress * 0.55) - line.shift * 110;
      final startX = endX - line.len;

      final paint = Paint()
        ..strokeWidth = line.stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0.0),
            color.withValues(alpha: opacity),
          ],
        ).createShader(Rect.fromLTRB(startX, y, endX, y));

      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SpeedLinesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.opacity != opacity ||
        oldDelegate.color != color;
  }
}
