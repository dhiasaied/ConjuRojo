import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../widgets/app_scaffold.dart';
import 'verbs_screen.dart';
import 'adjectives_screen.dart';
import 'quiz_screen.dart';
import 'progress_screen.dart';
import 'games_screen.dart';
import 'help_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _bgController;
  late final Animation<double> _bgT;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    )..repeat(reverse: true);
    _bgT = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<_HomeItem> items = [
      _HomeItem('Verbos', Icons.edit, VerbsScreen.routeName),
      _HomeItem('Adjetivos', Icons.color_lens, AdjectivesScreen.routeName),
      _HomeItem('Ejercicios / Quiz', Icons.quiz, QuizScreen.routeName),
      _HomeItem('Resultados / Progreso', Icons.insights, ProgressScreen.routeName),
      _HomeItem('Juegos', Icons.videogame_asset, GamesScreen.routeName),
      _HomeItem('Ayuda / Soporte', Icons.help_outline, HelpScreen.routeName),
    ];

    return AppScaffold(
      title: 'ConjuRojo',
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated minimal pattern background (no gradients)
          AnimatedBuilder(
            animation: _bgT,
            builder: (context, _) {
              final double t = _bgT.value;
              return CustomPaint(
                painter: _PatternPainter(shift: t),
              );
            },
          ),
          AnimatedBuilder(
            animation: _bgT,
            builder: (context, _) {
              final double t = _bgT.value;
              final double rad = t * 2 * math.pi;
              return Stack(children: [
                Positioned(
                  top: -30 + 8 * math.sin(rad),
                  left: -20 + 10 * math.cos(rad),
                  child: const _SoftBlob(size: 180, color: Color(0xFFFFFFFF)),
                ),
                Positioned(
                  bottom: -20 + 10 * math.cos(rad * 0.9),
                  right: -10 + 8 * math.sin(rad * 0.9),
                  child: const _SoftBlob(size: 140, color: Color(0xFFFFEBEE)),
                ),
                Positioned(
                  top: 120 + 12 * math.sin(rad * 1.3),
                  right: 24 + 8 * math.cos(rad * 1.3),
                  child: Transform.rotate(
                    angle: 0.08 * math.sin(rad * 1.3),
                    child: const _SoftRing(size: 80, color: Color(0xFFFFFFFF)),
                  ),
                ),
                Positioned(
                  bottom: 120 + 12 * math.cos(rad * 1.5),
                  left: 32 + 10 * math.sin(rad * 1.5),
                  child: Transform.rotate(
                    angle: -0.06 * math.cos(rad * 1.5),
                    child: const _SoftRing(size: 62, color: Color(0xFFFFEBEE)),
                  ),
                ),
              ]);
            },
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final int crossAxis = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                      ? 3
                      : 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroHeader(anim: _bgT),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: crossAxis,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: items
                          .map((item) => _HomeCard(item: item, anim: _bgT))
                          .toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HomeItem {
  _HomeItem(this.title, this.icon, this.route);
  final String title;
  final IconData icon;
  final String route;
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({this.anim});
  final Animation<double>? anim;
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          AnimatedBuilder(
            animation: anim ?? kAlwaysCompleteAnimation,
            builder: (context, _) {
              final double t = (anim?.value ?? 1.0);
              return Transform.rotate(
                angle: 0.06 * math.sin(t * 2 * math.pi),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(6, 6)),
                      BoxShadow(color: Color(0x55FFFFFF), blurRadius: 6, offset: Offset(-4, -4)),
                    ],
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: Color(0xFFE53935)),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _ThreeDTitle(text: 'Bienvenido a ConjuRojo'),
                SizedBox(height: 4),
                Text('Aprende verbos, adjetivos con ejercicios y juegos.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatefulWidget {
  const _HomeCard({required this.item, this.anim});
  final _HomeItem item;
  final Animation<double>? anim;

  @override
  State<_HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<_HomeCard> {
  bool _hovering = false;
  bool _pressed = false;

  void _setHover(bool v) {
    setState(() => _hovering = v);
  }

  void _setPressed(bool v) {
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _setHover(true),
      onExit: (_) => _setHover(false),
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(widget.item.route),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedBuilder(
            animation: widget.anim ?? kAlwaysCompleteAnimation,
            builder: (context, _) {
              final double t = (widget.anim?.value ?? 1.0);
              final double rad = t * 2 * math.pi;
              final double bob = 2 * math.sin(rad + widget.item.hashCode % 5);
              final double tilt = 0.012 * math.sin(rad + (widget.item.hashCode % 7));
              final double scale = _pressed
                  ? 0.98
                  : _hovering
                      ? 1.02
                      : 1.0;
              final Color borderColor = const Color(0xFFE53935).withOpacity(0.12 + 0.08 * math.sin(rad));
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..translate(0.0, bob)
                  ..rotateX(tilt)
                  ..rotateY(-tilt)
                  ..scale(scale),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: _hovering ? 2 : 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(_hovering ? 0.10 : 0.06),
                        blurRadius: _hovering ? 16 : 10,
                        offset: const Offset(0, 6),
                      ),
                      const BoxShadow(
                        color: Color(0x11FFFFFF),
                        blurRadius: 6,
                        offset: Offset(-4, -4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        width: _hovering ? 60 : 56,
                        height: _hovering ? 60 : 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(6, 6)),
                            BoxShadow(color: Color(0x55FFFFFF), blurRadius: 6, offset: Offset(-4, -4)),
                          ],
                        ),
                        child: Icon(widget.item.icon, size: 32, color: const Color(0xFFE53935)),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.item.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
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
          BoxShadow(color: Color(0x1AE53935), blurRadius: 24, spreadRadius: 4, offset: Offset(8, 8)),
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
          BoxShadow(color: Color(0x1AE53935), blurRadius: 18, spreadRadius: 2, offset: Offset(6, 6)),
          BoxShadow(color: Color(0x11FFFFFF), blurRadius: 12, spreadRadius: -2, offset: Offset(-4, -4)),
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
      alignment: Alignment.centerLeft,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0x22000000),
            letterSpacing: 0.2,
          ),
        ),
        Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: 0.2,
            shadows: [
              Shadow(color: Color(0x33000000), offset: Offset(0, 1), blurRadius: 2),
              Shadow(color: Color(0x1A000000), offset: Offset(0, 3), blurRadius: 6),
            ],
          ),
        ),
      ],
    );
  }
}


class _PatternPainter extends CustomPainter {
  _PatternPainter({required this.shift});

  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle diagonal lines moving slowly; solid colors only
    final Paint line = Paint()
      ..color = const Color(0x10E53935)
      ..strokeWidth = 1.0;

    final double spacing = 28.0;
    final double offset = (shift * spacing * 1.2) % spacing;

    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      final double dx = x + offset;
      final Offset p1 = Offset(dx, -8);
      final Offset p2 = Offset(dx - size.height, size.height + 8);
      canvas.drawLine(p1, p2, line);
    }

    // Tiny dots layer for texture
    final Paint dot = Paint()..color = const Color(0x0F000000);
    final double dotStep = 36.0;
    final double dy = (shift * dotStep) % dotStep;
    for (double y = 0; y < size.height; y += dotStep) {
      for (double x = 0; x < size.width; x += dotStep) {
        canvas.drawCircle(Offset(x + 4, (y + dy) % size.height), 0.8, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) {
    return oldDelegate.shift != shift;
  }
}


