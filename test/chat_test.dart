import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:pranata/features/letters/data/letter_prefill.dart';
import 'package:pranata/features/letters/data/letter_pdf_generator.dart';
import 'package:pranata/features/chat/data/chat_repository.dart';
import 'package:pranata/features/chat/domain/chat_answer.dart';
import 'package:pranata/features/chat/domain/chat_repository.dart';
import 'package:pranata/features/chat/presentation/chat_notifier.dart';
import 'package:pranata/features/letters/data/letter_database.dart';

class _DocumentContextChatRepository implements ChatRepository {
  JsonMap? receivedContext;

  @override
  Future<ChatAnswer> send(
    List<ChatTurn> messages, {
    JsonMap? docContext,
  }) async {
    receivedContext = docContext;
    return const ChatAnswer(
      outOfScope: false,
      category: 'perjanjian',
      sessionTitle: 'Dokumen',
      empathy: 'Saya memahami pertanyaan Anda.',
      clarifyingQuestions: <String>[],
      steps: <ChatStep>[],
      followUps: <String>[],
      sources: <ChatSource>[],
      confidence: 'low',
      disclaimer: 'Informasi awal.',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Bipartit prefill mengisi kedua penanda tanpa mengubah template lain',
    () {
      final normalized = normalizeBipartitePrefill(<String, dynamic>{
        'invitedPartyName': 'PT Contoh',
        'invitedPartyRole': 'Pihak perusahaan',
        'story': 'Pembahasan jadwal kerja dan komunikasi tertulis.',
        'purpose': 'Menyepakati tindak lanjut bersama.',
      });
      expect(normalized['invitedPartyName'], 'PT Contoh');
      expect(normalized['invitedPartyRole'], 'Pihak perusahaan');
      final result = resolveBipartiteTemplate(
        'Bahas: [CERITA / HAL YANG INGIN DIBAHAS]\nTujuan: [PERIKSA DAN LENGKAPI TUJUAN SURAT]',
        normalized,
      );
      expect(
        result,
        contains('Pembahasan jadwal kerja dan komunikasi tertulis.'),
      );
      expect(result, contains('Menyepakati tindak lanjut bersama.'));
      expect(result, isNot(contains('[CERITA / HAL YANG INGIN DIBAHAS]')));
      expect(result, isNot(contains('[PERIKSA DAN LENGKAPI TUJUAN SURAT]')));
    },
  );

  test(
    'prefill kasus PHK mengisi pihak awal dan peran tetap bisa dipetakan',
    () {
      final normalized = normalizeBipartitePrefill(<String, dynamic>{
        'story': 'Saya di-PHK dan ingin berunding dengan pihak terkait.',
        'recipientRole': 'Perwakilan perusahaan',
      });
      expect(normalized['invitedPartyName'], 'Pimpinan perusahaan');
      expect(normalized['invitedPartyRole'], 'Perwakilan perusahaan');
    },
  );

  test(
    'draf Bipartit langsung tanpa prefill tidak menyisakan penanda',
    () async {
      final raw = await rootBundle.loadString(
        'assets/legal/letter_templates/templates.json',
      );
      final templates =
          (jsonDecode(raw) as Map<String, dynamic>)['templates']
              as List<dynamic>;
      final bipartite = templates.cast<Map<String, dynamic>>().singleWhere(
        (item) => item['id'] == 'bipartite_invitation',
      );
      final body = resolveBipartiteTemplate(
        bipartite['body'] as String,
        const <String, String>{
          'invitedPartyName': 'Pemilik tanah',
          'discussionPoints': 'Membicarakan batas lahan.',
        },
      );
      expect(body, contains('Belum diisi'));
      expect(body, contains('Kepada: Pemilik tanah'));
      expect(body, contains('Membicarakan batas lahan.'));
      expect(body, isNot(contains(RegExp(r'\[[^\]]+\]'))));
      final pdf = await LetterPdfGenerator().generate(
        body: body,
        draftNotice: 'Draf belum ditinjau.',
        disclaimer: 'Periksa kembali sebelum digunakan.',
      );
      expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    },
  );

  test('riwayat chat dan feedback tersimpan lokal di Drift', () async {
    final database = LetterDatabase.forTesting(NativeDatabase.memory());
    await database.saveChatEntry(
      id: 'ai-1',
      sessionId: 'session-1',
      role: 'assistant',
      content: 'Jawaban singkat',
      answerJson: jsonEncode(<String, dynamic>{'sessionTitle': 'Sesi demo'}),
      createdAt: DateTime(2026, 12, 13),
    );
    await database.saveChatFeedback('ai-1', 1);
    final rows = await database.loadChatHistory();
    expect(rows, hasLength(1));
    expect(rows.single.sessionId, 'session-1');
    expect(rows.single.feedback, 1);
    expect(rows.single.answerJson, contains('Sesi demo'));
    await database.close();
  });

  test('ChatNotifier meneruskan konteks dokumen ke repository', () async {
    final database = LetterDatabase.forTesting(NativeDatabase.memory());
    final repository = _DocumentContextChatRepository();
    final notifier = ChatNotifier(repository: repository, database: database);
    await notifier.send(
      'Apa yang perlu saya periksa?',
      docContext: <String, dynamic>{
        'title': 'Contoh perjanjian',
        'summary': 'Ada satu bagian yang perlu diperiksa.',
      },
    );
    expect(repository.receivedContext?['title'], 'Contoh perjanjian');
    expect(
      repository.receivedContext?['summary'],
      'Ada satu bagian yang perlu diperiksa.',
    );
    await database.close();
  });

  test(
    'ChatNotifier memuat Mock, menyimpan sesi, dan menandai umpan balik',
    () async {
      final database = LetterDatabase.forTesting(NativeDatabase.memory());
      final notifier = ChatNotifier(
        repository: const MockChatRepository(),
        database: database,
      );
      await notifier.loadHistory();
      await notifier.send('Saya diminta berhenti bekerja tanpa penjelasan.');

      expect(notifier.entries, hasLength(2));
      expect(notifier.entries.first.role, 'user');
      expect(
        notifier.entries.last.answer?.letterOffer?.type,
        'bipartite_invitation',
      );
      await notifier.setFeedback(notifier.entries.last.id, 1);
      expect(notifier.entries.last.feedback, 1);
      expect(await database.loadChatHistory(), hasLength(2));
      notifier.dispose();
      await database.close();
    },
  );
}
