import 'package:flutter/material.dart';
import '../core/tts_service.dart';

class TtsButton extends StatelessWidget {
  const TtsButton({super.key, required this.text, this.locale});

  final String text;
  final String? locale;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.volume_up),
      tooltip: 'Escuchar',
      onPressed: () => TtsService().speak(text, locale: locale),
    );
  }
}


