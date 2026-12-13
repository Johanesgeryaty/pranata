import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

typedef LetterPdfOutput = Future<bool> Function(
  Uint8List bytes, {
  required bool print,
});

final Provider<LetterPdfOutput> letterPdfOutputProvider =
    Provider<LetterPdfOutput>((ref) => _deliverLetterPdf);

Future<bool> _deliverLetterPdf(Uint8List bytes, {required bool print}) {
  if (print) {
    return Printing.layoutPdf(onLayout: (_) => bytes, name: 'draf-pranata.pdf');
  }
  return Printing.sharePdf(bytes: bytes, filename: 'draf-pranata.pdf');
}
