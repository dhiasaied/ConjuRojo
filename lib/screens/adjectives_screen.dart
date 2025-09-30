import 'package:flutter/material.dart';
import '../widgets/app_scaffold.dart';
import '../core/tts_service.dart';

class AdjectivesScreen extends StatelessWidget {
  const AdjectivesScreen({super.key});
  static const String routeName = '/adjectives';

  @override
  Widget build(BuildContext context) {
    final Map<String, List<String>> groups = {
      '-or': ['trabajador', 'hablador', 'pensador', 'soñador', 'encantador', 'vencedor'],
      '-án': ['holgazán', 'charlatán', 'galán', 'haragán', 'tacañán (ej.)', 'truhan'],
      '-ón': ['grandullón', 'tragón', 'burlón', 'comilón', 'mandón', 'respondón'],
      '-ín': ['bailarín', 'saltarín', 'juguetón (irregular)', 'femenín (ej.)', 'cantarín', 'traviesín (ej.)'],
      'terminados en -e o consonante': ['interesante', 'fácil', 'difícil', 'joven', 'feliz', 'gris', 'azul', 'popular'],
      'terminados en -o': ['bonito', 'pequeño', 'alto', 'bajo', 'nuevo', 'viejo', 'blanco', 'negro'],
    };

    return AppScaffold(
      title: 'Adjetivos',
      body: ListView(
        children: groups.entries.map((entry) => _GroupCard(title: entry.key, items: entry.value)).toList(),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.title, required this.items});
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...items.map((w) => _AdjectiveChip(displayText: w)),
        ],
      ),
    );
  }

}


RichText _buildHighlightedWord(String word) {
  final String ending = _inferAdjectiveEnding(word);
  final String stem = word.substring(0, word.length - ending.length);
  return RichText(
    text: TextSpan(
      style: const TextStyle(color: Colors.black87, fontSize: 16),
      children: [
        TextSpan(text: stem),
        TextSpan(text: ending, style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

String _inferAdjectiveEnding(String word) {
  for (final e in ['or', 'án', 'ón', 'ín']) {
    if (word.endsWith(e)) return e;
  }
  if (word.endsWith('o')) return 'o';
  if (word.endsWith('e')) return 'e';
  final last = word[word.length - 1];
  return RegExp(r'[aeiouáéíóú]').hasMatch(last) ? '' : last;
}

class _AdjectiveChip extends StatefulWidget {
  const _AdjectiveChip({required this.displayText});
  final String displayText;

  @override
  State<_AdjectiveChip> createState() => _AdjectiveChipState();
}

class _AdjectiveChipState extends State<_AdjectiveChip> {
  bool _hovering = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Color pillColor = const Color(0xFFFFF1F1);
    final Color borderColor = const Color(0x22E53935);
    final Color textColor = const Color(0xFF7A2D2B);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () => TtsService().speak(widget.displayText, locale: 'es-ES'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: pillColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _hovering ? const Color(0x33E53935) : borderColor, width: _hovering ? 2 : 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_hovering ? 0.10 : 0.06),
                blurRadius: _hovering ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: _hovering ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: _hovering ? 0.2 : 0.1,
                  ),
                  child: _buildHighlightedWord(widget.displayText),
                ),
              ),
              const SizedBox(width: 8),
              _VoiceButtonAdj(text: widget.displayText, hovering: _hovering, pressed: _pressed),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceButtonAdj extends StatefulWidget {
  const _VoiceButtonAdj({required this.text, required this.hovering, required this.pressed});
  final String text;
  final bool hovering;
  final bool pressed;

  @override
  State<_VoiceButtonAdj> createState() => _VoiceButtonAdjState();
}

class _VoiceButtonAdjState extends State<_VoiceButtonAdj> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _t = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    _controller
      ..stop()
      ..reset()
      ..forward();
    await TtsService().speak(widget.text, locale: 'es-ES');
  }

  @override
  Widget build(BuildContext context) {
    final double scale = widget.pressed ? 0.95 : (widget.hovering ? 1.08 : 1.0);
    return AnimatedScale(
      duration: const Duration(milliseconds: 140),
      scale: scale,
      curve: Curves.easeOut,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _t,
            builder: (context, _) {
              final double p = _t.value;
              final double r = 22 + 10 * p;
              final double opacity = (1 - p).clamp(0.0, 1.0);
              return Container(
                width: r,
                height: r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x33E53935).withOpacity(opacity), width: 2),
                ),
              );
            },
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(widget.hovering ? 0.12 : 0.06),
                  blurRadius: widget.hovering ? 14 : 10,
                  offset: const Offset(0, 6),
                ),
                const BoxShadow(color: Color(0x11FFFFFF), blurRadius: 6, offset: Offset(-4, -4)),
              ],
              border: Border.all(color: const Color(0x22E53935), width: widget.hovering ? 2 : 1),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _play,
                child: const Center(
                  child: Icon(Icons.volume_up, color: Color(0xFFE53935), size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

