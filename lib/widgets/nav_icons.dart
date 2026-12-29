import 'package:flutter/material.dart';

enum NavIconType { home, favorites, message, profile }

/// Pixel-accurate vector icons matching the GoFast bottom navigation bar
/// (Iconly / Iconsax style: rounded pentagon home with inner pill, soft heart,
/// centered-tail 3-dot message bubble, and circle + closed-oval profile).
class GoFastNavIcon extends StatelessWidget {
  final NavIconType type;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  const GoFastNavIcon({
    super.key,
    required this.type,
    required this.isSelected,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoFastNavIconPainter(
        type: type,
        isSelected: isSelected,
        color: isSelected ? activeColor : inactiveColor,
      ),
    );
  }
}

class _GoFastNavIconPainter extends CustomPainter {
  final NavIconType type;
  final bool isSelected;
  final Color color;

  const _GoFastNavIconPainter({
    required this.type,
    required this.isSelected,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    switch (type) {
      case NavIconType.home:
        _paintHome(canvas);
      case NavIconType.favorites:
        _paintHeart(canvas);
      case NavIconType.message:
        _paintMessage(canvas);
      case NavIconType.profile:
        _paintProfile(canvas);
    }

    canvas.restore();
  }

  void _paintHome(Canvas canvas) {
    // Rounded-pentagon house silhouette (no overhanging eaves)
    final path = Path()
      ..moveTo(10.2, 2.75)
      ..quadraticBezierTo(12.0, 1.45, 13.8, 2.75)
      ..lineTo(19.65, 7.1)
      ..quadraticBezierTo(21.15, 8.25, 21.15, 10.15)
      ..lineTo(21.15, 17.6)
      ..quadraticBezierTo(21.15, 21.1, 17.65, 21.1)
      ..lineTo(6.35, 21.1)
      ..quadraticBezierTo(2.85, 21.1, 2.85, 17.6)
      ..lineTo(2.85, 10.15)
      ..quadraticBezierTo(2.85, 8.25, 4.35, 7.1)
      ..close();

    if (isSelected) {
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      // Small white vertical pill near bottom center
      final pillPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(11.15, 14.3, 1.7, 3.6),
          const Radius.circular(1.0),
        ),
        pillPaint,
      );
    } else {
      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, strokePaint);

      // Small vertical dash inside
      canvas.drawLine(
        const Offset(12.0, 14.6),
        const Offset(12.0, 17.5),
        strokePaint,
      );
    }
  }

  void _paintHeart(Canvas canvas) {
    final path = Path()
      ..moveTo(12.0, 20.4)
      ..cubicTo(11.55, 20.4, 3.2, 15.1, 3.2, 9.25)
      ..cubicTo(3.2, 5.85, 5.75, 3.55, 8.65, 3.55)
      ..cubicTo(10.35, 3.55, 11.45, 4.4, 12.0, 5.35)
      ..cubicTo(12.55, 4.4, 13.65, 3.55, 15.35, 3.55)
      ..cubicTo(18.25, 3.55, 20.8, 5.85, 20.8, 9.25)
      ..cubicTo(20.8, 15.1, 12.45, 20.4, 12.0, 20.4)
      ..close();

    if (isSelected) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.65
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _paintMessage(Canvas canvas) {
    // Rounded squircle speech bubble with centered bottom V-tail
    final path = Path()
      ..moveTo(7.4, 3.1)
      ..lineTo(16.6, 3.1)
      ..quadraticBezierTo(20.8, 3.1, 20.8, 7.3)
      ..lineTo(20.8, 14.2)
      ..quadraticBezierTo(20.8, 18.4, 16.6, 18.4)
      ..lineTo(14.5, 18.4)
      ..lineTo(12.6, 20.55)
      ..quadraticBezierTo(12.0, 21.2, 11.4, 20.55)
      ..lineTo(9.5, 18.4)
      ..lineTo(7.4, 18.4)
      ..quadraticBezierTo(3.2, 18.4, 3.2, 14.2)
      ..lineTo(3.2, 7.3)
      ..quadraticBezierTo(3.2, 3.1, 7.4, 3.1)
      ..close();

    if (isSelected) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.65
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Three centered horizontal dots inside bubble
    final dotPaint = Paint()
      ..color = isSelected ? Colors.white : color
      ..style = PaintingStyle.fill;
    const dotY = 10.8;
    const dotR = 1.05;
    canvas.drawCircle(const Offset(8.2, dotY), dotR, dotPaint);
    canvas.drawCircle(const Offset(12.0, dotY), dotR, dotPaint);
    canvas.drawCircle(const Offset(15.8, dotY), dotR, dotPaint);
  }

  void _paintProfile(Canvas canvas) {
    final headCenter = const Offset(12.0, 7.15);
    const headRadius = 3.95;

    // Closed oval/capsule torso underneath
    final bodyRect = Rect.fromCenter(
      center: const Offset(12.0, 17.55),
      width: 12.6,
      height: 6.1,
    );

    if (isSelected) {
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(headCenter, headRadius, fillPaint);
      canvas.drawOval(bodyRect, fillPaint);
    } else {
      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawCircle(headCenter, headRadius, strokePaint);
      canvas.drawOval(bodyRect, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoFastNavIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.isSelected != isSelected ||
        oldDelegate.color != color;
  }
}
