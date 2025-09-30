import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({super.key, required this.assetPath, required this.title});

  final String assetPath;
  final String title;

  static Route<void> route({required String assetPath, required String title}) {
    return MaterialPageRoute(builder: (_) => PdfViewerScreen(assetPath: assetPath, title: title));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SfPdfViewer.asset(assetPath),
    );
  }
}


