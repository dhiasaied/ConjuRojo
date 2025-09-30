import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _tiltController;
  late final Animation<double> _tiltAnimation;
  late final AnimationController _bgController;
  late final Animation<double> _bgT;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _tiltAnimation = Tween<double>(begin: -0.06, end: 0.06).animate(
      CurvedAnimation(parent: _tiltController, curve: Curves.easeInOutCubic),
    );

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat(reverse: true);
    _bgT = CurvedAnimation(
      parent: _bgController,
      curve: Curves.easeInOut,
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    });
  }

  @override
  void dispose() {
    _tiltController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated decorative shapes (solid fills, no gradients)
          AnimatedBuilder(
            animation: _bgT,
            builder: (context, _) {
              final double t = _bgT.value;
              final double rad = t * 2 * math.pi;

              return Stack(children: [
                Positioned(
                  top: -40 + 6 * math.sin(rad),
                  left: -20 + 8 * math.cos(rad),
                  child: Transform.rotate(
                    angle: 0.05 * math.sin(rad),
                    child: Transform.scale(
                      scale: 0.98 + 0.04 * math.sin(rad),
                      child: const _SoftBlob(size: 160, color: Color(0xFFFFFFFF)),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -30 + 8 * math.cos(rad * 0.8),
                  right: -10 + 6 * math.sin(rad * 0.8),
                  child: Transform.rotate(
                    angle: -0.04 * math.cos(rad * 0.8),
                    child: const _SoftBlob(size: 120, color: Color(0xFFFFEBEE)),
                  ),
                ),
                Positioned(
                  top: 90 + 10 * math.sin(rad * 1.2 + 1.1),
                  right: 24 + 8 * math.cos(rad * 1.2 + 0.6),
                  child: Transform.scale(
                    scale: 0.96 + 0.06 * math.cos(rad * 1.2),
                    child: const _SoftRing(size: 72, color: Color(0xFFFFFFFF)),
                  ),
                ),
                Positioned(
                  bottom: 100 + 10 * math.sin(rad * 1.6 + 0.4),
                  left: 30 + 10 * math.cos(rad * 1.6 + 0.2),
                  child: Transform.rotate(
                    angle: 0.08 * math.sin(rad * 1.6),
                    child: const _SoftRing(size: 56, color: Color(0xFFFFEBEE)),
                  ),
                ),
              ]);
            },
          ),
          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _tiltAnimation,
                  builder: (context, child) {
                    final double tilt = _tiltAnimation.value;
                    final Matrix4 transform = Matrix4.identity()
                      ..setEntry(3, 2, 0.0018)
                      ..rotateX(tilt)
                      ..rotateY(-tilt);
                    return Transform(
                      alignment: Alignment.center,
                      transform: transform,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33C62828),
                          offset: Offset(14, 14),
                          blurRadius: 28,
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: Color(0x66FFFFFF),
                          offset: Offset(-10, -10),
                          blurRadius: 22,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 100,
                        color: Color(0xFFE53935),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const _ThreeDTitle(text: 'ConjuRojo'),
                const SizedBox(height: 8),
                const Text(
                  'Domina los verbos en español',
                  style: TextStyle(
                    color: Color(0xFF6D6D6D),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _SoftBlob extends StatelessWidget {
  const _SoftBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AE53935),
            blurRadius: 24,
            spreadRadius: 4,
            offset: Offset(8, 8),
          ),
        ],
      ),
    );
  }
}

class _SoftRing extends StatelessWidget {
  const _SoftRing({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AE53935),
            blurRadius: 18,
            spreadRadius: 2,
            offset: Offset(6, 6),
          ),
          BoxShadow(
            color: Color(0x11FFFFFF),
            blurRadius: 12,
            spreadRadius: -2,
            offset: Offset(-4, -4),
          ),
        ],
        border: Border.all(color: color, width: size * 0.08),
      ),
    );
  }
}

class _ThreeDTitle extends StatelessWidget {
  const _ThreeDTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0x22000000),
            letterSpacing: 0.5,
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFFE53935),
            letterSpacing: 0.5,
            shadows: [
              Shadow(color: Color(0x33000000), offset: Offset(0, 2), blurRadius: 4),
              Shadow(color: Color(0x1A000000), offset: Offset(0, 6), blurRadius: 12),
            ],
          ),
        ),
      ],
    );
  }
}


