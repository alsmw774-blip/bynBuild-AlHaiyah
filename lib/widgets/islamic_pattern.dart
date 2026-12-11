import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class IslamicPatternBackground extends StatelessWidget {
  final Widget child;
  final Color patternColor;
  final double opacity;

  const IslamicPatternBackground({
    super.key,
    required this.child,
    this.patternColor = AppColors.gold,
    this.opacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _IslamicGeometryPainter(
              color: patternColor.withAlpha((opacity * 255).round()),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _IslamicGeometryPainter extends CustomPainter {
  final Color color;

  _IslamicGeometryPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const double step = 64.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        _drawOctagram(canvas, Offset(x, y), step * 0.36, paint);
      }
    }
  }

  void _drawOctagram(Canvas canvas, Offset center, double r, Paint paint) {
    final path1 = Path();
    final path2 = Path();
    for (int i = 0; i < 4; i++) {
      final a1 = (i * math.pi / 2);
      final p1 = Offset(
        center.dx + r * math.cos(a1),
        center.dy + r * math.sin(a1),
      );
      if (i == 0) {
        path1.moveTo(p1.dx, p1.dy);
      } else {
        path1.lineTo(p1.dx, p1.dy);
      }

      final a2 = a1 + (math.pi / 4);
      final p2 = Offset(
        center.dx + r * math.cos(a2),
        center.dy + r * math.sin(a2),
      );
      if (i == 0) {
        path2.moveTo(p2.dx, p2.dy);
      } else {
        path2.lineTo(p2.dx, p2.dy);
      }
    }
    path1.close();
    path2.close();
    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant _IslamicGeometryPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AcademyEmblem extends StatelessWidget {
  final double size;

  const AcademyEmblem({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.primaryLight, AppColors.primaryDark],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: AppColors.gold, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withAlpha(70),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: size * 0.62,
              color: AppColors.gold.withAlpha(90),
            ),
            Text(
              'ح',
              style: TextStyle(
                color: AppColors.goldLight,
                fontSize: size * 0.44,
                fontWeight: FontWeight.bold,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Route<T> smoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
