import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Remove before Play Store release
  await FirebaseAuth.instance.setSettings(
    appVerificationDisabledForTesting: true,
  );

  runApp(const SubHyatraApp());
}

class SubHyatraApp extends StatelessWidget {
  const SubHyatraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _busInController;
  late AnimationController _busStopController;
  late AnimationController _hornController;
  late AnimationController _logoController;
  late AnimationController _busOutController;
  late AnimationController _wheelController;
  late AnimationController _exitController;

  late Animation<double> _busStopBounceAnim;
  late Animation<double> _hornAnim;

  @override
  void initState() {
    super.initState();

    _busInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _busStopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _busStopBounceAnim = CurvedAnimation(
      parent: _busStopController,
      curve: Curves.easeOutBack,
    );

    _hornController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _hornAnim = CurvedAnimation(parent: _hornController, curve: Curves.easeOut);

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _busOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _runTimeline();
  }

  Future<void> _runTimeline() async {
    await Future.delayed(const Duration(milliseconds: 200));

    await _busInController.forward();

    _wheelController.stop();
    await _busStopController.forward();

    _hornController.forward();
    await _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 2000));

    _wheelController.repeat();
    await _busOutController.forward();

    await _exitController.forward();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _busInController.dispose();
    _busStopController.dispose();
    _hornController.dispose();
    _logoController.dispose();
    _busOutController.dispose();
    _wheelController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    const busW = 240.0;

    return Scaffold(
      backgroundColor: const Color(0xFF1E3A5F),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _busInController,
          _busStopController,
          _hornController,
          _logoController,
          _busOutController,
          _wheelController,
          _exitController,
        ]),
        builder: (context, child) {
          final double centerX = screenW / 2 - busW / 2;
          double busX;

          if (_busOutController.value > 0) {
            busX =
                centerX + (screenW - centerX + busW) * _busOutController.value;
          } else {
            busX = -busW + (centerX + busW) * _busInController.value;
          }

          final double bounceY = _busStopBounceAnim.value > 0
              ? -8.0 * (1 - _busStopBounceAnim.value)
              : 0.0;

          return Stack(
            children: [
              _buildStars(screenW, screenH),

              // Road
              Positioned(
                left: 0,
                right: 0,
                bottom: screenH * 0.25,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.3),
                        Colors.white.withValues(alpha: 0.5),
                        Colors.white.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Logo/Text
              Center(
                child: Opacity(
                  opacity: _logoController.value,
                  child: Transform.scale(
                    scale: 0.8 + (0.2 * _logoController.value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.directions_bus,
                          color: Colors.white.withValues(alpha: 0.95),
                          size: 70,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'SHUBHYATRA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                            shadows: [
                              Shadow(color: Color(0xFF4A90E2), blurRadius: 20),
                            ],
                          ),
                        ),
                        const Text(
                          'Your Journey Awaits',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Horn
              if (_hornController.value > 0 && _hornController.value < 1)
                Positioned(
                  left: busX + busW - 60,
                  bottom: screenH * 0.25 - 5,
                  child: Opacity(
                    opacity: (1 - _hornAnim.value),
                    child: Transform.scale(
                      scale: _hornAnim.value * 3,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF4A90E2),
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Bus
              Positioned(
                left: busX,
                bottom: screenH * 0.25 - 50 + bounceY,
                child: SizedBox(
                  width: busW,
                  height: 100,
                  child: _BusWidget(
                    wheelAngle: _wheelController.value * 2 * math.pi,
                  ),
                ),
              ),

              // Transition Overlay
              if (_exitController.value > 0)
                Positioned.fill(
                  child: Opacity(
                    opacity: _exitController.value,
                    child: Container(color: const Color(0xFF1E3A5F)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStars(double screenW, double screenH) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: List.generate(
            20,
            (i) => Positioned(
              left: (i * 123) % screenW,
              top: (i * 250) % (screenH * 0.6),
              child: Container(
                width: (i % 3 == 0) ? 3 : 2,
                height: (i % 3 == 0) ? 3 : 2,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BusWidget extends StatelessWidget {
  final double wheelAngle;
  const _BusWidget({required this.wheelAngle});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BusPainter(wheelAngle: wheelAngle),
      size: const Size(220, 80),
    );
  }
}

class _BusPainter extends CustomPainter {
  final double wheelAngle;
  _BusPainter({required this.wheelAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectXY(const Rect.fromLTWH(0, 10, 210, 60), 12, 12),
      bodyPaint,
    );

    final winPaint = Paint()..color = const Color(0xFF1E3A5F);
    for (int i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectXY(Rect.fromLTWH(15.0 + (i * 42), 20, 32, 28), 5, 5),
        winPaint,
      );
    }

    canvas.drawRRect(
      RRect.fromRectXY(const Rect.fromLTWH(202, 45, 8, 15), 3, 3),
      Paint()..color = const Color(0xFFFFC107),
    );

    _drawWheel(canvas, 50, 70);
    _drawWheel(canvas, 160, 70);
  }

  void _drawWheel(Canvas canvas, double cx, double cy) {
    canvas.drawCircle(
      Offset(cx, cy),
      14,
      Paint()..color = const Color(0xFF0D1F35),
    );
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(wheelAngle);
    canvas.drawLine(
      const Offset(-7, 0),
      const Offset(7, 0),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
