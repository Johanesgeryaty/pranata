// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'letter_database.dart';

// ignore_for_file: type=lint
class $LetterDraftsTable extends LetterDrafts
    with TableInfo<$LetterDraftsTable, LetterDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LetterDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, templateId, payload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'letter_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LetterDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LetterDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LetterDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LetterDraftsTable createAlias(String alias) {
    return $LetterDraftsTable(attachedDatabase, alias);
  }
}

class LetterDraft extends DataClass implements Insertable<LetterDraft> {
  final String id;
  final String templateId;
  final String payload;
  final DateTime updatedAt;
  const LetterDraft({
    required this.id,
    required this.templateId,
    required this.payload,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LetterDraftsCompanion toCompanion(bool nullToAbsent) {
    return LetterDraftsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      payload: Value(payload),
      updatedAt: Value(updatedAt),
    );
  }

  factory LetterDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LetterDraft(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LetterDraft copyWith({
    String? id,
    String? templateId,
    String? payload,
    DateTime? updatedAt,
  }) => LetterDraft(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    payload: payload ?? this.payload,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LetterDraft copyWithCompanion(LetterDraftsCompanion data) {
    return LetterDraft(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LetterDraft(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, templateId, payload, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LetterDraft &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt);
}

class LetterDraftsCompanion extends UpdateCompanion<LetterDraft> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String> payload;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LetterDraftsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LetterDraftsCompanion.insert({
    required String id,
    required String templateId,
    required String payload,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<LetterDraft> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? payload,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LetterDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String>? payload,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LetterDraftsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LetterDraftsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LetterDatabase extends GeneratedDatabase {
  _$LetterDatabase(QueryExecutor e) : super(e);
  $LetterDatabaseManager get managers => $LetterDatabaseManager(this);
  late final $LetterDraftsTable letterDrafts = $LetterDraftsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [letterDrafts];
}

typedef $$LetterDraftsTableCreateCompanionBuilder =
    LetterDraftsCompanion Function({
      required String id,
      required String templateId,
      required String payload,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LetterDraftsTableUpdateCompanionBuilder =
    LetterDraftsCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<String> payload,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LetterDraftsTableFilterComposer
    extends Composer<_$LetterDatabase, $LetterDraftsTable> {
  $$LetterDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LetterDraftsTableOrderingComposer
    extends Composer<_$LetterDatabase, $LetterDraftsTable> {
  $$LetterDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LetterDraftsTableAnnotationComposer
    extends Composer<_$LetterDatabase, $LetterDraftsTable> {
  $$LetterDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LetterDraftsTableTableManager
    extends
        RootTableManager<
          _$LetterDatabase,
          $LetterDraftsTable,
          LetterDraft,
          $$LetterDraftsTableFilterComposer,
          $$LetterDraftsTableOrderingComposer,
          $$LetterDraftsTableAnnotationComposer,
          $$LetterDraftsTableCreateCompanionBuilder,
          $$LetterDraftsTableUpdateCompanionBuilder,
          (
            LetterDraft,
            BaseReferences<_$LetterDatabase, $LetterDraftsTable, LetterDraft>,
          ),
          LetterDraft,
          PrefetchHooks Function()
        > {
  $$LetterDraftsTableTableManager(_$LetterDatabase db, $LetterDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LetterDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LetterDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LetterDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LetterDraftsCompanion(
                id: id,
                templateId: templateId,
                payload: payload,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required String payload,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LetterDraftsCompanion.insert(
                id: id,
                templateId: templateId,
                payload: payload,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LetterDraftsTable, LetterDraft>(table),
                  BaseReferences<
                    _$LetterDatabase,
                    $LetterDraftsTable,
                    LetterDraft
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LetterDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$LetterDatabase,
      $LetterDraftsTable,
      LetterDraft,
      $$LetterDraftsTableFilterComposer,
      $$LetterDraftsTableOrderingComposer,
      $$LetterDraftsTableAnnotationComposer,
      $$LetterDraftsTableCreateCompanionBuilder,
      $$LetterDraftsTableUpdateCompanionBuilder,
      (
        LetterDraft,
        BaseReferences<_$LetterDatabase, $LetterDraftsTable, LetterDraft>,
      ),
      LetterDraft,
      PrefetchHooks Function()
    >;

class $LetterDatabaseManager {
  final _$LetterDatabase _db;
  $LetterDatabaseManager(this._db);
  $$LetterDraftsTableTableManager get letterDrafts =>
      $$LetterDraftsTableTableManager(_db, _db.letterDrafts);
}
