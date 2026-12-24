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

class $CheckInsTable extends CheckIns with TableInfo<$CheckInsTable, CheckIn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodScoreMeta = const VerificationMeta(
    'moodScore',
  );
  @override
  late final GeneratedColumn<int> moodScore = GeneratedColumn<int>(
    'mood_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _energyScoreMeta = const VerificationMeta(
    'energyScore',
  );
  @override
  late final GeneratedColumn<int> energyScore = GeneratedColumn<int>(
    'energy_score',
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
  static const VerificationMeta _sharedAtUtcMeta = const VerificationMeta(
    'sharedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> sharedAtUtc = GeneratedColumn<DateTime>(
    'shared_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    day,
    moodScore,
    energyScore,
    note,
    sharedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckIn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('mood_score')) {
      context.handle(
        _moodScoreMeta,
        moodScore.isAcceptableOrUnknown(data['mood_score']!, _moodScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_moodScoreMeta);
    }
    if (data.containsKey('energy_score')) {
      context.handle(
        _energyScoreMeta,
        energyScore.isAcceptableOrUnknown(
          data['energy_score']!,
          _energyScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_energyScoreMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('shared_at_utc')) {
      context.handle(
        _sharedAtUtcMeta,
        sharedAtUtc.isAcceptableOrUnknown(
          data['shared_at_utc']!,
          _sharedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckIn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckIn(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      moodScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood_score'],
      )!,
      energyScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_score'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      sharedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shared_at_utc'],
      ),
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class CheckIn extends DataClass implements Insertable<CheckIn> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;

  /// Local calendar day formatted as `yyyy-MM-dd`.
  final String day;
  final int moodScore;
  final int energyScore;
  final String? note;

  /// Mood and note become visible to the partner only after sharing.
  final DateTime? sharedAtUtc;
  const CheckIn({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.day,
    required this.moodScore,
    required this.energyScore,
    this.note,
    this.sharedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['day'] = Variable<String>(day);
    map['mood_score'] = Variable<int>(moodScore);
    map['energy_score'] = Variable<int>(energyScore);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || sharedAtUtc != null) {
      map['shared_at_utc'] = Variable<DateTime>(sharedAtUtc);
    }
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      day: Value(day),
      moodScore: Value(moodScore),
      energyScore: Value(energyScore),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sharedAtUtc: sharedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedAtUtc),
    );
  }

  factory CheckIn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckIn(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      day: serializer.fromJson<String>(json['day']),
      moodScore: serializer.fromJson<int>(json['moodScore']),
      energyScore: serializer.fromJson<int>(json['energyScore']),
      note: serializer.fromJson<String?>(json['note']),
      sharedAtUtc: serializer.fromJson<DateTime?>(json['sharedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'day': serializer.toJson<String>(day),
      'moodScore': serializer.toJson<int>(moodScore),
      'energyScore': serializer.toJson<int>(energyScore),
      'note': serializer.toJson<String?>(note),
      'sharedAtUtc': serializer.toJson<DateTime?>(sharedAtUtc),
    };
  }

  CheckIn copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? day,
    int? moodScore,
    int? energyScore,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> sharedAtUtc = const Value.absent(),
  }) => CheckIn(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    day: day ?? this.day,
    moodScore: moodScore ?? this.moodScore,
    energyScore: energyScore ?? this.energyScore,
    note: note.present ? note.value : this.note,
    sharedAtUtc: sharedAtUtc.present ? sharedAtUtc.value : this.sharedAtUtc,
  );
  CheckIn copyWithCompanion(CheckInsCompanion data) {
    return CheckIn(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      day: data.day.present ? data.day.value : this.day,
      moodScore: data.moodScore.present ? data.moodScore.value : this.moodScore,
      energyScore: data.energyScore.present
          ? data.energyScore.value
          : this.energyScore,
      note: data.note.present ? data.note.value : this.note,
      sharedAtUtc: data.sharedAtUtc.present
          ? data.sharedAtUtc.value
          : this.sharedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckIn(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('day: $day, ')
          ..write('moodScore: $moodScore, ')
          ..write('energyScore: $energyScore, ')
          ..write('note: $note, ')
          ..write('sharedAtUtc: $sharedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    day,
    moodScore,
    energyScore,
    note,
    sharedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckIn &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.day == this.day &&
          other.moodScore == this.moodScore &&
          other.energyScore == this.energyScore &&
          other.note == this.note &&
          other.sharedAtUtc == this.sharedAtUtc);
}

class CheckInsCompanion extends UpdateCompanion<CheckIn> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> day;
  final Value<int> moodScore;
  final Value<int> energyScore;
  final Value<String?> note;
  final Value<DateTime?> sharedAtUtc;
  final Value<int> rowid;
  const CheckInsCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.day = const Value.absent(),
    this.moodScore = const Value.absent(),
    this.energyScore = const Value.absent(),
    this.note = const Value.absent(),
    this.sharedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInsCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String day,
    required int moodScore,
    required int energyScore,
    this.note = const Value.absent(),
    this.sharedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       day = Value(day),
       moodScore = Value(moodScore),
       energyScore = Value(energyScore);
  static Insertable<CheckIn> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? day,
    Expression<int>? moodScore,
    Expression<int>? energyScore,
    Expression<String>? note,
    Expression<DateTime>? sharedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (day != null) 'day': day,
      if (moodScore != null) 'mood_score': moodScore,
      if (energyScore != null) 'energy_score': energyScore,
      if (note != null) 'note': note,
      if (sharedAtUtc != null) 'shared_at_utc': sharedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? day,
    Value<int>? moodScore,
    Value<int>? energyScore,
    Value<String?>? note,
    Value<DateTime?>? sharedAtUtc,
    Value<int>? rowid,
  }) {
    return CheckInsCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      day: day ?? this.day,
      moodScore: moodScore ?? this.moodScore,
      energyScore: energyScore ?? this.energyScore,
      note: note ?? this.note,
      sharedAtUtc: sharedAtUtc ?? this.sharedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (moodScore.present) {
      map['mood_score'] = Variable<int>(moodScore.value);
    }
    if (energyScore.present) {
      map['energy_score'] = Variable<int>(energyScore.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sharedAtUtc.present) {
      map['shared_at_utc'] = Variable<DateTime>(sharedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('day: $day, ')
          ..write('moodScore: $moodScore, ')
          ..write('energyScore: $energyScore, ')
          ..write('note: $note, ')
          ..write('sharedAtUtc: $sharedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NvcDraftsTable extends NvcDrafts
    with TableInfo<$NvcDraftsTable, NvcDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NvcDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _observationMeta = const VerificationMeta(
    'observation',
  );
  @override
  late final GeneratedColumn<String> observation = GeneratedColumn<String>(
    'observation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _feelingMeta = const VerificationMeta(
    'feeling',
  );
  @override
  late final GeneratedColumn<String> feeling = GeneratedColumn<String>(
    'feeling',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _needMeta = const VerificationMeta('need');
  @override
  late final GeneratedColumn<String> need = GeneratedColumn<String>(
    'need',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _requestMeta = const VerificationMeta(
    'request',
  );
  @override
  late final GeneratedColumn<String> request = GeneratedColumn<String>(
    'request',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sentAtUtcMeta = const VerificationMeta(
    'sentAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> sentAtUtc = GeneratedColumn<DateTime>(
    'sent_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    observation,
    feeling,
    need,
    request,
    step,
    sentAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nvc_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<NvcDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('observation')) {
      context.handle(
        _observationMeta,
        observation.isAcceptableOrUnknown(
          data['observation']!,
          _observationMeta,
        ),
      );
    }
    if (data.containsKey('feeling')) {
      context.handle(
        _feelingMeta,
        feeling.isAcceptableOrUnknown(data['feeling']!, _feelingMeta),
      );
    }
    if (data.containsKey('need')) {
      context.handle(
        _needMeta,
        need.isAcceptableOrUnknown(data['need']!, _needMeta),
      );
    }
    if (data.containsKey('request')) {
      context.handle(
        _requestMeta,
        request.isAcceptableOrUnknown(data['request']!, _requestMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('sent_at_utc')) {
      context.handle(
        _sentAtUtcMeta,
        sentAtUtc.isAcceptableOrUnknown(data['sent_at_utc']!, _sentAtUtcMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NvcDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NvcDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      observation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation'],
      )!,
      feeling: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feeling'],
      )!,
      need: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}need'],
      )!,
      request: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      sentAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at_utc'],
      ),
    );
  }

  @override
  $NvcDraftsTable createAlias(String alias) {
    return $NvcDraftsTable(attachedDatabase, alias);
  }
}

class NvcDraft extends DataClass implements Insertable<NvcDraft> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final String observation;
  final String feeling;
  final String need;
  final String request;
  final int step;

  /// Drafts stay private until explicitly sent to the partner.
  final DateTime? sentAtUtc;
  const NvcDraft({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.observation,
    required this.feeling,
    required this.need,
    required this.request,
    required this.step,
    this.sentAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['observation'] = Variable<String>(observation);
    map['feeling'] = Variable<String>(feeling);
    map['need'] = Variable<String>(need);
    map['request'] = Variable<String>(request);
    map['step'] = Variable<int>(step);
    if (!nullToAbsent || sentAtUtc != null) {
      map['sent_at_utc'] = Variable<DateTime>(sentAtUtc);
    }
    return map;
  }

  NvcDraftsCompanion toCompanion(bool nullToAbsent) {
    return NvcDraftsCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      observation: Value(observation),
      feeling: Value(feeling),
      need: Value(need),
      request: Value(request),
      step: Value(step),
      sentAtUtc: sentAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAtUtc),
    );
  }

  factory NvcDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NvcDraft(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      observation: serializer.fromJson<String>(json['observation']),
      feeling: serializer.fromJson<String>(json['feeling']),
      need: serializer.fromJson<String>(json['need']),
      request: serializer.fromJson<String>(json['request']),
      step: serializer.fromJson<int>(json['step']),
      sentAtUtc: serializer.fromJson<DateTime?>(json['sentAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'observation': serializer.toJson<String>(observation),
      'feeling': serializer.toJson<String>(feeling),
      'need': serializer.toJson<String>(need),
      'request': serializer.toJson<String>(request),
      'step': serializer.toJson<int>(step),
      'sentAtUtc': serializer.toJson<DateTime?>(sentAtUtc),
    };
  }

  NvcDraft copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? observation,
    String? feeling,
    String? need,
    String? request,
    int? step,
    Value<DateTime?> sentAtUtc = const Value.absent(),
  }) => NvcDraft(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    observation: observation ?? this.observation,
    feeling: feeling ?? this.feeling,
    need: need ?? this.need,
    request: request ?? this.request,
    step: step ?? this.step,
    sentAtUtc: sentAtUtc.present ? sentAtUtc.value : this.sentAtUtc,
  );
  NvcDraft copyWithCompanion(NvcDraftsCompanion data) {
    return NvcDraft(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      observation: data.observation.present
          ? data.observation.value
          : this.observation,
      feeling: data.feeling.present ? data.feeling.value : this.feeling,
      need: data.need.present ? data.need.value : this.need,
      request: data.request.present ? data.request.value : this.request,
      step: data.step.present ? data.step.value : this.step,
      sentAtUtc: data.sentAtUtc.present ? data.sentAtUtc.value : this.sentAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NvcDraft(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('observation: $observation, ')
          ..write('feeling: $feeling, ')
          ..write('need: $need, ')
          ..write('request: $request, ')
          ..write('step: $step, ')
          ..write('sentAtUtc: $sentAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    observation,
    feeling,
    need,
    request,
    step,
    sentAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NvcDraft &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.observation == this.observation &&
          other.feeling == this.feeling &&
          other.need == this.need &&
          other.request == this.request &&
          other.step == this.step &&
          other.sentAtUtc == this.sentAtUtc);
}

class NvcDraftsCompanion extends UpdateCompanion<NvcDraft> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> observation;
  final Value<String> feeling;
  final Value<String> need;
  final Value<String> request;
  final Value<int> step;
  final Value<DateTime?> sentAtUtc;
  final Value<int> rowid;
  const NvcDraftsCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.observation = const Value.absent(),
    this.feeling = const Value.absent(),
    this.need = const Value.absent(),
    this.request = const Value.absent(),
    this.step = const Value.absent(),
    this.sentAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NvcDraftsCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.observation = const Value.absent(),
    this.feeling = const Value.absent(),
    this.need = const Value.absent(),
    this.request = const Value.absent(),
    this.step = const Value.absent(),
    this.sentAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId);
  static Insertable<NvcDraft> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? observation,
    Expression<String>? feeling,
    Expression<String>? need,
    Expression<String>? request,
    Expression<int>? step,
    Expression<DateTime>? sentAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (observation != null) 'observation': observation,
      if (feeling != null) 'feeling': feeling,
      if (need != null) 'need': need,
      if (request != null) 'request': request,
      if (step != null) 'step': step,
      if (sentAtUtc != null) 'sent_at_utc': sentAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NvcDraftsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? observation,
    Value<String>? feeling,
    Value<String>? need,
    Value<String>? request,
    Value<int>? step,
    Value<DateTime?>? sentAtUtc,
    Value<int>? rowid,
  }) {
    return NvcDraftsCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      observation: observation ?? this.observation,
      feeling: feeling ?? this.feeling,
      need: need ?? this.need,
      request: request ?? this.request,
      step: step ?? this.step,
      sentAtUtc: sentAtUtc ?? this.sentAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (observation.present) {
      map['observation'] = Variable<String>(observation.value);
    }
    if (feeling.present) {
      map['feeling'] = Variable<String>(feeling.value);
    }
    if (need.present) {
      map['need'] = Variable<String>(need.value);
    }
    if (request.present) {
      map['request'] = Variable<String>(request.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (sentAtUtc.present) {
      map['sent_at_utc'] = Variable<DateTime>(sentAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NvcDraftsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('observation: $observation, ')
          ..write('feeling: $feeling, ')
          ..write('need: $need, ')
          ..write('request: $request, ')
          ..write('step: $step, ')
          ..write('sentAtUtc: $sentAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DateIdeasTable extends DateIdeas
    with TableInfo<$DateIdeasTable, DateIdea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DateIdeasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _costTierMeta = const VerificationMeta(
    'costTier',
  );
  @override
  late final GeneratedColumn<int> costTier = GeneratedColumn<int>(
    'cost_tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    title,
    category,
    costTier,
    durationMin,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'date_ideas';
  @override
  VerificationContext validateIntegrity(
    Insertable<DateIdea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('cost_tier')) {
      context.handle(
        _costTierMeta,
        costTier.isAcceptableOrUnknown(data['cost_tier']!, _costTierMeta),
      );
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DateIdea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DateIdea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      costTier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_tier'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $DateIdeasTable createAlias(String alias) {
    return $DateIdeasTable(attachedDatabase, alias);
  }
}

class DateIdea extends DataClass implements Insertable<DateIdea> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final String title;
  final String category;
  final int costTier;
  final int durationMin;

  /// Built-in ideas are not synchronised; only custom ideas are shared.
  final bool isCustom;
  const DateIdea({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.title,
    required this.category,
    required this.costTier,
    required this.durationMin,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['cost_tier'] = Variable<int>(costTier);
    map['duration_min'] = Variable<int>(durationMin);
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  DateIdeasCompanion toCompanion(bool nullToAbsent) {
    return DateIdeasCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      title: Value(title),
      category: Value(category),
      costTier: Value(costTier),
      durationMin: Value(durationMin),
      isCustom: Value(isCustom),
    );
  }

  factory DateIdea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DateIdea(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      costTier: serializer.fromJson<int>(json['costTier']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'costTier': serializer.toJson<int>(costTier),
      'durationMin': serializer.toJson<int>(durationMin),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  DateIdea copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? title,
    String? category,
    int? costTier,
    int? durationMin,
    bool? isCustom,
  }) => DateIdea(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    title: title ?? this.title,
    category: category ?? this.category,
    costTier: costTier ?? this.costTier,
    durationMin: durationMin ?? this.durationMin,
    isCustom: isCustom ?? this.isCustom,
  );
  DateIdea copyWithCompanion(DateIdeasCompanion data) {
    return DateIdea(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      costTier: data.costTier.present ? data.costTier.value : this.costTier,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DateIdea(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('costTier: $costTier, ')
          ..write('durationMin: $durationMin, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    title,
    category,
    costTier,
    durationMin,
    isCustom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DateIdea &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.title == this.title &&
          other.category == this.category &&
          other.costTier == this.costTier &&
          other.durationMin == this.durationMin &&
          other.isCustom == this.isCustom);
}

class DateIdeasCompanion extends UpdateCompanion<DateIdea> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> title;
  final Value<String> category;
  final Value<int> costTier;
  final Value<int> durationMin;
  final Value<bool> isCustom;
  final Value<int> rowid;
  const DateIdeasCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.costTier = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DateIdeasCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String title,
    required String category,
    this.costTier = const Value.absent(),
    required int durationMin,
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       title = Value(title),
       category = Value(category),
       durationMin = Value(durationMin);
  static Insertable<DateIdea> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? title,
    Expression<String>? category,
    Expression<int>? costTier,
    Expression<int>? durationMin,
    Expression<bool>? isCustom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (costTier != null) 'cost_tier': costTier,
      if (durationMin != null) 'duration_min': durationMin,
      if (isCustom != null) 'is_custom': isCustom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DateIdeasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? title,
    Value<String>? category,
    Value<int>? costTier,
    Value<int>? durationMin,
    Value<bool>? isCustom,
    Value<int>? rowid,
  }) {
    return DateIdeasCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      title: title ?? this.title,
      category: category ?? this.category,
      costTier: costTier ?? this.costTier,
      durationMin: durationMin ?? this.durationMin,
      isCustom: isCustom ?? this.isCustom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (costTier.present) {
      map['cost_tier'] = Variable<int>(costTier.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DateIdeasCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('costTier: $costTier, ')
          ..write('durationMin: $durationMin, ')
          ..write('isCustom: $isCustom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DateSwipesTable extends DateSwipes
    with TableInfo<$DateSwipesTable, DateSwipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DateSwipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _ideaIdMeta = const VerificationMeta('ideaId');
  @override
  late final GeneratedColumn<String> ideaId = GeneratedColumn<String>(
    'idea_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verdictMeta = const VerificationMeta(
    'verdict',
  );
  @override
  late final GeneratedColumn<String> verdict = GeneratedColumn<String>(
    'verdict',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    ideaId,
    verdict,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'date_swipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DateSwipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('idea_id')) {
      context.handle(
        _ideaIdMeta,
        ideaId.isAcceptableOrUnknown(data['idea_id']!, _ideaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ideaIdMeta);
    }
    if (data.containsKey('verdict')) {
      context.handle(
        _verdictMeta,
        verdict.isAcceptableOrUnknown(data['verdict']!, _verdictMeta),
      );
    } else if (isInserting) {
      context.missing(_verdictMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DateSwipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DateSwipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      ideaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idea_id'],
      )!,
      verdict: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verdict'],
      )!,
    );
  }

  @override
  $DateSwipesTable createAlias(String alias) {
    return $DateSwipesTable(attachedDatabase, alias);
  }
}

class DateSwipe extends DataClass implements Insertable<DateSwipe> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final String ideaId;
  final String verdict;
  const DateSwipe({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.ideaId,
    required this.verdict,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['idea_id'] = Variable<String>(ideaId);
    map['verdict'] = Variable<String>(verdict);
    return map;
  }

  DateSwipesCompanion toCompanion(bool nullToAbsent) {
    return DateSwipesCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      ideaId: Value(ideaId),
      verdict: Value(verdict),
    );
  }

  factory DateSwipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DateSwipe(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      ideaId: serializer.fromJson<String>(json['ideaId']),
      verdict: serializer.fromJson<String>(json['verdict']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'ideaId': serializer.toJson<String>(ideaId),
      'verdict': serializer.toJson<String>(verdict),
    };
  }

  DateSwipe copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? ideaId,
    String? verdict,
  }) => DateSwipe(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    ideaId: ideaId ?? this.ideaId,
    verdict: verdict ?? this.verdict,
  );
  DateSwipe copyWithCompanion(DateSwipesCompanion data) {
    return DateSwipe(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      ideaId: data.ideaId.present ? data.ideaId.value : this.ideaId,
      verdict: data.verdict.present ? data.verdict.value : this.verdict,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DateSwipe(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('ideaId: $ideaId, ')
          ..write('verdict: $verdict')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    ideaId,
    verdict,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DateSwipe &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.ideaId == this.ideaId &&
          other.verdict == this.verdict);
}

class DateSwipesCompanion extends UpdateCompanion<DateSwipe> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> ideaId;
  final Value<String> verdict;
  final Value<int> rowid;
  const DateSwipesCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.ideaId = const Value.absent(),
    this.verdict = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DateSwipesCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String ideaId,
    required String verdict,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       ideaId = Value(ideaId),
       verdict = Value(verdict);
  static Insertable<DateSwipe> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? ideaId,
    Expression<String>? verdict,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (ideaId != null) 'idea_id': ideaId,
      if (verdict != null) 'verdict': verdict,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DateSwipesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? ideaId,
    Value<String>? verdict,
    Value<int>? rowid,
  }) {
    return DateSwipesCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      ideaId: ideaId ?? this.ideaId,
      verdict: verdict ?? this.verdict,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (ideaId.present) {
      map['idea_id'] = Variable<String>(ideaId.value);
    }
    if (verdict.present) {
      map['verdict'] = Variable<String>(verdict.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DateSwipesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('ideaId: $ideaId, ')
          ..write('verdict: $verdict, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DateMatchesTable extends DateMatches
    with TableInfo<$DateMatchesTable, DateMatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DateMatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _ideaIdMeta = const VerificationMeta('ideaId');
  @override
  late final GeneratedColumn<String> ideaId = GeneratedColumn<String>(
    'idea_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedAtUtcMeta = const VerificationMeta(
    'matchedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> matchedAtUtc = GeneratedColumn<DateTime>(
    'matched_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    ideaId,
    matchedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'date_matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<DateMatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('idea_id')) {
      context.handle(
        _ideaIdMeta,
        ideaId.isAcceptableOrUnknown(data['idea_id']!, _ideaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ideaIdMeta);
    }
    if (data.containsKey('matched_at_utc')) {
      context.handle(
        _matchedAtUtcMeta,
        matchedAtUtc.isAcceptableOrUnknown(
          data['matched_at_utc']!,
          _matchedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DateMatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DateMatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      ideaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idea_id'],
      )!,
      matchedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}matched_at_utc'],
      )!,
    );
  }

  @override
  $DateMatchesTable createAlias(String alias) {
    return $DateMatchesTable(attachedDatabase, alias);
  }
}

class DateMatch extends DataClass implements Insertable<DateMatch> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final String ideaId;
  final DateTime matchedAtUtc;
  const DateMatch({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.ideaId,
    required this.matchedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['idea_id'] = Variable<String>(ideaId);
    map['matched_at_utc'] = Variable<DateTime>(matchedAtUtc);
    return map;
  }

  DateMatchesCompanion toCompanion(bool nullToAbsent) {
    return DateMatchesCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      ideaId: Value(ideaId),
      matchedAtUtc: Value(matchedAtUtc),
    );
  }

  factory DateMatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DateMatch(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      ideaId: serializer.fromJson<String>(json['ideaId']),
      matchedAtUtc: serializer.fromJson<DateTime>(json['matchedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'ideaId': serializer.toJson<String>(ideaId),
      'matchedAtUtc': serializer.toJson<DateTime>(matchedAtUtc),
    };
  }

  DateMatch copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? ideaId,
    DateTime? matchedAtUtc,
  }) => DateMatch(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    ideaId: ideaId ?? this.ideaId,
    matchedAtUtc: matchedAtUtc ?? this.matchedAtUtc,
  );
  DateMatch copyWithCompanion(DateMatchesCompanion data) {
    return DateMatch(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      ideaId: data.ideaId.present ? data.ideaId.value : this.ideaId,
      matchedAtUtc: data.matchedAtUtc.present
          ? data.matchedAtUtc.value
          : this.matchedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DateMatch(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('ideaId: $ideaId, ')
          ..write('matchedAtUtc: $matchedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    ideaId,
    matchedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DateMatch &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.ideaId == this.ideaId &&
          other.matchedAtUtc == this.matchedAtUtc);
}

class DateMatchesCompanion extends UpdateCompanion<DateMatch> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> ideaId;
  final Value<DateTime> matchedAtUtc;
  final Value<int> rowid;
  const DateMatchesCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.ideaId = const Value.absent(),
    this.matchedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DateMatchesCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String ideaId,
    required DateTime matchedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       ideaId = Value(ideaId),
       matchedAtUtc = Value(matchedAtUtc);
  static Insertable<DateMatch> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? ideaId,
    Expression<DateTime>? matchedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (ideaId != null) 'idea_id': ideaId,
      if (matchedAtUtc != null) 'matched_at_utc': matchedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DateMatchesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? ideaId,
    Value<DateTime>? matchedAtUtc,
    Value<int>? rowid,
  }) {
    return DateMatchesCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      ideaId: ideaId ?? this.ideaId,
      matchedAtUtc: matchedAtUtc ?? this.matchedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (ideaId.present) {
      map['idea_id'] = Variable<String>(ideaId.value);
    }
    if (matchedAtUtc.present) {
      map['matched_at_utc'] = Variable<DateTime>(matchedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DateMatchesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('ideaId: $ideaId, ')
          ..write('matchedAtUtc: $matchedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SosSessionsTable extends SosSessions
    with TableInfo<$SosSessionsTable, SosSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SosSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _startedAtUtcMeta = const VerificationMeta(
    'startedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> startedAtUtc = GeneratedColumn<DateTime>(
    'started_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtUtcMeta = const VerificationMeta(
    'endsAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> endsAtUtc = GeneratedColumn<DateTime>(
    'ends_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtUtcMeta = const VerificationMeta(
    'completedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> completedAtUtc =
      GeneratedColumn<DateTime>(
        'completed_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    startedAtUtc,
    endsAtUtc,
    completedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sos_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SosSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('started_at_utc')) {
      context.handle(
        _startedAtUtcMeta,
        startedAtUtc.isAcceptableOrUnknown(
          data['started_at_utc']!,
          _startedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('ends_at_utc')) {
      context.handle(
        _endsAtUtcMeta,
        endsAtUtc.isAcceptableOrUnknown(data['ends_at_utc']!, _endsAtUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_endsAtUtcMeta);
    }
    if (data.containsKey('completed_at_utc')) {
      context.handle(
        _completedAtUtcMeta,
        completedAtUtc.isAcceptableOrUnknown(
          data['completed_at_utc']!,
          _completedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SosSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SosSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      startedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at_utc'],
      ),
      endsAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at_utc'],
      )!,
      completedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at_utc'],
      ),
    );
  }

  @override
  $SosSessionsTable createAlias(String alias) {
    return $SosSessionsTable(attachedDatabase, alias);
  }
}

class SosSession extends DataClass implements Insertable<SosSession> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final DateTime? startedAtUtc;

  /// Timer source of truth: survives backgrounding without relying on ticks.
  final DateTime endsAtUtc;
  final DateTime? completedAtUtc;
  const SosSession({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    this.startedAtUtc,
    required this.endsAtUtc,
    this.completedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    if (!nullToAbsent || startedAtUtc != null) {
      map['started_at_utc'] = Variable<DateTime>(startedAtUtc);
    }
    map['ends_at_utc'] = Variable<DateTime>(endsAtUtc);
    if (!nullToAbsent || completedAtUtc != null) {
      map['completed_at_utc'] = Variable<DateTime>(completedAtUtc);
    }
    return map;
  }

  SosSessionsCompanion toCompanion(bool nullToAbsent) {
    return SosSessionsCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      startedAtUtc: startedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAtUtc),
      endsAtUtc: Value(endsAtUtc),
      completedAtUtc: completedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtUtc),
    );
  }

  factory SosSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SosSession(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      startedAtUtc: serializer.fromJson<DateTime?>(json['startedAtUtc']),
      endsAtUtc: serializer.fromJson<DateTime>(json['endsAtUtc']),
      completedAtUtc: serializer.fromJson<DateTime?>(json['completedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'startedAtUtc': serializer.toJson<DateTime?>(startedAtUtc),
      'endsAtUtc': serializer.toJson<DateTime>(endsAtUtc),
      'completedAtUtc': serializer.toJson<DateTime?>(completedAtUtc),
    };
  }

  SosSession copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    Value<DateTime?> startedAtUtc = const Value.absent(),
    DateTime? endsAtUtc,
    Value<DateTime?> completedAtUtc = const Value.absent(),
  }) => SosSession(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    startedAtUtc: startedAtUtc.present ? startedAtUtc.value : this.startedAtUtc,
    endsAtUtc: endsAtUtc ?? this.endsAtUtc,
    completedAtUtc: completedAtUtc.present
        ? completedAtUtc.value
        : this.completedAtUtc,
  );
  SosSession copyWithCompanion(SosSessionsCompanion data) {
    return SosSession(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      startedAtUtc: data.startedAtUtc.present
          ? data.startedAtUtc.value
          : this.startedAtUtc,
      endsAtUtc: data.endsAtUtc.present ? data.endsAtUtc.value : this.endsAtUtc,
      completedAtUtc: data.completedAtUtc.present
          ? data.completedAtUtc.value
          : this.completedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SosSession(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('startedAtUtc: $startedAtUtc, ')
          ..write('endsAtUtc: $endsAtUtc, ')
          ..write('completedAtUtc: $completedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    startedAtUtc,
    endsAtUtc,
    completedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SosSession &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.startedAtUtc == this.startedAtUtc &&
          other.endsAtUtc == this.endsAtUtc &&
          other.completedAtUtc == this.completedAtUtc);
}

class SosSessionsCompanion extends UpdateCompanion<SosSession> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<DateTime?> startedAtUtc;
  final Value<DateTime> endsAtUtc;
  final Value<DateTime?> completedAtUtc;
  final Value<int> rowid;
  const SosSessionsCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.startedAtUtc = const Value.absent(),
    this.endsAtUtc = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SosSessionsCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.startedAtUtc = const Value.absent(),
    required DateTime endsAtUtc,
    this.completedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       endsAtUtc = Value(endsAtUtc);
  static Insertable<SosSession> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<DateTime>? startedAtUtc,
    Expression<DateTime>? endsAtUtc,
    Expression<DateTime>? completedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (startedAtUtc != null) 'started_at_utc': startedAtUtc,
      if (endsAtUtc != null) 'ends_at_utc': endsAtUtc,
      if (completedAtUtc != null) 'completed_at_utc': completedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SosSessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<DateTime?>? startedAtUtc,
    Value<DateTime>? endsAtUtc,
    Value<DateTime?>? completedAtUtc,
    Value<int>? rowid,
  }) {
    return SosSessionsCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      startedAtUtc: startedAtUtc ?? this.startedAtUtc,
      endsAtUtc: endsAtUtc ?? this.endsAtUtc,
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (startedAtUtc.present) {
      map['started_at_utc'] = Variable<DateTime>(startedAtUtc.value);
    }
    if (endsAtUtc.present) {
      map['ends_at_utc'] = Variable<DateTime>(endsAtUtc.value);
    }
    if (completedAtUtc.present) {
      map['completed_at_utc'] = Variable<DateTime>(completedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SosSessionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('startedAtUtc: $startedAtUtc, ')
          ..write('endsAtUtc: $endsAtUtc, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ToolEntriesTable extends ToolEntries
    with TableInfo<$ToolEntriesTable, ToolEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ToolEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _authorDeviceIdMeta = const VerificationMeta(
    'authorDeviceId',
  );
  @override
  late final GeneratedColumn<String> authorDeviceId = GeneratedColumn<String>(
    'author_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _toolIdMeta = const VerificationMeta('toolId');
  @override
  late final GeneratedColumn<String> toolId = GeneratedColumn<String>(
    'tool_id',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    toolId,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tool_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ToolEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('author_device_id')) {
      context.handle(
        _authorDeviceIdMeta,
        authorDeviceId.isAcceptableOrUnknown(
          data['author_device_id']!,
          _authorDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorDeviceIdMeta);
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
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
    if (data.containsKey('tool_id')) {
      context.handle(
        _toolIdMeta,
        toolId.isAcceptableOrUnknown(data['tool_id']!, _toolIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toolIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ToolEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ToolEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      authorDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_device_id'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      toolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ToolEntriesTable createAlias(String alias) {
    return $ToolEntriesTable(attachedDatabase, alias);
  }
}

class ToolEntry extends DataClass implements Insertable<ToolEntry> {
  final String id;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String authorDeviceId;
  final bool isPrivate;
  final int schemaVersion;
  final String toolId;
  final String payload;
  const ToolEntry({
    required this.id,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.authorDeviceId,
    required this.isPrivate,
    required this.schemaVersion,
    required this.toolId,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['author_device_id'] = Variable<String>(authorDeviceId);
    map['is_private'] = Variable<bool>(isPrivate);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['tool_id'] = Variable<String>(toolId);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ToolEntriesCompanion toCompanion(bool nullToAbsent) {
    return ToolEntriesCompanion(
      id: Value(id),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      authorDeviceId: Value(authorDeviceId),
      isPrivate: Value(isPrivate),
      schemaVersion: Value(schemaVersion),
      toolId: Value(toolId),
      payload: Value(payload),
    );
  }

  factory ToolEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ToolEntry(
      id: serializer.fromJson<String>(json['id']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      authorDeviceId: serializer.fromJson<String>(json['authorDeviceId']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      toolId: serializer.fromJson<String>(json['toolId']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'authorDeviceId': serializer.toJson<String>(authorDeviceId),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'toolId': serializer.toJson<String>(toolId),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ToolEntry copyWith({
    String? id,
    DateTime? createdAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? authorDeviceId,
    bool? isPrivate,
    int? schemaVersion,
    String? toolId,
    String? payload,
  }) => ToolEntry(
    id: id ?? this.id,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    authorDeviceId: authorDeviceId ?? this.authorDeviceId,
    isPrivate: isPrivate ?? this.isPrivate,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    toolId: toolId ?? this.toolId,
    payload: payload ?? this.payload,
  );
  ToolEntry copyWithCompanion(ToolEntriesCompanion data) {
    return ToolEntry(
      id: data.id.present ? data.id.value : this.id,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      authorDeviceId: data.authorDeviceId.present
          ? data.authorDeviceId.value
          : this.authorDeviceId,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      toolId: data.toolId.present ? data.toolId.value : this.toolId,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ToolEntry(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('toolId: $toolId, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    authorDeviceId,
    isPrivate,
    schemaVersion,
    toolId,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ToolEntry &&
          other.id == this.id &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.authorDeviceId == this.authorDeviceId &&
          other.isPrivate == this.isPrivate &&
          other.schemaVersion == this.schemaVersion &&
          other.toolId == this.toolId &&
          other.payload == this.payload);
}

class ToolEntriesCompanion extends UpdateCompanion<ToolEntry> {
  final Value<String> id;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> authorDeviceId;
  final Value<bool> isPrivate;
  final Value<int> schemaVersion;
  final Value<String> toolId;
  final Value<String> payload;
  final Value<int> rowid;
  const ToolEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.authorDeviceId = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.toolId = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ToolEntriesCompanion.insert({
    required String id,
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String authorDeviceId,
    this.isPrivate = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required String toolId,
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       authorDeviceId = Value(authorDeviceId),
       toolId = Value(toolId);
  static Insertable<ToolEntry> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? authorDeviceId,
    Expression<bool>? isPrivate,
    Expression<int>? schemaVersion,
    Expression<String>? toolId,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (authorDeviceId != null) 'author_device_id': authorDeviceId,
      if (isPrivate != null) 'is_private': isPrivate,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (toolId != null) 'tool_id': toolId,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ToolEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? authorDeviceId,
    Value<bool>? isPrivate,
    Value<int>? schemaVersion,
    Value<String>? toolId,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ToolEntriesCompanion(
      id: id ?? this.id,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      authorDeviceId: authorDeviceId ?? this.authorDeviceId,
      isPrivate: isPrivate ?? this.isPrivate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      toolId: toolId ?? this.toolId,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (authorDeviceId.present) {
      map['author_device_id'] = Variable<String>(authorDeviceId.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (toolId.present) {
      map['tool_id'] = Variable<String>(toolId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ToolEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('authorDeviceId: $authorDeviceId, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('toolId: $toolId, ')
          ..write('payload: $payload, ')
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
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $NvcDraftsTable nvcDrafts = $NvcDraftsTable(this);
  late final $DateIdeasTable dateIdeas = $DateIdeasTable(this);
  late final $DateSwipesTable dateSwipes = $DateSwipesTable(this);
  late final $DateMatchesTable dateMatches = $DateMatchesTable(this);
  late final $SosSessionsTable sosSessions = $SosSessionsTable(this);
  late final $ToolEntriesTable toolEntries = $ToolEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    gratitudeEntries,
    loveMapAnswers,
    batteryLogs,
    importantDates,
    checkIns,
    nvcDrafts,
    dateIdeas,
    dateSwipes,
    dateMatches,
    sosSessions,
    toolEntries,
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
typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  required String id,
  required DateTime createdAtUtc,
  required DateTime updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  required String authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  required String day,
  required int moodScore,
  required int energyScore,
  Value<String?> note,
  Value<DateTime?> sharedAtUtc,
  Value<int> rowid,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAtUtc,
  Value<DateTime> updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  Value<String> authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  Value<String> day,
  Value<int> moodScore,
  Value<int> energyScore,
  Value<String?> note,
  Value<DateTime?> sharedAtUtc,
  Value<int> rowid,
});

class $$CheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moodScore => $composableBuilder(
    column: $table.moodScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energyScore => $composableBuilder(
    column: $table.energyScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sharedAtUtc => $composableBuilder(
    column: $table.sharedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moodScore => $composableBuilder(
    column: $table.moodScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energyScore => $composableBuilder(
    column: $table.energyScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sharedAtUtc => $composableBuilder(
    column: $table.sharedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get moodScore =>
      $composableBuilder(column: $table.moodScore, builder: (column) => column);

  GeneratedColumn<int> get energyScore => $composableBuilder(
    column: $table.energyScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get sharedAtUtc => $composableBuilder(
    column: $table.sharedAtUtc,
    builder: (column) => column,
  );
}

class $$CheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInsTable,
          CheckIn,
          $$CheckInsTableFilterComposer,
          $$CheckInsTableOrderingComposer,
          $$CheckInsTableAnnotationComposer,
          $$CheckInsTableCreateCompanionBuilder,
          $$CheckInsTableUpdateCompanionBuilder,
          (CheckIn, BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn>),
          CheckIn,
          PrefetchHooks Function()
        > {
  $$CheckInsTableTableManager(_$AppDatabase db, $CheckInsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> moodScore = const Value.absent(),
                Value<int> energyScore = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> sharedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                day: day,
                moodScore: moodScore,
                energyScore: energyScore,
                note: note,
                sharedAtUtc: sharedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String day,
                required int moodScore,
                required int energyScore,
                Value<String?> note = const Value.absent(),
                Value<DateTime?> sharedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                day: day,
                moodScore: moodScore,
                energyScore: energyScore,
                note: note,
                sharedAtUtc: sharedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInsTable, CheckIn>(table),
                  BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn>(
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

typedef $$CheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInsTable,
      CheckIn,
      $$CheckInsTableFilterComposer,
      $$CheckInsTableOrderingComposer,
      $$CheckInsTableAnnotationComposer,
      $$CheckInsTableCreateCompanionBuilder,
      $$CheckInsTableUpdateCompanionBuilder,
      (CheckIn, BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn>),
      CheckIn,
      PrefetchHooks Function()
    >;
typedef $$NvcDraftsTableCreateCompanionBuilder = NvcDraftsCompanion Function({
  required String id,
  required DateTime createdAtUtc,
  required DateTime updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  required String authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  Value<String> observation,
  Value<String> feeling,
  Value<String> need,
  Value<String> request,
  Value<int> step,
  Value<DateTime?> sentAtUtc,
  Value<int> rowid,
});
typedef $$NvcDraftsTableUpdateCompanionBuilder = NvcDraftsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAtUtc,
  Value<DateTime> updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  Value<String> authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  Value<String> observation,
  Value<String> feeling,
  Value<String> need,
  Value<String> request,
  Value<int> step,
  Value<DateTime?> sentAtUtc,
  Value<int> rowid,
});

class $$NvcDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $NvcDraftsTable> {
  $$NvcDraftsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observation => $composableBuilder(
    column: $table.observation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeling => $composableBuilder(
    column: $table.feeling,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get need => $composableBuilder(
    column: $table.need,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get request => $composableBuilder(
    column: $table.request,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAtUtc => $composableBuilder(
    column: $table.sentAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NvcDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $NvcDraftsTable> {
  $$NvcDraftsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observation => $composableBuilder(
    column: $table.observation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeling => $composableBuilder(
    column: $table.feeling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get need => $composableBuilder(
    column: $table.need,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get request => $composableBuilder(
    column: $table.request,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAtUtc => $composableBuilder(
    column: $table.sentAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NvcDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NvcDraftsTable> {
  $$NvcDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observation => $composableBuilder(
    column: $table.observation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feeling =>
      $composableBuilder(column: $table.feeling, builder: (column) => column);

  GeneratedColumn<String> get need =>
      $composableBuilder(column: $table.need, builder: (column) => column);

  GeneratedColumn<String> get request =>
      $composableBuilder(column: $table.request, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAtUtc =>
      $composableBuilder(column: $table.sentAtUtc, builder: (column) => column);
}

class $$NvcDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NvcDraftsTable,
          NvcDraft,
          $$NvcDraftsTableFilterComposer,
          $$NvcDraftsTableOrderingComposer,
          $$NvcDraftsTableAnnotationComposer,
          $$NvcDraftsTableCreateCompanionBuilder,
          $$NvcDraftsTableUpdateCompanionBuilder,
          (NvcDraft, BaseReferences<_$AppDatabase, $NvcDraftsTable, NvcDraft>),
          NvcDraft,
          PrefetchHooks Function()
        > {
  $$NvcDraftsTableTableManager(_$AppDatabase db, $NvcDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NvcDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NvcDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NvcDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> observation = const Value.absent(),
                Value<String> feeling = const Value.absent(),
                Value<String> need = const Value.absent(),
                Value<String> request = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<DateTime?> sentAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NvcDraftsCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                observation: observation,
                feeling: feeling,
                need: need,
                request: request,
                step: step,
                sentAtUtc: sentAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> observation = const Value.absent(),
                Value<String> feeling = const Value.absent(),
                Value<String> need = const Value.absent(),
                Value<String> request = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<DateTime?> sentAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NvcDraftsCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                observation: observation,
                feeling: feeling,
                need: need,
                request: request,
                step: step,
                sentAtUtc: sentAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NvcDraftsTable, NvcDraft>(table),
                  BaseReferences<_$AppDatabase, $NvcDraftsTable, NvcDraft>(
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

typedef $$NvcDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NvcDraftsTable,
      NvcDraft,
      $$NvcDraftsTableFilterComposer,
      $$NvcDraftsTableOrderingComposer,
      $$NvcDraftsTableAnnotationComposer,
      $$NvcDraftsTableCreateCompanionBuilder,
      $$NvcDraftsTableUpdateCompanionBuilder,
      (NvcDraft, BaseReferences<_$AppDatabase, $NvcDraftsTable, NvcDraft>),
      NvcDraft,
      PrefetchHooks Function()
    >;
typedef $$DateIdeasTableCreateCompanionBuilder = DateIdeasCompanion Function({
  required String id,
  required DateTime createdAtUtc,
  required DateTime updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  required String authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  required String title,
  required String category,
  Value<int> costTier,
  required int durationMin,
  Value<bool> isCustom,
  Value<int> rowid,
});
typedef $$DateIdeasTableUpdateCompanionBuilder = DateIdeasCompanion Function({
  Value<String> id,
  Value<DateTime> createdAtUtc,
  Value<DateTime> updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  Value<String> authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  Value<String> title,
  Value<String> category,
  Value<int> costTier,
  Value<int> durationMin,
  Value<bool> isCustom,
  Value<int> rowid,
});

class $$DateIdeasTableFilterComposer
    extends Composer<_$AppDatabase, $DateIdeasTable> {
  $$DateIdeasTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costTier => $composableBuilder(
    column: $table.costTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DateIdeasTableOrderingComposer
    extends Composer<_$AppDatabase, $DateIdeasTable> {
  $$DateIdeasTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costTier => $composableBuilder(
    column: $table.costTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DateIdeasTableAnnotationComposer
    extends Composer<_$AppDatabase, $DateIdeasTable> {
  $$DateIdeasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get costTier =>
      $composableBuilder(column: $table.costTier, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);
}

class $$DateIdeasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DateIdeasTable,
          DateIdea,
          $$DateIdeasTableFilterComposer,
          $$DateIdeasTableOrderingComposer,
          $$DateIdeasTableAnnotationComposer,
          $$DateIdeasTableCreateCompanionBuilder,
          $$DateIdeasTableUpdateCompanionBuilder,
          (DateIdea, BaseReferences<_$AppDatabase, $DateIdeasTable, DateIdea>),
          DateIdea,
          PrefetchHooks Function()
        > {
  $$DateIdeasTableTableManager(_$AppDatabase db, $DateIdeasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DateIdeasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DateIdeasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DateIdeasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> costTier = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DateIdeasCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                title: title,
                category: category,
                costTier: costTier,
                durationMin: durationMin,
                isCustom: isCustom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String title,
                required String category,
                Value<int> costTier = const Value.absent(),
                required int durationMin,
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DateIdeasCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                title: title,
                category: category,
                costTier: costTier,
                durationMin: durationMin,
                isCustom: isCustom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DateIdeasTable, DateIdea>(table),
                  BaseReferences<_$AppDatabase, $DateIdeasTable, DateIdea>(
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

typedef $$DateIdeasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DateIdeasTable,
      DateIdea,
      $$DateIdeasTableFilterComposer,
      $$DateIdeasTableOrderingComposer,
      $$DateIdeasTableAnnotationComposer,
      $$DateIdeasTableCreateCompanionBuilder,
      $$DateIdeasTableUpdateCompanionBuilder,
      (DateIdea, BaseReferences<_$AppDatabase, $DateIdeasTable, DateIdea>),
      DateIdea,
      PrefetchHooks Function()
    >;
typedef $$DateSwipesTableCreateCompanionBuilder = DateSwipesCompanion Function({
  required String id,
  required DateTime createdAtUtc,
  required DateTime updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  required String authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  required String ideaId,
  required String verdict,
  Value<int> rowid,
});
typedef $$DateSwipesTableUpdateCompanionBuilder = DateSwipesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAtUtc,
  Value<DateTime> updatedAtUtc,
  Value<DateTime?> deletedAtUtc,
  Value<String> authorDeviceId,
  Value<bool> isPrivate,
  Value<int> schemaVersion,
  Value<String> ideaId,
  Value<String> verdict,
  Value<int> rowid,
});

class $$DateSwipesTableFilterComposer
    extends Composer<_$AppDatabase, $DateSwipesTable> {
  $$DateSwipesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ideaId => $composableBuilder(
    column: $table.ideaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DateSwipesTableOrderingComposer
    extends Composer<_$AppDatabase, $DateSwipesTable> {
  $$DateSwipesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ideaId => $composableBuilder(
    column: $table.ideaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verdict => $composableBuilder(
    column: $table.verdict,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DateSwipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DateSwipesTable> {
  $$DateSwipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ideaId =>
      $composableBuilder(column: $table.ideaId, builder: (column) => column);

  GeneratedColumn<String> get verdict =>
      $composableBuilder(column: $table.verdict, builder: (column) => column);
}

class $$DateSwipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DateSwipesTable,
          DateSwipe,
          $$DateSwipesTableFilterComposer,
          $$DateSwipesTableOrderingComposer,
          $$DateSwipesTableAnnotationComposer,
          $$DateSwipesTableCreateCompanionBuilder,
          $$DateSwipesTableUpdateCompanionBuilder,
          (
            DateSwipe,
            BaseReferences<_$AppDatabase, $DateSwipesTable, DateSwipe>,
          ),
          DateSwipe,
          PrefetchHooks Function()
        > {
  $$DateSwipesTableTableManager(_$AppDatabase db, $DateSwipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DateSwipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DateSwipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DateSwipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> ideaId = const Value.absent(),
                Value<String> verdict = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DateSwipesCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                ideaId: ideaId,
                verdict: verdict,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String ideaId,
                required String verdict,
                Value<int> rowid = const Value.absent(),
              }) => DateSwipesCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                ideaId: ideaId,
                verdict: verdict,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DateSwipesTable, DateSwipe>(table),
                  BaseReferences<_$AppDatabase, $DateSwipesTable, DateSwipe>(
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

typedef $$DateSwipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DateSwipesTable,
      DateSwipe,
      $$DateSwipesTableFilterComposer,
      $$DateSwipesTableOrderingComposer,
      $$DateSwipesTableAnnotationComposer,
      $$DateSwipesTableCreateCompanionBuilder,
      $$DateSwipesTableUpdateCompanionBuilder,
      (DateSwipe, BaseReferences<_$AppDatabase, $DateSwipesTable, DateSwipe>),
      DateSwipe,
      PrefetchHooks Function()
    >;
typedef $$DateMatchesTableCreateCompanionBuilder =
    DateMatchesCompanion Function({
      required String id,
      required DateTime createdAtUtc,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      required String authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      required String ideaId,
      required DateTime matchedAtUtc,
      Value<int> rowid,
    });
typedef $$DateMatchesTableUpdateCompanionBuilder =
    DateMatchesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAtUtc,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      Value<String> ideaId,
      Value<DateTime> matchedAtUtc,
      Value<int> rowid,
    });

class $$DateMatchesTableFilterComposer
    extends Composer<_$AppDatabase, $DateMatchesTable> {
  $$DateMatchesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ideaId => $composableBuilder(
    column: $table.ideaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get matchedAtUtc => $composableBuilder(
    column: $table.matchedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DateMatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $DateMatchesTable> {
  $$DateMatchesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ideaId => $composableBuilder(
    column: $table.ideaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get matchedAtUtc => $composableBuilder(
    column: $table.matchedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DateMatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DateMatchesTable> {
  $$DateMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ideaId =>
      $composableBuilder(column: $table.ideaId, builder: (column) => column);

  GeneratedColumn<DateTime> get matchedAtUtc => $composableBuilder(
    column: $table.matchedAtUtc,
    builder: (column) => column,
  );
}

class $$DateMatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DateMatchesTable,
          DateMatch,
          $$DateMatchesTableFilterComposer,
          $$DateMatchesTableOrderingComposer,
          $$DateMatchesTableAnnotationComposer,
          $$DateMatchesTableCreateCompanionBuilder,
          $$DateMatchesTableUpdateCompanionBuilder,
          (
            DateMatch,
            BaseReferences<_$AppDatabase, $DateMatchesTable, DateMatch>,
          ),
          DateMatch,
          PrefetchHooks Function()
        > {
  $$DateMatchesTableTableManager(_$AppDatabase db, $DateMatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DateMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DateMatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DateMatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> ideaId = const Value.absent(),
                Value<DateTime> matchedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DateMatchesCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                ideaId: ideaId,
                matchedAtUtc: matchedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String ideaId,
                required DateTime matchedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => DateMatchesCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                ideaId: ideaId,
                matchedAtUtc: matchedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DateMatchesTable, DateMatch>(table),
                  BaseReferences<_$AppDatabase, $DateMatchesTable, DateMatch>(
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

typedef $$DateMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DateMatchesTable,
      DateMatch,
      $$DateMatchesTableFilterComposer,
      $$DateMatchesTableOrderingComposer,
      $$DateMatchesTableAnnotationComposer,
      $$DateMatchesTableCreateCompanionBuilder,
      $$DateMatchesTableUpdateCompanionBuilder,
      (DateMatch, BaseReferences<_$AppDatabase, $DateMatchesTable, DateMatch>),
      DateMatch,
      PrefetchHooks Function()
    >;
typedef $$SosSessionsTableCreateCompanionBuilder =
    SosSessionsCompanion Function({
      required String id,
      required DateTime createdAtUtc,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      required String authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      Value<DateTime?> startedAtUtc,
      required DateTime endsAtUtc,
      Value<DateTime?> completedAtUtc,
      Value<int> rowid,
    });
typedef $$SosSessionsTableUpdateCompanionBuilder =
    SosSessionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAtUtc,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      Value<DateTime?> startedAtUtc,
      Value<DateTime> endsAtUtc,
      Value<DateTime?> completedAtUtc,
      Value<int> rowid,
    });

class $$SosSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SosSessionsTable> {
  $$SosSessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAtUtc => $composableBuilder(
    column: $table.startedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAtUtc => $composableBuilder(
    column: $table.endsAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SosSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SosSessionsTable> {
  $$SosSessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAtUtc => $composableBuilder(
    column: $table.startedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAtUtc => $composableBuilder(
    column: $table.endsAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SosSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SosSessionsTable> {
  $$SosSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAtUtc => $composableBuilder(
    column: $table.startedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endsAtUtc =>
      $composableBuilder(column: $table.endsAtUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => column,
  );
}

class $$SosSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SosSessionsTable,
          SosSession,
          $$SosSessionsTableFilterComposer,
          $$SosSessionsTableOrderingComposer,
          $$SosSessionsTableAnnotationComposer,
          $$SosSessionsTableCreateCompanionBuilder,
          $$SosSessionsTableUpdateCompanionBuilder,
          (
            SosSession,
            BaseReferences<_$AppDatabase, $SosSessionsTable, SosSession>,
          ),
          SosSession,
          PrefetchHooks Function()
        > {
  $$SosSessionsTableTableManager(_$AppDatabase db, $SosSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SosSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SosSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SosSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<DateTime?> startedAtUtc = const Value.absent(),
                Value<DateTime> endsAtUtc = const Value.absent(),
                Value<DateTime?> completedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SosSessionsCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                startedAtUtc: startedAtUtc,
                endsAtUtc: endsAtUtc,
                completedAtUtc: completedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<DateTime?> startedAtUtc = const Value.absent(),
                required DateTime endsAtUtc,
                Value<DateTime?> completedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SosSessionsCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                startedAtUtc: startedAtUtc,
                endsAtUtc: endsAtUtc,
                completedAtUtc: completedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SosSessionsTable, SosSession>(table),
                  BaseReferences<_$AppDatabase, $SosSessionsTable, SosSession>(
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

typedef $$SosSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SosSessionsTable,
      SosSession,
      $$SosSessionsTableFilterComposer,
      $$SosSessionsTableOrderingComposer,
      $$SosSessionsTableAnnotationComposer,
      $$SosSessionsTableCreateCompanionBuilder,
      $$SosSessionsTableUpdateCompanionBuilder,
      (
        SosSession,
        BaseReferences<_$AppDatabase, $SosSessionsTable, SosSession>,
      ),
      SosSession,
      PrefetchHooks Function()
    >;
typedef $$ToolEntriesTableCreateCompanionBuilder =
    ToolEntriesCompanion Function({
      required String id,
      required DateTime createdAtUtc,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      required String authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      required String toolId,
      Value<String> payload,
      Value<int> rowid,
    });
typedef $$ToolEntriesTableUpdateCompanionBuilder =
    ToolEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAtUtc,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> authorDeviceId,
      Value<bool> isPrivate,
      Value<int> schemaVersion,
      Value<String> toolId,
      Value<String> payload,
      Value<int> rowid,
    });

class $$ToolEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ToolEntriesTable> {
  $$ToolEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnFilters<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ToolEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ToolEntriesTable> {
  $$ToolEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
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

  ColumnOrderings<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ToolEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ToolEntriesTable> {
  $$ToolEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorDeviceId => $composableBuilder(
    column: $table.authorDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toolId =>
      $composableBuilder(column: $table.toolId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$ToolEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ToolEntriesTable,
          ToolEntry,
          $$ToolEntriesTableFilterComposer,
          $$ToolEntriesTableOrderingComposer,
          $$ToolEntriesTableAnnotationComposer,
          $$ToolEntriesTableCreateCompanionBuilder,
          $$ToolEntriesTableUpdateCompanionBuilder,
          (
            ToolEntry,
            BaseReferences<_$AppDatabase, $ToolEntriesTable, ToolEntry>,
          ),
          ToolEntry,
          PrefetchHooks Function()
        > {
  $$ToolEntriesTableTableManager(_$AppDatabase db, $ToolEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ToolEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ToolEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ToolEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> authorDeviceId = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> toolId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ToolEntriesCompanion(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                toolId: toolId,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String authorDeviceId,
                Value<bool> isPrivate = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required String toolId,
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ToolEntriesCompanion.insert(
                id: id,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                authorDeviceId: authorDeviceId,
                isPrivate: isPrivate,
                schemaVersion: schemaVersion,
                toolId: toolId,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ToolEntriesTable, ToolEntry>(table),
                  BaseReferences<_$AppDatabase, $ToolEntriesTable, ToolEntry>(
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

typedef $$ToolEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ToolEntriesTable,
      ToolEntry,
      $$ToolEntriesTableFilterComposer,
      $$ToolEntriesTableOrderingComposer,
      $$ToolEntriesTableAnnotationComposer,
      $$ToolEntriesTableCreateCompanionBuilder,
      $$ToolEntriesTableUpdateCompanionBuilder,
      (ToolEntry, BaseReferences<_$AppDatabase, $ToolEntriesTable, ToolEntry>),
      ToolEntry,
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
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$NvcDraftsTableTableManager get nvcDrafts =>
      $$NvcDraftsTableTableManager(_db, _db.nvcDrafts);
  $$DateIdeasTableTableManager get dateIdeas =>
      $$DateIdeasTableTableManager(_db, _db.dateIdeas);
  $$DateSwipesTableTableManager get dateSwipes =>
      $$DateSwipesTableTableManager(_db, _db.dateSwipes);
  $$DateMatchesTableTableManager get dateMatches =>
      $$DateMatchesTableTableManager(_db, _db.dateMatches);
  $$SosSessionsTableTableManager get sosSessions =>
      $$SosSessionsTableTableManager(_db, _db.sosSessions);
  $$ToolEntriesTableTableManager get toolEntries =>
      $$ToolEntriesTableTableManager(_db, _db.toolEntries);
}
