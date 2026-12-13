import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/document_analysis.dart';

abstract interface class DocumentRepository {
  Future<DocumentAnalysis> analyze({
    required Uint8List bytes,
    required String mimeType,
    String? hint,
  });
}

final Provider<DocumentRepository> documentRepositoryProvider =
    Provider<DocumentRepository>((ref) {
      if (AppEnvironment.useMock) return const MockDocumentRepository();
      return SupabaseDocumentRepository(Supabase.instance.client);
    });

final class MockDocumentRepository implements DocumentRepository {
  const MockDocumentRepository({
    this.delay = const Duration(milliseconds: 500),
    this.result,
  });

  final Duration delay;
  final DocumentAnalysis? result;

  @override
  Future<DocumentAnalysis> analyze({
    required Uint8List bytes,
    required String mimeType,
    String? hint,
  }) async {
    await Future<void>.delayed(delay);
    if (result != null) return result!;
    return DocumentAnalysis.fromJson(<String, dynamic>{
      'documentType': 'lainnya',
      'category': 'Contoh dokumen',
      'title': 'Contoh hasil pemeriksaan',
      'indicatorSummary': <String, int>{'danger': 0, 'warning': 1, 'safe': 0},
      'findings': <Map<String, dynamic>>[
        <String, dynamic>{
          'level': 'warning',
          'title': 'Contoh bagian yang perlu diperiksa',
          'clauseQuote': 'Contoh isi dokumen',
          'explanation': 'Ini contoh tampilan. Hasil pemeriksaan sebenarnya dapat berbeda.',
          'recommendation':
              'Periksa kembali isi dokumen dan tanyakan bila ragu.',
        },
      ],
      'keyPoints': <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Hal yang tertulis',
          'body': 'Ringkasan contoh isi dokumen.',
        },
        <String, dynamic>{
          'title': 'Hal yang perlu diperiksa',
          'body': 'Pastikan isi sesuai dengan kesepakatan Anda.',
        },
      ],
      'recommendations': <String>[
        'Periksa kembali setiap bagian sebelum mengambil keputusan.',
      ],
      'unreadableParts': <String>[],
      'confidence': 'medium',
      'needsLawyer': false,
      'disclaimer': 'Analisis ini dibuat otomatis, bisa keliru, dan bukan nasihat hukum. Verifikasi ke sumber resmi atau advokat/LBH.',
    });
  }
}

final class SupabaseDocumentRepository implements DocumentRepository {
  const SupabaseDocumentRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DocumentAnalysis> analyze({
    required Uint8List bytes,
    required String mimeType,
    String? hint,
  }) async {
    try {
      final response = await _client.functions
          .invoke(
            'analyze-document',
            body: <String, dynamic>{
              'fileBase64': base64Encode(bytes),
              'mimeType': mimeType,
              if (hint != null && hint.trim().isNotEmpty) 'hint': hint.trim(),
            },
          )
          .timeout(const Duration(seconds: 55));
      if (response.data is! Map<String, dynamic>) {
        throw const DocumentRepositoryFailure(AppFailureType.badOutput);
      }
      return DocumentAnalysis.fromJson(response.data as Map<String, dynamic>);
    } on DocumentRepositoryFailure {
      rethrow;
    } on TimeoutException {
      throw const DocumentRepositoryFailure(AppFailureType.timeout);
    } on FunctionException catch (error) {
      final details = error.details;
      final payload = details is Map<String, dynamic> ? details : null;
      final nested = payload?['error'];
      final errorObject = nested is Map<String, dynamic> ? nested : payload;
      final code = errorObject?['code'];
      if (code == 'QUOTA_USER') {
        throw const DocumentRepositoryFailure(AppFailureType.quotaUser);
      }
      if (code == 'QUOTA_GLOBAL') {
        throw const DocumentRepositoryFailure(AppFailureType.quotaGlobal);
      }
      if (code == 'TIMEOUT') {
        throw const DocumentRepositoryFailure(AppFailureType.timeout);
      }
      if (code == 'PAYLOAD_TOO_LARGE') {
        throw const DocumentRepositoryFailure(AppFailureType.fileTooLarge);
      }
      if (code == 'AI_BAD_OUTPUT') {
        throw const DocumentRepositoryFailure(AppFailureType.badOutput);
      }
      if (error.status == 0) {
        throw const DocumentRepositoryFailure(AppFailureType.network);
      }
      throw const DocumentRepositoryFailure(AppFailureType.server);
    } catch (error) {
      final description = error.toString().toLowerCase();
      if (description.contains('socketexception') ||
          description.contains('failed host lookup') ||
          description.contains('network is unreachable')) {
        throw const DocumentRepositoryFailure(AppFailureType.network);
      }
      throw const DocumentRepositoryFailure(AppFailureType.server);
    }
  }
}

final class DocumentRepositoryFailure implements Exception {
  const DocumentRepositoryFailure(this.type);
  final AppFailureType type;
}
