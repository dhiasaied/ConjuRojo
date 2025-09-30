import 'package:flutter/material.dart';
import '../widgets/app_scaffold.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  static const String routeName = '/progress';

  @override
  Widget build(BuildContext context) {
    // Demo stats; later can be wired to persisted data.
    const int totalCorrect = 42;
    const int totalWrong = 13;
    const int levelsCompleted = 2;
    const int totalLevels = 3;
    final double progress = levelsCompleted / totalLevels;

    return AppScaffold(
      title: 'Resultados / Progreso',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: 'Resumen',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final bool wide = constraints.maxWidth > 700;
                    final tiles = [
                      _StatTile(icon: Icons.check_circle, color: const Color(0xFF43A047), label: 'Aciertos', value: totalCorrect),
                      _StatTile(icon: Icons.error_outline, color: const Color(0xFFC62828), label: 'Errores', value: totalWrong),
                      _LevelTile(levelsCompleted: levelsCompleted, totalLevels: totalLevels),
                    ];
                    if (wide) {
                      return Row(
                        children: tiles.map((t) => Expanded(child: t)).toList(),
                      );
                    }
                    return Column(children: tiles);
                  },
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Progreso general'),
                    const SizedBox(height: 8),
                    _LinearProgress(value: progress),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.color, required this.label, required this.value});
  final IconData icon;
  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.20)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.10),
              border: Border.all(color: color.withOpacity(0.40)),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: value),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (_, v, __) => Text('$v', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.levelsCompleted, required this.totalLevels});
  final int levelsCompleted;
  final int totalLevels;

  @override
  Widget build(BuildContext context) {
    final double frac = levelsCompleted / totalLevels;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE53935).withOpacity(0.20)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE53935).withOpacity(0.10),
              border: Border.all(color: const Color(0xFFE53935).withOpacity(0.40)),
            ),
            child: const Icon(Icons.insights, color: Color(0xFFE53935)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Niveles completados', style: TextStyle(fontSize: 13, color: Colors.black54)),
                Text('$levelsCompleted/$totalLevels', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                _LinearProgress(value: frac),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinearProgress extends StatelessWidget {
  const _LinearProgress({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: const Color(0x11E53935),
        borderRadius: BorderRadius.circular(6),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            width: constraints.maxWidth * value.clamp(0.0, 1.0),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              borderRadius: BorderRadius.circular(6),
            ),
          );
        },
      ),
    );
  }
}

// Removed donut and streak components per request


