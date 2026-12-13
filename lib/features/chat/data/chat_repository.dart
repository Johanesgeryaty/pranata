import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/chat_answer.dart';
import '../domain/chat_repository.dart';

final class MockChatRepository implements ChatRepository {
  const MockChatRepository();

  @override
  Future<ChatAnswer> send(
    List<ChatTurn> messages, {
    JsonMap? docContext,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final question = messages.last.text;
    final normalized = question.toLowerCase();
    final outOfScope =
        normalized.contains('hack') ||
        normalized.contains('bobol akun') ||
        normalized.contains('mencuri');
    final offer =
        !outOfScope &&
            (normalized.contains('phk') ||
                normalized.contains('berhenti') ||
                normalized.contains('berunding') ||
                normalized.contains('bipartit'))
        ? ChatLetterOffer(
            type: 'bipartite_invitation',
            label: 'Buat Surat Bipartit Sekarang',
            prefill: <String, dynamic>{'topic': question},
          )
        : null;
    return ChatAnswer(
      outOfScope: outOfScope,
      category: 'lainnya',
      sessionTitle: 'Sesi konsultasi',
      empathy: outOfScope
          ? 'Saya tidak dapat membantu tindakan yang merugikan orang lain.'
          : 'Saya memahami situasi yang Anda ceritakan. Mari pikirkan langkah awal yang aman.',
      clarifyingQuestions: const <String>[],
      steps: outOfScope
          ? const <ChatStep>[]
          : const <ChatStep>[
              ChatStep(
                title: 'Simpan catatan yang relevan',
                body:
                    'Catat urutan kejadian dan simpan dokumen yang berkaitan.',
              ),
              ChatStep(
                title: 'Minta penjelasan dengan tenang',
                body: 'Jika aman, mintalah penjelasan tertulis dari pihak terkait.',
              ),
              ChatStep(
                title: 'Cari pendampingan',
                body: 'Anda dapat bertanya kepada LBH atau Posbakum setempat.',
              ),
            ],
      letterOffer: offer,
      followUps: outOfScope
          ? const <String>[]
          : const <String>[
              'Dokumen apa saja yang sebaiknya saya simpan?',
              'Bagaimana saya bisa mencari pendampingan?',
            ],
      sources: const <ChatSource>[],
      confidence: 'low',
      referral: outOfScope
          ? 'Silakan cari bantuan yang aman dan sesuai.'
          : 'Untuk arahan sesuai keadaan Anda, hubungi LBH atau Posbakum.',
      disclaimer: 'Informasi ini adalah panduan dan pemahaman awal, bukan nasihat hukum profesional. Hasil AI bisa keliru — mohon periksa kembali melalui sumber resmi atau advokat/LBH.',
    );
  }
}

final class SupabaseChatRepository implements ChatRepository {
  const SupabaseChatRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<ChatAnswer> send(
    List<ChatTurn> messages, {
    JsonMap? docContext,
  }) async {
    try {
      final response = await _client.functions
          .invoke(
            'chat',
            body: <String, dynamic>{
              'messages': messages
                  .map(
                    (turn) => <String, String>{
                      'role': turn.role,
                      'text': turn.text,
                    },
                  )
                  .toList(),
              'docContext': ?docContext,
            },
          )
          .timeout(const Duration(seconds: 55));
      if (response.data is! Map<String, dynamic>) {
        throw const ChatRepositoryFailure(AppFailureType.badOutput);
      }
      return ChatAnswer.fromJson(response.data as Map<String, dynamic>);
    } on ChatRepositoryFailure {
      rethrow;
    } on TimeoutException {
      throw const ChatRepositoryFailure(AppFailureType.timeout);
    } on FunctionException catch (error) {
      final details = error.details;
      final payload = details is Map<String, dynamic> ? details : null;
      final nested = payload?['error'];
      final errorObject = nested is Map<String, dynamic> ? nested : payload;
      final code = errorObject?['code'];
      if (code == 'QUOTA_USER') {
        throw const ChatRepositoryFailure(AppFailureType.quotaUser);
      }
      if (code == 'QUOTA_GLOBAL') {
        throw const ChatRepositoryFailure(AppFailureType.quotaGlobal);
      }
      if (code == 'TIMEOUT') {
        throw const ChatRepositoryFailure(AppFailureType.timeout);
      }
      if (code == 'AI_BAD_OUTPUT') {
        throw const ChatRepositoryFailure(AppFailureType.badOutput);
      }
      if (error.status == 0) {
        throw const ChatRepositoryFailure(AppFailureType.network);
      }
      throw const ChatRepositoryFailure(AppFailureType.server);
    } catch (error) {
      final description = error.toString().toLowerCase();
      if (description.contains('socketexception') ||
          description.contains('failed host lookup') ||
          description.contains('network is unreachable')) {
        throw const ChatRepositoryFailure(AppFailureType.network);
      }
      throw const ChatRepositoryFailure(AppFailureType.server);
    }
  }
}

final class ChatRepositoryFailure implements Exception {
  const ChatRepositoryFailure(this.type);
  final AppFailureType type;
}
