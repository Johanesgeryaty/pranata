import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pranata/features/letters/data/letter_database.dart';
import 'package:pranata/features/scan/data/document_repository.dart';
import 'package:pranata/features/scan/domain/document_analysis.dart'
    hide JsonMap;
import 'package:pranata/features/scan/presentation/document_scan_controller.dart';
import 'package:pranata/features/scan/presentation/scan_screen.dart';
import 'package:pranata/features/chat/domain/chat_answer.dart';
import 'package:pranata/features/chat/domain/chat_repository.dart';
import 'package:pranata/features/chat/presentation/chat_notifier.dart';
import 'package:pranata/l10n/app_localizations.dart';
import 'package:pranata/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

DocumentAnalysis _analysis({
  String documentType = 'lainnya',
  List<String> unreadableParts = const <String>[],
}) => DocumentAnalysis.fromJson(<String, dynamic>{
  'documentType': documentType,
  'category': 'Contoh dokumen',
  'title': 'Hasil pemeriksaan contoh',
  'indicatorSummary': <String, int>{'danger': 1, 'warning': 1, 'safe': 0},
  'findings': <Map<String, dynamic>>[
    <String, dynamic>{
      'level': 'danger',
      'title': 'Bagian berisiko',
      'clauseQuote': 'Contoh kutipan',
      'explanation': 'Contoh penjelasan risiko.',
    },
    <String, dynamic>{
      'level': 'warning',
      'title': 'Perlu diperiksa',
      'clauseQuote': 'Contoh lain',
      'explanation': 'Periksa kembali bagian ini.',
    },
  ],
  'keyPoints': <Map<String, dynamic>>[
    <String, dynamic>{'title': 'Kewajiban', 'body': 'Ringkasan kewajiban.'},
    <String, dynamic>{'title': 'Risiko', 'body': 'Ringkasan risiko.'},
  ],
  'recommendations': <String>['Periksa kembali sebelum mengambil keputusan.'],
  'unreadableParts': unreadableParts,
  'confidence': 'low',
  'needsLawyer': true,
  'disclaimer': 'Analisis otomatis; bukan nasihat hukum.',
});

class _TrackingChatRepository implements ChatRepository {
  int calls = 0;
  final List<JsonMap?> contexts = <JsonMap?>[];

  @override
  Future<ChatAnswer> send(
    List<ChatTurn> messages, {
    JsonMap? docContext,
  }) async {
    calls++;
    contexts.add(docContext);
    return const ChatAnswer(
      outOfScope: false,
      category: 'perjanjian',
      sessionTitle: 'Dokumen',
      empathy: 'Saya memahami pertanyaan Anda.',
      clarifyingQuestions: <String>[],
      steps: <ChatStep>[],
      followUps: <String>[],
      sources: <ChatSource>[],
      confidence: 'medium',
      disclaimer: 'Informasi awal.',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'riwayat menyimpan hasil analisis tanpa menyimpan berkas asli',
    () async {
      final database = LetterDatabase.forTesting(NativeDatabase.memory());
      final controller = DocumentScanController(
        repository: MockDocumentRepository(delay: Duration.zero),
        database: database,
      );
      await controller.loadHistory();
      expect(controller.recent, isEmpty);

      await controller.analyze(
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
        mimeType: 'image/jpeg',
        sourceType: 'image',
      );

      expect(controller.recent, hasLength(1));
      expect(
        controller.recent.single.analysis.title,
        'Contoh hasil pemeriksaan',
      );
      final rows = await database.loadScannedDocuments();
      expect(rows, hasLength(1));
      expect(rows.single.analysisJson, contains('Contoh hasil pemeriksaan'));
      expect(rows.single.sourceType, 'image');
      await database.close();
    },
  );

  testWidgets(
    'layar Cek Surat menampilkan hasil bukan surat dan tulisan buram',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final database = LetterDatabase.forTesting(NativeDatabase.memory());
      final repository = MockDocumentRepository(
        delay: Duration.zero,
        result: _analysis(
          documentType: 'bukan_dokumen_hukum',
          unreadableParts: const <String>['Bagian bawah halaman'],
        ),
      );
      final result = _analysis(
        documentType: 'bukan_dokumen_hukum',
        unreadableParts: const <String>['Bagian bawah halaman'],
      );
      await database.saveScannedDocument(
        id: 'sample-doc',
        sourceType: 'pdf',
        category: result.category,
        title: result.title,
        analysis: result.toJson(),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            letterDatabaseProvider.overrideWith((ref) {
              ref.onDispose(database.close);
              return database;
            }),
            documentRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ScanScreen(),
          ),
        ),
      );
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ScanScreen)),
      );
      final scanState = container.read(documentScanControllerProvider);
      await scanState.loadHistory();
      await tester.pump();
      expect(scanState.loadingHistory, isFalse);
      expect(scanState.historyFailed, isFalse);
      expect(scanState.recent, hasLength(1));
      expect(find.text('Pindai & Cek Surat Berbahaya'), findsOneWidget);
      expect(find.text('Hasil pemeriksaan contoh'), findsOneWidget);
      expect(
        find.text('Berkas ini tampaknya bukan dokumen hukum'),
        findsOneWidget,
      );
      expect(find.text('Sebagian tulisan sulit dibaca'), findsOneWidget);
      expect(find.text('Tanya Asisten AI Mengenai Surat Ini'), findsOneWidget);
      expect(
        find.text(
          'Informasi ini adalah panduan dan pemahaman awal, bukan nasihat hukum profesional. Hasil AI bisa keliru — mohon periksa kembali melalui sumber resmi atau advokat/LBH.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('tombol Cek Surat membuka chat berkonteks tanpa kirim otomatis', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'scan-chat@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    final database = LetterDatabase.forTesting(NativeDatabase.memory());
    final result = _analysis();
    await database.saveScannedDocument(
      id: 'scan-chat-doc',
      sourceType: 'pdf',
      category: result.category,
      title: result.title,
      analysis: result.toJson(),
    );
    final chatRepository = _TrackingChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            ref.onDispose(database.close);
            return database;
          }),
          documentRepositoryProvider.overrideWithValue(
            MockDocumentRepository(delay: Duration.zero, result: result),
          ),
          chatRepositoryProvider.overrideWithValue(chatRepository),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cek Surat').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('Tanya Asisten AI Mengenai Surat Ini'),
    );
    await tester.tap(find.text('Tanya Asisten AI Mengenai Surat Ini'));
    await tester.pumpAndSettle();

    expect(find.text('Hasil pemeriksaan contoh'), findsOneWidget);
    expect(find.text('Contoh dokumen'), findsOneWidget);
    expect(find.text('🔴 1'), findsOneWidget);
    expect(find.text('🟡 1'), findsOneWidget);
    expect(find.text('🔵 0'), findsOneWidget);
    expect(find.text('Apa risiko terbesar di surat ini?'), findsOneWidget);
    expect(find.text('Percakapan baru'), findsOneWidget);
    expect(chatRepository.calls, 0);

    await tester.tap(find.byTooltip('Lepas konteks dokumen'));
    await tester.pumpAndSettle();
    expect(find.text('Apa risiko terbesar di surat ini?'), findsNothing);
    expect(find.text('Percakapan baru'), findsNothing);
    expect(chatRepository.calls, 0);
  });
}
