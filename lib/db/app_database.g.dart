// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StudyCardsTable extends StudyCards
    with TableInfo<$StudyCardsTable, StudyCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _facetKeyMeta = const VerificationMeta(
    'facetKey',
  );
  @override
  late final GeneratedColumn<String> facetKey = GeneratedColumn<String>(
    'facet_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<DateTime> due = GeneratedColumn<DateTime>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReviewMeta = const VerificationMeta(
    'lastReview',
  );
  @override
  late final GeneratedColumn<DateTime> lastReview = GeneratedColumn<DateTime>(
    'last_review',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastExerciseTypeMeta = const VerificationMeta(
    'lastExerciseType',
  );
  @override
  late final GeneratedColumn<String> lastExerciseType = GeneratedColumn<String>(
    'last_exercise_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _leechPromptedAtMeta = const VerificationMeta(
    'leechPromptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> leechPromptedAt =
      GeneratedColumn<DateTime>(
        'leech_prompted_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    facetKey,
    state,
    due,
    stability,
    difficulty,
    step,
    lastReview,
    lapses,
    reps,
    suspended,
    lastExerciseType,
    createdAt,
    leechPromptedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyCardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('facet_key')) {
      context.handle(
        _facetKeyMeta,
        facetKey.isAcceptableOrUnknown(data['facet_key']!, _facetKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_facetKeyMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('last_review')) {
      context.handle(
        _lastReviewMeta,
        lastReview.isAcceptableOrUnknown(data['last_review']!, _lastReviewMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    if (data.containsKey('last_exercise_type')) {
      context.handle(
        _lastExerciseTypeMeta,
        lastExerciseType.isAcceptableOrUnknown(
          data['last_exercise_type']!,
          _lastExerciseTypeMeta,
        ),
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
    if (data.containsKey('leech_prompted_at')) {
      context.handle(
        _leechPromptedAtMeta,
        leechPromptedAt.isAcceptableOrUnknown(
          data['leech_prompted_at']!,
          _leechPromptedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyCardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      facetKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}facet_key'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      lastReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review'],
      ),
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
      lastExerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_exercise_type'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      leechPromptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}leech_prompted_at'],
      ),
    );
  }

  @override
  $StudyCardsTable createAlias(String alias) {
    return $StudyCardsTable(attachedDatabase, alias);
  }
}

class StudyCardRow extends DataClass implements Insertable<StudyCardRow> {
  /// `"$itemId|${facet.key}"`.
  final String id;
  final String itemId;
  final String facetKey;

  /// `CardState.index`.
  final int state;
  final DateTime due;
  final double? stability;
  final double? difficulty;
  final int? step;
  final DateTime? lastReview;
  final int lapses;
  final int reps;
  final bool suspended;
  final String? lastExerciseType;
  final DateTime createdAt;

  /// When the one-off "Make it stick" sheet was shown (§4.7).
  final DateTime? leechPromptedAt;
  const StudyCardRow({
    required this.id,
    required this.itemId,
    required this.facetKey,
    required this.state,
    required this.due,
    this.stability,
    this.difficulty,
    this.step,
    this.lastReview,
    required this.lapses,
    required this.reps,
    required this.suspended,
    this.lastExerciseType,
    required this.createdAt,
    this.leechPromptedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['facet_key'] = Variable<String>(facetKey);
    map['state'] = Variable<int>(state);
    map['due'] = Variable<DateTime>(due);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<int>(step);
    }
    if (!nullToAbsent || lastReview != null) {
      map['last_review'] = Variable<DateTime>(lastReview);
    }
    map['lapses'] = Variable<int>(lapses);
    map['reps'] = Variable<int>(reps);
    map['suspended'] = Variable<bool>(suspended);
    if (!nullToAbsent || lastExerciseType != null) {
      map['last_exercise_type'] = Variable<String>(lastExerciseType);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || leechPromptedAt != null) {
      map['leech_prompted_at'] = Variable<DateTime>(leechPromptedAt);
    }
    return map;
  }

  StudyCardsCompanion toCompanion(bool nullToAbsent) {
    return StudyCardsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      facetKey: Value(facetKey),
      state: Value(state),
      due: Value(due),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      lastReview: lastReview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReview),
      lapses: Value(lapses),
      reps: Value(reps),
      suspended: Value(suspended),
      lastExerciseType: lastExerciseType == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExerciseType),
      createdAt: Value(createdAt),
      leechPromptedAt: leechPromptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(leechPromptedAt),
    );
  }

  factory StudyCardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyCardRow(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      facetKey: serializer.fromJson<String>(json['facetKey']),
      state: serializer.fromJson<int>(json['state']),
      due: serializer.fromJson<DateTime>(json['due']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      step: serializer.fromJson<int?>(json['step']),
      lastReview: serializer.fromJson<DateTime?>(json['lastReview']),
      lapses: serializer.fromJson<int>(json['lapses']),
      reps: serializer.fromJson<int>(json['reps']),
      suspended: serializer.fromJson<bool>(json['suspended']),
      lastExerciseType: serializer.fromJson<String?>(json['lastExerciseType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      leechPromptedAt: serializer.fromJson<DateTime?>(json['leechPromptedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'facetKey': serializer.toJson<String>(facetKey),
      'state': serializer.toJson<int>(state),
      'due': serializer.toJson<DateTime>(due),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'step': serializer.toJson<int?>(step),
      'lastReview': serializer.toJson<DateTime?>(lastReview),
      'lapses': serializer.toJson<int>(lapses),
      'reps': serializer.toJson<int>(reps),
      'suspended': serializer.toJson<bool>(suspended),
      'lastExerciseType': serializer.toJson<String?>(lastExerciseType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'leechPromptedAt': serializer.toJson<DateTime?>(leechPromptedAt),
    };
  }

  StudyCardRow copyWith({
    String? id,
    String? itemId,
    String? facetKey,
    int? state,
    DateTime? due,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<int?> step = const Value.absent(),
    Value<DateTime?> lastReview = const Value.absent(),
    int? lapses,
    int? reps,
    bool? suspended,
    Value<String?> lastExerciseType = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> leechPromptedAt = const Value.absent(),
  }) => StudyCardRow(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    facetKey: facetKey ?? this.facetKey,
    state: state ?? this.state,
    due: due ?? this.due,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    step: step.present ? step.value : this.step,
    lastReview: lastReview.present ? lastReview.value : this.lastReview,
    lapses: lapses ?? this.lapses,
    reps: reps ?? this.reps,
    suspended: suspended ?? this.suspended,
    lastExerciseType: lastExerciseType.present
        ? lastExerciseType.value
        : this.lastExerciseType,
    createdAt: createdAt ?? this.createdAt,
    leechPromptedAt: leechPromptedAt.present
        ? leechPromptedAt.value
        : this.leechPromptedAt,
  );
  StudyCardRow copyWithCompanion(StudyCardsCompanion data) {
    return StudyCardRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      facetKey: data.facetKey.present ? data.facetKey.value : this.facetKey,
      state: data.state.present ? data.state.value : this.state,
      due: data.due.present ? data.due.value : this.due,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      step: data.step.present ? data.step.value : this.step,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      reps: data.reps.present ? data.reps.value : this.reps,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
      lastExerciseType: data.lastExerciseType.present
          ? data.lastExerciseType.value
          : this.lastExerciseType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      leechPromptedAt: data.leechPromptedAt.present
          ? data.leechPromptedAt.value
          : this.leechPromptedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyCardRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('facetKey: $facetKey, ')
          ..write('state: $state, ')
          ..write('due: $due, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('lastReview: $lastReview, ')
          ..write('lapses: $lapses, ')
          ..write('reps: $reps, ')
          ..write('suspended: $suspended, ')
          ..write('lastExerciseType: $lastExerciseType, ')
          ..write('createdAt: $createdAt, ')
          ..write('leechPromptedAt: $leechPromptedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    facetKey,
    state,
    due,
    stability,
    difficulty,
    step,
    lastReview,
    lapses,
    reps,
    suspended,
    lastExerciseType,
    createdAt,
    leechPromptedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyCardRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.facetKey == this.facetKey &&
          other.state == this.state &&
          other.due == this.due &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.step == this.step &&
          other.lastReview == this.lastReview &&
          other.lapses == this.lapses &&
          other.reps == this.reps &&
          other.suspended == this.suspended &&
          other.lastExerciseType == this.lastExerciseType &&
          other.createdAt == this.createdAt &&
          other.leechPromptedAt == this.leechPromptedAt);
}

class StudyCardsCompanion extends UpdateCompanion<StudyCardRow> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> facetKey;
  final Value<int> state;
  final Value<DateTime> due;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int?> step;
  final Value<DateTime?> lastReview;
  final Value<int> lapses;
  final Value<int> reps;
  final Value<bool> suspended;
  final Value<String?> lastExerciseType;
  final Value<DateTime> createdAt;
  final Value<DateTime?> leechPromptedAt;
  final Value<int> rowid;
  const StudyCardsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.facetKey = const Value.absent(),
    this.state = const Value.absent(),
    this.due = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.lapses = const Value.absent(),
    this.reps = const Value.absent(),
    this.suspended = const Value.absent(),
    this.lastExerciseType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.leechPromptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyCardsCompanion.insert({
    required String id,
    required String itemId,
    required String facetKey,
    required int state,
    required DateTime due,
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.step = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.lapses = const Value.absent(),
    this.reps = const Value.absent(),
    this.suspended = const Value.absent(),
    this.lastExerciseType = const Value.absent(),
    required DateTime createdAt,
    this.leechPromptedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       facetKey = Value(facetKey),
       state = Value(state),
       due = Value(due),
       createdAt = Value(createdAt);
  static Insertable<StudyCardRow> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? facetKey,
    Expression<int>? state,
    Expression<DateTime>? due,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? step,
    Expression<DateTime>? lastReview,
    Expression<int>? lapses,
    Expression<int>? reps,
    Expression<bool>? suspended,
    Expression<String>? lastExerciseType,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? leechPromptedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (facetKey != null) 'facet_key': facetKey,
      if (state != null) 'state': state,
      if (due != null) 'due': due,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (step != null) 'step': step,
      if (lastReview != null) 'last_review': lastReview,
      if (lapses != null) 'lapses': lapses,
      if (reps != null) 'reps': reps,
      if (suspended != null) 'suspended': suspended,
      if (lastExerciseType != null) 'last_exercise_type': lastExerciseType,
      if (createdAt != null) 'created_at': createdAt,
      if (leechPromptedAt != null) 'leech_prompted_at': leechPromptedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyCardsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? facetKey,
    Value<int>? state,
    Value<DateTime>? due,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int?>? step,
    Value<DateTime?>? lastReview,
    Value<int>? lapses,
    Value<int>? reps,
    Value<bool>? suspended,
    Value<String?>? lastExerciseType,
    Value<DateTime>? createdAt,
    Value<DateTime?>? leechPromptedAt,
    Value<int>? rowid,
  }) {
    return StudyCardsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      facetKey: facetKey ?? this.facetKey,
      state: state ?? this.state,
      due: due ?? this.due,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      step: step ?? this.step,
      lastReview: lastReview ?? this.lastReview,
      lapses: lapses ?? this.lapses,
      reps: reps ?? this.reps,
      suspended: suspended ?? this.suspended,
      lastExerciseType: lastExerciseType ?? this.lastExerciseType,
      createdAt: createdAt ?? this.createdAt,
      leechPromptedAt: leechPromptedAt ?? this.leechPromptedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (facetKey.present) {
      map['facet_key'] = Variable<String>(facetKey.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (due.present) {
      map['due'] = Variable<DateTime>(due.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<DateTime>(lastReview.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (lastExerciseType.present) {
      map['last_exercise_type'] = Variable<String>(lastExerciseType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (leechPromptedAt.present) {
      map['leech_prompted_at'] = Variable<DateTime>(leechPromptedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyCardsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('facetKey: $facetKey, ')
          ..write('state: $state, ')
          ..write('due: $due, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('step: $step, ')
          ..write('lastReview: $lastReview, ')
          ..write('lapses: $lapses, ')
          ..write('reps: $reps, ')
          ..write('suspended: $suspended, ')
          ..write('lastExerciseType: $lastExerciseType, ')
          ..write('createdAt: $createdAt, ')
          ..write('leechPromptedAt: $leechPromptedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evaluationMeta = const VerificationMeta(
    'evaluation',
  );
  @override
  late final GeneratedColumn<String> evaluation = GeneratedColumn<String>(
    'evaluation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMsMeta = const VerificationMeta(
    'responseMs',
  );
  @override
  late final GeneratedColumn<int> responseMs = GeneratedColumn<int>(
    'response_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateBeforeMeta = const VerificationMeta(
    'stateBefore',
  );
  @override
  late final GeneratedColumn<int> stateBefore = GeneratedColumn<int>(
    'state_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstAttemptMeta = const VerificationMeta(
    'firstAttempt',
  );
  @override
  late final GeneratedColumn<bool> firstAttempt = GeneratedColumn<bool>(
    'first_attempt',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_attempt" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    itemId,
    rating,
    exerciseType,
    evaluation,
    responseMs,
    reviewedAt,
    sessionId,
    stateBefore,
    firstAttempt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseTypeMeta);
    }
    if (data.containsKey('evaluation')) {
      context.handle(
        _evaluationMeta,
        evaluation.isAcceptableOrUnknown(data['evaluation']!, _evaluationMeta),
      );
    } else if (isInserting) {
      context.missing(_evaluationMeta);
    }
    if (data.containsKey('response_ms')) {
      context.handle(
        _responseMsMeta,
        responseMs.isAcceptableOrUnknown(data['response_ms']!, _responseMsMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMsMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('state_before')) {
      context.handle(
        _stateBeforeMeta,
        stateBefore.isAcceptableOrUnknown(
          data['state_before']!,
          _stateBeforeMeta,
        ),
      );
    }
    if (data.containsKey('first_attempt')) {
      context.handle(
        _firstAttemptMeta,
        firstAttempt.isAcceptableOrUnknown(
          data['first_attempt']!,
          _firstAttemptMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      evaluation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evaluation'],
      )!,
      responseMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_ms'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      stateBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state_before'],
      ),
      firstAttempt: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first_attempt'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final int id;
  final String? cardId;
  final String itemId;

  /// `Rating.index`, or null when the attempt did not rate FSRS (retry,
  /// practice-only exercise).
  final int? rating;
  final String exerciseType;

  /// correct / almost / wrong / override.
  final String evaluation;
  final int responseMs;
  final DateTime reviewedAt;
  final String? sessionId;

  /// `CardState.index` before this review (for true retention).
  final int? stateBefore;

  /// False for retry-queue repeats within a session.
  final bool firstAttempt;
  const ReviewLogRow({
    required this.id,
    this.cardId,
    required this.itemId,
    this.rating,
    required this.exerciseType,
    required this.evaluation,
    required this.responseMs,
    required this.reviewedAt,
    this.sessionId,
    this.stateBefore,
    required this.firstAttempt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<String>(cardId);
    }
    map['item_id'] = Variable<String>(itemId);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['exercise_type'] = Variable<String>(exerciseType);
    map['evaluation'] = Variable<String>(evaluation);
    map['response_ms'] = Variable<int>(responseMs);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || stateBefore != null) {
      map['state_before'] = Variable<int>(stateBefore);
    }
    map['first_attempt'] = Variable<bool>(firstAttempt);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      itemId: Value(itemId),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      exerciseType: Value(exerciseType),
      evaluation: Value(evaluation),
      responseMs: Value(responseMs),
      reviewedAt: Value(reviewedAt),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      stateBefore: stateBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(stateBefore),
      firstAttempt: Value(firstAttempt),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<String?>(json['cardId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      rating: serializer.fromJson<int?>(json['rating']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      evaluation: serializer.fromJson<String>(json['evaluation']),
      responseMs: serializer.fromJson<int>(json['responseMs']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      stateBefore: serializer.fromJson<int?>(json['stateBefore']),
      firstAttempt: serializer.fromJson<bool>(json['firstAttempt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<String?>(cardId),
      'itemId': serializer.toJson<String>(itemId),
      'rating': serializer.toJson<int?>(rating),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'evaluation': serializer.toJson<String>(evaluation),
      'responseMs': serializer.toJson<int>(responseMs),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'sessionId': serializer.toJson<String?>(sessionId),
      'stateBefore': serializer.toJson<int?>(stateBefore),
      'firstAttempt': serializer.toJson<bool>(firstAttempt),
    };
  }

  ReviewLogRow copyWith({
    int? id,
    Value<String?> cardId = const Value.absent(),
    String? itemId,
    Value<int?> rating = const Value.absent(),
    String? exerciseType,
    String? evaluation,
    int? responseMs,
    DateTime? reviewedAt,
    Value<String?> sessionId = const Value.absent(),
    Value<int?> stateBefore = const Value.absent(),
    bool? firstAttempt,
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId.present ? cardId.value : this.cardId,
    itemId: itemId ?? this.itemId,
    rating: rating.present ? rating.value : this.rating,
    exerciseType: exerciseType ?? this.exerciseType,
    evaluation: evaluation ?? this.evaluation,
    responseMs: responseMs ?? this.responseMs,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    stateBefore: stateBefore.present ? stateBefore.value : this.stateBefore,
    firstAttempt: firstAttempt ?? this.firstAttempt,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      rating: data.rating.present ? data.rating.value : this.rating,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      evaluation: data.evaluation.present
          ? data.evaluation.value
          : this.evaluation,
      responseMs: data.responseMs.present
          ? data.responseMs.value
          : this.responseMs,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      stateBefore: data.stateBefore.present
          ? data.stateBefore.value
          : this.stateBefore,
      firstAttempt: data.firstAttempt.present
          ? data.firstAttempt.value
          : this.firstAttempt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('itemId: $itemId, ')
          ..write('rating: $rating, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('evaluation: $evaluation, ')
          ..write('responseMs: $responseMs, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('sessionId: $sessionId, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('firstAttempt: $firstAttempt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    itemId,
    rating,
    exerciseType,
    evaluation,
    responseMs,
    reviewedAt,
    sessionId,
    stateBefore,
    firstAttempt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.itemId == this.itemId &&
          other.rating == this.rating &&
          other.exerciseType == this.exerciseType &&
          other.evaluation == this.evaluation &&
          other.responseMs == this.responseMs &&
          other.reviewedAt == this.reviewedAt &&
          other.sessionId == this.sessionId &&
          other.stateBefore == this.stateBefore &&
          other.firstAttempt == this.firstAttempt);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<int> id;
  final Value<String?> cardId;
  final Value<String> itemId;
  final Value<int?> rating;
  final Value<String> exerciseType;
  final Value<String> evaluation;
  final Value<int> responseMs;
  final Value<DateTime> reviewedAt;
  final Value<String?> sessionId;
  final Value<int?> stateBefore;
  final Value<bool> firstAttempt;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rating = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.evaluation = const Value.absent(),
    this.responseMs = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.stateBefore = const Value.absent(),
    this.firstAttempt = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    required String itemId,
    this.rating = const Value.absent(),
    required String exerciseType,
    required String evaluation,
    required int responseMs,
    required DateTime reviewedAt,
    this.sessionId = const Value.absent(),
    this.stateBefore = const Value.absent(),
    this.firstAttempt = const Value.absent(),
  }) : itemId = Value(itemId),
       exerciseType = Value(exerciseType),
       evaluation = Value(evaluation),
       responseMs = Value(responseMs),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewLogRow> custom({
    Expression<int>? id,
    Expression<String>? cardId,
    Expression<String>? itemId,
    Expression<int>? rating,
    Expression<String>? exerciseType,
    Expression<String>? evaluation,
    Expression<int>? responseMs,
    Expression<DateTime>? reviewedAt,
    Expression<String>? sessionId,
    Expression<int>? stateBefore,
    Expression<bool>? firstAttempt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (itemId != null) 'item_id': itemId,
      if (rating != null) 'rating': rating,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (evaluation != null) 'evaluation': evaluation,
      if (responseMs != null) 'response_ms': responseMs,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (sessionId != null) 'session_id': sessionId,
      if (stateBefore != null) 'state_before': stateBefore,
      if (firstAttempt != null) 'first_attempt': firstAttempt,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<int>? id,
    Value<String?>? cardId,
    Value<String>? itemId,
    Value<int?>? rating,
    Value<String>? exerciseType,
    Value<String>? evaluation,
    Value<int>? responseMs,
    Value<DateTime>? reviewedAt,
    Value<String?>? sessionId,
    Value<int?>? stateBefore,
    Value<bool>? firstAttempt,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      itemId: itemId ?? this.itemId,
      rating: rating ?? this.rating,
      exerciseType: exerciseType ?? this.exerciseType,
      evaluation: evaluation ?? this.evaluation,
      responseMs: responseMs ?? this.responseMs,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      sessionId: sessionId ?? this.sessionId,
      stateBefore: stateBefore ?? this.stateBefore,
      firstAttempt: firstAttempt ?? this.firstAttempt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (evaluation.present) {
      map['evaluation'] = Variable<String>(evaluation.value);
    }
    if (responseMs.present) {
      map['response_ms'] = Variable<int>(responseMs.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (stateBefore.present) {
      map['state_before'] = Variable<int>(stateBefore.value);
    }
    if (firstAttempt.present) {
      map['first_attempt'] = Variable<bool>(firstAttempt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('itemId: $itemId, ')
          ..write('rating: $rating, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('evaluation: $evaluation, ')
          ..write('responseMs: $responseMs, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('sessionId: $sessionId, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('firstAttempt: $firstAttempt')
          ..write(')'))
        .toString();
  }
}

class $ItemNotesTable extends ItemNotes
    with TableInfo<$ItemNotesTable, ItemNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mnemonicMeta = const VerificationMeta(
    'mnemonic',
  );
  @override
  late final GeneratedColumn<String> mnemonic = GeneratedColumn<String>(
    'mnemonic',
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
  List<GeneratedColumn> get $columns => [itemId, mnemonic, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('mnemonic')) {
      context.handle(
        _mnemonicMeta,
        mnemonic.isAcceptableOrUnknown(data['mnemonic']!, _mnemonicMeta),
      );
    } else if (isInserting) {
      context.missing(_mnemonicMeta);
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
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  ItemNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemNoteRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      mnemonic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mnemonic'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ItemNotesTable createAlias(String alias) {
    return $ItemNotesTable(attachedDatabase, alias);
  }
}

class ItemNoteRow extends DataClass implements Insertable<ItemNoteRow> {
  final String itemId;
  final String mnemonic;
  final DateTime updatedAt;
  const ItemNoteRow({
    required this.itemId,
    required this.mnemonic,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['mnemonic'] = Variable<String>(mnemonic);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ItemNotesCompanion toCompanion(bool nullToAbsent) {
    return ItemNotesCompanion(
      itemId: Value(itemId),
      mnemonic: Value(mnemonic),
      updatedAt: Value(updatedAt),
    );
  }

  factory ItemNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemNoteRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      mnemonic: serializer.fromJson<String>(json['mnemonic']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'mnemonic': serializer.toJson<String>(mnemonic),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ItemNoteRow copyWith({
    String? itemId,
    String? mnemonic,
    DateTime? updatedAt,
  }) => ItemNoteRow(
    itemId: itemId ?? this.itemId,
    mnemonic: mnemonic ?? this.mnemonic,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ItemNoteRow copyWithCompanion(ItemNotesCompanion data) {
    return ItemNoteRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      mnemonic: data.mnemonic.present ? data.mnemonic.value : this.mnemonic,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemNoteRow(')
          ..write('itemId: $itemId, ')
          ..write('mnemonic: $mnemonic, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, mnemonic, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemNoteRow &&
          other.itemId == this.itemId &&
          other.mnemonic == this.mnemonic &&
          other.updatedAt == this.updatedAt);
}

class ItemNotesCompanion extends UpdateCompanion<ItemNoteRow> {
  final Value<String> itemId;
  final Value<String> mnemonic;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ItemNotesCompanion({
    this.itemId = const Value.absent(),
    this.mnemonic = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemNotesCompanion.insert({
    required String itemId,
    required String mnemonic,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       mnemonic = Value(mnemonic),
       updatedAt = Value(updatedAt);
  static Insertable<ItemNoteRow> custom({
    Expression<String>? itemId,
    Expression<String>? mnemonic,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (mnemonic != null) 'mnemonic': mnemonic,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemNotesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? mnemonic,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ItemNotesCompanion(
      itemId: itemId ?? this.itemId,
      mnemonic: mnemonic ?? this.mnemonic,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (mnemonic.present) {
      map['mnemonic'] = Variable<String>(mnemonic.value);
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
    return (StringBuffer('ItemNotesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('mnemonic: $mnemonic, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemsDoneMeta = const VerificationMeta(
    'itemsDone',
  );
  @override
  late final GeneratedColumn<int> itemsDone = GeneratedColumn<int>(
    'items_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctFirstTryMeta = const VerificationMeta(
    'correctFirstTry',
  );
  @override
  late final GeneratedColumn<int> correctFirstTry = GeneratedColumn<int>(
    'correct_first_try',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    kind,
    itemsDone,
    correctFirstTry,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('items_done')) {
      context.handle(
        _itemsDoneMeta,
        itemsDone.isAcceptableOrUnknown(data['items_done']!, _itemsDoneMeta),
      );
    }
    if (data.containsKey('correct_first_try')) {
      context.handle(
        _correctFirstTryMeta,
        correctFirstTry.isAcceptableOrUnknown(
          data['correct_first_try']!,
          _correctFirstTryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      itemsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}items_done'],
      )!,
      correctFirstTry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_first_try'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// `SessionKind.name`: general / topic / quick / soundlab / catchup / weak.
  final String kind;
  final int itemsDone;
  final int correctFirstTry;
  const SessionRow({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.kind,
    required this.itemsDone,
    required this.correctFirstTry,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['kind'] = Variable<String>(kind);
    map['items_done'] = Variable<int>(itemsDone);
    map['correct_first_try'] = Variable<int>(correctFirstTry);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      kind: Value(kind),
      itemsDone: Value(itemsDone),
      correctFirstTry: Value(correctFirstTry),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      kind: serializer.fromJson<String>(json['kind']),
      itemsDone: serializer.fromJson<int>(json['itemsDone']),
      correctFirstTry: serializer.fromJson<int>(json['correctFirstTry']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'kind': serializer.toJson<String>(kind),
      'itemsDone': serializer.toJson<int>(itemsDone),
      'correctFirstTry': serializer.toJson<int>(correctFirstTry),
    };
  }

  SessionRow copyWith({
    String? id,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? kind,
    int? itemsDone,
    int? correctFirstTry,
  }) => SessionRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    kind: kind ?? this.kind,
    itemsDone: itemsDone ?? this.itemsDone,
    correctFirstTry: correctFirstTry ?? this.correctFirstTry,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      itemsDone: data.itemsDone.present ? data.itemsDone.value : this.itemsDone,
      correctFirstTry: data.correctFirstTry.present
          ? data.correctFirstTry.value
          : this.correctFirstTry,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('kind: $kind, ')
          ..write('itemsDone: $itemsDone, ')
          ..write('correctFirstTry: $correctFirstTry')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startedAt, endedAt, kind, itemsDone, correctFirstTry);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.kind == this.kind &&
          other.itemsDone == this.itemsDone &&
          other.correctFirstTry == this.correctFirstTry);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> kind;
  final Value<int> itemsDone;
  final Value<int> correctFirstTry;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.itemsDone = const Value.absent(),
    this.correctFirstTry = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String id,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required String kind,
    this.itemsDone = const Value.absent(),
    this.correctFirstTry = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       kind = Value(kind);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? kind,
    Expression<int>? itemsDone,
    Expression<int>? correctFirstTry,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (kind != null) 'kind': kind,
      if (itemsDone != null) 'items_done': itemsDone,
      if (correctFirstTry != null) 'correct_first_try': correctFirstTry,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? kind,
    Value<int>? itemsDone,
    Value<int>? correctFirstTry,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      kind: kind ?? this.kind,
      itemsDone: itemsDone ?? this.itemsDone,
      correctFirstTry: correctFirstTry ?? this.correctFirstTry,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (itemsDone.present) {
      map['items_done'] = Variable<int>(itemsDone.value);
    }
    if (correctFirstTry.present) {
      map['correct_first_try'] = Variable<int>(correctFirstTry.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('kind: $kind, ')
          ..write('itemsDone: $itemsDone, ')
          ..write('correctFirstTry: $correctFirstTry, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpeechAttemptsTable extends SpeechAttempts
    with TableInfo<$SpeechAttemptsTable, SpeechAttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeechAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedMeta = const VerificationMeta(
    'matched',
  );
  @override
  late final GeneratedColumn<bool> matched = GeneratedColumn<bool>(
    'matched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("matched" IN (0, 1))',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, itemId, transcript, matched, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speech_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeechAttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    } else if (isInserting) {
      context.missing(_transcriptMeta);
    }
    if (data.containsKey('matched')) {
      context.handle(
        _matchedMeta,
        matched.isAcceptableOrUnknown(data['matched']!, _matchedMeta),
      );
    } else if (isInserting) {
      context.missing(_matchedMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpeechAttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeechAttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      matched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}matched'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $SpeechAttemptsTable createAlias(String alias) {
    return $SpeechAttemptsTable(attachedDatabase, alias);
  }
}

class SpeechAttemptRow extends DataClass
    implements Insertable<SpeechAttemptRow> {
  final int id;
  final String itemId;
  final String transcript;
  final bool matched;
  final DateTime at;
  const SpeechAttemptRow({
    required this.id,
    required this.itemId,
    required this.transcript,
    required this.matched,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<String>(itemId);
    map['transcript'] = Variable<String>(transcript);
    map['matched'] = Variable<bool>(matched);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  SpeechAttemptsCompanion toCompanion(bool nullToAbsent) {
    return SpeechAttemptsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      transcript: Value(transcript),
      matched: Value(matched),
      at: Value(at),
    );
  }

  factory SpeechAttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeechAttemptRow(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      transcript: serializer.fromJson<String>(json['transcript']),
      matched: serializer.fromJson<bool>(json['matched']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<String>(itemId),
      'transcript': serializer.toJson<String>(transcript),
      'matched': serializer.toJson<bool>(matched),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  SpeechAttemptRow copyWith({
    int? id,
    String? itemId,
    String? transcript,
    bool? matched,
    DateTime? at,
  }) => SpeechAttemptRow(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    transcript: transcript ?? this.transcript,
    matched: matched ?? this.matched,
    at: at ?? this.at,
  );
  SpeechAttemptRow copyWithCompanion(SpeechAttemptsCompanion data) {
    return SpeechAttemptRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      matched: data.matched.present ? data.matched.value : this.matched,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeechAttemptRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('transcript: $transcript, ')
          ..write('matched: $matched, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, transcript, matched, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeechAttemptRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.transcript == this.transcript &&
          other.matched == this.matched &&
          other.at == this.at);
}

class SpeechAttemptsCompanion extends UpdateCompanion<SpeechAttemptRow> {
  final Value<int> id;
  final Value<String> itemId;
  final Value<String> transcript;
  final Value<bool> matched;
  final Value<DateTime> at;
  const SpeechAttemptsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.transcript = const Value.absent(),
    this.matched = const Value.absent(),
    this.at = const Value.absent(),
  });
  SpeechAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String itemId,
    required String transcript,
    required bool matched,
    required DateTime at,
  }) : itemId = Value(itemId),
       transcript = Value(transcript),
       matched = Value(matched),
       at = Value(at);
  static Insertable<SpeechAttemptRow> custom({
    Expression<int>? id,
    Expression<String>? itemId,
    Expression<String>? transcript,
    Expression<bool>? matched,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (transcript != null) 'transcript': transcript,
      if (matched != null) 'matched': matched,
      if (at != null) 'at': at,
    });
  }

  SpeechAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? itemId,
    Value<String>? transcript,
    Value<bool>? matched,
    Value<DateTime>? at,
  }) {
    return SpeechAttemptsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      transcript: transcript ?? this.transcript,
      matched: matched ?? this.matched,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (matched.present) {
      map['matched'] = Variable<bool>(matched.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeechAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('transcript: $transcript, ')
          ..write('matched: $matched, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $SettingsEntriesTable extends SettingsEntries
    with TableInfo<$SettingsEntriesTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsEntriesTable createAlias(String alias) {
    return $SettingsEntriesTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final String key;
  final String value;
  const SettingsRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingsEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingsRow copyWith({String? key, String? value}) =>
      SettingsRow(key: key ?? this.key, value: value ?? this.value);
  SettingsRow copyWithCompanion(SettingsEntriesCompanion data) {
    return SettingsRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsEntriesCompanion extends UpdateCompanion<SettingsRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsEntriesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingsRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TopicProgressTable extends TopicProgress
    with TableInfo<$TopicProgressTable, TopicProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guideOpenedAtMeta = const VerificationMeta(
    'guideOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> guideOpenedAt =
      GeneratedColumn<DateTime>(
        'guide_opened_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _introCompletedAtMeta = const VerificationMeta(
    'introCompletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> introCompletedAt =
      GeneratedColumn<DateTime>(
        'intro_completed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    topicId,
    guideOpenedAt,
    introCompletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topic_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('guide_opened_at')) {
      context.handle(
        _guideOpenedAtMeta,
        guideOpenedAt.isAcceptableOrUnknown(
          data['guide_opened_at']!,
          _guideOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('intro_completed_at')) {
      context.handle(
        _introCompletedAtMeta,
        introCompletedAt.isAcceptableOrUnknown(
          data['intro_completed_at']!,
          _introCompletedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topicId};
  @override
  TopicProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicProgressRow(
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      guideOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guide_opened_at'],
      ),
      introCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}intro_completed_at'],
      ),
    );
  }

  @override
  $TopicProgressTable createAlias(String alias) {
    return $TopicProgressTable(attachedDatabase, alias);
  }
}

class TopicProgressRow extends DataClass
    implements Insertable<TopicProgressRow> {
  final String topicId;
  final DateTime? guideOpenedAt;
  final DateTime? introCompletedAt;
  const TopicProgressRow({
    required this.topicId,
    this.guideOpenedAt,
    this.introCompletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic_id'] = Variable<String>(topicId);
    if (!nullToAbsent || guideOpenedAt != null) {
      map['guide_opened_at'] = Variable<DateTime>(guideOpenedAt);
    }
    if (!nullToAbsent || introCompletedAt != null) {
      map['intro_completed_at'] = Variable<DateTime>(introCompletedAt);
    }
    return map;
  }

  TopicProgressCompanion toCompanion(bool nullToAbsent) {
    return TopicProgressCompanion(
      topicId: Value(topicId),
      guideOpenedAt: guideOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(guideOpenedAt),
      introCompletedAt: introCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(introCompletedAt),
    );
  }

  factory TopicProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicProgressRow(
      topicId: serializer.fromJson<String>(json['topicId']),
      guideOpenedAt: serializer.fromJson<DateTime?>(json['guideOpenedAt']),
      introCompletedAt: serializer.fromJson<DateTime?>(
        json['introCompletedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topicId': serializer.toJson<String>(topicId),
      'guideOpenedAt': serializer.toJson<DateTime?>(guideOpenedAt),
      'introCompletedAt': serializer.toJson<DateTime?>(introCompletedAt),
    };
  }

  TopicProgressRow copyWith({
    String? topicId,
    Value<DateTime?> guideOpenedAt = const Value.absent(),
    Value<DateTime?> introCompletedAt = const Value.absent(),
  }) => TopicProgressRow(
    topicId: topicId ?? this.topicId,
    guideOpenedAt: guideOpenedAt.present
        ? guideOpenedAt.value
        : this.guideOpenedAt,
    introCompletedAt: introCompletedAt.present
        ? introCompletedAt.value
        : this.introCompletedAt,
  );
  TopicProgressRow copyWithCompanion(TopicProgressCompanion data) {
    return TopicProgressRow(
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      guideOpenedAt: data.guideOpenedAt.present
          ? data.guideOpenedAt.value
          : this.guideOpenedAt,
      introCompletedAt: data.introCompletedAt.present
          ? data.introCompletedAt.value
          : this.introCompletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicProgressRow(')
          ..write('topicId: $topicId, ')
          ..write('guideOpenedAt: $guideOpenedAt, ')
          ..write('introCompletedAt: $introCompletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(topicId, guideOpenedAt, introCompletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicProgressRow &&
          other.topicId == this.topicId &&
          other.guideOpenedAt == this.guideOpenedAt &&
          other.introCompletedAt == this.introCompletedAt);
}

class TopicProgressCompanion extends UpdateCompanion<TopicProgressRow> {
  final Value<String> topicId;
  final Value<DateTime?> guideOpenedAt;
  final Value<DateTime?> introCompletedAt;
  final Value<int> rowid;
  const TopicProgressCompanion({
    this.topicId = const Value.absent(),
    this.guideOpenedAt = const Value.absent(),
    this.introCompletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicProgressCompanion.insert({
    required String topicId,
    this.guideOpenedAt = const Value.absent(),
    this.introCompletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : topicId = Value(topicId);
  static Insertable<TopicProgressRow> custom({
    Expression<String>? topicId,
    Expression<DateTime>? guideOpenedAt,
    Expression<DateTime>? introCompletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topicId != null) 'topic_id': topicId,
      if (guideOpenedAt != null) 'guide_opened_at': guideOpenedAt,
      if (introCompletedAt != null) 'intro_completed_at': introCompletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicProgressCompanion copyWith({
    Value<String>? topicId,
    Value<DateTime?>? guideOpenedAt,
    Value<DateTime?>? introCompletedAt,
    Value<int>? rowid,
  }) {
    return TopicProgressCompanion(
      topicId: topicId ?? this.topicId,
      guideOpenedAt: guideOpenedAt ?? this.guideOpenedAt,
      introCompletedAt: introCompletedAt ?? this.introCompletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (guideOpenedAt.present) {
      map['guide_opened_at'] = Variable<DateTime>(guideOpenedAt.value);
    }
    if (introCompletedAt.present) {
      map['intro_completed_at'] = Variable<DateTime>(introCompletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicProgressCompanion(')
          ..write('topicId: $topicId, ')
          ..write('guideOpenedAt: $guideOpenedAt, ')
          ..write('introCompletedAt: $introCompletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemIntrosTable extends ItemIntros
    with TableInfo<$ItemIntrosTable, ItemIntroRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemIntrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _introducedAtMeta = const VerificationMeta(
    'introducedAt',
  );
  @override
  late final GeneratedColumn<DateTime> introducedAt = GeneratedColumn<DateTime>(
    'introduced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, introducedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_intros';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemIntroRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('introduced_at')) {
      context.handle(
        _introducedAtMeta,
        introducedAt.isAcceptableOrUnknown(
          data['introduced_at']!,
          _introducedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_introducedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  ItemIntroRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemIntroRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      introducedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}introduced_at'],
      )!,
    );
  }

  @override
  $ItemIntrosTable createAlias(String alias) {
    return $ItemIntrosTable(attachedDatabase, alias);
  }
}

class ItemIntroRow extends DataClass implements Insertable<ItemIntroRow> {
  final String itemId;
  final DateTime introducedAt;
  const ItemIntroRow({required this.itemId, required this.introducedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['introduced_at'] = Variable<DateTime>(introducedAt);
    return map;
  }

  ItemIntrosCompanion toCompanion(bool nullToAbsent) {
    return ItemIntrosCompanion(
      itemId: Value(itemId),
      introducedAt: Value(introducedAt),
    );
  }

  factory ItemIntroRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemIntroRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      introducedAt: serializer.fromJson<DateTime>(json['introducedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'introducedAt': serializer.toJson<DateTime>(introducedAt),
    };
  }

  ItemIntroRow copyWith({String? itemId, DateTime? introducedAt}) =>
      ItemIntroRow(
        itemId: itemId ?? this.itemId,
        introducedAt: introducedAt ?? this.introducedAt,
      );
  ItemIntroRow copyWithCompanion(ItemIntrosCompanion data) {
    return ItemIntroRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      introducedAt: data.introducedAt.present
          ? data.introducedAt.value
          : this.introducedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemIntroRow(')
          ..write('itemId: $itemId, ')
          ..write('introducedAt: $introducedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, introducedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemIntroRow &&
          other.itemId == this.itemId &&
          other.introducedAt == this.introducedAt);
}

class ItemIntrosCompanion extends UpdateCompanion<ItemIntroRow> {
  final Value<String> itemId;
  final Value<DateTime> introducedAt;
  final Value<int> rowid;
  const ItemIntrosCompanion({
    this.itemId = const Value.absent(),
    this.introducedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemIntrosCompanion.insert({
    required String itemId,
    required DateTime introducedAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       introducedAt = Value(introducedAt);
  static Insertable<ItemIntroRow> custom({
    Expression<String>? itemId,
    Expression<DateTime>? introducedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (introducedAt != null) 'introduced_at': introducedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemIntrosCompanion copyWith({
    Value<String>? itemId,
    Value<DateTime>? introducedAt,
    Value<int>? rowid,
  }) {
    return ItemIntrosCompanion(
      itemId: itemId ?? this.itemId,
      introducedAt: introducedAt ?? this.introducedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (introducedAt.present) {
      map['introduced_at'] = Variable<DateTime>(introducedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemIntrosCompanion(')
          ..write('itemId: $itemId, ')
          ..write('introducedAt: $introducedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserItemsTable extends UserItems
    with TableInfo<$UserItemsTable, UserItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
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
  List<GeneratedColumn> get $columns => [id, json, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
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
  UserItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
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
  $UserItemsTable createAlias(String alias) {
    return $UserItemsTable(attachedDatabase, alias);
  }
}

class UserItemRow extends DataClass implements Insertable<UserItemRow> {
  final String id;
  final String json;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserItemRow({
    required this.id,
    required this.json,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserItemsCompanion toCompanion(bool nullToAbsent) {
    return UserItemsCompanion(
      id: Value(id),
      json: Value(json),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserItemRow(
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserItemRow copyWith({
    String? id,
    String? json,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserItemRow(
    id: id ?? this.id,
    json: json ?? this.json,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserItemRow copyWithCompanion(UserItemsCompanion data) {
    return UserItemRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserItemRow(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserItemRow &&
          other.id == this.id &&
          other.json == this.json &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserItemsCompanion extends UpdateCompanion<UserItemRow> {
  final Value<String> id;
  final Value<String> json;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserItemsCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserItemsCompanion.insert({
    required String id,
    required String json,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       json = Value(json),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserItemRow> custom({
    Expression<String>? id,
    Expression<String>? json,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? json,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserItemsCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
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
    if (json.present) {
      map['json'] = Variable<String>(json.value);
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
    return (StringBuffer('UserItemsCompanion(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StudyCardsTable studyCards = $StudyCardsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $ItemNotesTable itemNotes = $ItemNotesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SpeechAttemptsTable speechAttempts = $SpeechAttemptsTable(this);
  late final $SettingsEntriesTable settingsEntries = $SettingsEntriesTable(
    this,
  );
  late final $TopicProgressTable topicProgress = $TopicProgressTable(this);
  late final $ItemIntrosTable itemIntros = $ItemIntrosTable(this);
  late final $UserItemsTable userItems = $UserItemsTable(this);
  late final Index idxCardsSuspendedDue = Index(
    'idx_cards_suspended_due',
    'CREATE INDEX idx_cards_suspended_due ON study_cards (suspended, due)',
  );
  late final Index idxCardsItem = Index(
    'idx_cards_item',
    'CREATE INDEX idx_cards_item ON study_cards (item_id)',
  );
  late final Index idxLogsCard = Index(
    'idx_logs_card',
    'CREATE INDEX idx_logs_card ON review_logs (card_id)',
  );
  late final Index idxLogsReviewedAt = Index(
    'idx_logs_reviewed_at',
    'CREATE INDEX idx_logs_reviewed_at ON review_logs (reviewed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    studyCards,
    reviewLogs,
    itemNotes,
    sessions,
    speechAttempts,
    settingsEntries,
    topicProgress,
    itemIntros,
    userItems,
    idxCardsSuspendedDue,
    idxCardsItem,
    idxLogsCard,
    idxLogsReviewedAt,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StudyCardsTableCreateCompanionBuilder = StudyCardsCompanion Function({
  required String id,
  required String itemId,
  required String facetKey,
  required int state,
  required DateTime due,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<int?> step,
  Value<DateTime?> lastReview,
  Value<int> lapses,
  Value<int> reps,
  Value<bool> suspended,
  Value<String?> lastExerciseType,
  required DateTime createdAt,
  Value<DateTime?> leechPromptedAt,
  Value<int> rowid,
});
typedef $$StudyCardsTableUpdateCompanionBuilder = StudyCardsCompanion Function({
  Value<String> id,
  Value<String> itemId,
  Value<String> facetKey,
  Value<int> state,
  Value<DateTime> due,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<int?> step,
  Value<DateTime?> lastReview,
  Value<int> lapses,
  Value<int> reps,
  Value<bool> suspended,
  Value<String?> lastExerciseType,
  Value<DateTime> createdAt,
  Value<DateTime?> leechPromptedAt,
  Value<int> rowid,
});

class $$StudyCardsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get facetKey => $composableBuilder(
    column: $table.facetKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastExerciseType => $composableBuilder(
    column: $table.lastExerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get leechPromptedAt => $composableBuilder(
    column: $table.leechPromptedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudyCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get facetKey => $composableBuilder(
    column: $table.facetKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastExerciseType => $composableBuilder(
    column: $table.lastExerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get leechPromptedAt => $composableBuilder(
    column: $table.leechPromptedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudyCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get facetKey =>
      $composableBuilder(column: $table.facetKey, builder: (column) => column);

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  GeneratedColumn<String> get lastExerciseType => $composableBuilder(
    column: $table.lastExerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get leechPromptedAt => $composableBuilder(
    column: $table.leechPromptedAt,
    builder: (column) => column,
  );
}

class $$StudyCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyCardsTable,
          StudyCardRow,
          $$StudyCardsTableFilterComposer,
          $$StudyCardsTableOrderingComposer,
          $$StudyCardsTableAnnotationComposer,
          $$StudyCardsTableCreateCompanionBuilder,
          $$StudyCardsTableUpdateCompanionBuilder,
          (
            StudyCardRow,
            BaseReferences<_$AppDatabase, $StudyCardsTable, StudyCardRow>,
          ),
          StudyCardRow,
          PrefetchHooks Function()
        > {
  $$StudyCardsTableTableManager(_$AppDatabase db, $StudyCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> facetKey = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<DateTime> due = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<String?> lastExerciseType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> leechPromptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyCardsCompanion(
                id: id,
                itemId: itemId,
                facetKey: facetKey,
                state: state,
                due: due,
                stability: stability,
                difficulty: difficulty,
                step: step,
                lastReview: lastReview,
                lapses: lapses,
                reps: reps,
                suspended: suspended,
                lastExerciseType: lastExerciseType,
                createdAt: createdAt,
                leechPromptedAt: leechPromptedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String facetKey,
                required int state,
                required DateTime due,
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<String?> lastExerciseType = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> leechPromptedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyCardsCompanion.insert(
                id: id,
                itemId: itemId,
                facetKey: facetKey,
                state: state,
                due: due,
                stability: stability,
                difficulty: difficulty,
                step: step,
                lastReview: lastReview,
                lapses: lapses,
                reps: reps,
                suspended: suspended,
                lastExerciseType: lastExerciseType,
                createdAt: createdAt,
                leechPromptedAt: leechPromptedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudyCardsTable, StudyCardRow>(table),
                  BaseReferences<_$AppDatabase, $StudyCardsTable, StudyCardRow>(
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

typedef $$StudyCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyCardsTable,
      StudyCardRow,
      $$StudyCardsTableFilterComposer,
      $$StudyCardsTableOrderingComposer,
      $$StudyCardsTableAnnotationComposer,
      $$StudyCardsTableCreateCompanionBuilder,
      $$StudyCardsTableUpdateCompanionBuilder,
      (
        StudyCardRow,
        BaseReferences<_$AppDatabase, $StudyCardsTable, StudyCardRow>,
      ),
      StudyCardRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  Value<String?> cardId,
  required String itemId,
  Value<int?> rating,
  required String exerciseType,
  required String evaluation,
  required int responseMs,
  required DateTime reviewedAt,
  Value<String?> sessionId,
  Value<int?> stateBefore,
  Value<bool> firstAttempt,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  Value<String?> cardId,
  Value<String> itemId,
  Value<int?> rating,
  Value<String> exerciseType,
  Value<String> evaluation,
  Value<int> responseMs,
  Value<DateTime> reviewedAt,
  Value<String?> sessionId,
  Value<int?> stateBefore,
  Value<bool> firstAttempt,
});

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get evaluation => $composableBuilder(
    column: $table.evaluation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get firstAttempt => $composableBuilder(
    column: $table.firstAttempt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get evaluation => $composableBuilder(
    column: $table.evaluation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get firstAttempt => $composableBuilder(
    column: $table.firstAttempt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get evaluation => $composableBuilder(
    column: $table.evaluation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get firstAttempt => $composableBuilder(
    column: $table.firstAttempt,
    builder: (column) => column,
  );
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (
            ReviewLogRow,
            BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>,
          ),
          ReviewLogRow,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> cardId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> exerciseType = const Value.absent(),
                Value<String> evaluation = const Value.absent(),
                Value<int> responseMs = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int?> stateBefore = const Value.absent(),
                Value<bool> firstAttempt = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                cardId: cardId,
                itemId: itemId,
                rating: rating,
                exerciseType: exerciseType,
                evaluation: evaluation,
                responseMs: responseMs,
                reviewedAt: reviewedAt,
                sessionId: sessionId,
                stateBefore: stateBefore,
                firstAttempt: firstAttempt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> cardId = const Value.absent(),
                required String itemId,
                Value<int?> rating = const Value.absent(),
                required String exerciseType,
                required String evaluation,
                required int responseMs,
                required DateTime reviewedAt,
                Value<String?> sessionId = const Value.absent(),
                Value<int?> stateBefore = const Value.absent(),
                Value<bool> firstAttempt = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                cardId: cardId,
                itemId: itemId,
                rating: rating,
                exerciseType: exerciseType,
                evaluation: evaluation,
                responseMs: responseMs,
                reviewedAt: reviewedAt,
                sessionId: sessionId,
                stateBefore: stateBefore,
                firstAttempt: firstAttempt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>(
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

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (
        ReviewLogRow,
        BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>,
      ),
      ReviewLogRow,
      PrefetchHooks Function()
    >;
typedef $$ItemNotesTableCreateCompanionBuilder = ItemNotesCompanion Function({
  required String itemId,
  required String mnemonic,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ItemNotesTableUpdateCompanionBuilder = ItemNotesCompanion Function({
  Value<String> itemId,
  Value<String> mnemonic,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ItemNotesTableFilterComposer
    extends Composer<_$AppDatabase, $ItemNotesTable> {
  $$ItemNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mnemonic => $composableBuilder(
    column: $table.mnemonic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemNotesTable> {
  $$ItemNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mnemonic => $composableBuilder(
    column: $table.mnemonic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemNotesTable> {
  $$ItemNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get mnemonic =>
      $composableBuilder(column: $table.mnemonic, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ItemNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemNotesTable,
          ItemNoteRow,
          $$ItemNotesTableFilterComposer,
          $$ItemNotesTableOrderingComposer,
          $$ItemNotesTableAnnotationComposer,
          $$ItemNotesTableCreateCompanionBuilder,
          $$ItemNotesTableUpdateCompanionBuilder,
          (
            ItemNoteRow,
            BaseReferences<_$AppDatabase, $ItemNotesTable, ItemNoteRow>,
          ),
          ItemNoteRow,
          PrefetchHooks Function()
        > {
  $$ItemNotesTableTableManager(_$AppDatabase db, $ItemNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> mnemonic = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemNotesCompanion(
                itemId: itemId,
                mnemonic: mnemonic,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String mnemonic,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ItemNotesCompanion.insert(
                itemId: itemId,
                mnemonic: mnemonic,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemNotesTable, ItemNoteRow>(table),
                  BaseReferences<_$AppDatabase, $ItemNotesTable, ItemNoteRow>(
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

typedef $$ItemNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemNotesTable,
      ItemNoteRow,
      $$ItemNotesTableFilterComposer,
      $$ItemNotesTableOrderingComposer,
      $$ItemNotesTableAnnotationComposer,
      $$ItemNotesTableCreateCompanionBuilder,
      $$ItemNotesTableUpdateCompanionBuilder,
      (
        ItemNoteRow,
        BaseReferences<_$AppDatabase, $ItemNotesTable, ItemNoteRow>,
      ),
      ItemNoteRow,
      PrefetchHooks Function()
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String id,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  required String kind,
  Value<int> itemsDone,
  Value<int> correctFirstTry,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> id,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<String> kind,
  Value<int> itemsDone,
  Value<int> correctFirstTry,
  Value<int> rowid,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemsDone => $composableBuilder(
    column: $table.itemsDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemsDone => $composableBuilder(
    column: $table.itemsDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get itemsDone =>
      $composableBuilder(column: $table.itemsDone, builder: (column) => column);

  GeneratedColumn<int> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => column,
  );
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (
            SessionRow,
            BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>,
          ),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> itemsDone = const Value.absent(),
                Value<int> correctFirstTry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                kind: kind,
                itemsDone: itemsDone,
                correctFirstTry: correctFirstTry,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required String kind,
                Value<int> itemsDone = const Value.absent(),
                Value<int> correctFirstTry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                kind: kind,
                itemsDone: itemsDone,
                correctFirstTry: correctFirstTry,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, SessionRow>(table),
                  BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>(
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

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>),
      SessionRow,
      PrefetchHooks Function()
    >;
typedef $$SpeechAttemptsTableCreateCompanionBuilder =
    SpeechAttemptsCompanion Function({
      Value<int> id,
      required String itemId,
      required String transcript,
      required bool matched,
      required DateTime at,
    });
typedef $$SpeechAttemptsTableUpdateCompanionBuilder =
    SpeechAttemptsCompanion Function({
      Value<int> id,
      Value<String> itemId,
      Value<String> transcript,
      Value<bool> matched,
      Value<DateTime> at,
    });

class $$SpeechAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $SpeechAttemptsTable> {
  $$SpeechAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpeechAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeechAttemptsTable> {
  $$SpeechAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpeechAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeechAttemptsTable> {
  $$SpeechAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get matched =>
      $composableBuilder(column: $table.matched, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$SpeechAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeechAttemptsTable,
          SpeechAttemptRow,
          $$SpeechAttemptsTableFilterComposer,
          $$SpeechAttemptsTableOrderingComposer,
          $$SpeechAttemptsTableAnnotationComposer,
          $$SpeechAttemptsTableCreateCompanionBuilder,
          $$SpeechAttemptsTableUpdateCompanionBuilder,
          (
            SpeechAttemptRow,
            BaseReferences<
              _$AppDatabase,
              $SpeechAttemptsTable,
              SpeechAttemptRow
            >,
          ),
          SpeechAttemptRow,
          PrefetchHooks Function()
        > {
  $$SpeechAttemptsTableTableManager(
    _$AppDatabase db,
    $SpeechAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeechAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeechAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeechAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<bool> matched = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => SpeechAttemptsCompanion(
                id: id,
                itemId: itemId,
                transcript: transcript,
                matched: matched,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String itemId,
                required String transcript,
                required bool matched,
                required DateTime at,
              }) => SpeechAttemptsCompanion.insert(
                id: id,
                itemId: itemId,
                transcript: transcript,
                matched: matched,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeechAttemptsTable, SpeechAttemptRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SpeechAttemptsTable,
                    SpeechAttemptRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpeechAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeechAttemptsTable,
      SpeechAttemptRow,
      $$SpeechAttemptsTableFilterComposer,
      $$SpeechAttemptsTableOrderingComposer,
      $$SpeechAttemptsTableAnnotationComposer,
      $$SpeechAttemptsTableCreateCompanionBuilder,
      $$SpeechAttemptsTableUpdateCompanionBuilder,
      (
        SpeechAttemptRow,
        BaseReferences<_$AppDatabase, $SpeechAttemptsTable, SpeechAttemptRow>,
      ),
      SpeechAttemptRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsEntriesTableCreateCompanionBuilder =
    SettingsEntriesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsEntriesTableUpdateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsEntriesTable> {
  $$SettingsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsEntriesTable,
          SettingsRow,
          $$SettingsEntriesTableFilterComposer,
          $$SettingsEntriesTableOrderingComposer,
          $$SettingsEntriesTableAnnotationComposer,
          $$SettingsEntriesTableCreateCompanionBuilder,
          $$SettingsEntriesTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsEntriesTableTableManager(
    _$AppDatabase db,
    $SettingsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsEntriesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsEntriesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsEntriesTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsEntriesTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsEntriesTable,
      SettingsRow,
      $$SettingsEntriesTableFilterComposer,
      $$SettingsEntriesTableOrderingComposer,
      $$SettingsEntriesTableAnnotationComposer,
      $$SettingsEntriesTableCreateCompanionBuilder,
      $$SettingsEntriesTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsEntriesTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$TopicProgressTableCreateCompanionBuilder =
    TopicProgressCompanion Function({
      required String topicId,
      Value<DateTime?> guideOpenedAt,
      Value<DateTime?> introCompletedAt,
      Value<int> rowid,
    });
typedef $$TopicProgressTableUpdateCompanionBuilder =
    TopicProgressCompanion Function({
      Value<String> topicId,
      Value<DateTime?> guideOpenedAt,
      Value<DateTime?> introCompletedAt,
      Value<int> rowid,
    });

class $$TopicProgressTableFilterComposer
    extends Composer<_$AppDatabase, $TopicProgressTable> {
  $$TopicProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guideOpenedAt => $composableBuilder(
    column: $table.guideOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get introCompletedAt => $composableBuilder(
    column: $table.introCompletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TopicProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicProgressTable> {
  $$TopicProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guideOpenedAt => $composableBuilder(
    column: $table.guideOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get introCompletedAt => $composableBuilder(
    column: $table.introCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TopicProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicProgressTable> {
  $$TopicProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<DateTime> get guideOpenedAt => $composableBuilder(
    column: $table.guideOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get introCompletedAt => $composableBuilder(
    column: $table.introCompletedAt,
    builder: (column) => column,
  );
}

class $$TopicProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TopicProgressTable,
          TopicProgressRow,
          $$TopicProgressTableFilterComposer,
          $$TopicProgressTableOrderingComposer,
          $$TopicProgressTableAnnotationComposer,
          $$TopicProgressTableCreateCompanionBuilder,
          $$TopicProgressTableUpdateCompanionBuilder,
          (
            TopicProgressRow,
            BaseReferences<
              _$AppDatabase,
              $TopicProgressTable,
              TopicProgressRow
            >,
          ),
          TopicProgressRow,
          PrefetchHooks Function()
        > {
  $$TopicProgressTableTableManager(_$AppDatabase db, $TopicProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> topicId = const Value.absent(),
                Value<DateTime?> guideOpenedAt = const Value.absent(),
                Value<DateTime?> introCompletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicProgressCompanion(
                topicId: topicId,
                guideOpenedAt: guideOpenedAt,
                introCompletedAt: introCompletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String topicId,
                Value<DateTime?> guideOpenedAt = const Value.absent(),
                Value<DateTime?> introCompletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicProgressCompanion.insert(
                topicId: topicId,
                guideOpenedAt: guideOpenedAt,
                introCompletedAt: introCompletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TopicProgressTable, TopicProgressRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TopicProgressTable,
                    TopicProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TopicProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TopicProgressTable,
      TopicProgressRow,
      $$TopicProgressTableFilterComposer,
      $$TopicProgressTableOrderingComposer,
      $$TopicProgressTableAnnotationComposer,
      $$TopicProgressTableCreateCompanionBuilder,
      $$TopicProgressTableUpdateCompanionBuilder,
      (
        TopicProgressRow,
        BaseReferences<_$AppDatabase, $TopicProgressTable, TopicProgressRow>,
      ),
      TopicProgressRow,
      PrefetchHooks Function()
    >;
typedef $$ItemIntrosTableCreateCompanionBuilder = ItemIntrosCompanion Function({
  required String itemId,
  required DateTime introducedAt,
  Value<int> rowid,
});
typedef $$ItemIntrosTableUpdateCompanionBuilder = ItemIntrosCompanion Function({
  Value<String> itemId,
  Value<DateTime> introducedAt,
  Value<int> rowid,
});

class $$ItemIntrosTableFilterComposer
    extends Composer<_$AppDatabase, $ItemIntrosTable> {
  $$ItemIntrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemIntrosTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemIntrosTable> {
  $$ItemIntrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemIntrosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemIntrosTable> {
  $$ItemIntrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<DateTime> get introducedAt => $composableBuilder(
    column: $table.introducedAt,
    builder: (column) => column,
  );
}

class $$ItemIntrosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemIntrosTable,
          ItemIntroRow,
          $$ItemIntrosTableFilterComposer,
          $$ItemIntrosTableOrderingComposer,
          $$ItemIntrosTableAnnotationComposer,
          $$ItemIntrosTableCreateCompanionBuilder,
          $$ItemIntrosTableUpdateCompanionBuilder,
          (
            ItemIntroRow,
            BaseReferences<_$AppDatabase, $ItemIntrosTable, ItemIntroRow>,
          ),
          ItemIntroRow,
          PrefetchHooks Function()
        > {
  $$ItemIntrosTableTableManager(_$AppDatabase db, $ItemIntrosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemIntrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemIntrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemIntrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<DateTime> introducedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemIntrosCompanion(
                itemId: itemId,
                introducedAt: introducedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required DateTime introducedAt,
                Value<int> rowid = const Value.absent(),
              }) => ItemIntrosCompanion.insert(
                itemId: itemId,
                introducedAt: introducedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemIntrosTable, ItemIntroRow>(table),
                  BaseReferences<_$AppDatabase, $ItemIntrosTable, ItemIntroRow>(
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

typedef $$ItemIntrosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemIntrosTable,
      ItemIntroRow,
      $$ItemIntrosTableFilterComposer,
      $$ItemIntrosTableOrderingComposer,
      $$ItemIntrosTableAnnotationComposer,
      $$ItemIntrosTableCreateCompanionBuilder,
      $$ItemIntrosTableUpdateCompanionBuilder,
      (
        ItemIntroRow,
        BaseReferences<_$AppDatabase, $ItemIntrosTable, ItemIntroRow>,
      ),
      ItemIntroRow,
      PrefetchHooks Function()
    >;
typedef $$UserItemsTableCreateCompanionBuilder = UserItemsCompanion Function({
  required String id,
  required String json,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$UserItemsTableUpdateCompanionBuilder = UserItemsCompanion Function({
  Value<String> id,
  Value<String> json,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$UserItemsTableFilterComposer
    extends Composer<_$AppDatabase, $UserItemsTable> {
  $$UserItemsTableFilterComposer({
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

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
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

class $$UserItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserItemsTable> {
  $$UserItemsTableOrderingComposer({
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

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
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

class $$UserItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserItemsTable> {
  $$UserItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserItemsTable,
          UserItemRow,
          $$UserItemsTableFilterComposer,
          $$UserItemsTableOrderingComposer,
          $$UserItemsTableAnnotationComposer,
          $$UserItemsTableCreateCompanionBuilder,
          $$UserItemsTableUpdateCompanionBuilder,
          (
            UserItemRow,
            BaseReferences<_$AppDatabase, $UserItemsTable, UserItemRow>,
          ),
          UserItemRow,
          PrefetchHooks Function()
        > {
  $$UserItemsTableTableManager(_$AppDatabase db, $UserItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserItemsCompanion(
                id: id,
                json: json,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String json,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserItemsCompanion.insert(
                id: id,
                json: json,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserItemsTable, UserItemRow>(table),
                  BaseReferences<_$AppDatabase, $UserItemsTable, UserItemRow>(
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

typedef $$UserItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserItemsTable,
      UserItemRow,
      $$UserItemsTableFilterComposer,
      $$UserItemsTableOrderingComposer,
      $$UserItemsTableAnnotationComposer,
      $$UserItemsTableCreateCompanionBuilder,
      $$UserItemsTableUpdateCompanionBuilder,
      (
        UserItemRow,
        BaseReferences<_$AppDatabase, $UserItemsTable, UserItemRow>,
      ),
      UserItemRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StudyCardsTableTableManager get studyCards =>
      $$StudyCardsTableTableManager(_db, _db.studyCards);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$ItemNotesTableTableManager get itemNotes =>
      $$ItemNotesTableTableManager(_db, _db.itemNotes);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SpeechAttemptsTableTableManager get speechAttempts =>
      $$SpeechAttemptsTableTableManager(_db, _db.speechAttempts);
  $$SettingsEntriesTableTableManager get settingsEntries =>
      $$SettingsEntriesTableTableManager(_db, _db.settingsEntries);
  $$TopicProgressTableTableManager get topicProgress =>
      $$TopicProgressTableTableManager(_db, _db.topicProgress);
  $$ItemIntrosTableTableManager get itemIntros =>
      $$ItemIntrosTableTableManager(_db, _db.itemIntros);
  $$UserItemsTableTableManager get userItems =>
      $$UserItemsTableTableManager(_db, _db.userItems);
}
