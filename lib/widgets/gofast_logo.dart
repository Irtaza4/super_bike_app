import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom GoFast logo matching the Dribbble shot, with animated eye-wink,
/// helmet morph, text slide-reveal, and light-sheen sweep.
class GoFastLogo extends StatelessWidget {
  final double iconHeight;
  final double fontSize;

  /// 0.0 -> 1.0: drives the helmet pop-in & morph from expressive eyes to final icon.
  final double iconMorphProgress;

  /// 0.0 = eyes open, 0.5 = right eye fully winked, 1.0 = eyes open again.
  final double winkProgress;

  /// 0.0 -> 1.0: slides and fades in the "GoFast" wordmark with letter-spacing settle.
  final double textRevealProgress;

  /// 0.0 -> 1.0: sweeps a bright sheen highlight across the "GoFast" text.
  final double shimmerProgress;

  /// Optional tap callback (e.g. to replay the wink).
  final VoidCallback? onTap;

  const GoFastLogo({
    super.key,
    this.iconHeight = 32,
    this.fontSize = 26,
    this.iconMorphProgress = 1.0,
    this.winkProgress = 0.0,
    this.textRevealProgress = 1.0,
    this.shimmerProgress = 1.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Subtle playful tilt during the wink peak
    final winkIntensity = math.sin(winkProgress.clamp(0.0, 1.0) * math.pi);
    final tiltAngle = -0.09 * winkIntensity;
    final iconScale = 0.72 + 0.28 * iconMorphProgress.clamp(0.0, 1.0);

    final reveal = textRevealProgress.clamp(0.0, 1.0);
    final letterSpacing = 3.2 - 3.6 * reveal; // settles smoothly to -0.4

    Widget wordmark = Text(
      'GoFast',
      style: TextStyle(
        color: Colors.white,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: letterSpacing,
      ),
    );

    // Apply sleek diagonal shimmer sweep while shimmerProgress is in (0, 1)
    if (shimmerProgress > 0.0 && shimmerProgress < 1.0) {
      final sweep = -0.6 + shimmerProgress * 2.2;
      wordmark = ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          return LinearGradient(
            begin: Alignment(sweep - 0.45, -0.5),
            end: Alignment(sweep + 0.45, 0.5),
            colors: const [
              Colors.white70,
              Colors.white,
              Color(0xFFD6DCFF),
              Colors.white,
              Colors.white70,
            ],
            stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
          ).createShader(bounds);
        },
        child: wordmark,
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Transform.scale(
            scale: iconScale,
            child: Transform.rotate(
              angle: tiltAngle,
              child: CustomPaint(
                size: Size(iconHeight * 1.48, iconHeight),
                painter: _GoFastHelmetPainter(
                  morphProgress: iconMorphProgress.clamp(0.0, 1.0),
                  winkIntensity: winkIntensity,
                ),
              ),
            ),
          ),
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: reveal.clamp(0.001, 1.0),
              child: Opacity(
                opacity: reveal,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Transform.translate(
                    offset: Offset((1.0 - reveal) * -14, 0),
                    child: wordmark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoFastHelmetPainter extends CustomPainter {
  final double morphProgress;
  final double winkIntensity;

  const _GoFastHelmetPainter({
    required this.morphProgress,
    required this.winkIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final bluePaint = Paint()
      ..color = AppColors.primaryBlue
      ..style = PaintingStyle.fill;

    // Outer white helmet frame fades/grows cleanly from a soft pill into the exact GoFast badge
    final bottomRightRadius =
        h * (0.48 - 0.32 * morphProgress); // morphs 0.48 -> 0.16 notch
    final outerInset = (1.0 - morphProgress) * (h * 0.12);

    final outerRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(outerInset, outerInset, w - outerInset, h - outerInset),
      topLeft: Radius.circular(h * 0.48),
      topRight: Radius.circular(h * 0.48),
      bottomLeft: Radius.circular(h * 0.48),
      bottomRight: Radius.circular(bottomRightRadius),
    );
    canvas.drawRRect(
      outerRect,
      whitePaint..color = Colors.white.withValues(alpha: morphProgress),
    );

    // Inner blue visor pill
    final insetX = w * 0.14;
    final insetY = h * 0.22;
    final visorRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(insetX, insetY, w - insetX * 2, h - insetY * 2),
      Radius.circular(h * 0.34),
    );
    canvas.drawRRect(visorRect, bluePaint);

    // Reset white paint opacity for eyes
    whitePaint.color = Colors.white;

    // Eyes start slightly larger & glance slightly right, then settle into the iconic dots
    final eyeScale = 1.25 - 0.25 * morphProgress;
    final dotRadius = h * 0.095 * eyeScale;
    final centerY = h * 0.5;
    final glanceX = (1.0 - morphProgress) * (w * 0.03);

    // Left eye (always open, subtly widens slightly during wink)
    final leftRadius = dotRadius * (1.0 + 0.08 * winkIntensity);
    canvas.drawCircle(
      Offset(w * 0.36 + glanceX, centerY),
      leftRadius,
      whitePaint,
    );

    // Right eye: smoothly morphs from circle -> sleek curved wink arc -> circle
    final rightCenter = Offset(w * 0.64 + glanceX, centerY);
    if (winkIntensity > 0.35) {
      final arcT = ((winkIntensity - 0.35) / 0.65).clamp(0.0, 1.0);
      final winkPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = (dotRadius * 0.85).clamp(1.8, 3.4)
        ..strokeCap = StrokeCap.round;

      final halfW = dotRadius * (1.15 + 0.35 * arcT);
      final curveDepth = dotRadius * 0.85 * arcT;
      final path = Path()
        ..moveTo(rightCenter.dx - halfW, rightCenter.dy + curveDepth * 0.2)
        ..quadraticBezierTo(
          rightCenter.dx,
          rightCenter.dy - curveDepth,
          rightCenter.dx + halfW,
          rightCenter.dy + curveDepth * 0.2,
        );
      canvas.drawPath(path, winkPaint);
    } else {
      // Squish vertically as it begins/ends the wink
      final squashY = (1.0 - winkIntensity * 2.1).clamp(0.22, 1.0);
      final stretchX = 1.0 + winkIntensity * 0.55;
      canvas.drawOval(
        Rect.fromCenter(
          center: rightCenter,
          width: dotRadius * 2 * stretchX,
          height: dotRadius * 2 * squashY,
        ),
        whitePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GoFastHelmetPainter oldDelegate) {
    return oldDelegate.morphProgress != morphProgress ||
        oldDelegate.winkIntensity != winkIntensity;
  }
}
