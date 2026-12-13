import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../auth/presentation/auth_controller.dart';

part 'letter_database.g.dart';

class LetterDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class LocalChatEntries extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text()();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get answerJson => text().nullable()();
  IntColumn get feedback => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class LocalScannedDocuments extends Table {
  TextColumn get id => text()();
  TextColumn get sourceType => text()();
  TextColumn get category => text()();
  TextColumn get title => text()();
  TextColumn get analysisJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DriftDatabase(
  tables: <Type>[LetterDrafts, LocalChatEntries, LocalScannedDocuments],
)
class LetterDatabase extends _$LetterDatabase {
  LetterDatabase({String name = 'pranata_letters'})
    : super(
        driftDatabase(
          name: name,
          web: kIsWeb
              ? DriftWebOptions(
                  sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                  driftWorker: Uri.parse('drift_worker.js'),
                )
              : null,
        ),
      );

  LetterDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) => migrator.createAll(),
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) await migrator.createTable(localChatEntries);
      if (from < 3) await migrator.createTable(localScannedDocuments);
    },
  );

  Future<void> saveScannedDocument({
    required String id,
    required String sourceType,
    required String category,
    required String title,
    required Map<String, dynamic> analysis,
    DateTime? createdAt,
  }) async {
    await into(localScannedDocuments).insertOnConflictUpdate(
      LocalScannedDocumentsCompanion.insert(
        id: id,
        sourceType: sourceType,
        category: category,
        title: title,
        analysisJson: jsonEncode(analysis),
        createdAt: createdAt ?? DateTime.now(),
      ),
    );
  }

  Future<List<LocalScannedDocument>> loadScannedDocuments({
    int limit = 20,
  }) async =>
      (select(localScannedDocuments)
            ..orderBy(<OrderingTerm Function($LocalScannedDocumentsTable)>[
              (table) => OrderingTerm.desc(table.createdAt),
            ])
            ..limit(limit))
          .get();

  Future<Map<String, dynamic>?> loadCurrentDraft() async {
    final row = await (select(
      letterDrafts,
    )..where((row) => row.id.equals('current'))).getSingleOrNull();
    if (row == null) return null;
    return <String, dynamic>{
      'templateId': row.templateId,
      ...jsonDecode(row.payload) as Map<String, dynamic>,
    };
  }

  Future<void> saveCurrentDraft(
    String templateId,
    Map<String, dynamic> data,
  ) async {
    await into(letterDrafts).insertOnConflictUpdate(
      LetterDraftsCompanion.insert(
        id: 'current',
        templateId: templateId,
        payload: jsonEncode(data),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteCurrentDraft() async {
    await (delete(letterDrafts)..where((row) => row.id.equals('current'))).go();
  }

  Future<List<LocalChatEntry>> loadChatHistory({int limit = 100}) async {
    final rows =
        await (select(localChatEntries)
              ..orderBy(<OrderingTerm Function($LocalChatEntriesTable)>[
                (table) => OrderingTerm.desc(table.createdAt),
              ])
              ..limit(limit))
            .get();
    return rows.reversed.toList(growable: false);
  }

  Future<void> saveChatEntry({
    required String id,
    required String sessionId,
    required String role,
    required String content,
    String? answerJson,
    DateTime? createdAt,
  }) async {
    await into(localChatEntries).insertOnConflictUpdate(
      LocalChatEntriesCompanion.insert(
        id: id,
        sessionId: sessionId,
        role: role,
        content: content,
        answerJson: Value<String?>(answerJson),
        createdAt: createdAt ?? DateTime.now(),
      ),
    );
  }

  Future<void> saveChatFeedback(String id, int? value) async {
    await (update(localChatEntries)..where((row) => row.id.equals(id))).write(
      LocalChatEntriesCompanion(feedback: Value<int?>(value)),
    );
  }
}

final Provider<LetterDatabase> letterDatabaseProvider =
    Provider<LetterDatabase>((ref) {
      final email = ref.watch(authControllerProvider).session?.email;
      final accountKey = email == null
          ? 'anonymous'
          : sha256.convert(utf8.encode(email.trim().toLowerCase())).toString();
      final database = LetterDatabase(name: 'pranata_letters_$accountKey');
      ref.onDispose(database.close);
      return database;
    });
