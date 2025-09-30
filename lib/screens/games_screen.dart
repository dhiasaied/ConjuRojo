import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../widgets/app_scaffold.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});
  static const String routeName = '/games';

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  static const int _roundSeconds = 60;
  final Random _rand = Random();

  int _timeLeft = _roundSeconds;
  int _score = 0;
  int _streak = 0;
  int _lives = 3;
  Timer? _timer;
  bool _playing = false;

  late _Challenge _current;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Juegos: Conjugation Rush',
      body: _buildGame(context),
    );
  }

  // Intro screen removed: game starts immediately

  Widget _buildGame(BuildContext context) {
    return Column(
      children: [
        SectionCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Badge(icon: Icons.timer, label: 'Tiempo', value: '$_timeLeft s'),
              _Badge(icon: Icons.favorite, label: 'Vidas', value: '$_lives'),
              _Badge(icon: Icons.star, label: 'Puntos', value: '$_score'),
              _Badge(icon: Icons.local_fire_department, label: 'Racha', value: '$_streak'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool wide = constraints.maxWidth > 700;
                final image = _buildImageCard(context);
                final grid = _buildChoicesGrid(context);
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: image),
                      const SizedBox(width: 16),
                      Expanded(child: grid),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    image,
                    const SizedBox(height: 16),
                    grid,
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _PillButton(
              label: 'Salir',
              icon: Icons.stop,
              color: const Color(0xFFC62828),
              variant: _PillVariant.outline,
              onTap: _giveUp,
            ),
            _PillButton(
              label: 'Saltar (-1 vida)',
              icon: Icons.fast_forward,
              color: const Color(0xFFE53935),
              variant: _PillVariant.filled,
              onTap: _skip,
            ),
          ],
        )
      ],
    );
  }

  void _start() {
    setState(() {
      _playing = true;
      _timeLeft = _roundSeconds;
      _score = 0;
      _streak = 0;
      _lives = 3;
      _current = _makeChallenge();
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 0 || _lives <= 0) {
        t.cancel();
        _endGame();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _endGame() {
    setState(() => _playing = false);
    final int finalScore = _score;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        backgroundColor: Colors.transparent,
        child: _GameOverCard(
          score: finalScore,
          onClose: () => Navigator.of(context).pop(),
          onRetry: () { Navigator.of(context).pop(); _start(); },
        ),
      ),
    );
  }

  void _skip() {
    if (!_playing) return;
    if (_lives <= 0) return;
    setState(() {
      _lives -= 1;
      _streak = 0;
      _current = _makeChallenge();
    });
  }

  void _select(String option) {
    if (!_playing) return;
    final bool correct = option == _current.correct;
    if (correct) {
      _streak += 1;
      final int base = 10;
      final int bonus = min(_streak, 5) * 2; // pequeño multiplicador por racha
      _score += base + bonus;
      _showSnack('¡Correcto! +${base + bonus}', Colors.green);
      setState(() => _current = _makeChallenge());
    } else {
      _lives -= 1;
      _streak = 0;
      _showSnack('Incorrecto. ${_current.explanation}', Colors.red);
      if (_lives <= 0) {
        _timer?.cancel();
        _endGame();
      } else {
        setState(() => _current = _makeChallenge());
      }
    }
  }

  void _giveUp() {
    _timer?.cancel();
    if (_playing) {
      _endGame();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Widget _buildImageCard(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      _current.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.black12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _current.display,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildChoicesGrid(BuildContext context) {
    final List<Color> colors = [
      const Color(0xFF1E88E5), // blue
      const Color(0xFFE53935), // red
      const Color(0xFFFB8C00), // orange
      const Color(0xFF43A047), // green
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.1,
      ),
      itemCount: _current.options.length,
      itemBuilder: (context, i) {
        final text = _current.options[i];
        final bg = colors[i % colors.length];
        return ElevatedButton(
          onPressed: () => _select(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        );
      },
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, duration: const Duration(milliseconds: 900)),
    );
  }

  _Challenge _makeChallenge() {
    // Simple image dataset from the web (royalty-free/illustrative)
    const data = [
      // base set
      {'verb': 'cocinar', 'pronoun': 'yo', 'img': 'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=900&q=60'},
      {'verb': 'hablar', 'pronoun': 'tú', 'img': 'https://images.unsplash.com/photo-1514890547357-a9ee9b9a5b2c?w=900&q=60'},
      {'verb': 'beber', 'pronoun': 'él/ella', 'img': 'https://images.unsplash.com/photo-1515003197210-e0cd71810b5f?w=900&q=60'},
      {'verb': 'estudiar', 'pronoun': 'nosotros', 'img': 'https://images.unsplash.com/photo-1523580846011-d3a5bc25702b?w=900&q=60'},
      {'verb': 'comer', 'pronoun': 'vosotros', 'img': 'https://images.unsplash.com/photo-1532634896-26909d0d4b6a?w=900&q=60'},
      {'verb': 'vivir', 'pronoun': 'ellos', 'img': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=900&q=60'},
      // extended set
      {'verb': 'leer', 'pronoun': 'yo', 'img': 'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=900&q=60'},
      {'verb': 'correr', 'pronoun': 'tú', 'img': 'https://images.unsplash.com/photo-1552674605-db6ffd4facb5?w=900&q=60'},
      {'verb': 'escribir', 'pronoun': 'él/ella', 'img': 'https://images.unsplash.com/photo-1515378791036-0648a3ef77b2?w=900&q=60'},
      {'verb': 'abrir', 'pronoun': 'nosotros', 'img': 'https://images.unsplash.com/photo-1505691723518-36a5ac3b2ac5?w=900&q=60'},
      {'verb': 'viajar', 'pronoun': 'vosotros', 'img': 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=900&q=60'},
      {'verb': 'aprender', 'pronoun': 'ellos', 'img': 'https://images.unsplash.com/photo-1523580846011-d3a5bc25702b?w=900&q=60'},
      {'verb': 'enseñar', 'pronoun': 'yo', 'img': 'https://images.unsplash.com/photo-1529070538774-1843cb3265df?w=900&q=60'},
      {'verb': 'escuchar', 'pronoun': 'tú', 'img': 'https://images.unsplash.com/photo-1517059224940-d4af9eec41e5?w=900&q=60'},
      {'verb': 'mirar', 'pronoun': 'él/ella', 'img': 'https://images.unsplash.com/photo-1487017159836-4e23ece2e4cf?w=900&q=60'},
      {'verb': 'trabajar', 'pronoun': 'nosotros', 'img': 'https://images.unsplash.com/photo-1552581234-26160f608093?w=900&q=60'},
      {'verb': 'descansar', 'pronoun': 'vosotros', 'img': 'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=900&q=60'},
      {'verb': 'comprar', 'pronoun': 'ellos', 'img': 'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=900&q=60'},
      {'verb': 'vender', 'pronoun': 'yo', 'img': 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=900&q=60'},
      {'verb': 'subir', 'pronoun': 'tú', 'img': 'https://images.unsplash.com/photo-1516569422849-9040b037703b?w=900&q=60'},
      {'verb': 'bajar', 'pronoun': 'él/ella', 'img': 'https://images.unsplash.com/photo-1520975916090-3105956dac38?w=900&q=60'},
      {'verb': 'nadar', 'pronoun': 'nosotros', 'img': 'https://images.unsplash.com/photo-1503342217505-b0a15cf70489?w=900&q=60'},
      {'verb': 'pensar', 'pronoun': 'vosotros', 'img': 'https://images.unsplash.com/photo-1529336953121-4d8b1f7f2c2b?w=900&q=60'},
      {'verb': 'soñar', 'pronoun': 'ellos', 'img': 'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?w=900&q=60'},
    ];
    final item = data[_rand.nextInt(data.length)];
    final String verb = item['verb'] as String;
    final String pronoun = item['pronoun'] as String;
    final String imageUrl = item['img'] as String;

    final String correct = _conjugatePresent(verb, pronoun);

    // Generate 3 distractors
    const pronouns = ['yo', 'tú', 'él/ella', 'nosotros', 'vosotros', 'ellos'];
    final endings = {
      'yo': ['o'],
      'tú': ['as', 'es'],
      'él/ella': ['a', 'e'],
      'nosotros': ['amos', 'emos', 'imos'],
      'vosotros': ['áis', 'éis', 'ís'],
      'ellos': ['an', 'en'],
    };

    List<String> opts = {correct}.toList();
    while (opts.length < 4) {
      final altPron = pronouns[_rand.nextInt(pronouns.length)];
      final altEndings = endings[altPron]!;
      final base = verb.substring(0, verb.length - 2);
      final end = altEndings[_rand.nextInt(altEndings.length)];
      final form = '$altPron ${_buildForm(base, verb, altPron, end)}';
      if (!opts.contains(form)) opts.add(form);
    }
    opts.shuffle(_rand);

    final exp = 'Presente: ${_explain(verb, pronoun, correct)}';
    final display = '$pronoun/$verb';
    return _Challenge(
      prompt: 'Conjuga en presente',
      options: opts,
      correct: correct,
      explanation: exp,
      imageUrl: imageUrl,
      display: display,
    );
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

  String _buildForm(String base, String verb, String pronoun, String end) {
    // choose matching family for consistency
    final fam = verb.substring(verb.length - 2);
    if (fam == 'ar' && ['amos','áis','as','a','an','o'].any((e)=>end.endsWith(e))) {
      return base + end;
    }
    if (fam == 'er' && ['emos','éis','es','e','en','o'].any((e)=>end.endsWith(e))) {
      return base + end;
    }
    if (fam == 'ir' && ['imos','ís','es','e','en','o'].any((e)=>end.endsWith(e))) {
      return base + end;
    }
    // fallback
    return base + end;
  }

  String _explain(String verb, String pronoun, String correct) {
    final base = verb.substring(0, verb.length - 2);
    final fam = verb.substring(verb.length - 2);
    final ending = correct.split(' ').last.replaceFirst(base, '');
    return '$pronoun + terminación de -$fam → ${base}$ending';
  }
}

enum _PillVariant { filled, outline }

class _PillButton extends StatefulWidget {
  const _PillButton({required this.label, required this.icon, required this.color, required this.onTap, this.variant = _PillVariant.filled});
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final _PillVariant variant;

  @override
  State<_PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<_PillButton> {
  bool _hover = false;
  bool _press = false;

  @override
  Widget build(BuildContext context) {
    final bool filled = widget.variant == _PillVariant.filled;
    final Color bg = filled ? Colors.white : Colors.white;
    final Color border = widget.color.withOpacity(filled ? 0.45 : 0.55);
    final Color fg = widget.color;
    final double scale = _press ? 0.96 : (_hover ? 1.04 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _press = true),
        onTapUp: (_) => setState(() => _press = false),
        onTapCancel: () => setState(() => _press = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          scale: scale,
          curve: Curves.easeOut,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _hover ? widget.color : border, width: _hover ? 2 : 1.5),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(_hover ? 0.14 : 0.08), blurRadius: _hover ? 16 : 10, offset: const Offset(0, 6)),
                const BoxShadow(color: Color(0x11FFFFFF), blurRadius: 6, offset: Offset(-4, -4)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: fg),
                const SizedBox(width: 8),
                Text(widget.label, style: TextStyle(fontWeight: FontWeight.w700, color: const Color(0xFF222222))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFE53935)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _Challenge {
  _Challenge({required this.prompt, required this.options, required this.correct, required this.explanation, required this.imageUrl, required this.display});
  final String prompt;
  final List<String> options;
  final String correct;
  final String explanation;
  final String imageUrl;
  final String display;
}


class _GameOverCard extends StatefulWidget {
  const _GameOverCard({required this.score, required this.onClose, required this.onRetry});
  final int score;
  final VoidCallback onClose;
  final VoidCallback onRetry;

  @override
  State<_GameOverCard> createState() => _GameOverCardState();
}

class _GameOverCardState extends State<_GameOverCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _t,
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(_t),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 12)),
            ],
            border: Border.all(color: const Color(0x22E53935), width: 1.5),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  Icon(Icons.flag, color: Color(0xFFE53935)),
                  SizedBox(width: 8),
                  Text('Fin del juego', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 12),
              Text('Puntuación: ${widget.score}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _PillButton(label: 'Cerrar', icon: Icons.close, color: const Color(0xFF7A2D2B), variant: _PillVariant.outline, onTap: widget.onClose),
                  const SizedBox(width: 10),
                  _PillButton(label: 'Reintentar', icon: Icons.refresh, color: const Color(0xFFE53935), variant: _PillVariant.filled, onTap: widget.onRetry),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

