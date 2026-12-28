// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class $SongsTable extends Songs with TableInfo<$SongsTable, SongRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalKeyMeta = const VerificationMeta(
    'originalKey',
  );
  @override
  late final GeneratedColumn<String> originalKey = GeneratedColumn<String>(
    'original_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
    'bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsCsvMeta = const VerificationMeta(
    'tagsCsv',
  );
  @override
  late final GeneratedColumn<String> tagsCsv = GeneratedColumn<String>(
    'tags_csv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _chordproBodyMeta = const VerificationMeta(
    'chordproBody',
  );
  @override
  late final GeneratedColumn<String> chordproBody = GeneratedColumn<String>(
    'chordpro_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _referenceUrlMeta = const VerificationMeta(
    'referenceUrl',
  );
  @override
  late final GeneratedColumn<String> referenceUrl = GeneratedColumn<String>(
    'reference_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    title,
    artist,
    originalKey,
    bpm,
    tagsCsv,
    chordproBody,
    referenceUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('original_key')) {
      context.handle(
        _originalKeyMeta,
        originalKey.isAcceptableOrUnknown(
          data['original_key']!,
          _originalKeyMeta,
        ),
      );
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    }
    if (data.containsKey('tags_csv')) {
      context.handle(
        _tagsCsvMeta,
        tagsCsv.isAcceptableOrUnknown(data['tags_csv']!, _tagsCsvMeta),
      );
    }
    if (data.containsKey('chordpro_body')) {
      context.handle(
        _chordproBodyMeta,
        chordproBody.isAcceptableOrUnknown(
          data['chordpro_body']!,
          _chordproBodyMeta,
        ),
      );
    }
    if (data.containsKey('reference_url')) {
      context.handle(
        _referenceUrlMeta,
        referenceUrl.isAcceptableOrUnknown(
          data['reference_url']!,
          _referenceUrlMeta,
        ),
      );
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
  SongRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      originalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_key'],
      ),
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bpm'],
      ),
      tagsCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_csv'],
      )!,
      chordproBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chordpro_body'],
      )!,
      referenceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_url'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }
}

class SongRow extends DataClass implements Insertable<SongRow> {
  final String id;
  final String title;
  final String? artist;
  final String? originalKey;
  final int? bpm;
  final String tagsCsv;
  final String chordproBody;
  final String? referenceUrl;
  final DateTime updatedAt;
  const SongRow({
    required this.id,
    required this.title,
    this.artist,
    this.originalKey,
    this.bpm,
    required this.tagsCsv,
    required this.chordproBody,
    this.referenceUrl,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || originalKey != null) {
      map['original_key'] = Variable<String>(originalKey);
    }
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<int>(bpm);
    }
    map['tags_csv'] = Variable<String>(tagsCsv);
    map['chordpro_body'] = Variable<String>(chordproBody);
    if (!nullToAbsent || referenceUrl != null) {
      map['reference_url'] = Variable<String>(referenceUrl);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      id: Value(id),
      title: Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      originalKey: originalKey == null && nullToAbsent
          ? const Value.absent()
          : Value(originalKey),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      tagsCsv: Value(tagsCsv),
      chordproBody: Value(chordproBody),
      referenceUrl: referenceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceUrl),
      updatedAt: Value(updatedAt),
    );
  }

  factory SongRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      originalKey: serializer.fromJson<String?>(json['originalKey']),
      bpm: serializer.fromJson<int?>(json['bpm']),
      tagsCsv: serializer.fromJson<String>(json['tagsCsv']),
      chordproBody: serializer.fromJson<String>(json['chordproBody']),
      referenceUrl: serializer.fromJson<String?>(json['referenceUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String?>(artist),
      'originalKey': serializer.toJson<String?>(originalKey),
      'bpm': serializer.toJson<int?>(bpm),
      'tagsCsv': serializer.toJson<String>(tagsCsv),
      'chordproBody': serializer.toJson<String>(chordproBody),
      'referenceUrl': serializer.toJson<String?>(referenceUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SongRow copyWith({
    String? id,
    String? title,
    Value<String?> artist = const Value.absent(),
    Value<String?> originalKey = const Value.absent(),
    Value<int?> bpm = const Value.absent(),
    String? tagsCsv,
    String? chordproBody,
    Value<String?> referenceUrl = const Value.absent(),
    DateTime? updatedAt,
  }) => SongRow(
    id: id ?? this.id,
    title: title ?? this.title,
    artist: artist.present ? artist.value : this.artist,
    originalKey: originalKey.present ? originalKey.value : this.originalKey,
    bpm: bpm.present ? bpm.value : this.bpm,
    tagsCsv: tagsCsv ?? this.tagsCsv,
    chordproBody: chordproBody ?? this.chordproBody,
    referenceUrl: referenceUrl.present ? referenceUrl.value : this.referenceUrl,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SongRow copyWithCompanion(SongsCompanion data) {
    return SongRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      originalKey: data.originalKey.present
          ? data.originalKey.value
          : this.originalKey,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      tagsCsv: data.tagsCsv.present ? data.tagsCsv.value : this.tagsCsv,
      chordproBody: data.chordproBody.present
          ? data.chordproBody.value
          : this.chordproBody,
      referenceUrl: data.referenceUrl.present
          ? data.referenceUrl.value
          : this.referenceUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('originalKey: $originalKey, ')
          ..write('bpm: $bpm, ')
          ..write('tagsCsv: $tagsCsv, ')
          ..write('chordproBody: $chordproBody, ')
          ..write('referenceUrl: $referenceUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artist,
    originalKey,
    bpm,
    tagsCsv,
    chordproBody,
    referenceUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.originalKey == this.originalKey &&
          other.bpm == this.bpm &&
          other.tagsCsv == this.tagsCsv &&
          other.chordproBody == this.chordproBody &&
          other.referenceUrl == this.referenceUrl &&
          other.updatedAt == this.updatedAt);
}

class SongsCompanion extends UpdateCompanion<SongRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> artist;
  final Value<String?> originalKey;
  final Value<int?> bpm;
  final Value<String> tagsCsv;
  final Value<String> chordproBody;
  final Value<String?> referenceUrl;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SongsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.originalKey = const Value.absent(),
    this.bpm = const Value.absent(),
    this.tagsCsv = const Value.absent(),
    this.chordproBody = const Value.absent(),
    this.referenceUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongsCompanion.insert({
    required String id,
    required String title,
    this.artist = const Value.absent(),
    this.originalKey = const Value.absent(),
    this.bpm = const Value.absent(),
    this.tagsCsv = const Value.absent(),
    this.chordproBody = const Value.absent(),
    this.referenceUrl = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<SongRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? originalKey,
    Expression<int>? bpm,
    Expression<String>? tagsCsv,
    Expression<String>? chordproBody,
    Expression<String>? referenceUrl,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (originalKey != null) 'original_key': originalKey,
      if (bpm != null) 'bpm': bpm,
      if (tagsCsv != null) 'tags_csv': tagsCsv,
      if (chordproBody != null) 'chordpro_body': chordproBody,
      if (referenceUrl != null) 'reference_url': referenceUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? artist,
    Value<String?>? originalKey,
    Value<int?>? bpm,
    Value<String>? tagsCsv,
    Value<String>? chordproBody,
    Value<String?>? referenceUrl,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SongsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      originalKey: originalKey ?? this.originalKey,
      bpm: bpm ?? this.bpm,
      tagsCsv: tagsCsv ?? this.tagsCsv,
      chordproBody: chordproBody ?? this.chordproBody,
      referenceUrl: referenceUrl ?? this.referenceUrl,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (originalKey.present) {
      map['original_key'] = Variable<String>(originalKey.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    if (tagsCsv.present) {
      map['tags_csv'] = Variable<String>(tagsCsv.value);
    }
    if (chordproBody.present) {
      map['chordpro_body'] = Variable<String>(chordproBody.value);
    }
    if (referenceUrl.present) {
      map['reference_url'] = Variable<String>(referenceUrl.value);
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
    return (StringBuffer('SongsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('originalKey: $originalKey, ')
          ..write('bpm: $bpm, ')
          ..write('tagsCsv: $tagsCsv, ')
          ..write('chordproBody: $chordproBody, ')
          ..write('referenceUrl: $referenceUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SetlistsTable extends Setlists
    with TableInfo<$SetlistsTable, SetlistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetlistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceDateMeta = const VerificationMeta(
    'serviceDate',
  );
  @override
  late final GeneratedColumn<DateTime> serviceDate = GeneratedColumn<DateTime>(
    'service_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, serviceDate, theme, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetlistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('service_date')) {
      context.handle(
        _serviceDateMeta,
        serviceDate.isAcceptableOrUnknown(
          data['service_date']!,
          _serviceDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceDateMeta);
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetlistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetlistRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serviceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}service_date'],
      )!,
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SetlistsTable createAlias(String alias) {
    return $SetlistsTable(attachedDatabase, alias);
  }
}

class SetlistRow extends DataClass implements Insertable<SetlistRow> {
  final String id;
  final DateTime serviceDate;
  final String? theme;
  final String? notes;
  const SetlistRow({
    required this.id,
    required this.serviceDate,
    this.theme,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_date'] = Variable<DateTime>(serviceDate);
    if (!nullToAbsent || theme != null) {
      map['theme'] = Variable<String>(theme);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SetlistsCompanion toCompanion(bool nullToAbsent) {
    return SetlistsCompanion(
      id: Value(id),
      serviceDate: Value(serviceDate),
      theme: theme == null && nullToAbsent
          ? const Value.absent()
          : Value(theme),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SetlistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetlistRow(
      id: serializer.fromJson<String>(json['id']),
      serviceDate: serializer.fromJson<DateTime>(json['serviceDate']),
      theme: serializer.fromJson<String?>(json['theme']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serviceDate': serializer.toJson<DateTime>(serviceDate),
      'theme': serializer.toJson<String?>(theme),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SetlistRow copyWith({
    String? id,
    DateTime? serviceDate,
    Value<String?> theme = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => SetlistRow(
    id: id ?? this.id,
    serviceDate: serviceDate ?? this.serviceDate,
    theme: theme.present ? theme.value : this.theme,
    notes: notes.present ? notes.value : this.notes,
  );
  SetlistRow copyWithCompanion(SetlistsCompanion data) {
    return SetlistRow(
      id: data.id.present ? data.id.value : this.id,
      serviceDate: data.serviceDate.present
          ? data.serviceDate.value
          : this.serviceDate,
      theme: data.theme.present ? data.theme.value : this.theme,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetlistRow(')
          ..write('id: $id, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('theme: $theme, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, serviceDate, theme, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetlistRow &&
          other.id == this.id &&
          other.serviceDate == this.serviceDate &&
          other.theme == this.theme &&
          other.notes == this.notes);
}

class SetlistsCompanion extends UpdateCompanion<SetlistRow> {
  final Value<String> id;
  final Value<DateTime> serviceDate;
  final Value<String?> theme;
  final Value<String?> notes;
  final Value<int> rowid;
  const SetlistsCompanion({
    this.id = const Value.absent(),
    this.serviceDate = const Value.absent(),
    this.theme = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SetlistsCompanion.insert({
    required String id,
    required DateTime serviceDate,
    this.theme = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       serviceDate = Value(serviceDate);
  static Insertable<SetlistRow> custom({
    Expression<String>? id,
    Expression<DateTime>? serviceDate,
    Expression<String>? theme,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serviceDate != null) 'service_date': serviceDate,
      if (theme != null) 'theme': theme,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SetlistsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? serviceDate,
    Value<String?>? theme,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return SetlistsCompanion(
      id: id ?? this.id,
      serviceDate: serviceDate ?? this.serviceDate,
      theme: theme ?? this.theme,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serviceDate.present) {
      map['service_date'] = Variable<DateTime>(serviceDate.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetlistsCompanion(')
          ..write('id: $id, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('theme: $theme, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SetlistSongsTable extends SetlistSongs
    with TableInfo<$SetlistSongsTable, SetlistSongRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetlistSongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _setlistIdMeta = const VerificationMeta(
    'setlistId',
  );
  @override
  late final GeneratedColumn<String> setlistId = GeneratedColumn<String>(
    'setlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedInKeyMeta = const VerificationMeta(
    'playedInKey',
  );
  @override
  late final GeneratedColumn<String> playedInKey = GeneratedColumn<String>(
    'played_in_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    setlistId,
    songId,
    playedInKey,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setlist_songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetlistSongRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setlist_id')) {
      context.handle(
        _setlistIdMeta,
        setlistId.isAcceptableOrUnknown(data['setlist_id']!, _setlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_setlistIdMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('played_in_key')) {
      context.handle(
        _playedInKeyMeta,
        playedInKey.isAcceptableOrUnknown(
          data['played_in_key']!,
          _playedInKeyMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {setlistId, songId};
  @override
  SetlistSongRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetlistSongRow(
      setlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setlist_id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      playedInKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}played_in_key'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $SetlistSongsTable createAlias(String alias) {
    return $SetlistSongsTable(attachedDatabase, alias);
  }
}

class SetlistSongRow extends DataClass implements Insertable<SetlistSongRow> {
  final String setlistId;
  final String songId;
  final String? playedInKey;
  final int position;
  const SetlistSongRow({
    required this.setlistId,
    required this.songId,
    this.playedInKey,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setlist_id'] = Variable<String>(setlistId);
    map['song_id'] = Variable<String>(songId);
    if (!nullToAbsent || playedInKey != null) {
      map['played_in_key'] = Variable<String>(playedInKey);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  SetlistSongsCompanion toCompanion(bool nullToAbsent) {
    return SetlistSongsCompanion(
      setlistId: Value(setlistId),
      songId: Value(songId),
      playedInKey: playedInKey == null && nullToAbsent
          ? const Value.absent()
          : Value(playedInKey),
      position: Value(position),
    );
  }

  factory SetlistSongRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetlistSongRow(
      setlistId: serializer.fromJson<String>(json['setlistId']),
      songId: serializer.fromJson<String>(json['songId']),
      playedInKey: serializer.fromJson<String?>(json['playedInKey']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'setlistId': serializer.toJson<String>(setlistId),
      'songId': serializer.toJson<String>(songId),
      'playedInKey': serializer.toJson<String?>(playedInKey),
      'position': serializer.toJson<int>(position),
    };
  }

  SetlistSongRow copyWith({
    String? setlistId,
    String? songId,
    Value<String?> playedInKey = const Value.absent(),
    int? position,
  }) => SetlistSongRow(
    setlistId: setlistId ?? this.setlistId,
    songId: songId ?? this.songId,
    playedInKey: playedInKey.present ? playedInKey.value : this.playedInKey,
    position: position ?? this.position,
  );
  SetlistSongRow copyWithCompanion(SetlistSongsCompanion data) {
    return SetlistSongRow(
      setlistId: data.setlistId.present ? data.setlistId.value : this.setlistId,
      songId: data.songId.present ? data.songId.value : this.songId,
      playedInKey: data.playedInKey.present
          ? data.playedInKey.value
          : this.playedInKey,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetlistSongRow(')
          ..write('setlistId: $setlistId, ')
          ..write('songId: $songId, ')
          ..write('playedInKey: $playedInKey, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(setlistId, songId, playedInKey, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetlistSongRow &&
          other.setlistId == this.setlistId &&
          other.songId == this.songId &&
          other.playedInKey == this.playedInKey &&
          other.position == this.position);
}

class SetlistSongsCompanion extends UpdateCompanion<SetlistSongRow> {
  final Value<String> setlistId;
  final Value<String> songId;
  final Value<String?> playedInKey;
  final Value<int> position;
  final Value<int> rowid;
  const SetlistSongsCompanion({
    this.setlistId = const Value.absent(),
    this.songId = const Value.absent(),
    this.playedInKey = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SetlistSongsCompanion.insert({
    required String setlistId,
    required String songId,
    this.playedInKey = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : setlistId = Value(setlistId),
       songId = Value(songId),
       position = Value(position);
  static Insertable<SetlistSongRow> custom({
    Expression<String>? setlistId,
    Expression<String>? songId,
    Expression<String>? playedInKey,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (setlistId != null) 'setlist_id': setlistId,
      if (songId != null) 'song_id': songId,
      if (playedInKey != null) 'played_in_key': playedInKey,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SetlistSongsCompanion copyWith({
    Value<String>? setlistId,
    Value<String>? songId,
    Value<String?>? playedInKey,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SetlistSongsCompanion(
      setlistId: setlistId ?? this.setlistId,
      songId: songId ?? this.songId,
      playedInKey: playedInKey ?? this.playedInKey,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (setlistId.present) {
      map['setlist_id'] = Variable<String>(setlistId.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (playedInKey.present) {
      map['played_in_key'] = Variable<String>(playedInKey.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetlistSongsCompanion(')
          ..write('setlistId: $setlistId, ')
          ..write('songId: $songId, ')
          ..write('playedInKey: $playedInKey, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('member'),
  );
  static const VerificationMeta _instrumentsCsvMeta = const VerificationMeta(
    'instrumentsCsv',
  );
  @override
  late final GeneratedColumn<String> instrumentsCsv = GeneratedColumn<String>(
    'instruments_csv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayName, role, instrumentsCsv];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('instruments_csv')) {
      context.handle(
        _instrumentsCsvMeta,
        instrumentsCsv.isAcceptableOrUnknown(
          data['instruments_csv']!,
          _instrumentsCsvMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      instrumentsCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instruments_csv'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final String displayName;
  final String role;
  final String instrumentsCsv;
  const ProfileRow({
    required this.id,
    required this.displayName,
    required this.role,
    required this.instrumentsCsv,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    map['instruments_csv'] = Variable<String>(instrumentsCsv);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      role: Value(role),
      instrumentsCsv: Value(instrumentsCsv),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      instrumentsCsv: serializer.fromJson<String>(json['instrumentsCsv']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'instrumentsCsv': serializer.toJson<String>(instrumentsCsv),
    };
  }

  ProfileRow copyWith({
    String? id,
    String? displayName,
    String? role,
    String? instrumentsCsv,
  }) => ProfileRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    instrumentsCsv: instrumentsCsv ?? this.instrumentsCsv,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      instrumentsCsv: data.instrumentsCsv.present
          ? data.instrumentsCsv.value
          : this.instrumentsCsv,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('instrumentsCsv: $instrumentsCsv')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, role, instrumentsCsv);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.instrumentsCsv == this.instrumentsCsv);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> role;
  final Value<String> instrumentsCsv;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.instrumentsCsv = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String displayName,
    this.role = const Value.absent(),
    this.instrumentsCsv = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<String>? instrumentsCsv,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (instrumentsCsv != null) 'instruments_csv': instrumentsCsv,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? role,
    Value<String>? instrumentsCsv,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      instrumentsCsv: instrumentsCsv ?? this.instrumentsCsv,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (instrumentsCsv.present) {
      map['instruments_csv'] = Variable<String>(instrumentsCsv.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('instrumentsCsv: $instrumentsCsv, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleAssignmentsTable extends ScheduleAssignments
    with TableInfo<$ScheduleAssignmentsTable, ScheduleAssignmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceDateMeta = const VerificationMeta(
    'serviceDate',
  );
  @override
  late final GeneratedColumn<DateTime> serviceDate = GeneratedColumn<DateTime>(
    'service_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, serviceDate, userId, role, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleAssignmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('service_date')) {
      context.handle(
        _serviceDateMeta,
        serviceDate.isAcceptableOrUnknown(
          data['service_date']!,
          _serviceDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceDateMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleAssignmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleAssignmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serviceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}service_date'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ScheduleAssignmentsTable createAlias(String alias) {
    return $ScheduleAssignmentsTable(attachedDatabase, alias);
  }
}

class ScheduleAssignmentRow extends DataClass
    implements Insertable<ScheduleAssignmentRow> {
  final String id;
  final DateTime serviceDate;
  final String userId;
  final String role;

  /// pending | accepted | declined
  final String status;
  const ScheduleAssignmentRow({
    required this.id,
    required this.serviceDate,
    required this.userId,
    required this.role,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_date'] = Variable<DateTime>(serviceDate);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    return map;
  }

  ScheduleAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return ScheduleAssignmentsCompanion(
      id: Value(id),
      serviceDate: Value(serviceDate),
      userId: Value(userId),
      role: Value(role),
      status: Value(status),
    );
  }

  factory ScheduleAssignmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleAssignmentRow(
      id: serializer.fromJson<String>(json['id']),
      serviceDate: serializer.fromJson<DateTime>(json['serviceDate']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serviceDate': serializer.toJson<DateTime>(serviceDate),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
    };
  }

  ScheduleAssignmentRow copyWith({
    String? id,
    DateTime? serviceDate,
    String? userId,
    String? role,
    String? status,
  }) => ScheduleAssignmentRow(
    id: id ?? this.id,
    serviceDate: serviceDate ?? this.serviceDate,
    userId: userId ?? this.userId,
    role: role ?? this.role,
    status: status ?? this.status,
  );
  ScheduleAssignmentRow copyWithCompanion(ScheduleAssignmentsCompanion data) {
    return ScheduleAssignmentRow(
      id: data.id.present ? data.id.value : this.id,
      serviceDate: data.serviceDate.present
          ? data.serviceDate.value
          : this.serviceDate,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleAssignmentRow(')
          ..write('id: $id, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, serviceDate, userId, role, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleAssignmentRow &&
          other.id == this.id &&
          other.serviceDate == this.serviceDate &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.status == this.status);
}

class ScheduleAssignmentsCompanion
    extends UpdateCompanion<ScheduleAssignmentRow> {
  final Value<String> id;
  final Value<DateTime> serviceDate;
  final Value<String> userId;
  final Value<String> role;
  final Value<String> status;
  final Value<int> rowid;
  const ScheduleAssignmentsCompanion({
    this.id = const Value.absent(),
    this.serviceDate = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleAssignmentsCompanion.insert({
    required String id,
    required DateTime serviceDate,
    required String userId,
    required String role,
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       serviceDate = Value(serviceDate),
       userId = Value(userId),
       role = Value(role);
  static Insertable<ScheduleAssignmentRow> custom({
    Expression<String>? id,
    Expression<DateTime>? serviceDate,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serviceDate != null) 'service_date': serviceDate,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleAssignmentsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? serviceDate,
    Value<String>? userId,
    Value<String>? role,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return ScheduleAssignmentsCompanion(
      id: id ?? this.id,
      serviceDate: serviceDate ?? this.serviceDate,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serviceDate.present) {
      map['service_date'] = Variable<DateTime>(serviceDate.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleAssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnavailableDatesTable extends UnavailableDates
    with TableInfo<$UnavailableDatesTable, AwayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnavailableDatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [userId, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unavailable_dates';
  @override
  VerificationContext validateIntegrity(
    Insertable<AwayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, day};
  @override
  AwayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AwayRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $UnavailableDatesTable createAlias(String alias) {
    return $UnavailableDatesTable(attachedDatabase, alias);
  }
}

class AwayRow extends DataClass implements Insertable<AwayRow> {
  final String userId;

  /// `yyyy-MM-dd`, as the server sends it.
  final String day;
  const AwayRow({required this.userId, required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['day'] = Variable<String>(day);
    return map;
  }

  UnavailableDatesCompanion toCompanion(bool nullToAbsent) {
    return UnavailableDatesCompanion(userId: Value(userId), day: Value(day));
  }

  factory AwayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AwayRow(
      userId: serializer.fromJson<String>(json['userId']),
      day: serializer.fromJson<String>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'day': serializer.toJson<String>(day),
    };
  }

  AwayRow copyWith({String? userId, String? day}) =>
      AwayRow(userId: userId ?? this.userId, day: day ?? this.day);
  AwayRow copyWithCompanion(UnavailableDatesCompanion data) {
    return AwayRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AwayRow(')
          ..write('userId: $userId, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AwayRow &&
          other.userId == this.userId &&
          other.day == this.day);
}

class UnavailableDatesCompanion extends UpdateCompanion<AwayRow> {
  final Value<String> userId;
  final Value<String> day;
  final Value<int> rowid;
  const UnavailableDatesCompanion({
    this.userId = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnavailableDatesCompanion.insert({
    required String userId,
    required String day,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       day = Value(day);
  static Insertable<AwayRow> custom({
    Expression<String>? userId,
    Expression<String>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnavailableDatesCompanion copyWith({
    Value<String>? userId,
    Value<String>? day,
    Value<int>? rowid,
  }) {
    return UnavailableDatesCompanion(
      userId: userId ?? this.userId,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnavailableDatesCompanion(')
          ..write('userId: $userId, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevotionsTable extends Devotions
    with TableInfo<$DevotionsTable, DevotionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevotionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scriptureRefMeta = const VerificationMeta(
    'scriptureRef',
  );
  @override
  late final GeneratedColumn<String> scriptureRef = GeneratedColumn<String>(
    'scripture_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    scriptureRef,
    publishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devotions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DevotionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('scripture_ref')) {
      context.handle(
        _scriptureRefMeta,
        scriptureRef.isAcceptableOrUnknown(
          data['scripture_ref']!,
          _scriptureRefMeta,
        ),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DevotionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DevotionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      scriptureRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scripture_ref'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
    );
  }

  @override
  $DevotionsTable createAlias(String alias) {
    return $DevotionsTable(attachedDatabase, alias);
  }
}

class DevotionRow extends DataClass implements Insertable<DevotionRow> {
  final String id;
  final String title;
  final String body;
  final String? scriptureRef;
  final DateTime publishedAt;
  const DevotionRow({
    required this.id,
    required this.title,
    required this.body,
    this.scriptureRef,
    required this.publishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || scriptureRef != null) {
      map['scripture_ref'] = Variable<String>(scriptureRef);
    }
    map['published_at'] = Variable<DateTime>(publishedAt);
    return map;
  }

  DevotionsCompanion toCompanion(bool nullToAbsent) {
    return DevotionsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      scriptureRef: scriptureRef == null && nullToAbsent
          ? const Value.absent()
          : Value(scriptureRef),
      publishedAt: Value(publishedAt),
    );
  }

  factory DevotionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DevotionRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      scriptureRef: serializer.fromJson<String?>(json['scriptureRef']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'scriptureRef': serializer.toJson<String?>(scriptureRef),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
    };
  }

  DevotionRow copyWith({
    String? id,
    String? title,
    String? body,
    Value<String?> scriptureRef = const Value.absent(),
    DateTime? publishedAt,
  }) => DevotionRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    scriptureRef: scriptureRef.present ? scriptureRef.value : this.scriptureRef,
    publishedAt: publishedAt ?? this.publishedAt,
  );
  DevotionRow copyWithCompanion(DevotionsCompanion data) {
    return DevotionRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      scriptureRef: data.scriptureRef.present
          ? data.scriptureRef.value
          : this.scriptureRef,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DevotionRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('scriptureRef: $scriptureRef, ')
          ..write('publishedAt: $publishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, body, scriptureRef, publishedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DevotionRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.scriptureRef == this.scriptureRef &&
          other.publishedAt == this.publishedAt);
}

class DevotionsCompanion extends UpdateCompanion<DevotionRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> scriptureRef;
  final Value<DateTime> publishedAt;
  final Value<int> rowid;
  const DevotionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.scriptureRef = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevotionsCompanion.insert({
    required String id,
    required String title,
    required String body,
    this.scriptureRef = const Value.absent(),
    required DateTime publishedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body),
       publishedAt = Value(publishedAt);
  static Insertable<DevotionRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? scriptureRef,
    Expression<DateTime>? publishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (scriptureRef != null) 'scripture_ref': scriptureRef,
      if (publishedAt != null) 'published_at': publishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevotionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? scriptureRef,
    Value<DateTime>? publishedAt,
    Value<int>? rowid,
  }) {
    return DevotionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      scriptureRef: scriptureRef ?? this.scriptureRef,
      publishedAt: publishedAt ?? this.publishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (scriptureRef.present) {
      map['scripture_ref'] = Variable<String>(scriptureRef.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevotionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('scriptureRef: $scriptureRef, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerRequestsTable extends PrayerRequests
    with TableInfo<$PrayerRequestsTable, PrayerRequestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerRequestsTable(this.attachedDatabase, [this._alias]);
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _isAnsweredMeta = const VerificationMeta(
    'isAnswered',
  );
  @override
  late final GeneratedColumn<bool> isAnswered = GeneratedColumn<bool>(
    'is_answered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_answered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    authorId,
    authorName,
    body,
    isAnswered,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerRequestRow> instance, {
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
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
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
    if (data.containsKey('is_answered')) {
      context.handle(
        _isAnsweredMeta,
        isAnswered.isAcceptableOrUnknown(data['is_answered']!, _isAnsweredMeta),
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
  PrayerRequestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerRequestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      isAnswered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_answered'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PrayerRequestsTable createAlias(String alias) {
    return $PrayerRequestsTable(attachedDatabase, alias);
  }
}

class PrayerRequestRow extends DataClass
    implements Insertable<PrayerRequestRow> {
  final String id;
  final String? authorId;
  final String? authorName;
  final String body;
  final bool isAnswered;
  final DateTime createdAt;
  const PrayerRequestRow({
    required this.id,
    this.authorId,
    this.authorName,
    required this.body,
    required this.isAnswered,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || authorId != null) {
      map['author_id'] = Variable<String>(authorId);
    }
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    map['body'] = Variable<String>(body);
    map['is_answered'] = Variable<bool>(isAnswered);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PrayerRequestsCompanion toCompanion(bool nullToAbsent) {
    return PrayerRequestsCompanion(
      id: Value(id),
      authorId: authorId == null && nullToAbsent
          ? const Value.absent()
          : Value(authorId),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      body: Value(body),
      isAnswered: Value(isAnswered),
      createdAt: Value(createdAt),
    );
  }

  factory PrayerRequestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerRequestRow(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String?>(json['authorId']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      body: serializer.fromJson<String>(json['body']),
      isAnswered: serializer.fromJson<bool>(json['isAnswered']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String?>(authorId),
      'authorName': serializer.toJson<String?>(authorName),
      'body': serializer.toJson<String>(body),
      'isAnswered': serializer.toJson<bool>(isAnswered),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PrayerRequestRow copyWith({
    String? id,
    Value<String?> authorId = const Value.absent(),
    Value<String?> authorName = const Value.absent(),
    String? body,
    bool? isAnswered,
    DateTime? createdAt,
  }) => PrayerRequestRow(
    id: id ?? this.id,
    authorId: authorId.present ? authorId.value : this.authorId,
    authorName: authorName.present ? authorName.value : this.authorName,
    body: body ?? this.body,
    isAnswered: isAnswered ?? this.isAnswered,
    createdAt: createdAt ?? this.createdAt,
  );
  PrayerRequestRow copyWithCompanion(PrayerRequestsCompanion data) {
    return PrayerRequestRow(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      body: data.body.present ? data.body.value : this.body,
      isAnswered: data.isAnswered.present
          ? data.isAnswered.value
          : this.isAnswered,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerRequestRow(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('isAnswered: $isAnswered, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, authorId, authorName, body, isAnswered, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerRequestRow &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.authorName == this.authorName &&
          other.body == this.body &&
          other.isAnswered == this.isAnswered &&
          other.createdAt == this.createdAt);
}

class PrayerRequestsCompanion extends UpdateCompanion<PrayerRequestRow> {
  final Value<String> id;
  final Value<String?> authorId;
  final Value<String?> authorName;
  final Value<String> body;
  final Value<bool> isAnswered;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PrayerRequestsCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.body = const Value.absent(),
    this.isAnswered = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerRequestsCompanion.insert({
    required String id,
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    required String body,
    this.isAnswered = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<PrayerRequestRow> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<String>? authorName,
    Expression<String>? body,
    Expression<bool>? isAnswered,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
      if (body != null) 'body': body,
      if (isAnswered != null) 'is_answered': isAnswered,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerRequestsCompanion copyWith({
    Value<String>? id,
    Value<String?>? authorId,
    Value<String?>? authorName,
    Value<String>? body,
    Value<bool>? isAnswered,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PrayerRequestsCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      body: body ?? this.body,
      isAnswered: isAnswered ?? this.isAnswered,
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
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (isAnswered.present) {
      map['is_answered'] = Variable<bool>(isAnswered.value);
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
    return (StringBuffer('PrayerRequestsCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('isAnswered: $isAnswered, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementsTable extends Announcements
    with TableInfo<$AnnouncementsTable, AnnouncementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [id, title, body, pinned, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcements';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnouncementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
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
  AnnouncementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnouncementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AnnouncementsTable createAlias(String alias) {
    return $AnnouncementsTable(attachedDatabase, alias);
  }
}

class AnnouncementRow extends DataClass implements Insertable<AnnouncementRow> {
  final String id;
  final String title;
  final String body;
  final bool pinned;
  final DateTime createdAt;
  const AnnouncementRow({
    required this.id,
    required this.title,
    required this.body,
    required this.pinned,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['pinned'] = Variable<bool>(pinned);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AnnouncementsCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      pinned: Value(pinned),
      createdAt: Value(createdAt),
    );
  }

  factory AnnouncementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnouncementRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'pinned': serializer.toJson<bool>(pinned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AnnouncementRow copyWith({
    String? id,
    String? title,
    String? body,
    bool? pinned,
    DateTime? createdAt,
  }) => AnnouncementRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    pinned: pinned ?? this.pinned,
    createdAt: createdAt ?? this.createdAt,
  );
  AnnouncementRow copyWithCompanion(AnnouncementsCompanion data) {
    return AnnouncementRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, body, pinned, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnouncementRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.pinned == this.pinned &&
          other.createdAt == this.createdAt);
}

class AnnouncementsCompanion extends UpdateCompanion<AnnouncementRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<bool> pinned;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AnnouncementsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.pinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnouncementsCompanion.insert({
    required String id,
    required String title,
    required String body,
    this.pinned = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<AnnouncementRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<bool>? pinned,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (pinned != null) 'pinned': pinned,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnouncementsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<bool>? pinned,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AnnouncementsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      pinned: pinned ?? this.pinned,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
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
    return (StringBuffer('AnnouncementsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongNotesTable extends SongNotes
    with TableInfo<$SongNotesTable, SongNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    songId,
    authorId,
    authorName,
    body,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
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
  SongNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SongNotesTable createAlias(String alias) {
    return $SongNotesTable(attachedDatabase, alias);
  }
}

class SongNoteRow extends DataClass implements Insertable<SongNoteRow> {
  final String id;
  final String songId;
  final String? authorId;
  final String? authorName;
  final String body;
  final DateTime createdAt;
  const SongNoteRow({
    required this.id,
    required this.songId,
    this.authorId,
    this.authorName,
    required this.body,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['song_id'] = Variable<String>(songId);
    if (!nullToAbsent || authorId != null) {
      map['author_id'] = Variable<String>(authorId);
    }
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SongNotesCompanion toCompanion(bool nullToAbsent) {
    return SongNotesCompanion(
      id: Value(id),
      songId: Value(songId),
      authorId: authorId == null && nullToAbsent
          ? const Value.absent()
          : Value(authorId),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      body: Value(body),
      createdAt: Value(createdAt),
    );
  }

  factory SongNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongNoteRow(
      id: serializer.fromJson<String>(json['id']),
      songId: serializer.fromJson<String>(json['songId']),
      authorId: serializer.fromJson<String?>(json['authorId']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'songId': serializer.toJson<String>(songId),
      'authorId': serializer.toJson<String?>(authorId),
      'authorName': serializer.toJson<String?>(authorName),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SongNoteRow copyWith({
    String? id,
    String? songId,
    Value<String?> authorId = const Value.absent(),
    Value<String?> authorName = const Value.absent(),
    String? body,
    DateTime? createdAt,
  }) => SongNoteRow(
    id: id ?? this.id,
    songId: songId ?? this.songId,
    authorId: authorId.present ? authorId.value : this.authorId,
    authorName: authorName.present ? authorName.value : this.authorName,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
  );
  SongNoteRow copyWithCompanion(SongNotesCompanion data) {
    return SongNoteRow(
      id: data.id.present ? data.id.value : this.id,
      songId: data.songId.present ? data.songId.value : this.songId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongNoteRow(')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, songId, authorId, authorName, body, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongNoteRow &&
          other.id == this.id &&
          other.songId == this.songId &&
          other.authorId == this.authorId &&
          other.authorName == this.authorName &&
          other.body == this.body &&
          other.createdAt == this.createdAt);
}

class SongNotesCompanion extends UpdateCompanion<SongNoteRow> {
  final Value<String> id;
  final Value<String> songId;
  final Value<String?> authorId;
  final Value<String?> authorName;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SongNotesCompanion({
    this.id = const Value.absent(),
    this.songId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongNotesCompanion.insert({
    required String id,
    required String songId,
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    required String body,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       songId = Value(songId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<SongNoteRow> custom({
    Expression<String>? id,
    Expression<String>? songId,
    Expression<String>? authorId,
    Expression<String>? authorName,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (songId != null) 'song_id': songId,
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? songId,
    Value<String?>? authorId,
    Value<String?>? authorName,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SongNotesCompanion(
      id: id ?? this.id,
      songId: songId ?? this.songId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      body: body ?? this.body,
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
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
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
    return (StringBuffer('SongNotesCompanion(')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $SetlistsTable setlists = $SetlistsTable(this);
  late final $SetlistSongsTable setlistSongs = $SetlistSongsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $ScheduleAssignmentsTable scheduleAssignments =
      $ScheduleAssignmentsTable(this);
  late final $UnavailableDatesTable unavailableDates = $UnavailableDatesTable(
    this,
  );
  late final $DevotionsTable devotions = $DevotionsTable(this);
  late final $PrayerRequestsTable prayerRequests = $PrayerRequestsTable(this);
  late final $AnnouncementsTable announcements = $AnnouncementsTable(this);
  late final $SongNotesTable songNotes = $SongNotesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    songs,
    setlists,
    setlistSongs,
    profiles,
    scheduleAssignments,
    unavailableDates,
    devotions,
    prayerRequests,
    announcements,
    songNotes,
  ];
}

typedef $$SongsTableCreateCompanionBuilder =
    SongsCompanion Function({
      required String id,
      required String title,
      Value<String?> artist,
      Value<String?> originalKey,
      Value<int?> bpm,
      Value<String> tagsCsv,
      Value<String> chordproBody,
      Value<String?> referenceUrl,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SongsTableUpdateCompanionBuilder =
    SongsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> artist,
      Value<String?> originalKey,
      Value<int?> bpm,
      Value<String> tagsCsv,
      Value<String> chordproBody,
      Value<String?> referenceUrl,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SongsTableFilterComposer extends Composer<_$AppDb, $SongsTable> {
  $$SongsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalKey => $composableBuilder(
    column: $table.originalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsCsv => $composableBuilder(
    column: $table.tagsCsv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chordproBody => $composableBuilder(
    column: $table.chordproBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongsTableOrderingComposer extends Composer<_$AppDb, $SongsTable> {
  $$SongsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalKey => $composableBuilder(
    column: $table.originalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsCsv => $composableBuilder(
    column: $table.tagsCsv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chordproBody => $composableBuilder(
    column: $table.chordproBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongsTableAnnotationComposer extends Composer<_$AppDb, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get originalKey => $composableBuilder(
    column: $table.originalKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumn<String> get tagsCsv =>
      $composableBuilder(column: $table.tagsCsv, builder: (column) => column);

  GeneratedColumn<String> get chordproBody => $composableBuilder(
    column: $table.chordproBody,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceUrl => $composableBuilder(
    column: $table.referenceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SongsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SongsTable,
          SongRow,
          $$SongsTableFilterComposer,
          $$SongsTableOrderingComposer,
          $$SongsTableAnnotationComposer,
          $$SongsTableCreateCompanionBuilder,
          $$SongsTableUpdateCompanionBuilder,
          (SongRow, BaseReferences<_$AppDb, $SongsTable, SongRow>),
          SongRow,
          PrefetchHooks Function()
        > {
  $$SongsTableTableManager(_$AppDb db, $SongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> originalKey = const Value.absent(),
                Value<int?> bpm = const Value.absent(),
                Value<String> tagsCsv = const Value.absent(),
                Value<String> chordproBody = const Value.absent(),
                Value<String?> referenceUrl = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion(
                id: id,
                title: title,
                artist: artist,
                originalKey: originalKey,
                bpm: bpm,
                tagsCsv: tagsCsv,
                chordproBody: chordproBody,
                referenceUrl: referenceUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> artist = const Value.absent(),
                Value<String?> originalKey = const Value.absent(),
                Value<int?> bpm = const Value.absent(),
                Value<String> tagsCsv = const Value.absent(),
                Value<String> chordproBody = const Value.absent(),
                Value<String?> referenceUrl = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion.insert(
                id: id,
                title: title,
                artist: artist,
                originalKey: originalKey,
                bpm: bpm,
                tagsCsv: tagsCsv,
                chordproBody: chordproBody,
                referenceUrl: referenceUrl,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongsTable, SongRow>(table),
                  BaseReferences<_$AppDb, $SongsTable, SongRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SongsTable,
      SongRow,
      $$SongsTableFilterComposer,
      $$SongsTableOrderingComposer,
      $$SongsTableAnnotationComposer,
      $$SongsTableCreateCompanionBuilder,
      $$SongsTableUpdateCompanionBuilder,
      (SongRow, BaseReferences<_$AppDb, $SongsTable, SongRow>),
      SongRow,
      PrefetchHooks Function()
    >;
typedef $$SetlistsTableCreateCompanionBuilder =
    SetlistsCompanion Function({
      required String id,
      required DateTime serviceDate,
      Value<String?> theme,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$SetlistsTableUpdateCompanionBuilder =
    SetlistsCompanion Function({
      Value<String> id,
      Value<DateTime> serviceDate,
      Value<String?> theme,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$SetlistsTableFilterComposer extends Composer<_$AppDb, $SetlistsTable> {
  $$SetlistsTableFilterComposer({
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

  ColumnFilters<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SetlistsTableOrderingComposer
    extends Composer<_$AppDb, $SetlistsTable> {
  $$SetlistsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SetlistsTableAnnotationComposer
    extends Composer<_$AppDb, $SetlistsTable> {
  $$SetlistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$SetlistsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SetlistsTable,
          SetlistRow,
          $$SetlistsTableFilterComposer,
          $$SetlistsTableOrderingComposer,
          $$SetlistsTableAnnotationComposer,
          $$SetlistsTableCreateCompanionBuilder,
          $$SetlistsTableUpdateCompanionBuilder,
          (SetlistRow, BaseReferences<_$AppDb, $SetlistsTable, SetlistRow>),
          SetlistRow,
          PrefetchHooks Function()
        > {
  $$SetlistsTableTableManager(_$AppDb db, $SetlistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetlistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetlistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetlistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> serviceDate = const Value.absent(),
                Value<String?> theme = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SetlistsCompanion(
                id: id,
                serviceDate: serviceDate,
                theme: theme,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime serviceDate,
                Value<String?> theme = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SetlistsCompanion.insert(
                id: id,
                serviceDate: serviceDate,
                theme: theme,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetlistsTable, SetlistRow>(table),
                  BaseReferences<_$AppDb, $SetlistsTable, SetlistRow>(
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

typedef $$SetlistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SetlistsTable,
      SetlistRow,
      $$SetlistsTableFilterComposer,
      $$SetlistsTableOrderingComposer,
      $$SetlistsTableAnnotationComposer,
      $$SetlistsTableCreateCompanionBuilder,
      $$SetlistsTableUpdateCompanionBuilder,
      (SetlistRow, BaseReferences<_$AppDb, $SetlistsTable, SetlistRow>),
      SetlistRow,
      PrefetchHooks Function()
    >;
typedef $$SetlistSongsTableCreateCompanionBuilder =
    SetlistSongsCompanion Function({
      required String setlistId,
      required String songId,
      Value<String?> playedInKey,
      required int position,
      Value<int> rowid,
    });
typedef $$SetlistSongsTableUpdateCompanionBuilder =
    SetlistSongsCompanion Function({
      Value<String> setlistId,
      Value<String> songId,
      Value<String?> playedInKey,
      Value<int> position,
      Value<int> rowid,
    });

class $$SetlistSongsTableFilterComposer
    extends Composer<_$AppDb, $SetlistSongsTable> {
  $$SetlistSongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get setlistId => $composableBuilder(
    column: $table.setlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playedInKey => $composableBuilder(
    column: $table.playedInKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SetlistSongsTableOrderingComposer
    extends Composer<_$AppDb, $SetlistSongsTable> {
  $$SetlistSongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get setlistId => $composableBuilder(
    column: $table.setlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playedInKey => $composableBuilder(
    column: $table.playedInKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SetlistSongsTableAnnotationComposer
    extends Composer<_$AppDb, $SetlistSongsTable> {
  $$SetlistSongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get setlistId =>
      $composableBuilder(column: $table.setlistId, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get playedInKey => $composableBuilder(
    column: $table.playedInKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$SetlistSongsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SetlistSongsTable,
          SetlistSongRow,
          $$SetlistSongsTableFilterComposer,
          $$SetlistSongsTableOrderingComposer,
          $$SetlistSongsTableAnnotationComposer,
          $$SetlistSongsTableCreateCompanionBuilder,
          $$SetlistSongsTableUpdateCompanionBuilder,
          (
            SetlistSongRow,
            BaseReferences<_$AppDb, $SetlistSongsTable, SetlistSongRow>,
          ),
          SetlistSongRow,
          PrefetchHooks Function()
        > {
  $$SetlistSongsTableTableManager(_$AppDb db, $SetlistSongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetlistSongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetlistSongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetlistSongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> setlistId = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<String?> playedInKey = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SetlistSongsCompanion(
                setlistId: setlistId,
                songId: songId,
                playedInKey: playedInKey,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String setlistId,
                required String songId,
                Value<String?> playedInKey = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => SetlistSongsCompanion.insert(
                setlistId: setlistId,
                songId: songId,
                playedInKey: playedInKey,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetlistSongsTable, SetlistSongRow>(table),
                  BaseReferences<_$AppDb, $SetlistSongsTable, SetlistSongRow>(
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

typedef $$SetlistSongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SetlistSongsTable,
      SetlistSongRow,
      $$SetlistSongsTableFilterComposer,
      $$SetlistSongsTableOrderingComposer,
      $$SetlistSongsTableAnnotationComposer,
      $$SetlistSongsTableCreateCompanionBuilder,
      $$SetlistSongsTableUpdateCompanionBuilder,
      (
        SetlistSongRow,
        BaseReferences<_$AppDb, $SetlistSongsTable, SetlistSongRow>,
      ),
      SetlistSongRow,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      required String id,
      required String displayName,
      Value<String> role,
      Value<String> instrumentsCsv,
      Value<int> rowid,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> role,
      Value<String> instrumentsCsv,
      Value<int> rowid,
    });

class $$ProfilesTableFilterComposer extends Composer<_$AppDb, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instrumentsCsv => $composableBuilder(
    column: $table.instrumentsCsv,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDb, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instrumentsCsv => $composableBuilder(
    column: $table.instrumentsCsv,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDb, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get instrumentsCsv => $composableBuilder(
    column: $table.instrumentsCsv,
    builder: (column) => column,
  );
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (ProfileRow, BaseReferences<_$AppDb, $ProfilesTable, ProfileRow>),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDb db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> instrumentsCsv = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                displayName: displayName,
                role: role,
                instrumentsCsv: instrumentsCsv,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String> role = const Value.absent(),
                Value<String> instrumentsCsv = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                role: role,
                instrumentsCsv: instrumentsCsv,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<_$AppDb, $ProfilesTable, ProfileRow>(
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

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$AppDb, $ProfilesTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$ScheduleAssignmentsTableCreateCompanionBuilder =
    ScheduleAssignmentsCompanion Function({
      required String id,
      required DateTime serviceDate,
      required String userId,
      required String role,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$ScheduleAssignmentsTableUpdateCompanionBuilder =
    ScheduleAssignmentsCompanion Function({
      Value<String> id,
      Value<DateTime> serviceDate,
      Value<String> userId,
      Value<String> role,
      Value<String> status,
      Value<int> rowid,
    });

class $$ScheduleAssignmentsTableFilterComposer
    extends Composer<_$AppDb, $ScheduleAssignmentsTable> {
  $$ScheduleAssignmentsTableFilterComposer({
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

  ColumnFilters<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScheduleAssignmentsTableOrderingComposer
    extends Composer<_$AppDb, $ScheduleAssignmentsTable> {
  $$ScheduleAssignmentsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScheduleAssignmentsTableAnnotationComposer
    extends Composer<_$AppDb, $ScheduleAssignmentsTable> {
  $$ScheduleAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$ScheduleAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ScheduleAssignmentsTable,
          ScheduleAssignmentRow,
          $$ScheduleAssignmentsTableFilterComposer,
          $$ScheduleAssignmentsTableOrderingComposer,
          $$ScheduleAssignmentsTableAnnotationComposer,
          $$ScheduleAssignmentsTableCreateCompanionBuilder,
          $$ScheduleAssignmentsTableUpdateCompanionBuilder,
          (
            ScheduleAssignmentRow,
            BaseReferences<
              _$AppDb,
              $ScheduleAssignmentsTable,
              ScheduleAssignmentRow
            >,
          ),
          ScheduleAssignmentRow,
          PrefetchHooks Function()
        > {
  $$ScheduleAssignmentsTableTableManager(
    _$AppDb db,
    $ScheduleAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleAssignmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduleAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> serviceDate = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleAssignmentsCompanion(
                id: id,
                serviceDate: serviceDate,
                userId: userId,
                role: role,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime serviceDate,
                required String userId,
                required String role,
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleAssignmentsCompanion.insert(
                id: id,
                serviceDate: serviceDate,
                userId: userId,
                role: role,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleAssignmentsTable, ScheduleAssignmentRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDb,
                    $ScheduleAssignmentsTable,
                    ScheduleAssignmentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScheduleAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ScheduleAssignmentsTable,
      ScheduleAssignmentRow,
      $$ScheduleAssignmentsTableFilterComposer,
      $$ScheduleAssignmentsTableOrderingComposer,
      $$ScheduleAssignmentsTableAnnotationComposer,
      $$ScheduleAssignmentsTableCreateCompanionBuilder,
      $$ScheduleAssignmentsTableUpdateCompanionBuilder,
      (
        ScheduleAssignmentRow,
        BaseReferences<
          _$AppDb,
          $ScheduleAssignmentsTable,
          ScheduleAssignmentRow
        >,
      ),
      ScheduleAssignmentRow,
      PrefetchHooks Function()
    >;
typedef $$UnavailableDatesTableCreateCompanionBuilder =
    UnavailableDatesCompanion Function({
      required String userId,
      required String day,
      Value<int> rowid,
    });
typedef $$UnavailableDatesTableUpdateCompanionBuilder =
    UnavailableDatesCompanion Function({
      Value<String> userId,
      Value<String> day,
      Value<int> rowid,
    });

class $$UnavailableDatesTableFilterComposer
    extends Composer<_$AppDb, $UnavailableDatesTable> {
  $$UnavailableDatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnavailableDatesTableOrderingComposer
    extends Composer<_$AppDb, $UnavailableDatesTable> {
  $$UnavailableDatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnavailableDatesTableAnnotationComposer
    extends Composer<_$AppDb, $UnavailableDatesTable> {
  $$UnavailableDatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$UnavailableDatesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $UnavailableDatesTable,
          AwayRow,
          $$UnavailableDatesTableFilterComposer,
          $$UnavailableDatesTableOrderingComposer,
          $$UnavailableDatesTableAnnotationComposer,
          $$UnavailableDatesTableCreateCompanionBuilder,
          $$UnavailableDatesTableUpdateCompanionBuilder,
          (AwayRow, BaseReferences<_$AppDb, $UnavailableDatesTable, AwayRow>),
          AwayRow,
          PrefetchHooks Function()
        > {
  $$UnavailableDatesTableTableManager(_$AppDb db, $UnavailableDatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnavailableDatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnavailableDatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnavailableDatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnavailableDatesCompanion(
                userId: userId,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String day,
                Value<int> rowid = const Value.absent(),
              }) => UnavailableDatesCompanion.insert(
                userId: userId,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnavailableDatesTable, AwayRow>(table),
                  BaseReferences<_$AppDb, $UnavailableDatesTable, AwayRow>(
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

typedef $$UnavailableDatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $UnavailableDatesTable,
      AwayRow,
      $$UnavailableDatesTableFilterComposer,
      $$UnavailableDatesTableOrderingComposer,
      $$UnavailableDatesTableAnnotationComposer,
      $$UnavailableDatesTableCreateCompanionBuilder,
      $$UnavailableDatesTableUpdateCompanionBuilder,
      (AwayRow, BaseReferences<_$AppDb, $UnavailableDatesTable, AwayRow>),
      AwayRow,
      PrefetchHooks Function()
    >;
typedef $$DevotionsTableCreateCompanionBuilder =
    DevotionsCompanion Function({
      required String id,
      required String title,
      required String body,
      Value<String?> scriptureRef,
      required DateTime publishedAt,
      Value<int> rowid,
    });
typedef $$DevotionsTableUpdateCompanionBuilder =
    DevotionsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> body,
      Value<String?> scriptureRef,
      Value<DateTime> publishedAt,
      Value<int> rowid,
    });

class $$DevotionsTableFilterComposer
    extends Composer<_$AppDb, $DevotionsTable> {
  $$DevotionsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scriptureRef => $composableBuilder(
    column: $table.scriptureRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevotionsTableOrderingComposer
    extends Composer<_$AppDb, $DevotionsTable> {
  $$DevotionsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scriptureRef => $composableBuilder(
    column: $table.scriptureRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevotionsTableAnnotationComposer
    extends Composer<_$AppDb, $DevotionsTable> {
  $$DevotionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get scriptureRef => $composableBuilder(
    column: $table.scriptureRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );
}

class $$DevotionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $DevotionsTable,
          DevotionRow,
          $$DevotionsTableFilterComposer,
          $$DevotionsTableOrderingComposer,
          $$DevotionsTableAnnotationComposer,
          $$DevotionsTableCreateCompanionBuilder,
          $$DevotionsTableUpdateCompanionBuilder,
          (DevotionRow, BaseReferences<_$AppDb, $DevotionsTable, DevotionRow>),
          DevotionRow,
          PrefetchHooks Function()
        > {
  $$DevotionsTableTableManager(_$AppDb db, $DevotionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevotionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevotionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevotionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> scriptureRef = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevotionsCompanion(
                id: id,
                title: title,
                body: body,
                scriptureRef: scriptureRef,
                publishedAt: publishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                Value<String?> scriptureRef = const Value.absent(),
                required DateTime publishedAt,
                Value<int> rowid = const Value.absent(),
              }) => DevotionsCompanion.insert(
                id: id,
                title: title,
                body: body,
                scriptureRef: scriptureRef,
                publishedAt: publishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevotionsTable, DevotionRow>(table),
                  BaseReferences<_$AppDb, $DevotionsTable, DevotionRow>(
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

typedef $$DevotionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $DevotionsTable,
      DevotionRow,
      $$DevotionsTableFilterComposer,
      $$DevotionsTableOrderingComposer,
      $$DevotionsTableAnnotationComposer,
      $$DevotionsTableCreateCompanionBuilder,
      $$DevotionsTableUpdateCompanionBuilder,
      (DevotionRow, BaseReferences<_$AppDb, $DevotionsTable, DevotionRow>),
      DevotionRow,
      PrefetchHooks Function()
    >;
typedef $$PrayerRequestsTableCreateCompanionBuilder =
    PrayerRequestsCompanion Function({
      required String id,
      Value<String?> authorId,
      Value<String?> authorName,
      required String body,
      Value<bool> isAnswered,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PrayerRequestsTableUpdateCompanionBuilder =
    PrayerRequestsCompanion Function({
      Value<String> id,
      Value<String?> authorId,
      Value<String?> authorName,
      Value<String> body,
      Value<bool> isAnswered,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PrayerRequestsTableFilterComposer
    extends Composer<_$AppDb, $PrayerRequestsTable> {
  $$PrayerRequestsTableFilterComposer({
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

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAnswered => $composableBuilder(
    column: $table.isAnswered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerRequestsTableOrderingComposer
    extends Composer<_$AppDb, $PrayerRequestsTable> {
  $$PrayerRequestsTableOrderingComposer({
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

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAnswered => $composableBuilder(
    column: $table.isAnswered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerRequestsTableAnnotationComposer
    extends Composer<_$AppDb, $PrayerRequestsTable> {
  $$PrayerRequestsTableAnnotationComposer({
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

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get isAnswered => $composableBuilder(
    column: $table.isAnswered,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PrayerRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $PrayerRequestsTable,
          PrayerRequestRow,
          $$PrayerRequestsTableFilterComposer,
          $$PrayerRequestsTableOrderingComposer,
          $$PrayerRequestsTableAnnotationComposer,
          $$PrayerRequestsTableCreateCompanionBuilder,
          $$PrayerRequestsTableUpdateCompanionBuilder,
          (
            PrayerRequestRow,
            BaseReferences<_$AppDb, $PrayerRequestsTable, PrayerRequestRow>,
          ),
          PrayerRequestRow,
          PrefetchHooks Function()
        > {
  $$PrayerRequestsTableTableManager(_$AppDb db, $PrayerRequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> authorId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> isAnswered = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrayerRequestsCompanion(
                id: id,
                authorId: authorId,
                authorName: authorName,
                body: body,
                isAnswered: isAnswered,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> authorId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                required String body,
                Value<bool> isAnswered = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PrayerRequestsCompanion.insert(
                id: id,
                authorId: authorId,
                authorName: authorName,
                body: body,
                isAnswered: isAnswered,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerRequestsTable, PrayerRequestRow>(table),
                  BaseReferences<
                    _$AppDb,
                    $PrayerRequestsTable,
                    PrayerRequestRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $PrayerRequestsTable,
      PrayerRequestRow,
      $$PrayerRequestsTableFilterComposer,
      $$PrayerRequestsTableOrderingComposer,
      $$PrayerRequestsTableAnnotationComposer,
      $$PrayerRequestsTableCreateCompanionBuilder,
      $$PrayerRequestsTableUpdateCompanionBuilder,
      (
        PrayerRequestRow,
        BaseReferences<_$AppDb, $PrayerRequestsTable, PrayerRequestRow>,
      ),
      PrayerRequestRow,
      PrefetchHooks Function()
    >;
typedef $$AnnouncementsTableCreateCompanionBuilder =
    AnnouncementsCompanion Function({
      required String id,
      required String title,
      required String body,
      Value<bool> pinned,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AnnouncementsTableUpdateCompanionBuilder =
    AnnouncementsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> body,
      Value<bool> pinned,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AnnouncementsTableFilterComposer
    extends Composer<_$AppDb, $AnnouncementsTable> {
  $$AnnouncementsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnouncementsTableOrderingComposer
    extends Composer<_$AppDb, $AnnouncementsTable> {
  $$AnnouncementsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnouncementsTableAnnotationComposer
    extends Composer<_$AppDb, $AnnouncementsTable> {
  $$AnnouncementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AnnouncementsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $AnnouncementsTable,
          AnnouncementRow,
          $$AnnouncementsTableFilterComposer,
          $$AnnouncementsTableOrderingComposer,
          $$AnnouncementsTableAnnotationComposer,
          $$AnnouncementsTableCreateCompanionBuilder,
          $$AnnouncementsTableUpdateCompanionBuilder,
          (
            AnnouncementRow,
            BaseReferences<_$AppDb, $AnnouncementsTable, AnnouncementRow>,
          ),
          AnnouncementRow,
          PrefetchHooks Function()
        > {
  $$AnnouncementsTableTableManager(_$AppDb db, $AnnouncementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnouncementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementsCompanion(
                id: id,
                title: title,
                body: body,
                pinned: pinned,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                Value<bool> pinned = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementsCompanion.insert(
                id: id,
                title: title,
                body: body,
                pinned: pinned,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnouncementsTable, AnnouncementRow>(table),
                  BaseReferences<_$AppDb, $AnnouncementsTable, AnnouncementRow>(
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

typedef $$AnnouncementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $AnnouncementsTable,
      AnnouncementRow,
      $$AnnouncementsTableFilterComposer,
      $$AnnouncementsTableOrderingComposer,
      $$AnnouncementsTableAnnotationComposer,
      $$AnnouncementsTableCreateCompanionBuilder,
      $$AnnouncementsTableUpdateCompanionBuilder,
      (
        AnnouncementRow,
        BaseReferences<_$AppDb, $AnnouncementsTable, AnnouncementRow>,
      ),
      AnnouncementRow,
      PrefetchHooks Function()
    >;
typedef $$SongNotesTableCreateCompanionBuilder =
    SongNotesCompanion Function({
      required String id,
      required String songId,
      Value<String?> authorId,
      Value<String?> authorName,
      required String body,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SongNotesTableUpdateCompanionBuilder =
    SongNotesCompanion Function({
      Value<String> id,
      Value<String> songId,
      Value<String?> authorId,
      Value<String?> authorName,
      Value<String> body,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SongNotesTableFilterComposer
    extends Composer<_$AppDb, $SongNotesTable> {
  $$SongNotesTableFilterComposer({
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

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongNotesTableOrderingComposer
    extends Composer<_$AppDb, $SongNotesTable> {
  $$SongNotesTableOrderingComposer({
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

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongNotesTableAnnotationComposer
    extends Composer<_$AppDb, $SongNotesTable> {
  $$SongNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SongNotesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SongNotesTable,
          SongNoteRow,
          $$SongNotesTableFilterComposer,
          $$SongNotesTableOrderingComposer,
          $$SongNotesTableAnnotationComposer,
          $$SongNotesTableCreateCompanionBuilder,
          $$SongNotesTableUpdateCompanionBuilder,
          (SongNoteRow, BaseReferences<_$AppDb, $SongNotesTable, SongNoteRow>),
          SongNoteRow,
          PrefetchHooks Function()
        > {
  $$SongNotesTableTableManager(_$AppDb db, $SongNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<String?> authorId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongNotesCompanion(
                id: id,
                songId: songId,
                authorId: authorId,
                authorName: authorName,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String songId,
                Value<String?> authorId = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                required String body,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SongNotesCompanion.insert(
                id: id,
                songId: songId,
                authorId: authorId,
                authorName: authorName,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongNotesTable, SongNoteRow>(table),
                  BaseReferences<_$AppDb, $SongNotesTable, SongNoteRow>(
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

typedef $$SongNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SongNotesTable,
      SongNoteRow,
      $$SongNotesTableFilterComposer,
      $$SongNotesTableOrderingComposer,
      $$SongNotesTableAnnotationComposer,
      $$SongNotesTableCreateCompanionBuilder,
      $$SongNotesTableUpdateCompanionBuilder,
      (SongNoteRow, BaseReferences<_$AppDb, $SongNotesTable, SongNoteRow>),
      SongNoteRow,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$SetlistsTableTableManager get setlists =>
      $$SetlistsTableTableManager(_db, _db.setlists);
  $$SetlistSongsTableTableManager get setlistSongs =>
      $$SetlistSongsTableTableManager(_db, _db.setlistSongs);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$ScheduleAssignmentsTableTableManager get scheduleAssignments =>
      $$ScheduleAssignmentsTableTableManager(_db, _db.scheduleAssignments);
  $$UnavailableDatesTableTableManager get unavailableDates =>
      $$UnavailableDatesTableTableManager(_db, _db.unavailableDates);
  $$DevotionsTableTableManager get devotions =>
      $$DevotionsTableTableManager(_db, _db.devotions);
  $$PrayerRequestsTableTableManager get prayerRequests =>
      $$PrayerRequestsTableTableManager(_db, _db.prayerRequests);
  $$AnnouncementsTableTableManager get announcements =>
      $$AnnouncementsTableTableManager(_db, _db.announcements);
  $$SongNotesTableTableManager get songNotes =>
      $$SongNotesTableTableManager(_db, _db.songNotes);
}
