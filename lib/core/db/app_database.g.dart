// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GratitudeEntriesTable extends GratitudeEntries
    with TableInfo<$GratitudeEntriesTable, GratitudeEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GratitudeEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shared'),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partnerReactionMeta = const VerificationMeta(
    'partnerReaction',
  );
  @override
  late final GeneratedColumn<String> partnerReaction = GeneratedColumn<String>(
    'partner_reaction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdAtUtc = GeneratedColumn<DateTime>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    body,
    partnerReaction,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gratitude_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<GratitudeEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('partner_reaction')) {
      context.handle(
        _partnerReactionMeta,
        partnerReaction.isAcceptableOrUnknown(
          data['partner_reaction']!,
          _partnerReactionMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GratitudeEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GratitudeEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      partnerReaction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_reaction'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $GratitudeEntriesTable createAlias(String alias) {
    return $GratitudeEntriesTable(attachedDatabase, alias);
  }
}

class GratitudeEntry extends DataClass implements Insertable<GratitudeEntry> {
  final String id;
  final String authorId;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String visibility;
  final int schemaVersion;
  final String body;
  final String? partnerReaction;
  final DateTime createdAtUtc;
  const GratitudeEntry({
    required this.id,
    required this.authorId,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.visibility,
    required this.schemaVersion,
    required this.body,
    this.partnerReaction,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['author_id'] = Variable<String>(authorId);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['visibility'] = Variable<String>(visibility);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || partnerReaction != null) {
      map['partner_reaction'] = Variable<String>(partnerReaction);
    }
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    return map;
  }

  GratitudeEntriesCompanion toCompanion(bool nullToAbsent) {
    return GratitudeEntriesCompanion(
      id: Value(id),
      authorId: Value(authorId),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      visibility: Value(visibility),
      schemaVersion: Value(schemaVersion),
      body: Value(body),
      partnerReaction: partnerReaction == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerReaction),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory GratitudeEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GratitudeEntry(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String>(json['authorId']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      visibility: serializer.fromJson<String>(json['visibility']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      body: serializer.fromJson<String>(json['body']),
      partnerReaction: serializer.fromJson<String?>(json['partnerReaction']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String>(authorId),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'visibility': serializer.toJson<String>(visibility),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'body': serializer.toJson<String>(body),
      'partnerReaction': serializer.toJson<String?>(partnerReaction),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
    };
  }

  GratitudeEntry copyWith({
    String? id,
    String? authorId,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? visibility,
    int? schemaVersion,
    String? body,
    Value<String?> partnerReaction = const Value.absent(),
    DateTime? createdAtUtc,
  }) => GratitudeEntry(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    visibility: visibility ?? this.visibility,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    body: body ?? this.body,
    partnerReaction: partnerReaction.present
        ? partnerReaction.value
        : this.partnerReaction,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  GratitudeEntry copyWithCompanion(GratitudeEntriesCompanion data) {
    return GratitudeEntry(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      body: data.body.present ? data.body.value : this.body,
      partnerReaction: data.partnerReaction.present
          ? data.partnerReaction.value
          : this.partnerReaction,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GratitudeEntry(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('body: $body, ')
          ..write('partnerReaction: $partnerReaction, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    body,
    partnerReaction,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GratitudeEntry &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.visibility == this.visibility &&
          other.schemaVersion == this.schemaVersion &&
          other.body == this.body &&
          other.partnerReaction == this.partnerReaction &&
          other.createdAtUtc == this.createdAtUtc);
}

class GratitudeEntriesCompanion extends UpdateCompanion<GratitudeEntry> {
  final Value<String> id;
  final Value<String> authorId;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> visibility;
  final Value<int> schemaVersion;
  final Value<String> body;
  final Value<String?> partnerReaction;
  final Value<DateTime> createdAtUtc;
  final Value<int> rowid;
  const GratitudeEntriesCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.body = const Value.absent(),
    this.partnerReaction = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GratitudeEntriesCompanion.insert({
    required String id,
    required String authorId,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String body,
    this.partnerReaction = const Value.absent(),
    required DateTime createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorId = Value(authorId),
       updatedAtUtc = Value(updatedAtUtc),
       body = Value(body),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<GratitudeEntry> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? visibility,
    Expression<int>? schemaVersion,
    Expression<String>? body,
    Expression<String>? partnerReaction,
    Expression<DateTime>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (visibility != null) 'visibility': visibility,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (body != null) 'body': body,
      if (partnerReaction != null) 'partner_reaction': partnerReaction,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GratitudeEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? authorId,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? visibility,
    Value<int>? schemaVersion,
    Value<String>? body,
    Value<String?>? partnerReaction,
    Value<DateTime>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return GratitudeEntriesCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      visibility: visibility ?? this.visibility,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      body: body ?? this.body,
      partnerReaction: partnerReaction ?? this.partnerReaction,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (partnerReaction.present) {
      map['partner_reaction'] = Variable<String>(partnerReaction.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GratitudeEntriesCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('body: $body, ')
          ..write('partnerReaction: $partnerReaction, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoveMapAnswersTable extends LoveMapAnswers
    with TableInfo<$LoveMapAnswersTable, LoveMapAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoveMapAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shared'),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdAtUtc = GeneratedColumn<DateTime>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    questionId,
    answer,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'love_map_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoveMapAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoveMapAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoveMapAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $LoveMapAnswersTable createAlias(String alias) {
    return $LoveMapAnswersTable(attachedDatabase, alias);
  }
}

class LoveMapAnswer extends DataClass implements Insertable<LoveMapAnswer> {
  final String id;
  final String authorId;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String visibility;
  final int schemaVersion;
  final String questionId;
  final String answer;
  final DateTime createdAtUtc;
  const LoveMapAnswer({
    required this.id,
    required this.authorId,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.visibility,
    required this.schemaVersion,
    required this.questionId,
    required this.answer,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['author_id'] = Variable<String>(authorId);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['visibility'] = Variable<String>(visibility);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['question_id'] = Variable<String>(questionId);
    map['answer'] = Variable<String>(answer);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    return map;
  }

  LoveMapAnswersCompanion toCompanion(bool nullToAbsent) {
    return LoveMapAnswersCompanion(
      id: Value(id),
      authorId: Value(authorId),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      visibility: Value(visibility),
      schemaVersion: Value(schemaVersion),
      questionId: Value(questionId),
      answer: Value(answer),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory LoveMapAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoveMapAnswer(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String>(json['authorId']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      visibility: serializer.fromJson<String>(json['visibility']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      questionId: serializer.fromJson<String>(json['questionId']),
      answer: serializer.fromJson<String>(json['answer']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String>(authorId),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'visibility': serializer.toJson<String>(visibility),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'questionId': serializer.toJson<String>(questionId),
      'answer': serializer.toJson<String>(answer),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
    };
  }

  LoveMapAnswer copyWith({
    String? id,
    String? authorId,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? visibility,
    int? schemaVersion,
    String? questionId,
    String? answer,
    DateTime? createdAtUtc,
  }) => LoveMapAnswer(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    visibility: visibility ?? this.visibility,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    questionId: questionId ?? this.questionId,
    answer: answer ?? this.answer,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  LoveMapAnswer copyWithCompanion(LoveMapAnswersCompanion data) {
    return LoveMapAnswer(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      answer: data.answer.present ? data.answer.value : this.answer,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoveMapAnswer(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('questionId: $questionId, ')
          ..write('answer: $answer, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    questionId,
    answer,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoveMapAnswer &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.visibility == this.visibility &&
          other.schemaVersion == this.schemaVersion &&
          other.questionId == this.questionId &&
          other.answer == this.answer &&
          other.createdAtUtc == this.createdAtUtc);
}

class LoveMapAnswersCompanion extends UpdateCompanion<LoveMapAnswer> {
  final Value<String> id;
  final Value<String> authorId;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> visibility;
  final Value<int> schemaVersion;
  final Value<String> questionId;
  final Value<String> answer;
  final Value<DateTime> createdAtUtc;
  final Value<int> rowid;
  const LoveMapAnswersCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.questionId = const Value.absent(),
    this.answer = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoveMapAnswersCompanion.insert({
    required String id,
    required String authorId,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String questionId,
    required String answer,
    required DateTime createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorId = Value(authorId),
       updatedAtUtc = Value(updatedAtUtc),
       questionId = Value(questionId),
       answer = Value(answer),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<LoveMapAnswer> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? visibility,
    Expression<int>? schemaVersion,
    Expression<String>? questionId,
    Expression<String>? answer,
    Expression<DateTime>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (visibility != null) 'visibility': visibility,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (questionId != null) 'question_id': questionId,
      if (answer != null) 'answer': answer,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoveMapAnswersCompanion copyWith({
    Value<String>? id,
    Value<String>? authorId,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? visibility,
    Value<int>? schemaVersion,
    Value<String>? questionId,
    Value<String>? answer,
    Value<DateTime>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return LoveMapAnswersCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      visibility: visibility ?? this.visibility,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      questionId: questionId ?? this.questionId,
      answer: answer ?? this.answer,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoveMapAnswersCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('questionId: $questionId, ')
          ..write('answer: $answer, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BatteryLogsTable extends BatteryLogs
    with TableInfo<$BatteryLogsTable, BatteryLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BatteryLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shared'),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtUtcMeta = const VerificationMeta(
    'loggedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAtUtc = GeneratedColumn<DateTime>(
    'logged_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    level,
    note,
    loggedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'battery_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BatteryLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('logged_at_utc')) {
      context.handle(
        _loggedAtUtcMeta,
        loggedAtUtc.isAcceptableOrUnknown(
          data['logged_at_utc']!,
          _loggedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BatteryLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BatteryLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      loggedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at_utc'],
      )!,
    );
  }

  @override
  $BatteryLogsTable createAlias(String alias) {
    return $BatteryLogsTable(attachedDatabase, alias);
  }
}

class BatteryLog extends DataClass implements Insertable<BatteryLog> {
  final String id;
  final String authorId;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String visibility;
  final int schemaVersion;
  final int level;
  final String? note;
  final DateTime loggedAtUtc;
  const BatteryLog({
    required this.id,
    required this.authorId,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.visibility,
    required this.schemaVersion,
    required this.level,
    this.note,
    required this.loggedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['author_id'] = Variable<String>(authorId);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['visibility'] = Variable<String>(visibility);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['level'] = Variable<int>(level);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['logged_at_utc'] = Variable<DateTime>(loggedAtUtc);
    return map;
  }

  BatteryLogsCompanion toCompanion(bool nullToAbsent) {
    return BatteryLogsCompanion(
      id: Value(id),
      authorId: Value(authorId),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      visibility: Value(visibility),
      schemaVersion: Value(schemaVersion),
      level: Value(level),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      loggedAtUtc: Value(loggedAtUtc),
    );
  }

  factory BatteryLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BatteryLog(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String>(json['authorId']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      visibility: serializer.fromJson<String>(json['visibility']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      level: serializer.fromJson<int>(json['level']),
      note: serializer.fromJson<String?>(json['note']),
      loggedAtUtc: serializer.fromJson<DateTime>(json['loggedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String>(authorId),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'visibility': serializer.toJson<String>(visibility),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'level': serializer.toJson<int>(level),
      'note': serializer.toJson<String?>(note),
      'loggedAtUtc': serializer.toJson<DateTime>(loggedAtUtc),
    };
  }

  BatteryLog copyWith({
    String? id,
    String? authorId,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? visibility,
    int? schemaVersion,
    int? level,
    Value<String?> note = const Value.absent(),
    DateTime? loggedAtUtc,
  }) => BatteryLog(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    visibility: visibility ?? this.visibility,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    level: level ?? this.level,
    note: note.present ? note.value : this.note,
    loggedAtUtc: loggedAtUtc ?? this.loggedAtUtc,
  );
  BatteryLog copyWithCompanion(BatteryLogsCompanion data) {
    return BatteryLog(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      level: data.level.present ? data.level.value : this.level,
      note: data.note.present ? data.note.value : this.note,
      loggedAtUtc: data.loggedAtUtc.present
          ? data.loggedAtUtc.value
          : this.loggedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BatteryLog(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('level: $level, ')
          ..write('note: $note, ')
          ..write('loggedAtUtc: $loggedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    level,
    note,
    loggedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BatteryLog &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.visibility == this.visibility &&
          other.schemaVersion == this.schemaVersion &&
          other.level == this.level &&
          other.note == this.note &&
          other.loggedAtUtc == this.loggedAtUtc);
}

class BatteryLogsCompanion extends UpdateCompanion<BatteryLog> {
  final Value<String> id;
  final Value<String> authorId;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> visibility;
  final Value<int> schemaVersion;
  final Value<int> level;
  final Value<String?> note;
  final Value<DateTime> loggedAtUtc;
  final Value<int> rowid;
  const BatteryLogsCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.level = const Value.absent(),
    this.note = const Value.absent(),
    this.loggedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BatteryLogsCompanion.insert({
    required String id,
    required String authorId,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required int level,
    this.note = const Value.absent(),
    required DateTime loggedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorId = Value(authorId),
       updatedAtUtc = Value(updatedAtUtc),
       level = Value(level),
       loggedAtUtc = Value(loggedAtUtc);
  static Insertable<BatteryLog> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? visibility,
    Expression<int>? schemaVersion,
    Expression<int>? level,
    Expression<String>? note,
    Expression<DateTime>? loggedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (visibility != null) 'visibility': visibility,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (level != null) 'level': level,
      if (note != null) 'note': note,
      if (loggedAtUtc != null) 'logged_at_utc': loggedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BatteryLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? authorId,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? visibility,
    Value<int>? schemaVersion,
    Value<int>? level,
    Value<String?>? note,
    Value<DateTime>? loggedAtUtc,
    Value<int>? rowid,
  }) {
    return BatteryLogsCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      visibility: visibility ?? this.visibility,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      level: level ?? this.level,
      note: note ?? this.note,
      loggedAtUtc: loggedAtUtc ?? this.loggedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (loggedAtUtc.present) {
      map['logged_at_utc'] = Variable<DateTime>(loggedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BatteryLogsCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('level: $level, ')
          ..write('note: $note, ')
          ..write('loggedAtUtc: $loggedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportantDatesTable extends ImportantDates
    with TableInfo<$ImportantDatesTable, ImportantDate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportantDatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('shared'),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _dateUtcMeta = const VerificationMeta(
    'dateUtc',
  );
  @override
  late final GeneratedColumn<DateTime> dateUtc = GeneratedColumn<DateTime>(
    'date_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderDaysBeforeMeta =
      const VerificationMeta('reminderDaysBefore');
  @override
  late final GeneratedColumn<int> reminderDaysBefore = GeneratedColumn<int>(
    'reminder_days_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdAtUtc = GeneratedColumn<DateTime>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    title,
    dateUtc,
    reminderDaysBefore,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'important_dates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportantDate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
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
    if (data.containsKey('date_utc')) {
      context.handle(
        _dateUtcMeta,
        dateUtc.isAcceptableOrUnknown(data['date_utc']!, _dateUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_dateUtcMeta);
    }
    if (data.containsKey('reminder_days_before')) {
      context.handle(
        _reminderDaysBeforeMeta,
        reminderDaysBefore.isAcceptableOrUnknown(
          data['reminder_days_before']!,
          _reminderDaysBeforeMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportantDate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportantDate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      dateUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_utc'],
      )!,
      reminderDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_days_before'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $ImportantDatesTable createAlias(String alias) {
    return $ImportantDatesTable(attachedDatabase, alias);
  }
}

class ImportantDate extends DataClass implements Insertable<ImportantDate> {
  final String id;
  final String authorId;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String visibility;
  final int schemaVersion;
  final String title;
  final DateTime dateUtc;
  final int reminderDaysBefore;
  final DateTime createdAtUtc;
  const ImportantDate({
    required this.id,
    required this.authorId,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.visibility,
    required this.schemaVersion,
    required this.title,
    required this.dateUtc,
    required this.reminderDaysBefore,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['author_id'] = Variable<String>(authorId);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['visibility'] = Variable<String>(visibility);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['title'] = Variable<String>(title);
    map['date_utc'] = Variable<DateTime>(dateUtc);
    map['reminder_days_before'] = Variable<int>(reminderDaysBefore);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    return map;
  }

  ImportantDatesCompanion toCompanion(bool nullToAbsent) {
    return ImportantDatesCompanion(
      id: Value(id),
      authorId: Value(authorId),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      visibility: Value(visibility),
      schemaVersion: Value(schemaVersion),
      title: Value(title),
      dateUtc: Value(dateUtc),
      reminderDaysBefore: Value(reminderDaysBefore),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory ImportantDate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportantDate(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String>(json['authorId']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      visibility: serializer.fromJson<String>(json['visibility']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      title: serializer.fromJson<String>(json['title']),
      dateUtc: serializer.fromJson<DateTime>(json['dateUtc']),
      reminderDaysBefore: serializer.fromJson<int>(json['reminderDaysBefore']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String>(authorId),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'visibility': serializer.toJson<String>(visibility),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'title': serializer.toJson<String>(title),
      'dateUtc': serializer.toJson<DateTime>(dateUtc),
      'reminderDaysBefore': serializer.toJson<int>(reminderDaysBefore),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
    };
  }

  ImportantDate copyWith({
    String? id,
    String? authorId,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? visibility,
    int? schemaVersion,
    String? title,
    DateTime? dateUtc,
    int? reminderDaysBefore,
    DateTime? createdAtUtc,
  }) => ImportantDate(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    visibility: visibility ?? this.visibility,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    title: title ?? this.title,
    dateUtc: dateUtc ?? this.dateUtc,
    reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  ImportantDate copyWithCompanion(ImportantDatesCompanion data) {
    return ImportantDate(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      title: data.title.present ? data.title.value : this.title,
      dateUtc: data.dateUtc.present ? data.dateUtc.value : this.dateUtc,
      reminderDaysBefore: data.reminderDaysBefore.present
          ? data.reminderDaysBefore.value
          : this.reminderDaysBefore,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportantDate(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('title: $title, ')
          ..write('dateUtc: $dateUtc, ')
          ..write('reminderDaysBefore: $reminderDaysBefore, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    updatedAtUtc,
    deletedAtUtc,
    visibility,
    schemaVersion,
    title,
    dateUtc,
    reminderDaysBefore,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportantDate &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.visibility == this.visibility &&
          other.schemaVersion == this.schemaVersion &&
          other.title == this.title &&
          other.dateUtc == this.dateUtc &&
          other.reminderDaysBefore == this.reminderDaysBefore &&
          other.createdAtUtc == this.createdAtUtc);
}

class ImportantDatesCompanion extends UpdateCompanion<ImportantDate> {
  final Value<String> id;
  final Value<String> authorId;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> visibility;
  final Value<int> schemaVersion;
  final Value<String> title;
  final Value<DateTime> dateUtc;
  final Value<int> reminderDaysBefore;
  final Value<DateTime> createdAtUtc;
  final Value<int> rowid;
  const ImportantDatesCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.title = const Value.absent(),
    this.dateUtc = const Value.absent(),
    this.reminderDaysBefore = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportantDatesCompanion.insert({
    required String id,
    required String authorId,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.visibility = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String title,
    required DateTime dateUtc,
    this.reminderDaysBefore = const Value.absent(),
    required DateTime createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorId = Value(authorId),
       updatedAtUtc = Value(updatedAtUtc),
       title = Value(title),
       dateUtc = Value(dateUtc),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<ImportantDate> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? visibility,
    Expression<int>? schemaVersion,
    Expression<String>? title,
    Expression<DateTime>? dateUtc,
    Expression<int>? reminderDaysBefore,
    Expression<DateTime>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (visibility != null) 'visibility': visibility,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (title != null) 'title': title,
      if (dateUtc != null) 'date_utc': dateUtc,
      if (reminderDaysBefore != null)
        'reminder_days_before': reminderDaysBefore,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportantDatesCompanion copyWith({
    Value<String>? id,
    Value<String>? authorId,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? visibility,
    Value<int>? schemaVersion,
    Value<String>? title,
    Value<DateTime>? dateUtc,
    Value<int>? reminderDaysBefore,
    Value<DateTime>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return ImportantDatesCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      visibility: visibility ?? this.visibility,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      title: title ?? this.title,
      dateUtc: dateUtc ?? this.dateUtc,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dateUtc.present) {
      map['date_utc'] = Variable<DateTime>(dateUtc.value);
    }
    if (reminderDaysBefore.present) {
      map['reminder_days_before'] = Variable<int>(reminderDaysBefore.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportantDatesCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('visibility: $visibility, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('title: $title, ')
          ..write('dateUtc: $dateUtc, ')
          ..write('reminderDaysBefore: $reminderDaysBefore, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GratitudeEntriesTable gratitudeEntries = $GratitudeEntriesTable(
    this,
  );
  late final $LoveMapAnswersTable loveMapAnswers = $LoveMapAnswersTable(this);
  late final $BatteryLogsTable batteryLogs = $BatteryLogsTable(this);
  late final $ImportantDatesTable importantDates = $ImportantDatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gratitudeEntries,
    loveMapAnswers,
    batteryLogs,
    importantDates,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$GratitudeEntriesTableCreateCompanionBuilder =
    GratitudeEntriesCompanion Function({
      required String id,
      required String authorId,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      required String body,
      Value<String?> partnerReaction,
      required DateTime createdAtUtc,
      Value<int> rowid,
    });
typedef $$GratitudeEntriesTableUpdateCompanionBuilder =
    GratitudeEntriesCompanion Function({
      Value<String> id,
      Value<String> authorId,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      Value<String> body,
      Value<String?> partnerReaction,
      Value<DateTime> createdAtUtc,
      Value<int> rowid,
    });

class $$GratitudeEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $GratitudeEntriesTable> {
  $$GratitudeEntriesTableFilterComposer({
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

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerReaction => $composableBuilder(
    column: $table.partnerReaction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GratitudeEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $GratitudeEntriesTable> {
  $$GratitudeEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerReaction => $composableBuilder(
    column: $table.partnerReaction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GratitudeEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GratitudeEntriesTable> {
  $$GratitudeEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get partnerReaction => $composableBuilder(
    column: $table.partnerReaction,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$GratitudeEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GratitudeEntriesTable,
          GratitudeEntry,
          $$GratitudeEntriesTableFilterComposer,
          $$GratitudeEntriesTableOrderingComposer,
          $$GratitudeEntriesTableAnnotationComposer,
          $$GratitudeEntriesTableCreateCompanionBuilder,
          $$GratitudeEntriesTableUpdateCompanionBuilder,
          (
            GratitudeEntry,
            BaseReferences<
              _$AppDatabase,
              $GratitudeEntriesTable,
              GratitudeEntry
            >,
          ),
          GratitudeEntry,
          PrefetchHooks Function()
        > {
  $$GratitudeEntriesTableTableManager(
    _$AppDatabase db,
    $GratitudeEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GratitudeEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GratitudeEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GratitudeEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> partnerReaction = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GratitudeEntriesCompanion(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                body: body,
                partnerReaction: partnerReaction,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String authorId,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String body,
                Value<String?> partnerReaction = const Value.absent(),
                required DateTime createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => GratitudeEntriesCompanion.insert(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                body: body,
                partnerReaction: partnerReaction,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GratitudeEntriesTable, GratitudeEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GratitudeEntriesTable,
                    GratitudeEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GratitudeEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GratitudeEntriesTable,
      GratitudeEntry,
      $$GratitudeEntriesTableFilterComposer,
      $$GratitudeEntriesTableOrderingComposer,
      $$GratitudeEntriesTableAnnotationComposer,
      $$GratitudeEntriesTableCreateCompanionBuilder,
      $$GratitudeEntriesTableUpdateCompanionBuilder,
      (
        GratitudeEntry,
        BaseReferences<_$AppDatabase, $GratitudeEntriesTable, GratitudeEntry>,
      ),
      GratitudeEntry,
      PrefetchHooks Function()
    >;
typedef $$LoveMapAnswersTableCreateCompanionBuilder =
    LoveMapAnswersCompanion Function({
      required String id,
      required String authorId,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      required String questionId,
      required String answer,
      required DateTime createdAtUtc,
      Value<int> rowid,
    });
typedef $$LoveMapAnswersTableUpdateCompanionBuilder =
    LoveMapAnswersCompanion Function({
      Value<String> id,
      Value<String> authorId,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      Value<String> questionId,
      Value<String> answer,
      Value<DateTime> createdAtUtc,
      Value<int> rowid,
    });

class $$LoveMapAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $LoveMapAnswersTable> {
  $$LoveMapAnswersTableFilterComposer({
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

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LoveMapAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $LoveMapAnswersTable> {
  $$LoveMapAnswersTableOrderingComposer({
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

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LoveMapAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoveMapAnswersTable> {
  $$LoveMapAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$LoveMapAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoveMapAnswersTable,
          LoveMapAnswer,
          $$LoveMapAnswersTableFilterComposer,
          $$LoveMapAnswersTableOrderingComposer,
          $$LoveMapAnswersTableAnnotationComposer,
          $$LoveMapAnswersTableCreateCompanionBuilder,
          $$LoveMapAnswersTableUpdateCompanionBuilder,
          (
            LoveMapAnswer,
            BaseReferences<_$AppDatabase, $LoveMapAnswersTable, LoveMapAnswer>,
          ),
          LoveMapAnswer,
          PrefetchHooks Function()
        > {
  $$LoveMapAnswersTableTableManager(
    _$AppDatabase db,
    $LoveMapAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoveMapAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoveMapAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoveMapAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoveMapAnswersCompanion(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                questionId: questionId,
                answer: answer,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String authorId,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String questionId,
                required String answer,
                required DateTime createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => LoveMapAnswersCompanion.insert(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                questionId: questionId,
                answer: answer,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoveMapAnswersTable, LoveMapAnswer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LoveMapAnswersTable,
                    LoveMapAnswer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LoveMapAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoveMapAnswersTable,
      LoveMapAnswer,
      $$LoveMapAnswersTableFilterComposer,
      $$LoveMapAnswersTableOrderingComposer,
      $$LoveMapAnswersTableAnnotationComposer,
      $$LoveMapAnswersTableCreateCompanionBuilder,
      $$LoveMapAnswersTableUpdateCompanionBuilder,
      (
        LoveMapAnswer,
        BaseReferences<_$AppDatabase, $LoveMapAnswersTable, LoveMapAnswer>,
      ),
      LoveMapAnswer,
      PrefetchHooks Function()
    >;
typedef $$BatteryLogsTableCreateCompanionBuilder =
    BatteryLogsCompanion Function({
      required String id,
      required String authorId,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      required int level,
      Value<String?> note,
      required DateTime loggedAtUtc,
      Value<int> rowid,
    });
typedef $$BatteryLogsTableUpdateCompanionBuilder =
    BatteryLogsCompanion Function({
      Value<String> id,
      Value<String> authorId,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      Value<int> level,
      Value<String?> note,
      Value<DateTime> loggedAtUtc,
      Value<int> rowid,
    });

class $$BatteryLogsTableFilterComposer
    extends Composer<_$AppDatabase, $BatteryLogsTable> {
  $$BatteryLogsTableFilterComposer({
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

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAtUtc => $composableBuilder(
    column: $table.loggedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BatteryLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $BatteryLogsTable> {
  $$BatteryLogsTableOrderingComposer({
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

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAtUtc => $composableBuilder(
    column: $table.loggedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BatteryLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BatteryLogsTable> {
  $$BatteryLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAtUtc => $composableBuilder(
    column: $table.loggedAtUtc,
    builder: (column) => column,
  );
}

class $$BatteryLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BatteryLogsTable,
          BatteryLog,
          $$BatteryLogsTableFilterComposer,
          $$BatteryLogsTableOrderingComposer,
          $$BatteryLogsTableAnnotationComposer,
          $$BatteryLogsTableCreateCompanionBuilder,
          $$BatteryLogsTableUpdateCompanionBuilder,
          (
            BatteryLog,
            BaseReferences<_$AppDatabase, $BatteryLogsTable, BatteryLog>,
          ),
          BatteryLog,
          PrefetchHooks Function()
        > {
  $$BatteryLogsTableTableManager(_$AppDatabase db, $BatteryLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BatteryLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BatteryLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BatteryLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> loggedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BatteryLogsCompanion(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                level: level,
                note: note,
                loggedAtUtc: loggedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String authorId,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required int level,
                Value<String?> note = const Value.absent(),
                required DateTime loggedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => BatteryLogsCompanion.insert(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                level: level,
                note: note,
                loggedAtUtc: loggedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BatteryLogsTable, BatteryLog>(table),
                  BaseReferences<_$AppDatabase, $BatteryLogsTable, BatteryLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BatteryLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BatteryLogsTable,
      BatteryLog,
      $$BatteryLogsTableFilterComposer,
      $$BatteryLogsTableOrderingComposer,
      $$BatteryLogsTableAnnotationComposer,
      $$BatteryLogsTableCreateCompanionBuilder,
      $$BatteryLogsTableUpdateCompanionBuilder,
      (
        BatteryLog,
        BaseReferences<_$AppDatabase, $BatteryLogsTable, BatteryLog>,
      ),
      BatteryLog,
      PrefetchHooks Function()
    >;
typedef $$ImportantDatesTableCreateCompanionBuilder =
    ImportantDatesCompanion Function({
      required String id,
      required String authorId,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      required String title,
      required DateTime dateUtc,
      Value<int> reminderDaysBefore,
      required DateTime createdAtUtc,
      Value<int> rowid,
    });
typedef $$ImportantDatesTableUpdateCompanionBuilder =
    ImportantDatesCompanion Function({
      Value<String> id,
      Value<String> authorId,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> visibility,
      Value<int> schemaVersion,
      Value<String> title,
      Value<DateTime> dateUtc,
      Value<int> reminderDaysBefore,
      Value<DateTime> createdAtUtc,
      Value<int> rowid,
    });

class $$ImportantDatesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportantDatesTable> {
  $$ImportantDatesTableFilterComposer({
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

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateUtc => $composableBuilder(
    column: $table.dateUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportantDatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportantDatesTable> {
  $$ImportantDatesTableOrderingComposer({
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

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateUtc => $composableBuilder(
    column: $table.dateUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportantDatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportantDatesTable> {
  $$ImportantDatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get dateUtc =>
      $composableBuilder(column: $table.dateUtc, builder: (column) => column);

  GeneratedColumn<int> get reminderDaysBefore => $composableBuilder(
    column: $table.reminderDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$ImportantDatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportantDatesTable,
          ImportantDate,
          $$ImportantDatesTableFilterComposer,
          $$ImportantDatesTableOrderingComposer,
          $$ImportantDatesTableAnnotationComposer,
          $$ImportantDatesTableCreateCompanionBuilder,
          $$ImportantDatesTableUpdateCompanionBuilder,
          (
            ImportantDate,
            BaseReferences<_$AppDatabase, $ImportantDatesTable, ImportantDate>,
          ),
          ImportantDate,
          PrefetchHooks Function()
        > {
  $$ImportantDatesTableTableManager(
    _$AppDatabase db,
    $ImportantDatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportantDatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportantDatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportantDatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> dateUtc = const Value.absent(),
                Value<int> reminderDaysBefore = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportantDatesCompanion(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                title: title,
                dateUtc: dateUtc,
                reminderDaysBefore: reminderDaysBefore,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String authorId,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String title,
                required DateTime dateUtc,
                Value<int> reminderDaysBefore = const Value.absent(),
                required DateTime createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => ImportantDatesCompanion.insert(
                id: id,
                authorId: authorId,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                visibility: visibility,
                schemaVersion: schemaVersion,
                title: title,
                dateUtc: dateUtc,
                reminderDaysBefore: reminderDaysBefore,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportantDatesTable, ImportantDate>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportantDatesTable,
                    ImportantDate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportantDatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportantDatesTable,
      ImportantDate,
      $$ImportantDatesTableFilterComposer,
      $$ImportantDatesTableOrderingComposer,
      $$ImportantDatesTableAnnotationComposer,
      $$ImportantDatesTableCreateCompanionBuilder,
      $$ImportantDatesTableUpdateCompanionBuilder,
      (
        ImportantDate,
        BaseReferences<_$AppDatabase, $ImportantDatesTable, ImportantDate>,
      ),
      ImportantDate,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GratitudeEntriesTableTableManager get gratitudeEntries =>
      $$GratitudeEntriesTableTableManager(_db, _db.gratitudeEntries);
  $$LoveMapAnswersTableTableManager get loveMapAnswers =>
      $$LoveMapAnswersTableTableManager(_db, _db.loveMapAnswers);
  $$BatteryLogsTableTableManager get batteryLogs =>
      $$BatteryLogsTableTableManager(_db, _db.batteryLogs);
  $$ImportantDatesTableTableManager get importantDates =>
      $$ImportantDatesTableTableManager(_db, _db.importantDates);
}
