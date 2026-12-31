import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/stock_controller.dart';
import 'login_page.dart';

/// Attractive Stocka splash screen with custom inventory box logo,
/// "Smart Inventory, Safer Communities" tagline, brown-white background
/// illustration, and smooth loading animation.
class SplashPage extends StatefulWidget {
  final StockController controller;

  const SplashPage({super.key, required this.controller});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward();

    _navTimer = Timer(const Duration(milliseconds: 2200), _goToDashboard);
  }

  void _goToDashboard() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) =>
            LoginPage(controller: widget.controller),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Stack(
        children: [
          // Brown & white/cream background illustration
          const Positioned.fill(
            child: CustomPaint(painter: _SplashBackgroundPainter()),
          ),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Stocka application logo
                        Container(
                          width: 112,
                          height: 112,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.espressoBrown
                                    .withValues(alpha: 0.22),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/stocka_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Stocka',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: AppTheme.espressoBrown,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Smart Inventory, Safer Communities',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.walnutBrown,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: const LinearProgressIndicator(
                              minHeight: 5,
                              backgroundColor: AppTheme.creamSurface,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.warmCaramel,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _SplashBackgroundPainter extends CustomPainter {
  const _SplashBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topBlob = Paint()
      ..color = AppTheme.creamSurface
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.12),
      size.width * 0.42,
      topBlob,
    );

    final accentRing = Paint()
      ..color = AppTheme.warmCaramel.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.82),
      size.width * 0.36,
      accentRing,
    );

    final bottomWave = Paint()
      ..color = AppTheme.espressoBrown.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.78,
        size.width,
        size.height * 0.9,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, bottomWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InventoryBoxLogoPainter extends CustomPainter {
  const _InventoryBoxLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final boxPaint = Paint()
      ..color = AppTheme.creamBackground
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = AppTheme.warmCaramel.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    // Isometric cube representing an inventory box
    final top = Offset(cx, cy - 26);
    final leftTop = Offset(cx - 26, cy - 12);
    final rightTop = Offset(cx + 26, cy - 12);
    final center = Offset(cx, cy + 2);
    final leftBottom = Offset(cx - 26, cy + 16);
    final rightBottom = Offset(cx + 26, cy + 16);
    final bottom = Offset(cx, cy + 30);

    final topFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(rightTop.dx, rightTop.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(leftTop.dx, leftTop.dy)
      ..close();
    canvas.drawPath(topFace, fillPaint);
    canvas.drawPath(topFace, boxPaint);

    final leftFace = Path()
      ..moveTo(leftTop.dx, leftTop.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(leftBottom.dx, leftBottom.dy)
      ..close();
    canvas.drawPath(leftFace, boxPaint);

    final rightFace = Path()
      ..moveTo(rightTop.dx, rightTop.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(rightBottom.dx, rightBottom.dy)
      ..close();
    canvas.drawPath(rightFace, boxPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
