import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class LetterPdfGenerator {
  Future<Uint8List> generate({
    required String body,
    required String draftNotice,
    required String disclaimer,
  }) async {
    final regularData = await rootBundle.load(
      'assets/fonts/CourierPrime-Regular.ttf',
    );
    final boldData = await rootBundle.load(
      'assets/fonts/CourierPrime-Bold.ttf',
    );
    final italicData = await rootBundle.load(
      'assets/fonts/CourierPrime-Italic.ttf',
    );
    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    final italic = pw.Font.ttf(italicData);
    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold, italic: italic),
    );
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(52),
        build: (context) => <pw.Widget>[
          pw.Text(
            body,
            style: pw.TextStyle(font: regular, fontSize: 11, lineSpacing: 4),
          ),
          pw.SizedBox(height: 24),
          pw.Text(draftNotice, style: pw.TextStyle(font: italic, fontSize: 8)),
          pw.SizedBox(height: 8),
          pw.Text(disclaimer, style: pw.TextStyle(font: regular, fontSize: 9)),
        ],
      ),
    );
    return document.save();
  }
}
