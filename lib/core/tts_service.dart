import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._internal();

  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    // Prefer a high‑quality Spanish voice if available, otherwise fall back to language only
    try {
      final voices = await _flutterTts.getVoices; // platform dependent; may be null on some
      if (voices is List) {
        // Normalize voice entries to Map<String, dynamic>
        final List<Map<String, dynamic>> spanishVoices = voices
            .whereType<Map>()
            .map<Map<String, dynamic>>((v) => v.map((k, v) => MapEntry(k.toString(), v)))
            .where((v) {
              final locale = (v['locale'] ?? v['language'] ?? '').toString().toLowerCase();
              final name = (v['name'] ?? '').toString().toLowerCase();
              return locale.startsWith('es') || name.contains('es-');
            })
            .toList();

        // Try to prefer Castilian es-ES, then es-MX, then any es*
        Map<String, dynamic>? pick;
        pick = spanishVoices.firstWhere(
          (v) => (v['locale'] ?? v['language'] ?? '').toString().toLowerCase() == 'es-es',
          orElse: () => {},
        );
        if (pick.isEmpty && spanishVoices.isNotEmpty) {
          pick = spanishVoices.firstWhere(
            (v) => (v['locale'] ?? v['language'] ?? '').toString().toLowerCase().startsWith('es-mx'),
            orElse: () => spanishVoices.first,
          );
        }

        if (pick.isNotEmpty) {
          await _flutterTts.setVoice({
            'name': pick['name'] ?? '',
            'locale': (pick['locale'] ?? pick['language'] ?? 'es-ES').toString(),
          });
        } else {
          await _flutterTts.setLanguage('es-ES');
        }
      } else {
        await _flutterTts.setLanguage('es-ES');
      }
    } catch (_) {
      await _flutterTts.setLanguage('es-ES');
    }

    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);
    // Ensure we wait until speech completes to avoid overlaps/cutoffs
    await _flutterTts.awaitSpeakCompletion(true);
    _isInitialized = true;
  }

  Future<void> speak(String text, {String? locale}) async {
    if (text.trim().isEmpty) return;
    await _ensureInitialized();
    // Respect explicit locale when provided by caller
    if (locale != null && locale.trim().isNotEmpty) {
      try {
        await _flutterTts.setLanguage(locale);
      } catch (_) {
        // ignore if not supported on device; continue with current Spanish voice
      }
    }
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}


