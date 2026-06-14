// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

// ─────────────────────────────────────────────
// STAT CARD
// ─────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(icon, size: 80, color: Colors.white.withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// DARK FEATURE CARD
// ─────────────────────────────────────────────
class DarkFeatureCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;

  const DarkFeatureCard({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: child,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MAP FALLBACK
// ─────────────────────────────────────────────
class MapFallback extends StatelessWidget {
  const MapFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardDark,
      child: Stack(
        children: [
          CustomPaint(size: Size.infinite, painter: _GridPainter()),
          const Positioned(
            left: 8, top: 0, bottom: 0,
            child: Center(child: Icon(Icons.chevron_left, color: AppColors.primary, size: 40)),
          ),
          const Positioned(
            right: 8, top: 0, bottom: 0,
            child: Center(child: Icon(Icons.chevron_right, color: AppColors.primary, size: 40)),
          ),
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('MAP', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 3)),
                SizedBox(height: 8),
                Icon(Icons.map, color: AppColors.primary, size: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.08)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// SOS FALLBACK
// ─────────────────────────────────────────────
class SOSFallback extends StatelessWidget {
  const SOSFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardDark,
      child: Stack(
        children: [
          CustomPaint(size: Size.infinite, painter: _NetworkPainter()),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70, height: 70,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Center(
                    child: Text('SOS', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('CAMPUS EMERGENCY', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NetworkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.primary.withOpacity(0.2)..strokeWidth = 1;
    final points = [
      Offset(size.width * 0.1, size.height * 0.2),
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.5, size.height * 0.3),
      Offset(size.width * 0.7, size.height * 0.8),
      Offset(size.width * 0.9, size.height * 0.2),
      Offset(size.width * 0.15, size.height * 0.9),
      Offset(size.width * 0.85, size.height * 0.6),
    ];
    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        canvas.drawLine(points[i], points[j], paint);
      }
    }
    final dotPaint = Paint()..color = AppColors.primary.withOpacity(0.5);
    for (final point in points) {
      canvas.drawCircle(point, 3, dotPaint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}