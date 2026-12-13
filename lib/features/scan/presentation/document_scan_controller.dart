import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/errors/app_failure.dart';
import '../../letters/data/letter_database.dart';
import '../data/document_repository.dart';
import '../domain/document_analysis.dart';

final ChangeNotifierProvider<DocumentScanController>
documentScanControllerProvider = ChangeNotifierProvider((ref) {
  final controller = DocumentScanController(
    repository: ref.watch(documentRepositoryProvider),
    database: ref.watch(letterDatabaseProvider),
  );
  unawaited(controller.loadHistory());
  return controller;
});

final class ScannedDocumentRecord {
  const ScannedDocumentRecord({
    required this.id,
    required this.sourceType,
    required this.analysis,
    required this.createdAt,
  });

  final String id;
  final String sourceType;
  final DocumentAnalysis analysis;
  final DateTime createdAt;

  factory ScannedDocumentRecord.fromDatabase(LocalScannedDocument row) =>
      ScannedDocumentRecord(
        id: row.id,
        sourceType: row.sourceType,
        analysis: DocumentAnalysis.fromJson(
          jsonDecode(row.analysisJson) as Map<String, dynamic>,
        ),
        createdAt: row.createdAt,
      );
}

final class DocumentScanController extends ChangeNotifier {
  DocumentScanController({required this.repository, required this.database});

  final DocumentRepository repository;
  final LetterDatabase database;
  List<ScannedDocumentRecord> recent = <ScannedDocumentRecord>[];
  ScannedDocumentRecord? selected;
  bool loadingHistory = true;
  bool historyFailed = false;
  bool analyzing = false;
  AppFailureType? failure;

  void setFailure(AppFailureType value) {
    failure = value;
    notifyListeners();
  }

  Future<void> loadHistory() async {
    loadingHistory = true;
    historyFailed = false;
    notifyListeners();
    try {
      final rows = await database.loadScannedDocuments().timeout(
        const Duration(seconds: 15),
      );
      recent = rows.map(ScannedDocumentRecord.fromDatabase).toList();
      selected = recent.isEmpty ? null : recent.first;
    } catch (_) {
      historyFailed = true;
    } finally {
      loadingHistory = false;
      notifyListeners();
    }
  }

  void select(String id) {
    for (final record in recent) {
      if (record.id == id) {
        selected = selected?.id == id ? null : record;
        notifyListeners();
        return;
      }
    }
  }

  Future<void> analyze({
    required Uint8List bytes,
    required String mimeType,
    required String sourceType,
  }) async {
    if (analyzing) return;
    analyzing = true;
    failure = null;
    notifyListeners();
    try {
      final result = await repository
          .analyze(bytes: bytes, mimeType: mimeType)
          .timeout(const Duration(seconds: 55));
      final now = DateTime.now();
      final id = 'doc-${now.microsecondsSinceEpoch}';
      final record = ScannedDocumentRecord(
        id: id,
        sourceType: sourceType,
        analysis: result,
        createdAt: now,
      );
      selected = record;
      recent = <ScannedDocumentRecord>[
        record,
        ...recent.where((item) => item.id != id),
      ].take(20).toList();
      try {
        await database
            .saveScannedDocument(
              id: id,
              sourceType: sourceType,
              category: result.category,
              title: result.title,
              analysis: result.toJson(),
              createdAt: now,
            )
            .timeout(const Duration(seconds: 15));
      } catch (_) {
        historyFailed = true;
      }
    } on DocumentRepositoryFailure catch (error) {
      failure = error.type;
    } on TimeoutException {
      failure = AppFailureType.timeout;
    } catch (_) {
      failure = AppFailureType.server;
    } finally {
      analyzing = false;
      notifyListeners();
    }
  }
}
