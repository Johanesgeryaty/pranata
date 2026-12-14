import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pranata/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:pranata/features/letters/data/letter_database.dart';
import 'package:pranata/features/letters/data/letter_pdf_generator.dart';
import 'package:pranata/features/letters/data/letter_pdf_output.dart';
import 'package:pranata/features/chat/presentation/chat_widgets.dart';
import 'package:flutter/services.dart';
import 'package:pranata/features/letters/presentation/letters_screen.dart';
import 'package:pranata/core/router/app_router.dart';
import 'package:pranata/l10n/app_localizations.dart';

Future<void> _pumpUntilLetterReady(WidgetTester tester) async {
  for (var attempt = 0; attempt < 30; attempt++) {
    await tester.pump();
    if (find
        .text('Buat Surat Resmi Tanpa Pusing Format & Bahasa Hukum')
        .evaluate()
        .isNotEmpty) {
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
  }
  fail('Layar Buat Surat tidak selesai dimuat.');
}

Future<void> _openLettersAtStepFour(WidgetTester tester) async {
  await tester.tap(find.text('Buat Surat').last);
  await _pumpUntilLetterReady(tester);
  await _advanceLettersToStepFour(tester);
}

Future<void> _advanceLettersToStepFour(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
  await tester.tap(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
  await tester.pumpAndSettle();
  expect(find.text('Langkah 2 dari 4'), findsOneWidget);
  await tester.enterText(find.byType(TextField).first, 'Tangerang');
  await tester.ensureVisible(find.text('Lanjut'));
  await tester.tap(find.text('Lanjut').last);
  await tester.pumpAndSettle();
  expect(find.text('Langkah 3 dari 4'), findsOneWidget);
  await tester.ensureVisible(find.text('Lanjut'));
  await tester.tap(find.text('Lanjut').last);
  await tester.pumpAndSettle();
  expect(find.text('Langkah 4 dari 4'), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('every bundled letter template is explicitly draft', () async {
    final raw = await rootBundle.loadString(
      'assets/legal/letter_templates/templates.json',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final templates = json['templates'] as List<dynamic>;
    expect(templates, hasLength(5));
    for (final item in templates.cast<Map<String, dynamic>>()) {
      expect(item['status'], 'draft');
      expect(item['reviewer'], isNull);
      expect(item['verified_at'], isNull);
      expect(item['source_url'], isNull);
    }
  });

  test('Drift stores and restores the local letter draft', () async {
    final db = LetterDatabase.forTesting(NativeDatabase.memory());
    await db.saveCurrentDraft('posbakum_request', <String, dynamic>{
      'name': 'Warga Demo',
      'story': 'Contoh cerita',
    });
    final saved = await db.loadCurrentDraft();
    expect(saved?['templateId'], 'posbakum_request');
    expect(saved?['name'], 'Warga Demo');
    expect(saved?['story'], 'Contoh cerita');
    await db.close();
  });

  test(
    'PDF generator builds a document with the bundled Courier Prime fonts',
    () async {
      final bytes = await LetterPdfGenerator().generate(
        body: 'DRAF SURAT\nNama: Warga Demo',
        draftNotice: 'DRAF — belum ditinjau.',
        disclaimer: 'Draf ini dibuat otomatis berdasarkan data yang Anda isi. Periksa kembali isinya sebelum digunakan; sesuaikan bila perlu dengan bantuan LBH/Posbakum.',
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    },
  );

  testWidgets('Beranda memfilter kasus dan navigasi tab menjaga state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'demo@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Halo Warga, Apa yang Sedang Membebani Pikiran Anda?'),
      findsOneWidget,
    );
    expect(find.text('Layanan Bantuan Terbuka'), findsOneWidget);

    final Finder debtFilter = find.widgetWithText(ChoiceChip, 'Pinjol & Utang');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(debtFilter);
    tester.widget<ChoiceChip>(debtFilter).onSelected!(true);
    await tester.pumpAndSettle();
    for (
      var attempt = 0;
      attempt < 10 &&
          find
              .text('Pinjaman Online Menagih Kasar & Teror Kontak')
              .evaluate()
              .isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(
      find.text('Pinjaman Online Menagih Kasar & Teror Kontak'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tanya AI').last);
    await tester.pumpAndSettle();
    expect(find.byType(PersonaHeader), findsOneWidget);
    for (var attempt = 0; attempt < 20; attempt++) {
      if (find
          .text('Ada hal hukum yang ingin Anda tanyakan?')
          .evaluate()
          .isNotEmpty) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(
      find.text('Ada hal hukum yang ingin Anda tanyakan?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Beranda').last);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(debtFilter).selected, isTrue);
    expect(
      find.text('Pinjaman Online Menagih Kasar & Teror Kontak'),
      findsOneWidget,
    );
    expect(
      find.text('Sengketa Batas Tanah & Hak Waris Keluarga'),
      findsNothing,
    );
  });

  testWidgets('tawaran Bipartit membawa prefill ke Langkah 2', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: const LettersScreen(
              initialType: 'bipartite_invitation',
              initialPrefill: <String, dynamic>{
                'story': 'Saya di-PHK dan ingin meminta penjelasan tertulis.',
                'purpose': 'Menyepakati tindak lanjut bersama.',
              },
            ),
          ),
        ),
      ),
    );
    await _pumpUntilLetterReady(tester);
    final continueButton = find.byType(FilledButton).first;
    tester.widget<FilledButton>(continueButton).onPressed!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Langkah 2 dari 4'), findsOneWidget);
    expect(find.textContaining('Pokok bahasan perundingan'), findsOneWidget);
    expect(
      find.text('Saya di-PHK dan ingin meminta penjelasan tertulis.'),
      findsOneWidget,
    );
    expect(find.text('Pimpinan perusahaan'), findsOneWidget);
    expect(find.textContaining('Hasil yang diharapkan'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Tangerang');
    final next = find.byType(FilledButton).first;
    tester.widget<FilledButton>(next).onPressed!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining('Saya di-PHK dan ingin meminta penjelasan tertulis.'),
      findsWidgets,
    );
    expect(
      find.textContaining('Menyepakati tindak lanjut bersama.'),
      findsWidgets,
    );
    expect(find.text('[CERITA / HAL YANG INGIN DIBAHAS]'), findsNothing);
    expect(find.text('[PERIKSA DAN LENGKAPI TUJUAN SURAT]'), findsNothing);
  });

  testWidgets(
    'Bipartit tampil sebagai kartu kelima dan bisa dipilih langsung',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            letterDatabaseProvider.overrideWith((ref) {
              final db = LetterDatabase.forTesting(NativeDatabase.memory());
              ref.onDispose(db.close);
              return db;
            }),
          ],
          child: MaterialApp(
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: LettersScreen()),
          ),
        ),
      );
      await _pumpUntilLetterReady(tester);

      for (final title in <String>[
        'Permohonan Pengacara Gratis (Posbakum)',
        'Pengaduan Pemotongan Gaji / PHK',
        'Penolakan Penagihan Ilegal Pinjol',
        'Surat Kuasa Dokumen Keluarga',
        'Surat Undangan Perundingan (Bipartit)',
      ]) {
        expect(find.text(title), findsOneWidget);
      }

      final bipartiteCard = find.text('Surat Undangan Perundingan (Bipartit)');
      await tester.ensureVisible(bipartiteCard);
      await tester.tap(bipartiteCard);
      await tester.pump();
      expect(
        find.text(
          'Gunakan sebagai langkah pertama untuk mengajak pihak lain berunding secara damai sebelum menempuh jalur lain, misalnya perusahaan, pemilik tanah, atau pihak yang berselisih dengan Anda. Cocok saat masalahnya masih bisa dibicarakan.',
        ),
        findsOneWidget,
      );

      final continueButton = find.byType(FilledButton).first;
      tester.widget<FilledButton>(continueButton).onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Langkah 2 dari 4'), findsOneWidget);
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .every((field) => field.controller?.text.isEmpty ?? true),
        isTrue,
      );
      await tester.enterText(find.byType(TextField).first, 'Tangerang');
      tester.widget<FilledButton>(find.byType(FilledButton).first).onPressed!();
      await tester.pump();
      expect(find.textContaining('Langkah 2 dari 4'), findsOneWidget);
      expect(
        find.text('Isi nama pihak yang ingin Anda ajak berunding.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).at(1), 'Pemilik tanah');
      tester.widget<FilledButton>(find.byType(FilledButton).first).onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Langkah 3 dari 4'), findsOneWidget);
      expect(find.textContaining('['), findsNothing);
      expect(find.textContaining('Pemilik tanah'), findsWidgets);
    },
  );
  testWidgets('pengguna baru melihat onboarding dan dapat menuju login', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang di Pranata!'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sudah punya akun?\nAyo masuk ke aplikasi!'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Daftar Sekarang!'));
    await tester.tap(find.text('Daftar Sekarang!'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum punya akun?\nAyo daftarkan sekarang!'),
      findsOneWidget,
    );
  });

  testWidgets('Buat Surat menampilkan pratinjau draft dan membuka Langkah 2', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-demo@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Surat').last);
    await _pumpUntilLetterReady(tester);

    expect(
      find.text('Buat Surat Resmi Tanpa Pusing Format & Bahasa Hukum'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Pratinjau Draf Surat Otomatis'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Pratinjau Draf Surat Otomatis'), findsOneWidget);
    expect(
      find.text('Draf — rujukan hukum belum diverifikasi'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Lanjutkan & Lihat Surat Siap Unduh →'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2 dari 4'), findsOneWidget);
    expect(find.textContaining('Kota Surat'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Tangerang');
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 3 dari 4'), findsOneWidget);
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Unduh PDF'), findsOneWidget);
    expect(find.text('Cetak'), findsOneWidget);
    expect(find.text('Kirim via WhatsApp'), findsNothing);
  });

  testWidgets(
    'unduh sukses memberi pilihan dan Buat Surat Lagi menghapus draf',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_done': true,
        'mock_session_email': 'letter-finish@example.com',
        'mock_session_name': 'Warga Demo',
        'mock_session_remember': true,
      });
      late LetterDatabase database;
      String? requestedFileName;
      LetterPdfAction? requestedAction;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            letterDatabaseProvider.overrideWith((ref) {
              database = LetterDatabase.forTesting(NativeDatabase.memory());
              ref.onDispose(database.close);
              return database;
            }),
            letterPdfOutputProvider.overrideWith(
              (ref) => (bytes, {required action, required fileName}) async {
                requestedFileName = fileName;
                requestedAction = action;
                return LetterPdfOutputResult.savedToDownloads;
              },
            ),
          ],
          child: const PranataApp(),
        ),
      );
      await tester.pumpAndSettle();
      await _openLettersAtStepFour(tester);
      await tester.ensureVisible(find.text('Unduh PDF'));
      await tester.tap(find.text('Unduh PDF'));
      await tester.pumpAndSettle();

      expect(find.text('Surat berhasil diunduh'), findsOneWidget);
      expect(find.text('Surat tersimpan di folder Downloads'), findsOneWidget);
      expect(requestedAction, LetterPdfAction.download);
      expect(
        requestedFileName,
        matches(RegExp(r'^Pranata_posbakum_request_\d{8}-\d{4}\.pdf$')),
      );
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Buat Surat Lagi'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Unduh PDF'),
            )
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Cetak'),
            )
            .onPressed,
        isNotNull,
      );
      expect(find.text('Bagikan'), findsOneWidget);
      expect(await database.loadCurrentDraft(), isNotNull);

      await tester.ensureVisible(find.text('Buat Surat Lagi'));
      await tester.tap(find.text('Buat Surat Lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Jenis Surat'), findsOneWidget);
      expect(find.text('Sudah Punya SKTM'), findsOneWidget);
      expect(find.text('Surat berhasil diunduh'), findsNothing);
      expect(await database.loadCurrentDraft(), isNull);
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .take(3)
            .every((field) => field.controller?.text.isEmpty ?? true),
        isTrue,
      );
    },
  );

  testWidgets('cetak sukses lalu Selesai mereset draf dan membuka Beranda', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-home@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    late LetterDatabase database;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            database = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(database.close);
            return database;
          }),
          letterPdfOutputProvider.overrideWith(
            (ref) =>
                (bytes, {required action, required fileName}) async =>
                    LetterPdfOutputResult.printed,
          ),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await _openLettersAtStepFour(tester);
    await tester.ensureVisible(find.text('Cetak'));
    await tester.tap(find.text('Cetak'));
    await tester.pumpAndSettle();
    expect(find.text('Surat dikirim ke printer'), findsOneWidget);

    await tester.ensureVisible(find.text('Selesai'));
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(
      find.text('Halo Warga, Apa yang Sedang Membebani Pikiran Anda?'),
      findsOneWidget,
    );
    expect(await database.loadCurrentDraft(), isNull);
    await tester.tap(find.text('Buat Surat').last);
    await _pumpUntilLetterReady(tester);
    expect(find.text('Langkah 1 dari 4'), findsOneWidget);
    expect(find.text('Pilih Jenis Surat'), findsOneWidget);
  });

  testWidgets('cetak dibatalkan tidak menampilkan sukses atau menghapus draf', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-cancel@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    late LetterDatabase database;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            database = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(database.close);
            return database;
          }),
          letterPdfOutputProvider.overrideWith(
            (ref) =>
                (bytes, {required action, required fileName}) async =>
                    LetterPdfOutputResult.cancelled,
          ),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await _openLettersAtStepFour(tester);
    await tester.ensureVisible(find.text('Cetak'));
    await tester.tap(find.text('Cetak'));
    await tester.pumpAndSettle();
    expect(find.text('Surat dikirim ke printer'), findsNothing);
    expect(
      find.text('Pencetakan dibatalkan. Draf Anda tetap tersimpan.'),
      findsOneWidget,
    );
    expect(find.text('Langkah 4 dari 4'), findsOneWidget);
    expect(await database.loadCurrentDraft(), isNotNull);
  });

  testWidgets('bagikan terpisah dan unduh gagal mempertahankan draf', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-share-fail@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    late LetterDatabase database;
    final actions = <LetterPdfAction>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            database = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(database.close);
            return database;
          }),
          letterPdfOutputProvider.overrideWith(
            (ref) => (bytes, {required action, required fileName}) async {
              actions.add(action);
              return action == LetterPdfAction.share
                  ? LetterPdfOutputResult.shared
                  : LetterPdfOutputResult.failed;
            },
          ),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await _openLettersAtStepFour(tester);
    await tester.ensureVisible(find.text('Bagikan'));
    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();
    expect(find.text('Menu berbagi dibuka.'), findsOneWidget);
    expect(actions, <LetterPdfAction>[LetterPdfAction.share]);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Unduh PDF'));
    await tester.tap(find.text('Unduh PDF'));
    await tester.pumpAndSettle();
    expect(
      find.text('PDF belum berhasil diunduh. Draf Anda tetap tersimpan.'),
      findsOneWidget,
    );
    expect(find.text('Surat berhasil diunduh'), findsNothing);
    expect(find.text('Langkah 4 dari 4'), findsOneWidget);
    expect(actions.last, LetterPdfAction.download);
    expect(await database.loadCurrentDraft(), isNotNull);
  });

  testWidgets('draf belum selesai tetap tersimpan saat berpindah tab', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-unsent@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    late LetterDatabase database;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            database = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(database.close);
            return database;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Surat').last);
    await _pumpUntilLetterReady(tester);
    await tester.ensureVisible(
      find.text('Lanjutkan & Lihat Surat Siap Unduh →'),
    );
    await tester.tap(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Tangerang');
    await tester.pump(const Duration(milliseconds: 400));
    expect((await database.loadCurrentDraft())?['step'], 2);

    await tester.tap(find.text('Tanya AI').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Surat').last);
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2 dari 4'), findsOneWidget);
    expect((await database.loadCurrentDraft())?['step'], 2);
  });

  testWidgets('reset menghapus prefill Bipartit dari jalur Tanya AI', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'letter-prefill-reset@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    late LetterDatabase database;
    final container = ProviderContainer(
      overrides: [
        letterDatabaseProvider.overrideWith((ref) {
          database = LetterDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(database.close);
          return database;
        }),
        letterPdfOutputProvider.overrideWith(
          (ref) =>
              (bytes, {required action, required fileName}) async =>
                  LetterPdfOutputResult.savedToDownloads,
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    router.go(
      '/letters?type=bipartite_invitation',
      extra: <String, dynamic>{
        'invitedPartyName': 'Pemilik tanah',
        'story': 'Cerita yang dibawa dari Tanya AI',
        'desiredOutcome': 'Kesepakatan bersama',
      },
    );
    await _pumpUntilLetterReady(tester);
    await tester.ensureVisible(
      find.text('Lanjutkan & Lihat Surat Siap Unduh →'),
    );
    await tester.tap(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2 dari 4'), findsOneWidget);
    expect(find.text('Pemilik tanah'), findsOneWidget);
    expect(find.text('Cerita yang dibawa dari Tanya AI'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'Tangerang');
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut').last);
    await tester.pumpAndSettle();
    expect(find.text('Langkah 4 dari 4'), findsOneWidget);
    await tester.ensureVisible(find.text('Unduh PDF'));
    await tester.tap(find.text('Unduh PDF'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Buat Surat Lagi'));
    await tester.tap(find.text('Buat Surat Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Jenis Surat'), findsOneWidget);
    expect(find.text('Sudah Punya SKTM'), findsOneWidget);
    expect(find.text('Pemilik tanah'), findsNothing);
    expect(find.text('Cerita yang dibawa dari Tanya AI'), findsNothing);
    expect(await database.loadCurrentDraft(), isNull);
  });

  testWidgets('rincian dan batas kuasa wajib masuk ke draf surat keluarga', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'family-letter@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Surat').last);
    await _pumpUntilLetterReady(tester);
    await tester.ensureVisible(find.text('Surat Kuasa Dokumen Keluarga'));
    await tester.tap(find.text('Surat Kuasa Dokumen Keluarga'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lanjutkan & Lihat Surat Siap Unduh →'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Lanjutkan & Lihat Surat Siap Unduh →'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Rincian dan batas kuasa'), findsOneWidget);
    expect(
      find.textContaining('Tuliskan apa yang boleh dan tidak boleh dilakukan'),
      findsOneWidget,
    );
    expect(find.textContaining('Tanyakan ke instansi tujuan.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Tangerang');
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(
      find.text('Isi rincian dan batas kuasa sebelum melanjutkan.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.textContaining('Rincian dan batas kuasa'));
    final detailsField = find.byType(TextField).last;
    expect(tester.widget<TextField>(detailsField).maxLines, 4);
    await tester.enterText(
      detailsField,
      'Penerima boleh mengambil dokumen. Penerima tidak boleh mengubah isi dokumen.',
    );
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    final draftField = tester.widget<TextField>(find.byType(TextField).first);
    final draftText = draftField.controller!.text;
    expect(draftText, contains('Penerima boleh mengambil dokumen.'));
    expect(draftText, isNot(contains('[RINCIAN DAN BATAS KUASA]')));
    expect(draftText, isNot(contains('[ISI DAN PERIKSA]')));
  });

  testWidgets('letter screen shows retry when Drift database open fails', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'database-error@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          letterDatabaseProvider.overrideWith((ref) {
            final db = LetterDatabase.forTesting(
              NativeDatabase.memory(
                setup: (_) => throw StateError('database open failed'),
              ),
            );
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const PranataApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Surat').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Draf belum dapat dimuat. Perubahan baru tetap bisa Anda isi.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
