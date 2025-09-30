import 'package:flutter/material.dart';
import 'dart:math';
import '../widgets/app_scaffold.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  static const String routeName = '/quiz';

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int _level = 1;
  int _current = 0;
  int _correct = 0;

  late List<_Question> _questions;
  final Random _rand = Random();

  late final AnimationController _bgController;
  late final Animation<double> _bgT;

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestionsForLevel(_level);
    _bgController = AnimationController(vsync: this, duration: const Duration(milliseconds: 6500))..repeat(reverse: true);
    _bgT = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_current];
    final ThemeData theme = Theme.of(context);

    return AppScaffold(
      title: 'Ejercicios - Nivel $_level',
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated minimal background with solid colors only
          AnimatedBuilder(
            animation: _bgT,
            builder: (context, _) {
              return CustomPaint(painter: _QuizPatternPainter(shift: _bgT.value));
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with level badge and progress
                  Row(
                    children: [
                      _LevelBadge(level: _level),
                      const SizedBox(width: 12),
                      Expanded(child: _FancyProgress(current: _current, total: _questions.length)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Question card
                  SectionCard(
                    title: 'Pregunta',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(4, 4)),
                              BoxShadow(color: Color(0x33FFFFFF), blurRadius: 4, offset: Offset(-3, -3)),
                            ],
                            border: Border.all(color: const Color(0x22E53935)),
                          ),
                          child: const Icon(Icons.help_center_outlined, color: Color(0xFFE53935)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.prompt,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Options
                  SectionCard(
                    title: 'Opciones',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < q.options.length; i++)
                          _OptionChip(
                            text: q.options[i].text,
                            prefix: String.fromCharCode(65 + i),
                            onTap: () => _select(q.options[i].correct),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Footer stats pill
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x22E53935)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 6)),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFE53935).withOpacity(0.10),
                            border: Border.all(color: const Color(0xFFE53935).withOpacity(0.40)),
                          ),
                          child: const Icon(Icons.emoji_events_outlined, color: Color(0xFFE53935)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Correctas: $_correct / ${_questions.length}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _level = 1;
                            _current = 0;
                            _correct = 0;
                            _questions = _buildQuestionsForLevel(_level);
                          }),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reiniciar'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _select(bool correct) {
    final bool wasLast = _current == _questions.length - 1;
    if (correct) {
      _correct++;
      _showAlert('¡Bien!', _AlertKind.success);
    } else {
      _showAlert('Try again: ${_questions[_current].explanation}', _AlertKind.error);
      return; // no avanzar si falla
    }
    if (wasLast) {
      if (_level < 3) {
        setState(() {
          _level++;
          _current = 0;
          _questions = _buildQuestionsForLevel(_level);
        });
        _showAlert('Nivel $_level desbloqueado', _AlertKind.info);
      } else {
        _showAlert('¡Has completado todos los niveles!', _AlertKind.info);
      }
    } else {
      setState(() => _current++);
    }
  }

  void _showAlert(String msg, _AlertKind kind) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          content: _AlertToast(message: msg, kind: kind),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  List<_Question> _buildQuestionsForLevel(int level) {
    switch (level) {
      case 1:
        return List.generate(10, (i) => _presentQuestion(i));
      case 2:
        return List.generate(10, (i) => _pastQuestion(i));
      default:
        return List.generate(10, (i) => _futureQuestion(i));
    }
  }

  _Question _presentQuestion(int i) {
    final data = _randomVerbAndPronoun();
    final verb = data.$1;
    final pronoun = data.$2;
    final correct = _conjugatePresent(verb, pronoun);
    final opts = _buildOptions(correct, verb, pronoun, Tense.present);
    return _Question(
      prompt: 'Conjuga en presente: $pronoun ($verb)',
      options: opts,
      explanation: 'Presente: ${_explain(verb, pronoun, correct)}',
    );
  }

  _Question _pastQuestion(int i) {
    final data = _randomVerbAndPronoun();
    final verb = data.$1;
    final pronoun = data.$2;
    final correct = _conjugatePreterite(verb, pronoun);
    final opts = _buildOptions(correct, verb, pronoun, Tense.preterite);
    return _Question(
      prompt: 'Conjuga en pretérito: $pronoun ($verb)',
      options: opts,
      explanation: 'Pretérito: ${_explain(verb, pronoun, correct)}',
    );
  }

  _Question _futureQuestion(int i) {
    final data = _randomVerbAndPronoun();
    final verb = data.$1;
    final pronoun = data.$2;
    final correct = _conjugateFuture(verb, pronoun);
    final opts = _buildOptions(correct, verb, pronoun, Tense.future);
    return _Question(
      prompt: 'Conjuga en futuro: $pronoun ($verb)',
      options: opts,
      explanation: 'Futuro: ${_explain(verb, pronoun, correct)}',
    );
  }

  // --- helpers for random generation and conjugation ---
  (String, String) _randomVerbAndPronoun() {
    const verbs = ['hablar', 'cocinar', 'estudiar', 'cantar', 'comer', 'beber', 'aprender', 'leer', 'correr', 'vivir', 'abrir', 'escribir'];
    const pronouns = ['yo', 'tú', 'él/ella', 'nosotros', 'vosotros', 'ellos'];
    final verb = verbs[_rand.nextInt(verbs.length)];
    final pronoun = pronouns[_rand.nextInt(pronouns.length)];
    return (verb, pronoun);
  }

  List<_Option> _buildOptions(String correct, String verb, String pronoun, Tense tense) {
    List<String> candidates = {correct}.toList();
    while (candidates.length < 3) {
      final p2 = _randomPronoun();
      final alt = switch (tense) {
        Tense.present => _conjugatePresent(verb, p2),
        Tense.preterite => _conjugatePreterite(verb, p2),
        Tense.future => _conjugateFuture(verb, p2),
      };
      if (!candidates.contains(alt)) candidates.add(alt);
    }
    candidates.shuffle(_rand);
    return candidates.map((t) => _Option(t, t == correct)).toList();
  }

  String _randomPronoun() {
    const pronouns = ['yo', 'tú', 'él/ella', 'nosotros', 'vosotros', 'ellos'];
    return pronouns[_rand.nextInt(pronouns.length)];
  }

  String _conjugatePresent(String verb, String pronoun) {
    final base = verb.substring(0, verb.length - 2);
    final ending = verb.substring(verb.length - 2);
    switch (ending) {
      case 'ar':
        switch (pronoun) {
          case 'yo': return 'yo ${base}o';
          case 'tú': return 'tú ${base}as';
          case 'él/ella': return 'él/ella ${base}a';
          case 'nosotros': return 'nosotros ${base}amos';
          case 'vosotros': return 'vosotros ${base}áis';
          default: return 'ellos ${base}an';
        }
      case 'er':
        switch (pronoun) {
          case 'yo': return 'yo ${base}o';
          case 'tú': return 'tú ${base}es';
          case 'él/ella': return 'él/ella ${base}e';
          case 'nosotros': return 'nosotros ${base}emos';
          case 'vosotros': return 'vosotros ${base}éis';
          default: return 'ellos ${base}en';
        }
      default:
        switch (pronoun) {
          case 'yo': return 'yo ${base}o';
          case 'tú': return 'tú ${base}es';
          case 'él/ella': return 'él/ella ${base}e';
          case 'nosotros': return 'nosotros ${base}imos';
          case 'vosotros': return 'vosotros ${base}ís';
          default: return 'ellos ${base}en';
        }
    }
  }

  String _conjugatePreterite(String verb, String pronoun) {
    final base = verb.substring(0, verb.length - 2);
    final ending = verb.substring(verb.length - 2);
    if (ending == 'ar') {
      switch (pronoun) {
        case 'yo': return 'yo ${base}é';
        case 'tú': return 'tú ${base}aste';
        case 'él/ella': return 'él/ella ${base}ó';
        case 'nosotros': return 'nosotros ${base}amos';
        case 'vosotros': return 'vosotros ${base}asteis';
        default: return 'ellos ${base}aron';
      }
    } else {
      // -er / -ir
      switch (pronoun) {
        case 'yo': return 'yo ${base}í';
        case 'tú': return 'tú ${base}iste';
        case 'él/ella': return 'él/ella ${base}ió';
        case 'nosotros': return 'nosotros ${base}imos';
        case 'vosotros': return 'vosotros ${base}isteis';
        default: return 'ellos ${base}ieron';
      }
    }
  }

  String _conjugateFuture(String verb, String pronoun) {
    final infinitive = verb;
    switch (pronoun) {
      case 'yo': return 'yo ${infinitive}é';
      case 'tú': return 'tú ${infinitive}ás';
      case 'él/ella': return 'él/ella ${infinitive}á';
      case 'nosotros': return 'nosotros ${infinitive}emos';
      case 'vosotros': return 'vosotros ${infinitive}éis';
      default: return 'ellos ${infinitive}án';
    }
  }

  String _explain(String verb, String pronoun, String correct) {
    final parts = correct.split(' ');
    return '${parts.first} + forma correcta de "$verb" → ${parts.sublist(1).join(' ')}';
  }
}

enum Tense { present, preterite, future }

class _Question {
  _Question({required this.prompt, required this.options, required this.explanation});
  final String prompt;
  final List<_Option> options;
  final String explanation;
}

class _Option {
  _Option(this.text, this.correct);
  final String text;
  final bool correct;
}

enum _AlertKind { success, error, info }

class _AlertToast extends StatefulWidget {
  const _AlertToast({required this.message, required this.kind});
  final String message;
  final _AlertKind kind;

  @override
  State<_AlertToast> createState() => _AlertToastState();
}

class _AlertToastState extends State<_AlertToast> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();
  late final Animation<double> _t = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = switch (widget.kind) {
      _AlertKind.success => const Color(0xFF2E7D32),
      _AlertKind.error => const Color(0xFFC62828),
      _AlertKind.info => const Color(0xFF3949AB),
    };

    final IconData icon = switch (widget.kind) {
      _AlertKind.success => Icons.check_circle,
      _AlertKind.error => Icons.error_outline,
      _AlertKind.info => Icons.info_outline,
    };

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, scale, _) {
        return Transform.scale(
          scale: scale * (0.98 + 0.02 * _t.value),
          child: Material(
            color: Colors.white,
            elevation: 10,
            shadowColor: Colors.black.withOpacity(0.18),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withOpacity(0.35), width: 1.5),
              ),
              child: Row(
                children: [
                  // Accent side bar
                  Container(width: 4, height: 28, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 10),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withOpacity(0.10),
                      border: Border.all(color: accent.withOpacity(0.45)),
                    ),
                    child: Icon(icon, color: accent, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.message,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF222222)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OptionChip extends StatefulWidget {
  const _OptionChip({required this.text, required this.onTap, this.prefix});
  final String text;
  final VoidCallback onTap;
  final String? prefix;

  @override
  State<_OptionChip> createState() => _OptionChipState();
}

class _OptionChipState extends State<_OptionChip> {
  bool _hovering = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const Color pillColor = Color(0xFFFFF1F1);
    const Color borderBase = Color(0x22E53935);
    const Color textColor = Color(0xFF7A2D2B);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: pillColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _hovering ? const Color(0x33E53935) : borderBase, width: _hovering ? 2 : 1),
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
              if (widget.prefix != null)
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFFFFF),
                    border: Border.all(color: const Color(0x33E53935)),
                  ),
                  child: Center(
                    child: Text(
                      widget.prefix!,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFE53935)),
                    ),
                  ),
                ),
              if (widget.prefix != null) const SizedBox(width: 10),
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
                  child: Text(widget.text),
                ),
              ),
              AnimatedScale(
                duration: const Duration(milliseconds: 140),
                scale: _pressed ? 0.92 : (_hovering ? 1.08 : 1.0),
                curve: Curves.easeOut,
                child: const Icon(Icons.touch_app, color: Color(0xFFE53935)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Old compact progress bar removed (superseded by _FancyProgress)

// Enhanced header progress with percentage and ticks
class _FancyProgress extends StatelessWidget {
  const _FancyProgress({required this.current, required this.total});
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final double frac = total == 0 ? 0 : current / total;
    final String pct = (frac * 100).round().toString();
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0x11E53935),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x22E53935)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOut,
                width: constraints.maxWidth * frac,
                decoration: const BoxDecoration(color: Color(0xFFE53935)),
              );
            },
          ),
          Positioned.fill(
            child: Row(
              children: List.generate(10, (i) {
                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: const Color(0x22E53935), width: i == 9 ? 0 : 1),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Text(
                '$pct%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x22E53935)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE53935).withOpacity(0.10),
              border: Border.all(color: const Color(0xFFE53935).withOpacity(0.40)),
            ),
            child: const Icon(Icons.star, size: 16, color: Color(0xFFE53935)),
          ),
          const SizedBox(width: 8),
          Text('Nivel $level', style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

// Minimal pattern painter (no gradients)
class _QuizPatternPainter extends CustomPainter {
  _QuizPatternPainter({required this.shift});
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = const Color(0x10E53935)
      ..strokeWidth = 1.0;

    final double spacing = 26.0;
    final double offset = (shift * spacing * 1.2) % spacing;

    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      final double dx = x + offset;
      final Offset p1 = Offset(dx, -8);
      final Offset p2 = Offset(dx - size.height, size.height + 8);
      canvas.drawLine(p1, p2, line);
    }

    final Paint dot = Paint()..color = const Color(0x0F000000);
    final double dotStep = 34.0;
    final double dy = (shift * dotStep) % dotStep;
    for (double y = 0; y < size.height; y += dotStep) {
      for (double x = 0; x < size.width; x += dotStep) {
        canvas.drawCircle(Offset(x + 4, (y + dy) % size.height), 0.8, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QuizPatternPainter oldDelegate) {
    return oldDelegate.shift != shift;
  }
}


