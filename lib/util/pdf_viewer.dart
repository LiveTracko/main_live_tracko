import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PDFViewerFromUrl extends StatelessWidget {
  final String url;

  PDFViewerFromUrl({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('View PDF')),
      body: SfPdfViewer.network(
        url,
        onDocumentLoadFailed: (details) {
          print("PDF Load Failed: ${details.error}");
        },
      ),
    );
  }
}
