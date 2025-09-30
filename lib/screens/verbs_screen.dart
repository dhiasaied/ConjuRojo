import 'package:flutter/material.dart';
// import '../widgets/tts_button.dart';
import '../core/tts_service.dart';
import '../widgets/app_scaffold.dart';

class VerbsScreen extends StatelessWidget {
  const VerbsScreen({super.key});
  static const String routeName = '/verbs';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: AppScaffold(
        title: 'Verbos',
        bottom: const TabBar(
          tabs: [
            Tab(text: '-ar'),
            Tab(text: '-er'),
            Tab(text: '-ir'),
          ],
        ),
        body: const TabBarView(
          children: [
            _VerbFamilyTab(family: 'ar'),
            _VerbFamilyTab(family: 'er'),
            _VerbFamilyTab(family: 'ir'),
          ],
        ),
      ),
    );
  }
}

class _VerbFamilyTab extends StatelessWidget {
  const _VerbFamilyTab({required this.family});
  final String family;

  @override
  Widget build(BuildContext context) {
    // pronoun helpers not needed here

    final List<String> sampleVerbs = switch (family) {
      'ar' => [
        'hablar', 'estudiar', 'cantar', 'trabajar', 'caminar', 'escuchar', 'mirar', 'viajar', 'cocinar', 'enseñar'
      ],
      'er' => [
        'comer', 'beber', 'aprender', 'leer', 'correr', 'vender', 'comprender', 'temer', 'romper', 'prometer'
      ],
      _ => [
        'vivir', 'abrir', 'escribir', 'compartir', 'recibir', 'permitir', 'subir', 'decidir', 'insistir', 'describir'
      ],
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Familia -$family', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Selecciona un verbo para escuchar sus conjugaciones.'),
        const SizedBox(height: 16),
        ...sampleVerbs.map((v) => _VerbCard(verb: v)),
      ],
    );
  }
}

class _VerbCard extends StatelessWidget {
  const _VerbCard({required this.verb});
  final String verb;

  @override
  Widget build(BuildContext context) {
    Map<String, String> conjugations = _presentConjugations(verb);
    return SectionCard(
      title: verb,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...conjugations.entries.map((e) => _ConjugationChip(displayText: '${e.key} ${e.value}')),
        ],
      ),
    );
  }

  Map<String, String> _presentConjugations(String infinitive) {
    String stem = infinitive.substring(0, infinitive.length - 2);
    String ending = infinitive.substring(infinitive.length - 2);
    switch (ending) {
      case 'ar':
        return {
          'yo': '${stem}o',
          'tú': '${stem}as',
          'él/ella': '${stem}a',
          'nosotros': '${stem}amos',
          'vosotros': '${stem}áis',
          'ellos': '${stem}an',
        };
      case 'er':
        return {
          'yo': '${stem}o',
          'tú': '${stem}es',
          'él/ella': '${stem}e',
          'nosotros': '${stem}emos',
          'vosotros': '${stem}éis',
          'ellos': '${stem}en',
        };
      default:
        return {
          'yo': '${stem}o',
          'tú': '${stem}es',
          'él/ella': '${stem}e',
          'nosotros': '${stem}imos',
          'vosotros': '${stem}ís',
          'ellos': '${stem}en',
        };
    }
  }

  // Removed _highlightEnding; replaced by pill design in _ConjugationChip
}


class _ConjugationChip extends StatefulWidget {
  const _ConjugationChip({required this.displayText});
  final String displayText;

  @override
  State<_ConjugationChip> createState() => _ConjugationChipState();
}

class _ConjugationChipState extends State<_ConjugationChip> {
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
                  child: Text(widget.displayText),
                ),
              ),
              AnimatedScale(
                duration: const Duration(milliseconds: 140),
                scale: _pressed ? 0.92 : (_hovering ? 1.08 : 1.0),
                curve: Curves.easeOut,
                child: _VoiceButton(text: widget.displayText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceButton extends StatefulWidget {
  const _VoiceButton({required this.text});
  final String text;

  @override
  State<_VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<_VoiceButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;
  bool _hovering = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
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
    final double scale = _pressed ? 0.95 : (_hovering ? 1.08 : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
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
                  final double r = 20 + 12 * p;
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(_hovering ? 0.12 : 0.06),
                      blurRadius: _hovering ? 14 : 10,
                      offset: const Offset(0, 6),
                    ),
                    const BoxShadow(color: Color(0x11FFFFFF), blurRadius: 6, offset: Offset(-4, -4)),
                  ],
                  border: Border.all(color: const Color(0x22E53935), width: _hovering ? 2 : 1),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _play,
                    child: const Center(
                      child: Icon(Icons.volume_up, color: Color(0xFFE53935), size: 20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

