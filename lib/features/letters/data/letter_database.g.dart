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

class $LocalChatEntriesTable extends LocalChatEntries
    with TableInfo<$LocalChatEntriesTable, LocalChatEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChatEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerJsonMeta = const VerificationMeta(
    'answerJson',
  );
  @override
  late final GeneratedColumn<String> answerJson = GeneratedColumn<String>(
    'answer_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feedbackMeta = const VerificationMeta(
    'feedback',
  );
  @override
  late final GeneratedColumn<int> feedback = GeneratedColumn<int>(
    'feedback',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    role,
    content,
    answerJson,
    feedback,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_chat_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalChatEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('answer_json')) {
      context.handle(
        _answerJsonMeta,
        answerJson.isAcceptableOrUnknown(data['answer_json']!, _answerJsonMeta),
      );
    }
    if (data.containsKey('feedback')) {
      context.handle(
        _feedbackMeta,
        feedback.isAcceptableOrUnknown(data['feedback']!, _feedbackMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalChatEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChatEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      answerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_json'],
      ),
      feedback: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}feedback'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalChatEntriesTable createAlias(String alias) {
    return $LocalChatEntriesTable(attachedDatabase, alias);
  }
}

class LocalChatEntry extends DataClass implements Insertable<LocalChatEntry> {
  final String id;
  final String sessionId;
  final String role;
  final String content;
  final String? answerJson;
  final int? feedback;
  final DateTime createdAt;
  const LocalChatEntry({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    this.answerJson,
    this.feedback,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || answerJson != null) {
      map['answer_json'] = Variable<String>(answerJson);
    }
    if (!nullToAbsent || feedback != null) {
      map['feedback'] = Variable<int>(feedback);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalChatEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalChatEntriesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      role: Value(role),
      content: Value(content),
      answerJson: answerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(answerJson),
      feedback: feedback == null && nullToAbsent
          ? const Value.absent()
          : Value(feedback),
      createdAt: Value(createdAt),
    );
  }

  factory LocalChatEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChatEntry(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      answerJson: serializer.fromJson<String?>(json['answerJson']),
      feedback: serializer.fromJson<int?>(json['feedback']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'answerJson': serializer.toJson<String?>(answerJson),
      'feedback': serializer.toJson<int?>(feedback),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalChatEntry copyWith({
    String? id,
    String? sessionId,
    String? role,
    String? content,
    Value<String?> answerJson = const Value.absent(),
    Value<int?> feedback = const Value.absent(),
    DateTime? createdAt,
  }) => LocalChatEntry(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    role: role ?? this.role,
    content: content ?? this.content,
    answerJson: answerJson.present ? answerJson.value : this.answerJson,
    feedback: feedback.present ? feedback.value : this.feedback,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalChatEntry copyWithCompanion(LocalChatEntriesCompanion data) {
    return LocalChatEntry(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      answerJson: data.answerJson.present
          ? data.answerJson.value
          : this.answerJson,
      feedback: data.feedback.present ? data.feedback.value : this.feedback,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatEntry(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('answerJson: $answerJson, ')
          ..write('feedback: $feedback, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    role,
    content,
    answerJson,
    feedback,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChatEntry &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.role == this.role &&
          other.content == this.content &&
          other.answerJson == this.answerJson &&
          other.feedback == this.feedback &&
          other.createdAt == this.createdAt);
}

class LocalChatEntriesCompanion extends UpdateCompanion<LocalChatEntry> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> role;
  final Value<String> content;
  final Value<String?> answerJson;
  final Value<int?> feedback;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalChatEntriesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.answerJson = const Value.absent(),
    this.feedback = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalChatEntriesCompanion.insert({
    required String id,
    required String sessionId,
    required String role,
    required String content,
    this.answerJson = const Value.absent(),
    this.feedback = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<LocalChatEntry> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? answerJson,
    Expression<int>? feedback,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (answerJson != null) 'answer_json': answerJson,
      if (feedback != null) 'feedback': feedback,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalChatEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? role,
    Value<String>? content,
    Value<String?>? answerJson,
    Value<int?>? feedback,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalChatEntriesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      answerJson: answerJson ?? this.answerJson,
      feedback: feedback ?? this.feedback,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (answerJson.present) {
      map['answer_json'] = Variable<String>(answerJson.value);
    }
    if (feedback.present) {
      map['feedback'] = Variable<int>(feedback.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatEntriesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('answerJson: $answerJson, ')
          ..write('feedback: $feedback, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalScannedDocumentsTable extends LocalScannedDocuments
    with TableInfo<$LocalScannedDocumentsTable, LocalScannedDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalScannedDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _analysisJsonMeta = const VerificationMeta(
    'analysisJson',
  );
  @override
  late final GeneratedColumn<String> analysisJson = GeneratedColumn<String>(
    'analysis_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceType,
    category,
    title,
    analysisJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_scanned_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalScannedDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('analysis_json')) {
      context.handle(
        _analysisJsonMeta,
        analysisJson.isAcceptableOrUnknown(
          data['analysis_json']!,
          _analysisJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_analysisJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalScannedDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalScannedDocument(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      analysisJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analysis_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalScannedDocumentsTable createAlias(String alias) {
    return $LocalScannedDocumentsTable(attachedDatabase, alias);
  }
}

class LocalScannedDocument extends DataClass
    implements Insertable<LocalScannedDocument> {
  final String id;
  final String sourceType;
  final String category;
  final String title;
  final String analysisJson;
  final DateTime createdAt;
  const LocalScannedDocument({
    required this.id,
    required this.sourceType,
    required this.category,
    required this.title,
    required this.analysisJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    map['analysis_json'] = Variable<String>(analysisJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalScannedDocumentsCompanion toCompanion(bool nullToAbsent) {
    return LocalScannedDocumentsCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      category: Value(category),
      title: Value(title),
      analysisJson: Value(analysisJson),
      createdAt: Value(createdAt),
    );
  }

  factory LocalScannedDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalScannedDocument(
      id: serializer.fromJson<String>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      analysisJson: serializer.fromJson<String>(json['analysisJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'analysisJson': serializer.toJson<String>(analysisJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalScannedDocument copyWith({
    String? id,
    String? sourceType,
    String? category,
    String? title,
    String? analysisJson,
    DateTime? createdAt,
  }) => LocalScannedDocument(
    id: id ?? this.id,
    sourceType: sourceType ?? this.sourceType,
    category: category ?? this.category,
    title: title ?? this.title,
    analysisJson: analysisJson ?? this.analysisJson,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalScannedDocument copyWithCompanion(LocalScannedDocumentsCompanion data) {
    return LocalScannedDocument(
      id: data.id.present ? data.id.value : this.id,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      analysisJson: data.analysisJson.present
          ? data.analysisJson.value
          : this.analysisJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalScannedDocument(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('analysisJson: $analysisJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sourceType, category, title, analysisJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalScannedDocument &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.category == this.category &&
          other.title == this.title &&
          other.analysisJson == this.analysisJson &&
          other.createdAt == this.createdAt);
}

class LocalScannedDocumentsCompanion
    extends UpdateCompanion<LocalScannedDocument> {
  final Value<String> id;
  final Value<String> sourceType;
  final Value<String> category;
  final Value<String> title;
  final Value<String> analysisJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalScannedDocumentsCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.analysisJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalScannedDocumentsCompanion.insert({
    required String id,
    required String sourceType,
    required String category,
    required String title,
    required String analysisJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceType = Value(sourceType),
       category = Value(category),
       title = Value(title),
       analysisJson = Value(analysisJson),
       createdAt = Value(createdAt);
  static Insertable<LocalScannedDocument> custom({
    Expression<String>? id,
    Expression<String>? sourceType,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? analysisJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (analysisJson != null) 'analysis_json': analysisJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalScannedDocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceType,
    Value<String>? category,
    Value<String>? title,
    Value<String>? analysisJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalScannedDocumentsCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      category: category ?? this.category,
      title: title ?? this.title,
      analysisJson: analysisJson ?? this.analysisJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (analysisJson.present) {
      map['analysis_json'] = Variable<String>(analysisJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalScannedDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('analysisJson: $analysisJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalChatSessionsTable extends LocalChatSessions
    with TableInfo<$LocalChatSessionsTable, LocalChatSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChatSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contextJsonMeta = const VerificationMeta(
    'contextJson',
  );
  @override
  late final GeneratedColumn<String> contextJson = GeneratedColumn<String>(
    'context_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    contextJson,
    title,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_chat_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalChatSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    if (data.containsKey('context_json')) {
      context.handle(
        _contextJsonMeta,
        contextJson.isAcceptableOrUnknown(
          data['context_json']!,
          _contextJsonMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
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
  LocalChatSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChatSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      ),
      contextJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_json'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalChatSessionsTable createAlias(String alias) {
    return $LocalChatSessionsTable(attachedDatabase, alias);
  }
}

class LocalChatSession extends DataClass
    implements Insertable<LocalChatSession> {
  final String id;
  final String? documentId;
  final String? contextJson;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalChatSession({
    required this.id,
    this.documentId,
    this.contextJson,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<String>(documentId);
    }
    if (!nullToAbsent || contextJson != null) {
      map['context_json'] = Variable<String>(contextJson);
    }
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalChatSessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalChatSessionsCompanion(
      id: Value(id),
      documentId: documentId == null && nullToAbsent
          ? const Value.absent()
          : Value(documentId),
      contextJson: contextJson == null && nullToAbsent
          ? const Value.absent()
          : Value(contextJson),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalChatSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChatSession(
      id: serializer.fromJson<String>(json['id']),
      documentId: serializer.fromJson<String?>(json['documentId']),
      contextJson: serializer.fromJson<String?>(json['contextJson']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentId': serializer.toJson<String?>(documentId),
      'contextJson': serializer.toJson<String?>(contextJson),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalChatSession copyWith({
    String? id,
    Value<String?> documentId = const Value.absent(),
    Value<String?> contextJson = const Value.absent(),
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LocalChatSession(
    id: id ?? this.id,
    documentId: documentId.present ? documentId.value : this.documentId,
    contextJson: contextJson.present ? contextJson.value : this.contextJson,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalChatSession copyWithCompanion(LocalChatSessionsCompanion data) {
    return LocalChatSession(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      contextJson: data.contextJson.present
          ? data.contextJson.value
          : this.contextJson,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatSession(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('contextJson: $contextJson, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, documentId, contextJson, title, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChatSession &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.contextJson == this.contextJson &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalChatSessionsCompanion extends UpdateCompanion<LocalChatSession> {
  final Value<String> id;
  final Value<String?> documentId;
  final Value<String?> contextJson;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalChatSessionsCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.contextJson = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalChatSessionsCompanion.insert({
    required String id,
    this.documentId = const Value.absent(),
    this.contextJson = const Value.absent(),
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalChatSession> custom({
    Expression<String>? id,
    Expression<String>? documentId,
    Expression<String>? contextJson,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (contextJson != null) 'context_json': contextJson,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalChatSessionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? documentId,
    Value<String?>? contextJson,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalChatSessionsCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      contextJson: contextJson ?? this.contextJson,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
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
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (contextJson.present) {
      map['context_json'] = Variable<String>(contextJson.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('LocalChatSessionsCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('contextJson: $contextJson, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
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
  late final $LocalChatEntriesTable localChatEntries = $LocalChatEntriesTable(
    this,
  );
  late final $LocalScannedDocumentsTable localScannedDocuments =
      $LocalScannedDocumentsTable(this);
  late final $LocalChatSessionsTable localChatSessions =
      $LocalChatSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    letterDrafts,
    localChatEntries,
    localScannedDocuments,
    localChatSessions,
  ];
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
typedef $$LocalChatEntriesTableCreateCompanionBuilder =
    LocalChatEntriesCompanion Function({
      required String id,
      required String sessionId,
      required String role,
      required String content,
      Value<String?> answerJson,
      Value<int?> feedback,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$LocalChatEntriesTableUpdateCompanionBuilder =
    LocalChatEntriesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> role,
      Value<String> content,
      Value<String?> answerJson,
      Value<int?> feedback,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$LocalChatEntriesTableFilterComposer
    extends Composer<_$LetterDatabase, $LocalChatEntriesTable> {
  $$LocalChatEntriesTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalChatEntriesTableOrderingComposer
    extends Composer<_$LetterDatabase, $LocalChatEntriesTable> {
  $$LocalChatEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feedback => $composableBuilder(
    column: $table.feedback,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalChatEntriesTableAnnotationComposer
    extends Composer<_$LetterDatabase, $LocalChatEntriesTable> {
  $$LocalChatEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feedback =>
      $composableBuilder(column: $table.feedback, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalChatEntriesTableTableManager
    extends
        RootTableManager<
          _$LetterDatabase,
          $LocalChatEntriesTable,
          LocalChatEntry,
          $$LocalChatEntriesTableFilterComposer,
          $$LocalChatEntriesTableOrderingComposer,
          $$LocalChatEntriesTableAnnotationComposer,
          $$LocalChatEntriesTableCreateCompanionBuilder,
          $$LocalChatEntriesTableUpdateCompanionBuilder,
          (
            LocalChatEntry,
            BaseReferences<
              _$LetterDatabase,
              $LocalChatEntriesTable,
              LocalChatEntry
            >,
          ),
          LocalChatEntry,
          PrefetchHooks Function()
        > {
  $$LocalChatEntriesTableTableManager(
    _$LetterDatabase db,
    $LocalChatEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChatEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChatEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChatEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> answerJson = const Value.absent(),
                Value<int?> feedback = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalChatEntriesCompanion(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                answerJson: answerJson,
                feedback: feedback,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String role,
                required String content,
                Value<String?> answerJson = const Value.absent(),
                Value<int?> feedback = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalChatEntriesCompanion.insert(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                answerJson: answerJson,
                feedback: feedback,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalChatEntriesTable, LocalChatEntry>(table),
                  BaseReferences<
                    _$LetterDatabase,
                    $LocalChatEntriesTable,
                    LocalChatEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalChatEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LetterDatabase,
      $LocalChatEntriesTable,
      LocalChatEntry,
      $$LocalChatEntriesTableFilterComposer,
      $$LocalChatEntriesTableOrderingComposer,
      $$LocalChatEntriesTableAnnotationComposer,
      $$LocalChatEntriesTableCreateCompanionBuilder,
      $$LocalChatEntriesTableUpdateCompanionBuilder,
      (
        LocalChatEntry,
        BaseReferences<
          _$LetterDatabase,
          $LocalChatEntriesTable,
          LocalChatEntry
        >,
      ),
      LocalChatEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalScannedDocumentsTableCreateCompanionBuilder =
    LocalScannedDocumentsCompanion Function({
      required String id,
      required String sourceType,
      required String category,
      required String title,
      required String analysisJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$LocalScannedDocumentsTableUpdateCompanionBuilder =
    LocalScannedDocumentsCompanion Function({
      Value<String> id,
      Value<String> sourceType,
      Value<String> category,
      Value<String> title,
      Value<String> analysisJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$LocalScannedDocumentsTableFilterComposer
    extends Composer<_$LetterDatabase, $LocalScannedDocumentsTable> {
  $$LocalScannedDocumentsTableFilterComposer({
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

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get analysisJson => $composableBuilder(
    column: $table.analysisJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalScannedDocumentsTableOrderingComposer
    extends Composer<_$LetterDatabase, $LocalScannedDocumentsTable> {
  $$LocalScannedDocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get analysisJson => $composableBuilder(
    column: $table.analysisJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalScannedDocumentsTableAnnotationComposer
    extends Composer<_$LetterDatabase, $LocalScannedDocumentsTable> {
  $$LocalScannedDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get analysisJson => $composableBuilder(
    column: $table.analysisJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalScannedDocumentsTableTableManager
    extends
        RootTableManager<
          _$LetterDatabase,
          $LocalScannedDocumentsTable,
          LocalScannedDocument,
          $$LocalScannedDocumentsTableFilterComposer,
          $$LocalScannedDocumentsTableOrderingComposer,
          $$LocalScannedDocumentsTableAnnotationComposer,
          $$LocalScannedDocumentsTableCreateCompanionBuilder,
          $$LocalScannedDocumentsTableUpdateCompanionBuilder,
          (
            LocalScannedDocument,
            BaseReferences<
              _$LetterDatabase,
              $LocalScannedDocumentsTable,
              LocalScannedDocument
            >,
          ),
          LocalScannedDocument,
          PrefetchHooks Function()
        > {
  $$LocalScannedDocumentsTableTableManager(
    _$LetterDatabase db,
    $LocalScannedDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalScannedDocumentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalScannedDocumentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalScannedDocumentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> analysisJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalScannedDocumentsCompanion(
                id: id,
                sourceType: sourceType,
                category: category,
                title: title,
                analysisJson: analysisJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceType,
                required String category,
                required String title,
                required String analysisJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalScannedDocumentsCompanion.insert(
                id: id,
                sourceType: sourceType,
                category: category,
                title: title,
                analysisJson: analysisJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocalScannedDocumentsTable,
                    LocalScannedDocument
                  >(table),
                  BaseReferences<
                    _$LetterDatabase,
                    $LocalScannedDocumentsTable,
                    LocalScannedDocument
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalScannedDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$LetterDatabase,
      $LocalScannedDocumentsTable,
      LocalScannedDocument,
      $$LocalScannedDocumentsTableFilterComposer,
      $$LocalScannedDocumentsTableOrderingComposer,
      $$LocalScannedDocumentsTableAnnotationComposer,
      $$LocalScannedDocumentsTableCreateCompanionBuilder,
      $$LocalScannedDocumentsTableUpdateCompanionBuilder,
      (
        LocalScannedDocument,
        BaseReferences<
          _$LetterDatabase,
          $LocalScannedDocumentsTable,
          LocalScannedDocument
        >,
      ),
      LocalScannedDocument,
      PrefetchHooks Function()
    >;
typedef $$LocalChatSessionsTableCreateCompanionBuilder =
    LocalChatSessionsCompanion Function({
      required String id,
      Value<String?> documentId,
      Value<String?> contextJson,
      required String title,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LocalChatSessionsTableUpdateCompanionBuilder =
    LocalChatSessionsCompanion Function({
      Value<String> id,
      Value<String?> documentId,
      Value<String?> contextJson,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalChatSessionsTableFilterComposer
    extends Composer<_$LetterDatabase, $LocalChatSessionsTable> {
  $$LocalChatSessionsTableFilterComposer({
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

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalChatSessionsTableOrderingComposer
    extends Composer<_$LetterDatabase, $LocalChatSessionsTable> {
  $$LocalChatSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalChatSessionsTableAnnotationComposer
    extends Composer<_$LetterDatabase, $LocalChatSessionsTable> {
  $$LocalChatSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contextJson => $composableBuilder(
    column: $table.contextJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalChatSessionsTableTableManager
    extends
        RootTableManager<
          _$LetterDatabase,
          $LocalChatSessionsTable,
          LocalChatSession,
          $$LocalChatSessionsTableFilterComposer,
          $$LocalChatSessionsTableOrderingComposer,
          $$LocalChatSessionsTableAnnotationComposer,
          $$LocalChatSessionsTableCreateCompanionBuilder,
          $$LocalChatSessionsTableUpdateCompanionBuilder,
          (
            LocalChatSession,
            BaseReferences<
              _$LetterDatabase,
              $LocalChatSessionsTable,
              LocalChatSession
            >,
          ),
          LocalChatSession,
          PrefetchHooks Function()
        > {
  $$LocalChatSessionsTableTableManager(
    _$LetterDatabase db,
    $LocalChatSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChatSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChatSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChatSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> documentId = const Value.absent(),
                Value<String?> contextJson = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalChatSessionsCompanion(
                id: id,
                documentId: documentId,
                contextJson: contextJson,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> documentId = const Value.absent(),
                Value<String?> contextJson = const Value.absent(),
                required String title,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalChatSessionsCompanion.insert(
                id: id,
                documentId: documentId,
                contextJson: contextJson,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalChatSessionsTable, LocalChatSession>(table),
                  BaseReferences<
                    _$LetterDatabase,
                    $LocalChatSessionsTable,
                    LocalChatSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalChatSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LetterDatabase,
      $LocalChatSessionsTable,
      LocalChatSession,
      $$LocalChatSessionsTableFilterComposer,
      $$LocalChatSessionsTableOrderingComposer,
      $$LocalChatSessionsTableAnnotationComposer,
      $$LocalChatSessionsTableCreateCompanionBuilder,
      $$LocalChatSessionsTableUpdateCompanionBuilder,
      (
        LocalChatSession,
        BaseReferences<
          _$LetterDatabase,
          $LocalChatSessionsTable,
          LocalChatSession
        >,
      ),
      LocalChatSession,
      PrefetchHooks Function()
    >;

class $LetterDatabaseManager {
  final _$LetterDatabase _db;
  $LetterDatabaseManager(this._db);
  $$LetterDraftsTableTableManager get letterDrafts =>
      $$LetterDraftsTableTableManager(_db, _db.letterDrafts);
  $$LocalChatEntriesTableTableManager get localChatEntries =>
      $$LocalChatEntriesTableTableManager(_db, _db.localChatEntries);
  $$LocalScannedDocumentsTableTableManager get localScannedDocuments =>
      $$LocalScannedDocumentsTableTableManager(_db, _db.localScannedDocuments);
  $$LocalChatSessionsTableTableManager get localChatSessions =>
      $$LocalChatSessionsTableTableManager(_db, _db.localChatSessions);
}
