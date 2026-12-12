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

@DriftDatabase(tables: <Type>[LetterDrafts])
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
  int get schemaVersion => 1;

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
