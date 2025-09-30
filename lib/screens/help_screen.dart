import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_saver/file_saver.dart';
import '../widgets/app_scaffold.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  static const String routeName = '/help';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda / Soporte')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _HeaderCard(),
          const SizedBox(height: 12),
          const SectionCard(
            title: 'Guía rápida',
            child: _BulletList(items: [
              'Elige una sección desde la pantalla de inicio.',
              'Pulsa el icono de voz para escuchar la pronunciación.',
              'Completa ejercicios para subir de nivel.',
            ]),
          ),
          const SizedBox(height: 12),
          const SectionCard(
            title: 'Preguntas frecuentes',
            child: Column(
              children: [
                _HelpTile(icon: Icons.menu_book_rounded, title: '¿Cómo empiezo?', subtitle: 'Desde "Verbos", "Adjetivos" o "Ejercicios".'),
                _HelpTile(icon: Icons.volume_up, title: 'Audio', subtitle: 'Usa el botón de voz junto a cada palabra.'),
                _HelpTile(icon: Icons.insights, title: 'Progreso', subtitle: 'Los aciertos desbloquean niveles y guardan tu avance local.'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Recursos',
            child: Column(
              children: [
                _PdfTile(
                  title: 'Ver PDF: Verbos Conjugados',
                  subtitle: 'Abrir asset/pdf/verbos_conjugados.pdf',
                  onTap: () async {
                    try {
                      final ByteData data = await rootBundle.load('asset/pdf/verbos_conjugados.pdf');
                      await FileSaver.instance.saveFile(
                        name: 'verbos_conjugados',
                        bytes: data.buffer.asUint8List(),
                        ext: 'pdf',
                        mimeType: MimeType.pdf,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No se pudo descargar el PDF: $e')),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SectionCard(
            title: 'Contacto',
            child: _HelpTile(icon: Icons.email_outlined, title: 'support@conjured.app', subtitle: 'Escríbenos si necesitas ayuda.'),
          ),
        ],
      ),
    );
  }
}


class _HeaderCard extends StatelessWidget {
  const _HeaderCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 6)),
        ],
        border: Border.all(color: const Color(0x22E53935)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE53935).withOpacity(0.10),
              border: Border.all(color: const Color(0xFFE53935).withOpacity(0.40)),
            ),
            child: const Icon(Icons.help_outline, color: Color(0xFFE53935)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Encuentra respuestas rápidas y recursos útiles para sacar el máximo provecho de ConjuRojo.',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});
  final List<String> items;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map((t) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(child: Text(t)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

class _HelpTile extends StatefulWidget {
  const _HelpTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  State<_HelpTile> createState() => _HelpTileState();
}

class _HelpTileState extends State<_HelpTile> {
  bool _hover = false;
  bool _press = false;
  @override
  Widget build(BuildContext context) {
    final double scale = _press ? 0.98 : (_hover ? 1.01 : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _press = true),
        onTapUp: (_) => setState(() => _press = false),
        onTapCancel: () => setState(() => _press = false),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          scale: scale,
          curve: Curves.easeOut,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x22E53935)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(_hover ? 0.10 : 0.06), blurRadius: _hover ? 14 : 10, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE53935).withOpacity(0.10),
                    border: Border.all(color: const Color(0xFFE53935).withOpacity(0.40)),
                  ),
                  child: Icon(widget.icon, color: const Color(0xFFE53935)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(widget.subtitle, style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PdfTile extends StatefulWidget {
  const _PdfTile({required this.title, required this.subtitle, required this.onTap});
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  State<_PdfTile> createState() => _PdfTileState();
}

class _PdfTileState extends State<_PdfTile> {
  bool _hover = false;
  bool _press = false;
  @override
  Widget build(BuildContext context) {
    final double scale = _press ? 0.98 : (_hover ? 1.01 : 1.0);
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
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x22E53935)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(_hover ? 0.10 : 0.06), blurRadius: _hover ? 14 : 10, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: const [
                Icon(Icons.picture_as_pdf, color: Color(0xFFE53935)),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Ver PDF: Verbos Conjugados', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


