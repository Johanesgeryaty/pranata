import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:public_file_saver/public_file_saver.dart';

enum LetterPdfAction { download, print, share }

enum LetterPdfOutputResult {
  savedToDownloads,
  savedToSelectedLocation,
  printed,
  shared,
  cancelled,
  failed,
}

typedef LetterPdfOutput = Future<LetterPdfOutputResult> Function(
  Uint8List bytes, {
  required LetterPdfAction action,
  required String fileName,
});

final Provider<LetterPdfOutput> letterPdfOutputProvider =
    Provider<LetterPdfOutput>((ref) => deliverLetterPdf);

final MethodChannel _androidInfoChannel = MethodChannel(
  'id.ac.bsi.pranata/platform_info',
);

String letterPdfFileName(String typeId, DateTime time) {
  final timestamp = DateFormat('yyyyMMdd-HHmm').format(time);
  return 'Pranata_${typeId}_$timestamp.pdf';
}

Future<LetterPdfOutputResult> deliverLetterPdf(
  Uint8List bytes, {
  required LetterPdfAction action,
  required String fileName,
}) async {
  switch (action) {
    case LetterPdfAction.print:
      final didPrint = await Printing.layoutPdf(
        onLayout: (_) => bytes,
        name: fileName,
      );
      return didPrint
          ? LetterPdfOutputResult.printed
          : LetterPdfOutputResult.cancelled;
    case LetterPdfAction.share:
      final didShare = await Printing.sharePdf(
        bytes: bytes,
        filename: fileName,
      );
      return didShare
          ? LetterPdfOutputResult.shared
          : LetterPdfOutputResult.cancelled;
    case LetterPdfAction.download:
      final saver = PublicFileSaver();
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      if (isAndroid) {
        final sdkInt = await _androidInfoChannel.invokeMethod<int>(
          'androidSdkInt',
        );
        if (sdkInt == null) return LetterPdfOutputResult.failed;
        if (sdkInt < 29) {
          // SAF lets the user choose Downloads without a storage permission.
          final saved = await saver.save(
            bytes: bytes,
            fileName: fileName,
            mimeType: 'application/pdf',
            useDialog: true,
          );
          return saved?.isSuccess == true
              ? LetterPdfOutputResult.savedToSelectedLocation
              : LetterPdfOutputResult.cancelled;
        }
        final saved = await saver.save(
          bytes: bytes,
          fileName: fileName,
          mimeType: 'application/pdf',
        );
        return saved?.isSuccess == true
            ? LetterPdfOutputResult.savedToDownloads
            : LetterPdfOutputResult.failed;
      }
      final saved = await saver.save(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'application/pdf',
        useDialog: true,
      );
      return saved?.isSuccess == true
          ? LetterPdfOutputResult.savedToSelectedLocation
          : LetterPdfOutputResult.cancelled;
  }
}
