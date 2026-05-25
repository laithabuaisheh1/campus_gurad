import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _textFadeAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Logo: fade + scale
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    // Subtitle: appears after logo
    _textFadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();

    // Navigate to login after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 255, 255, 1),
      body: SafeArea(
        child: Stack(
          children: [
            // ── Center: Logo card + title ──────────────────────
            Center(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo card (grey rounded square like in design)
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/logo.jpeg',
                            width: 140,
                            height: 140,
                            // Fallback widget in case asset not added yet:
                            errorBuilder: (context, error, stackTrace) =>
                                _buildFallbackLogo(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // "CAMPUS GUARD" text
                      const Text(
                        'CAMPUS\nGUARD',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 5,
                          color: Color(0xFFCC0000),
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Bottom: subtitle text ───────────────────────────
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _textFadeAnim,
                child: const Text(
                  'University Security System',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFFCC0000),
                    fontStyle: FontStyle.italic,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fallback if logo asset not found yet
  Widget _buildFallbackLogo() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Shield shape
        CustomPaint(size: const Size(100, 110), painter: _ShieldPainter()),
        // Icon on top
        const Icon(Icons.security, color: Colors.white, size: 44),
      ],
    );
  }
}

// Simple shield painter as logo placeholder
class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFCC0000);
    final path = Path();

    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height * 0.25);
    path.lineTo(size.width, size.height * 0.6);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2,
      size.height,
    );
    path.quadraticBezierTo(0, size.height * 0.6, 0, size.height * 0.6);
    path.lineTo(0, size.height * 0.25);
    path.close();

    canvas.drawPath(path, paint);

    // Dark top bar
    final topPaint = Paint()..color = const Color(0xFF1A1A1A);
    final topPath = Path();
    topPath.moveTo(size.width / 2, 0);
    topPath.lineTo(size.width, size.height * 0.25);
    topPath.lineTo(size.width, size.height * 0.3);
    topPath.lineTo(0, size.height * 0.3);
    topPath.lineTo(0, size.height * 0.25);
    topPath.close();
    canvas.drawPath(topPath, topPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
