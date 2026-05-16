// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $GlucoseReadingsTable extends GlucoseReadings
    with TableInfo<$GlucoseReadingsTable, GlucoseReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlucoseReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
      'value', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
      'tag', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, value, tag, notes, timestamp, isSynced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glucose_readings';
  @override
  VerificationContext validateIntegrity(Insertable<GlucoseReading> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
          _tagMeta, tag.isAcceptableOrUnknown(data['tag']!, _tagMeta));
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GlucoseReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlucoseReading(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}value'])!,
      tag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timestamp'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $GlucoseReadingsTable createAlias(String alias) {
    return $GlucoseReadingsTable(attachedDatabase, alias);
  }
}

class GlucoseReading extends DataClass implements Insertable<GlucoseReading> {
  final int id;
  final double value;
  final String tag;
  final String notes;
  final int timestamp;
  final bool isSynced;
  const GlucoseReading(
      {required this.id,
      required this.value,
      required this.tag,
      required this.notes,
      required this.timestamp,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['value'] = Variable<double>(value);
    map['tag'] = Variable<String>(tag);
    map['notes'] = Variable<String>(notes);
    map['timestamp'] = Variable<int>(timestamp);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  GlucoseReadingsCompanion toCompanion(bool nullToAbsent) {
    return GlucoseReadingsCompanion(
      id: Value(id),
      value: Value(value),
      tag: Value(tag),
      notes: Value(notes),
      timestamp: Value(timestamp),
      isSynced: Value(isSynced),
    );
  }

  factory GlucoseReading.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlucoseReading(
      id: serializer.fromJson<int>(json['id']),
      value: serializer.fromJson<double>(json['value']),
      tag: serializer.fromJson<String>(json['tag']),
      notes: serializer.fromJson<String>(json['notes']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'value': serializer.toJson<double>(value),
      'tag': serializer.toJson<String>(tag),
      'notes': serializer.toJson<String>(notes),
      'timestamp': serializer.toJson<int>(timestamp),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  GlucoseReading copyWith(
          {int? id,
          double? value,
          String? tag,
          String? notes,
          int? timestamp,
          bool? isSynced}) =>
      GlucoseReading(
        id: id ?? this.id,
        value: value ?? this.value,
        tag: tag ?? this.tag,
        notes: notes ?? this.notes,
        timestamp: timestamp ?? this.timestamp,
        isSynced: isSynced ?? this.isSynced,
      );
  GlucoseReading copyWithCompanion(GlucoseReadingsCompanion data) {
    return GlucoseReading(
      id: data.id.present ? data.id.value : this.id,
      value: data.value.present ? data.value.value : this.value,
      tag: data.tag.present ? data.tag.value : this.tag,
      notes: data.notes.present ? data.notes.value : this.notes,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseReading(')
          ..write('id: $id, ')
          ..write('value: $value, ')
          ..write('tag: $tag, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, value, tag, notes, timestamp, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlucoseReading &&
          other.id == this.id &&
          other.value == this.value &&
          other.tag == this.tag &&
          other.notes == this.notes &&
          other.timestamp == this.timestamp &&
          other.isSynced == this.isSynced);
}

class GlucoseReadingsCompanion extends UpdateCompanion<GlucoseReading> {
  final Value<int> id;
  final Value<double> value;
  final Value<String> tag;
  final Value<String> notes;
  final Value<int> timestamp;
  final Value<bool> isSynced;
  const GlucoseReadingsCompanion({
    this.id = const Value.absent(),
    this.value = const Value.absent(),
    this.tag = const Value.absent(),
    this.notes = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.isSynced = const Value.absent(),
  });
  GlucoseReadingsCompanion.insert({
    this.id = const Value.absent(),
    required double value,
    required String tag,
    this.notes = const Value.absent(),
    required int timestamp,
    this.isSynced = const Value.absent(),
  })  : value = Value(value),
        tag = Value(tag),
        timestamp = Value(timestamp);
  static Insertable<GlucoseReading> custom({
    Expression<int>? id,
    Expression<double>? value,
    Expression<String>? tag,
    Expression<String>? notes,
    Expression<int>? timestamp,
    Expression<bool>? isSynced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (value != null) 'value': value,
      if (tag != null) 'tag': tag,
      if (notes != null) 'notes': notes,
      if (timestamp != null) 'timestamp': timestamp,
      if (isSynced != null) 'is_synced': isSynced,
    });
  }

  GlucoseReadingsCompanion copyWith(
      {Value<int>? id,
      Value<double>? value,
      Value<String>? tag,
      Value<String>? notes,
      Value<int>? timestamp,
      Value<bool>? isSynced}) {
    return GlucoseReadingsCompanion(
      id: id ?? this.id,
      value: value ?? this.value,
      tag: tag ?? this.tag,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseReadingsCompanion(')
          ..write('id: $id, ')
          ..write('value: $value, ')
          ..write('tag: $tag, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }
}

class $BloodPressureReadingsTable extends BloodPressureReadings
    with TableInfo<$BloodPressureReadingsTable, BloodPressureReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BloodPressureReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _systolicMeta =
      const VerificationMeta('systolic');
  @override
  late final GeneratedColumn<int> systolic = GeneratedColumn<int>(
      'systolic', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _diastolicMeta =
      const VerificationMeta('diastolic');
  @override
  late final GeneratedColumn<int> diastolic = GeneratedColumn<int>(
      'diastolic', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _heartRateMeta =
      const VerificationMeta('heartRate');
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
      'heart_rate', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _armMeta = const VerificationMeta('arm');
  @override
  late final GeneratedColumn<String> arm = GeneratedColumn<String>(
      'arm', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('LEFT'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, systolic, diastolic, heartRate, arm, notes, timestamp, isSynced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blood_pressure_readings';
  @override
  VerificationContext validateIntegrity(
      Insertable<BloodPressureReading> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('systolic')) {
      context.handle(_systolicMeta,
          systolic.isAcceptableOrUnknown(data['systolic']!, _systolicMeta));
    } else if (isInserting) {
      context.missing(_systolicMeta);
    }
    if (data.containsKey('diastolic')) {
      context.handle(_diastolicMeta,
          diastolic.isAcceptableOrUnknown(data['diastolic']!, _diastolicMeta));
    } else if (isInserting) {
      context.missing(_diastolicMeta);
    }
    if (data.containsKey('heart_rate')) {
      context.handle(_heartRateMeta,
          heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta));
    }
    if (data.containsKey('arm')) {
      context.handle(
          _armMeta, arm.isAcceptableOrUnknown(data['arm']!, _armMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BloodPressureReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BloodPressureReading(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      systolic: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}systolic'])!,
      diastolic: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}diastolic'])!,
      heartRate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}heart_rate']),
      arm: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arm'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timestamp'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $BloodPressureReadingsTable createAlias(String alias) {
    return $BloodPressureReadingsTable(attachedDatabase, alias);
  }
}

class BloodPressureReading extends DataClass
    implements Insertable<BloodPressureReading> {
  final int id;
  final int systolic;
  final int diastolic;
  final int? heartRate;
  final String arm;
  final String notes;
  final int timestamp;
  final bool isSynced;
  const BloodPressureReading(
      {required this.id,
      required this.systolic,
      required this.diastolic,
      this.heartRate,
      required this.arm,
      required this.notes,
      required this.timestamp,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['systolic'] = Variable<int>(systolic);
    map['diastolic'] = Variable<int>(diastolic);
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    map['arm'] = Variable<String>(arm);
    map['notes'] = Variable<String>(notes);
    map['timestamp'] = Variable<int>(timestamp);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  BloodPressureReadingsCompanion toCompanion(bool nullToAbsent) {
    return BloodPressureReadingsCompanion(
      id: Value(id),
      systolic: Value(systolic),
      diastolic: Value(diastolic),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
      arm: Value(arm),
      notes: Value(notes),
      timestamp: Value(timestamp),
      isSynced: Value(isSynced),
    );
  }

  factory BloodPressureReading.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BloodPressureReading(
      id: serializer.fromJson<int>(json['id']),
      systolic: serializer.fromJson<int>(json['systolic']),
      diastolic: serializer.fromJson<int>(json['diastolic']),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
      arm: serializer.fromJson<String>(json['arm']),
      notes: serializer.fromJson<String>(json['notes']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'systolic': serializer.toJson<int>(systolic),
      'diastolic': serializer.toJson<int>(diastolic),
      'heartRate': serializer.toJson<int?>(heartRate),
      'arm': serializer.toJson<String>(arm),
      'notes': serializer.toJson<String>(notes),
      'timestamp': serializer.toJson<int>(timestamp),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  BloodPressureReading copyWith(
          {int? id,
          int? systolic,
          int? diastolic,
          Value<int?> heartRate = const Value.absent(),
          String? arm,
          String? notes,
          int? timestamp,
          bool? isSynced}) =>
      BloodPressureReading(
        id: id ?? this.id,
        systolic: systolic ?? this.systolic,
        diastolic: diastolic ?? this.diastolic,
        heartRate: heartRate.present ? heartRate.value : this.heartRate,
        arm: arm ?? this.arm,
        notes: notes ?? this.notes,
        timestamp: timestamp ?? this.timestamp,
        isSynced: isSynced ?? this.isSynced,
      );
  BloodPressureReading copyWithCompanion(BloodPressureReadingsCompanion data) {
    return BloodPressureReading(
      id: data.id.present ? data.id.value : this.id,
      systolic: data.systolic.present ? data.systolic.value : this.systolic,
      diastolic: data.diastolic.present ? data.diastolic.value : this.diastolic,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
      arm: data.arm.present ? data.arm.value : this.arm,
      notes: data.notes.present ? data.notes.value : this.notes,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BloodPressureReading(')
          ..write('id: $id, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('heartRate: $heartRate, ')
          ..write('arm: $arm, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, systolic, diastolic, heartRate, arm, notes, timestamp, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BloodPressureReading &&
          other.id == this.id &&
          other.systolic == this.systolic &&
          other.diastolic == this.diastolic &&
          other.heartRate == this.heartRate &&
          other.arm == this.arm &&
          other.notes == this.notes &&
          other.timestamp == this.timestamp &&
          other.isSynced == this.isSynced);
}

class BloodPressureReadingsCompanion
    extends UpdateCompanion<BloodPressureReading> {
  final Value<int> id;
  final Value<int> systolic;
  final Value<int> diastolic;
  final Value<int?> heartRate;
  final Value<String> arm;
  final Value<String> notes;
  final Value<int> timestamp;
  final Value<bool> isSynced;
  const BloodPressureReadingsCompanion({
    this.id = const Value.absent(),
    this.systolic = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.arm = const Value.absent(),
    this.notes = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.isSynced = const Value.absent(),
  });
  BloodPressureReadingsCompanion.insert({
    this.id = const Value.absent(),
    required int systolic,
    required int diastolic,
    this.heartRate = const Value.absent(),
    this.arm = const Value.absent(),
    this.notes = const Value.absent(),
    required int timestamp,
    this.isSynced = const Value.absent(),
  })  : systolic = Value(systolic),
        diastolic = Value(diastolic),
        timestamp = Value(timestamp);
  static Insertable<BloodPressureReading> custom({
    Expression<int>? id,
    Expression<int>? systolic,
    Expression<int>? diastolic,
    Expression<int>? heartRate,
    Expression<String>? arm,
    Expression<String>? notes,
    Expression<int>? timestamp,
    Expression<bool>? isSynced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (systolic != null) 'systolic': systolic,
      if (diastolic != null) 'diastolic': diastolic,
      if (heartRate != null) 'heart_rate': heartRate,
      if (arm != null) 'arm': arm,
      if (notes != null) 'notes': notes,
      if (timestamp != null) 'timestamp': timestamp,
      if (isSynced != null) 'is_synced': isSynced,
    });
  }

  BloodPressureReadingsCompanion copyWith(
      {Value<int>? id,
      Value<int>? systolic,
      Value<int>? diastolic,
      Value<int?>? heartRate,
      Value<String>? arm,
      Value<String>? notes,
      Value<int>? timestamp,
      Value<bool>? isSynced}) {
    return BloodPressureReadingsCompanion(
      id: id ?? this.id,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      heartRate: heartRate ?? this.heartRate,
      arm: arm ?? this.arm,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (systolic.present) {
      map['systolic'] = Variable<int>(systolic.value);
    }
    if (diastolic.present) {
      map['diastolic'] = Variable<int>(diastolic.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    if (arm.present) {
      map['arm'] = Variable<String>(arm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BloodPressureReadingsCompanion(')
          ..write('id: $id, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('heartRate: $heartRate, ')
          ..write('arm: $arm, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }
}

class $WeightReadingsTable extends WeightReadings
    with TableInfo<$WeightReadingsTable, WeightReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, weightKg, notes, timestamp];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_readings';
  @override
  VerificationContext validateIntegrity(Insertable<WeightReading> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightReading(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timestamp'])!,
    );
  }

  @override
  $WeightReadingsTable createAlias(String alias) {
    return $WeightReadingsTable(attachedDatabase, alias);
  }
}

class WeightReading extends DataClass implements Insertable<WeightReading> {
  final int id;
  final double weightKg;
  final String notes;
  final int timestamp;
  const WeightReading(
      {required this.id,
      required this.weightKg,
      required this.notes,
      required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['weight_kg'] = Variable<double>(weightKg);
    map['notes'] = Variable<String>(notes);
    map['timestamp'] = Variable<int>(timestamp);
    return map;
  }

  WeightReadingsCompanion toCompanion(bool nullToAbsent) {
    return WeightReadingsCompanion(
      id: Value(id),
      weightKg: Value(weightKg),
      notes: Value(notes),
      timestamp: Value(timestamp),
    );
  }

  factory WeightReading.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightReading(
      id: serializer.fromJson<int>(json['id']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      notes: serializer.fromJson<String>(json['notes']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weightKg': serializer.toJson<double>(weightKg),
      'notes': serializer.toJson<String>(notes),
      'timestamp': serializer.toJson<int>(timestamp),
    };
  }

  WeightReading copyWith(
          {int? id, double? weightKg, String? notes, int? timestamp}) =>
      WeightReading(
        id: id ?? this.id,
        weightKg: weightKg ?? this.weightKg,
        notes: notes ?? this.notes,
        timestamp: timestamp ?? this.timestamp,
      );
  WeightReading copyWithCompanion(WeightReadingsCompanion data) {
    return WeightReading(
      id: data.id.present ? data.id.value : this.id,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      notes: data.notes.present ? data.notes.value : this.notes,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightReading(')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, weightKg, notes, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightReading &&
          other.id == this.id &&
          other.weightKg == this.weightKg &&
          other.notes == this.notes &&
          other.timestamp == this.timestamp);
}

class WeightReadingsCompanion extends UpdateCompanion<WeightReading> {
  final Value<int> id;
  final Value<double> weightKg;
  final Value<String> notes;
  final Value<int> timestamp;
  const WeightReadingsCompanion({
    this.id = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.notes = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  WeightReadingsCompanion.insert({
    this.id = const Value.absent(),
    required double weightKg,
    this.notes = const Value.absent(),
    required int timestamp,
  })  : weightKg = Value(weightKg),
        timestamp = Value(timestamp);
  static Insertable<WeightReading> custom({
    Expression<int>? id,
    Expression<double>? weightKg,
    Expression<String>? notes,
    Expression<int>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weightKg != null) 'weight_kg': weightKg,
      if (notes != null) 'notes': notes,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  WeightReadingsCompanion copyWith(
      {Value<int>? id,
      Value<double>? weightKg,
      Value<String>? notes,
      Value<int>? timestamp}) {
    return WeightReadingsCompanion(
      id: id ?? this.id,
      weightKg: weightKg ?? this.weightKg,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightReadingsCompanion(')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('notes: $notes, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _carbsLevelMeta =
      const VerificationMeta('carbsLevel');
  @override
  late final GeneratedColumn<String> carbsLevel = GeneratedColumn<String>(
      'carbs_level', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('MEDIUM'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, description, category, carbsLevel, timestamp];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(Insertable<FoodEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('carbs_level')) {
      context.handle(
          _carbsLevelMeta,
          carbsLevel.isAcceptableOrUnknown(
              data['carbs_level']!, _carbsLevelMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      carbsLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}carbs_level'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}timestamp'])!,
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }
}

class FoodEntry extends DataClass implements Insertable<FoodEntry> {
  final int id;
  final String description;
  final String category;
  final String carbsLevel;
  final int timestamp;
  const FoodEntry(
      {required this.id,
      required this.description,
      required this.category,
      required this.carbsLevel,
      required this.timestamp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['carbs_level'] = Variable<String>(carbsLevel);
    map['timestamp'] = Variable<int>(timestamp);
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      id: Value(id),
      description: Value(description),
      category: Value(category),
      carbsLevel: Value(carbsLevel),
      timestamp: Value(timestamp),
    );
  }

  factory FoodEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntry(
      id: serializer.fromJson<int>(json['id']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      carbsLevel: serializer.fromJson<String>(json['carbsLevel']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'carbsLevel': serializer.toJson<String>(carbsLevel),
      'timestamp': serializer.toJson<int>(timestamp),
    };
  }

  FoodEntry copyWith(
          {int? id,
          String? description,
          String? category,
          String? carbsLevel,
          int? timestamp}) =>
      FoodEntry(
        id: id ?? this.id,
        description: description ?? this.description,
        category: category ?? this.category,
        carbsLevel: carbsLevel ?? this.carbsLevel,
        timestamp: timestamp ?? this.timestamp,
      );
  FoodEntry copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntry(
      id: data.id.present ? data.id.value : this.id,
      description:
          data.description.present ? data.description.value : this.description,
      category: data.category.present ? data.category.value : this.category,
      carbsLevel:
          data.carbsLevel.present ? data.carbsLevel.value : this.carbsLevel,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntry(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('carbsLevel: $carbsLevel, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, description, category, carbsLevel, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntry &&
          other.id == this.id &&
          other.description == this.description &&
          other.category == this.category &&
          other.carbsLevel == this.carbsLevel &&
          other.timestamp == this.timestamp);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntry> {
  final Value<int> id;
  final Value<String> description;
  final Value<String> category;
  final Value<String> carbsLevel;
  final Value<int> timestamp;
  const FoodEntriesCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.carbsLevel = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String description,
    required String category,
    this.carbsLevel = const Value.absent(),
    required int timestamp,
  })  : description = Value(description),
        category = Value(category),
        timestamp = Value(timestamp);
  static Insertable<FoodEntry> custom({
    Expression<int>? id,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? carbsLevel,
    Expression<int>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (carbsLevel != null) 'carbs_level': carbsLevel,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  FoodEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? description,
      Value<String>? category,
      Value<String>? carbsLevel,
      Value<int>? timestamp}) {
    return FoodEntriesCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
      category: category ?? this.category,
      carbsLevel: carbsLevel ?? this.carbsLevel,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (carbsLevel.present) {
      map['carbs_level'] = Variable<String>(carbsLevel.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('carbsLevel: $carbsLevel, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $UserProfileTable extends UserProfile
    with TableInfo<$UserProfileTable, UserProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pregnancyStartDateMeta =
      const VerificationMeta('pregnancyStartDate');
  @override
  late final GeneratedColumn<int> pregnancyStartDate = GeneratedColumn<int>(
      'pregnancy_start_date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _doctorNameMeta =
      const VerificationMeta('doctorName');
  @override
  late final GeneratedColumn<String> doctorName = GeneratedColumn<String>(
      'doctor_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _doctorPhoneMeta =
      const VerificationMeta('doctorPhone');
  @override
  late final GeneratedColumn<String> doctorPhone = GeneratedColumn<String>(
      'doctor_phone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _targetGlucoseFastingMeta =
      const VerificationMeta('targetGlucoseFasting');
  @override
  late final GeneratedColumn<double> targetGlucoseFasting =
      GeneratedColumn<double>('target_glucose_fasting', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(95.0));
  static const VerificationMeta _targetGlucosePostMealMeta =
      const VerificationMeta('targetGlucosePostMeal');
  @override
  late final GeneratedColumn<double> targetGlucosePostMeal =
      GeneratedColumn<double>('target_glucose_post_meal', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(120.0));
  static const VerificationMeta _targetSystolicMaxMeta =
      const VerificationMeta('targetSystolicMax');
  @override
  late final GeneratedColumn<int> targetSystolicMax = GeneratedColumn<int>(
      'target_systolic_max', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(140));
  static const VerificationMeta _targetDiastolicMaxMeta =
      const VerificationMeta('targetDiastolicMax');
  @override
  late final GeneratedColumn<int> targetDiastolicMax = GeneratedColumn<int>(
      'target_diastolic_max', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(90));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        pregnancyStartDate,
        doctorName,
        doctorPhone,
        targetGlucoseFasting,
        targetGlucosePostMeal,
        targetSystolicMax,
        targetDiastolicMax
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('pregnancy_start_date')) {
      context.handle(
          _pregnancyStartDateMeta,
          pregnancyStartDate.isAcceptableOrUnknown(
              data['pregnancy_start_date']!, _pregnancyStartDateMeta));
    } else if (isInserting) {
      context.missing(_pregnancyStartDateMeta);
    }
    if (data.containsKey('doctor_name')) {
      context.handle(
          _doctorNameMeta,
          doctorName.isAcceptableOrUnknown(
              data['doctor_name']!, _doctorNameMeta));
    }
    if (data.containsKey('doctor_phone')) {
      context.handle(
          _doctorPhoneMeta,
          doctorPhone.isAcceptableOrUnknown(
              data['doctor_phone']!, _doctorPhoneMeta));
    }
    if (data.containsKey('target_glucose_fasting')) {
      context.handle(
          _targetGlucoseFastingMeta,
          targetGlucoseFasting.isAcceptableOrUnknown(
              data['target_glucose_fasting']!, _targetGlucoseFastingMeta));
    }
    if (data.containsKey('target_glucose_post_meal')) {
      context.handle(
          _targetGlucosePostMealMeta,
          targetGlucosePostMeal.isAcceptableOrUnknown(
              data['target_glucose_post_meal']!, _targetGlucosePostMealMeta));
    }
    if (data.containsKey('target_systolic_max')) {
      context.handle(
          _targetSystolicMaxMeta,
          targetSystolicMax.isAcceptableOrUnknown(
              data['target_systolic_max']!, _targetSystolicMaxMeta));
    }
    if (data.containsKey('target_diastolic_max')) {
      context.handle(
          _targetDiastolicMaxMeta,
          targetDiastolicMax.isAcceptableOrUnknown(
              data['target_diastolic_max']!, _targetDiastolicMaxMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      pregnancyStartDate: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pregnancy_start_date'])!,
      doctorName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}doctor_name'])!,
      doctorPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}doctor_phone'])!,
      targetGlucoseFasting: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}target_glucose_fasting'])!,
      targetGlucosePostMeal: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}target_glucose_post_meal'])!,
      targetSystolicMax: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}target_systolic_max'])!,
      targetDiastolicMax: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}target_diastolic_max'])!,
    );
  }

  @override
  $UserProfileTable createAlias(String alias) {
    return $UserProfileTable(attachedDatabase, alias);
  }
}

class UserProfileData extends DataClass implements Insertable<UserProfileData> {
  final int id;
  final String name;
  final int pregnancyStartDate;
  final String doctorName;
  final String doctorPhone;
  final double targetGlucoseFasting;
  final double targetGlucosePostMeal;
  final int targetSystolicMax;
  final int targetDiastolicMax;
  const UserProfileData(
      {required this.id,
      required this.name,
      required this.pregnancyStartDate,
      required this.doctorName,
      required this.doctorPhone,
      required this.targetGlucoseFasting,
      required this.targetGlucosePostMeal,
      required this.targetSystolicMax,
      required this.targetDiastolicMax});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['pregnancy_start_date'] = Variable<int>(pregnancyStartDate);
    map['doctor_name'] = Variable<String>(doctorName);
    map['doctor_phone'] = Variable<String>(doctorPhone);
    map['target_glucose_fasting'] = Variable<double>(targetGlucoseFasting);
    map['target_glucose_post_meal'] = Variable<double>(targetGlucosePostMeal);
    map['target_systolic_max'] = Variable<int>(targetSystolicMax);
    map['target_diastolic_max'] = Variable<int>(targetDiastolicMax);
    return map;
  }

  UserProfileCompanion toCompanion(bool nullToAbsent) {
    return UserProfileCompanion(
      id: Value(id),
      name: Value(name),
      pregnancyStartDate: Value(pregnancyStartDate),
      doctorName: Value(doctorName),
      doctorPhone: Value(doctorPhone),
      targetGlucoseFasting: Value(targetGlucoseFasting),
      targetGlucosePostMeal: Value(targetGlucosePostMeal),
      targetSystolicMax: Value(targetSystolicMax),
      targetDiastolicMax: Value(targetDiastolicMax),
    );
  }

  factory UserProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      pregnancyStartDate: serializer.fromJson<int>(json['pregnancyStartDate']),
      doctorName: serializer.fromJson<String>(json['doctorName']),
      doctorPhone: serializer.fromJson<String>(json['doctorPhone']),
      targetGlucoseFasting:
          serializer.fromJson<double>(json['targetGlucoseFasting']),
      targetGlucosePostMeal:
          serializer.fromJson<double>(json['targetGlucosePostMeal']),
      targetSystolicMax: serializer.fromJson<int>(json['targetSystolicMax']),
      targetDiastolicMax: serializer.fromJson<int>(json['targetDiastolicMax']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'pregnancyStartDate': serializer.toJson<int>(pregnancyStartDate),
      'doctorName': serializer.toJson<String>(doctorName),
      'doctorPhone': serializer.toJson<String>(doctorPhone),
      'targetGlucoseFasting': serializer.toJson<double>(targetGlucoseFasting),
      'targetGlucosePostMeal': serializer.toJson<double>(targetGlucosePostMeal),
      'targetSystolicMax': serializer.toJson<int>(targetSystolicMax),
      'targetDiastolicMax': serializer.toJson<int>(targetDiastolicMax),
    };
  }

  UserProfileData copyWith(
          {int? id,
          String? name,
          int? pregnancyStartDate,
          String? doctorName,
          String? doctorPhone,
          double? targetGlucoseFasting,
          double? targetGlucosePostMeal,
          int? targetSystolicMax,
          int? targetDiastolicMax}) =>
      UserProfileData(
        id: id ?? this.id,
        name: name ?? this.name,
        pregnancyStartDate: pregnancyStartDate ?? this.pregnancyStartDate,
        doctorName: doctorName ?? this.doctorName,
        doctorPhone: doctorPhone ?? this.doctorPhone,
        targetGlucoseFasting: targetGlucoseFasting ?? this.targetGlucoseFasting,
        targetGlucosePostMeal:
            targetGlucosePostMeal ?? this.targetGlucosePostMeal,
        targetSystolicMax: targetSystolicMax ?? this.targetSystolicMax,
        targetDiastolicMax: targetDiastolicMax ?? this.targetDiastolicMax,
      );
  UserProfileData copyWithCompanion(UserProfileCompanion data) {
    return UserProfileData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      pregnancyStartDate: data.pregnancyStartDate.present
          ? data.pregnancyStartDate.value
          : this.pregnancyStartDate,
      doctorName:
          data.doctorName.present ? data.doctorName.value : this.doctorName,
      doctorPhone:
          data.doctorPhone.present ? data.doctorPhone.value : this.doctorPhone,
      targetGlucoseFasting: data.targetGlucoseFasting.present
          ? data.targetGlucoseFasting.value
          : this.targetGlucoseFasting,
      targetGlucosePostMeal: data.targetGlucosePostMeal.present
          ? data.targetGlucosePostMeal.value
          : this.targetGlucosePostMeal,
      targetSystolicMax: data.targetSystolicMax.present
          ? data.targetSystolicMax.value
          : this.targetSystolicMax,
      targetDiastolicMax: data.targetDiastolicMax.present
          ? data.targetDiastolicMax.value
          : this.targetDiastolicMax,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pregnancyStartDate: $pregnancyStartDate, ')
          ..write('doctorName: $doctorName, ')
          ..write('doctorPhone: $doctorPhone, ')
          ..write('targetGlucoseFasting: $targetGlucoseFasting, ')
          ..write('targetGlucosePostMeal: $targetGlucosePostMeal, ')
          ..write('targetSystolicMax: $targetSystolicMax, ')
          ..write('targetDiastolicMax: $targetDiastolicMax')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      pregnancyStartDate,
      doctorName,
      doctorPhone,
      targetGlucoseFasting,
      targetGlucosePostMeal,
      targetSystolicMax,
      targetDiastolicMax);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileData &&
          other.id == this.id &&
          other.name == this.name &&
          other.pregnancyStartDate == this.pregnancyStartDate &&
          other.doctorName == this.doctorName &&
          other.doctorPhone == this.doctorPhone &&
          other.targetGlucoseFasting == this.targetGlucoseFasting &&
          other.targetGlucosePostMeal == this.targetGlucosePostMeal &&
          other.targetSystolicMax == this.targetSystolicMax &&
          other.targetDiastolicMax == this.targetDiastolicMax);
}

class UserProfileCompanion extends UpdateCompanion<UserProfileData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> pregnancyStartDate;
  final Value<String> doctorName;
  final Value<String> doctorPhone;
  final Value<double> targetGlucoseFasting;
  final Value<double> targetGlucosePostMeal;
  final Value<int> targetSystolicMax;
  final Value<int> targetDiastolicMax;
  const UserProfileCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pregnancyStartDate = const Value.absent(),
    this.doctorName = const Value.absent(),
    this.doctorPhone = const Value.absent(),
    this.targetGlucoseFasting = const Value.absent(),
    this.targetGlucosePostMeal = const Value.absent(),
    this.targetSystolicMax = const Value.absent(),
    this.targetDiastolicMax = const Value.absent(),
  });
  UserProfileCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int pregnancyStartDate,
    this.doctorName = const Value.absent(),
    this.doctorPhone = const Value.absent(),
    this.targetGlucoseFasting = const Value.absent(),
    this.targetGlucosePostMeal = const Value.absent(),
    this.targetSystolicMax = const Value.absent(),
    this.targetDiastolicMax = const Value.absent(),
  })  : name = Value(name),
        pregnancyStartDate = Value(pregnancyStartDate);
  static Insertable<UserProfileData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? pregnancyStartDate,
    Expression<String>? doctorName,
    Expression<String>? doctorPhone,
    Expression<double>? targetGlucoseFasting,
    Expression<double>? targetGlucosePostMeal,
    Expression<int>? targetSystolicMax,
    Expression<int>? targetDiastolicMax,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pregnancyStartDate != null)
        'pregnancy_start_date': pregnancyStartDate,
      if (doctorName != null) 'doctor_name': doctorName,
      if (doctorPhone != null) 'doctor_phone': doctorPhone,
      if (targetGlucoseFasting != null)
        'target_glucose_fasting': targetGlucoseFasting,
      if (targetGlucosePostMeal != null)
        'target_glucose_post_meal': targetGlucosePostMeal,
      if (targetSystolicMax != null) 'target_systolic_max': targetSystolicMax,
      if (targetDiastolicMax != null)
        'target_diastolic_max': targetDiastolicMax,
    });
  }

  UserProfileCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<int>? pregnancyStartDate,
      Value<String>? doctorName,
      Value<String>? doctorPhone,
      Value<double>? targetGlucoseFasting,
      Value<double>? targetGlucosePostMeal,
      Value<int>? targetSystolicMax,
      Value<int>? targetDiastolicMax}) {
    return UserProfileCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pregnancyStartDate: pregnancyStartDate ?? this.pregnancyStartDate,
      doctorName: doctorName ?? this.doctorName,
      doctorPhone: doctorPhone ?? this.doctorPhone,
      targetGlucoseFasting: targetGlucoseFasting ?? this.targetGlucoseFasting,
      targetGlucosePostMeal:
          targetGlucosePostMeal ?? this.targetGlucosePostMeal,
      targetSystolicMax: targetSystolicMax ?? this.targetSystolicMax,
      targetDiastolicMax: targetDiastolicMax ?? this.targetDiastolicMax,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (pregnancyStartDate.present) {
      map['pregnancy_start_date'] = Variable<int>(pregnancyStartDate.value);
    }
    if (doctorName.present) {
      map['doctor_name'] = Variable<String>(doctorName.value);
    }
    if (doctorPhone.present) {
      map['doctor_phone'] = Variable<String>(doctorPhone.value);
    }
    if (targetGlucoseFasting.present) {
      map['target_glucose_fasting'] =
          Variable<double>(targetGlucoseFasting.value);
    }
    if (targetGlucosePostMeal.present) {
      map['target_glucose_post_meal'] =
          Variable<double>(targetGlucosePostMeal.value);
    }
    if (targetSystolicMax.present) {
      map['target_systolic_max'] = Variable<int>(targetSystolicMax.value);
    }
    if (targetDiastolicMax.present) {
      map['target_diastolic_max'] = Variable<int>(targetDiastolicMax.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pregnancyStartDate: $pregnancyStartDate, ')
          ..write('doctorName: $doctorName, ')
          ..write('doctorPhone: $doctorPhone, ')
          ..write('targetGlucoseFasting: $targetGlucoseFasting, ')
          ..write('targetGlucosePostMeal: $targetGlucosePostMeal, ')
          ..write('targetSystolicMax: $targetSystolicMax, ')
          ..write('targetDiastolicMax: $targetDiastolicMax')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GlucoseReadingsTable glucoseReadings =
      $GlucoseReadingsTable(this);
  late final $BloodPressureReadingsTable bloodPressureReadings =
      $BloodPressureReadingsTable(this);
  late final $WeightReadingsTable weightReadings = $WeightReadingsTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $UserProfileTable userProfile = $UserProfileTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        glucoseReadings,
        bloodPressureReadings,
        weightReadings,
        foodEntries,
        userProfile
      ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$GlucoseReadingsTableCreateCompanionBuilder = GlucoseReadingsCompanion
    Function({
  Value<int> id,
  required double value,
  required String tag,
  Value<String> notes,
  required int timestamp,
  Value<bool> isSynced,
});
typedef $$GlucoseReadingsTableUpdateCompanionBuilder = GlucoseReadingsCompanion
    Function({
  Value<int> id,
  Value<double> value,
  Value<String> tag,
  Value<String> notes,
  Value<int> timestamp,
  Value<bool> isSynced,
});

class $$GlucoseReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));
}

class $$GlucoseReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));
}

class $$GlucoseReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$GlucoseReadingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GlucoseReadingsTable,
    GlucoseReading,
    $$GlucoseReadingsTableFilterComposer,
    $$GlucoseReadingsTableOrderingComposer,
    $$GlucoseReadingsTableAnnotationComposer,
    $$GlucoseReadingsTableCreateCompanionBuilder,
    $$GlucoseReadingsTableUpdateCompanionBuilder,
    (
      GlucoseReading,
      BaseReferences<_$AppDatabase, $GlucoseReadingsTable, GlucoseReading>
    ),
    GlucoseReading,
    PrefetchHooks Function()> {
  $$GlucoseReadingsTableTableManager(
      _$AppDatabase db, $GlucoseReadingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlucoseReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlucoseReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlucoseReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<double> value = const Value.absent(),
            Value<String> tag = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> timestamp = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
          }) =>
              GlucoseReadingsCompanion(
            id: id,
            value: value,
            tag: tag,
            notes: notes,
            timestamp: timestamp,
            isSynced: isSynced,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required double value,
            required String tag,
            Value<String> notes = const Value.absent(),
            required int timestamp,
            Value<bool> isSynced = const Value.absent(),
          }) =>
              GlucoseReadingsCompanion.insert(
            id: id,
            value: value,
            tag: tag,
            notes: notes,
            timestamp: timestamp,
            isSynced: isSynced,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GlucoseReadingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GlucoseReadingsTable,
    GlucoseReading,
    $$GlucoseReadingsTableFilterComposer,
    $$GlucoseReadingsTableOrderingComposer,
    $$GlucoseReadingsTableAnnotationComposer,
    $$GlucoseReadingsTableCreateCompanionBuilder,
    $$GlucoseReadingsTableUpdateCompanionBuilder,
    (
      GlucoseReading,
      BaseReferences<_$AppDatabase, $GlucoseReadingsTable, GlucoseReading>
    ),
    GlucoseReading,
    PrefetchHooks Function()>;
typedef $$BloodPressureReadingsTableCreateCompanionBuilder
    = BloodPressureReadingsCompanion Function({
  Value<int> id,
  required int systolic,
  required int diastolic,
  Value<int?> heartRate,
  Value<String> arm,
  Value<String> notes,
  required int timestamp,
  Value<bool> isSynced,
});
typedef $$BloodPressureReadingsTableUpdateCompanionBuilder
    = BloodPressureReadingsCompanion Function({
  Value<int> id,
  Value<int> systolic,
  Value<int> diastolic,
  Value<int?> heartRate,
  Value<String> arm,
  Value<String> notes,
  Value<int> timestamp,
  Value<bool> isSynced,
});

class $$BloodPressureReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $BloodPressureReadingsTable> {
  $$BloodPressureReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get systolic => $composableBuilder(
      column: $table.systolic, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get diastolic => $composableBuilder(
      column: $table.diastolic, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get heartRate => $composableBuilder(
      column: $table.heartRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arm => $composableBuilder(
      column: $table.arm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));
}

class $$BloodPressureReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BloodPressureReadingsTable> {
  $$BloodPressureReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get systolic => $composableBuilder(
      column: $table.systolic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diastolic => $composableBuilder(
      column: $table.diastolic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get heartRate => $composableBuilder(
      column: $table.heartRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arm => $composableBuilder(
      column: $table.arm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));
}

class $$BloodPressureReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BloodPressureReadingsTable> {
  $$BloodPressureReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get systolic =>
      $composableBuilder(column: $table.systolic, builder: (column) => column);

  GeneratedColumn<int> get diastolic =>
      $composableBuilder(column: $table.diastolic, builder: (column) => column);

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  GeneratedColumn<String> get arm =>
      $composableBuilder(column: $table.arm, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$BloodPressureReadingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BloodPressureReadingsTable,
    BloodPressureReading,
    $$BloodPressureReadingsTableFilterComposer,
    $$BloodPressureReadingsTableOrderingComposer,
    $$BloodPressureReadingsTableAnnotationComposer,
    $$BloodPressureReadingsTableCreateCompanionBuilder,
    $$BloodPressureReadingsTableUpdateCompanionBuilder,
    (
      BloodPressureReading,
      BaseReferences<_$AppDatabase, $BloodPressureReadingsTable,
          BloodPressureReading>
    ),
    BloodPressureReading,
    PrefetchHooks Function()> {
  $$BloodPressureReadingsTableTableManager(
      _$AppDatabase db, $BloodPressureReadingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BloodPressureReadingsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$BloodPressureReadingsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BloodPressureReadingsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> systolic = const Value.absent(),
            Value<int> diastolic = const Value.absent(),
            Value<int?> heartRate = const Value.absent(),
            Value<String> arm = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> timestamp = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
          }) =>
              BloodPressureReadingsCompanion(
            id: id,
            systolic: systolic,
            diastolic: diastolic,
            heartRate: heartRate,
            arm: arm,
            notes: notes,
            timestamp: timestamp,
            isSynced: isSynced,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int systolic,
            required int diastolic,
            Value<int?> heartRate = const Value.absent(),
            Value<String> arm = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required int timestamp,
            Value<bool> isSynced = const Value.absent(),
          }) =>
              BloodPressureReadingsCompanion.insert(
            id: id,
            systolic: systolic,
            diastolic: diastolic,
            heartRate: heartRate,
            arm: arm,
            notes: notes,
            timestamp: timestamp,
            isSynced: isSynced,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BloodPressureReadingsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $BloodPressureReadingsTable,
        BloodPressureReading,
        $$BloodPressureReadingsTableFilterComposer,
        $$BloodPressureReadingsTableOrderingComposer,
        $$BloodPressureReadingsTableAnnotationComposer,
        $$BloodPressureReadingsTableCreateCompanionBuilder,
        $$BloodPressureReadingsTableUpdateCompanionBuilder,
        (
          BloodPressureReading,
          BaseReferences<_$AppDatabase, $BloodPressureReadingsTable,
              BloodPressureReading>
        ),
        BloodPressureReading,
        PrefetchHooks Function()>;
typedef $$WeightReadingsTableCreateCompanionBuilder = WeightReadingsCompanion
    Function({
  Value<int> id,
  required double weightKg,
  Value<String> notes,
  required int timestamp,
});
typedef $$WeightReadingsTableUpdateCompanionBuilder = WeightReadingsCompanion
    Function({
  Value<int> id,
  Value<double> weightKg,
  Value<String> notes,
  Value<int> timestamp,
});

class $$WeightReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightReadingsTable> {
  $$WeightReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));
}

class $$WeightReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightReadingsTable> {
  $$WeightReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));
}

class $$WeightReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightReadingsTable> {
  $$WeightReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$WeightReadingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WeightReadingsTable,
    WeightReading,
    $$WeightReadingsTableFilterComposer,
    $$WeightReadingsTableOrderingComposer,
    $$WeightReadingsTableAnnotationComposer,
    $$WeightReadingsTableCreateCompanionBuilder,
    $$WeightReadingsTableUpdateCompanionBuilder,
    (
      WeightReading,
      BaseReferences<_$AppDatabase, $WeightReadingsTable, WeightReading>
    ),
    WeightReading,
    PrefetchHooks Function()> {
  $$WeightReadingsTableTableManager(
      _$AppDatabase db, $WeightReadingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<double> weightKg = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> timestamp = const Value.absent(),
          }) =>
              WeightReadingsCompanion(
            id: id,
            weightKg: weightKg,
            notes: notes,
            timestamp: timestamp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required double weightKg,
            Value<String> notes = const Value.absent(),
            required int timestamp,
          }) =>
              WeightReadingsCompanion.insert(
            id: id,
            weightKg: weightKg,
            notes: notes,
            timestamp: timestamp,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeightReadingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WeightReadingsTable,
    WeightReading,
    $$WeightReadingsTableFilterComposer,
    $$WeightReadingsTableOrderingComposer,
    $$WeightReadingsTableAnnotationComposer,
    $$WeightReadingsTableCreateCompanionBuilder,
    $$WeightReadingsTableUpdateCompanionBuilder,
    (
      WeightReading,
      BaseReferences<_$AppDatabase, $WeightReadingsTable, WeightReading>
    ),
    WeightReading,
    PrefetchHooks Function()>;
typedef $$FoodEntriesTableCreateCompanionBuilder = FoodEntriesCompanion
    Function({
  Value<int> id,
  required String description,
  required String category,
  Value<String> carbsLevel,
  required int timestamp,
});
typedef $$FoodEntriesTableUpdateCompanionBuilder = FoodEntriesCompanion
    Function({
  Value<int> id,
  Value<String> description,
  Value<String> category,
  Value<String> carbsLevel,
  Value<int> timestamp,
});

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get carbsLevel => $composableBuilder(
      column: $table.carbsLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get carbsLevel => $composableBuilder(
      column: $table.carbsLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get carbsLevel => $composableBuilder(
      column: $table.carbsLevel, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$FoodEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FoodEntriesTable,
    FoodEntry,
    $$FoodEntriesTableFilterComposer,
    $$FoodEntriesTableOrderingComposer,
    $$FoodEntriesTableAnnotationComposer,
    $$FoodEntriesTableCreateCompanionBuilder,
    $$FoodEntriesTableUpdateCompanionBuilder,
    (FoodEntry, BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntry>),
    FoodEntry,
    PrefetchHooks Function()> {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> carbsLevel = const Value.absent(),
            Value<int> timestamp = const Value.absent(),
          }) =>
              FoodEntriesCompanion(
            id: id,
            description: description,
            category: category,
            carbsLevel: carbsLevel,
            timestamp: timestamp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String description,
            required String category,
            Value<String> carbsLevel = const Value.absent(),
            required int timestamp,
          }) =>
              FoodEntriesCompanion.insert(
            id: id,
            description: description,
            category: category,
            carbsLevel: carbsLevel,
            timestamp: timestamp,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FoodEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FoodEntriesTable,
    FoodEntry,
    $$FoodEntriesTableFilterComposer,
    $$FoodEntriesTableOrderingComposer,
    $$FoodEntriesTableAnnotationComposer,
    $$FoodEntriesTableCreateCompanionBuilder,
    $$FoodEntriesTableUpdateCompanionBuilder,
    (FoodEntry, BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntry>),
    FoodEntry,
    PrefetchHooks Function()>;
typedef $$UserProfileTableCreateCompanionBuilder = UserProfileCompanion
    Function({
  Value<int> id,
  required String name,
  required int pregnancyStartDate,
  Value<String> doctorName,
  Value<String> doctorPhone,
  Value<double> targetGlucoseFasting,
  Value<double> targetGlucosePostMeal,
  Value<int> targetSystolicMax,
  Value<int> targetDiastolicMax,
});
typedef $$UserProfileTableUpdateCompanionBuilder = UserProfileCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<int> pregnancyStartDate,
  Value<String> doctorName,
  Value<String> doctorPhone,
  Value<double> targetGlucoseFasting,
  Value<double> targetGlucosePostMeal,
  Value<int> targetSystolicMax,
  Value<int> targetDiastolicMax,
});

class $$UserProfileTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pregnancyStartDate => $composableBuilder(
      column: $table.pregnancyStartDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get doctorName => $composableBuilder(
      column: $table.doctorName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get doctorPhone => $composableBuilder(
      column: $table.doctorPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetGlucoseFasting => $composableBuilder(
      column: $table.targetGlucoseFasting,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetGlucosePostMeal => $composableBuilder(
      column: $table.targetGlucosePostMeal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetSystolicMax => $composableBuilder(
      column: $table.targetSystolicMax,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetDiastolicMax => $composableBuilder(
      column: $table.targetDiastolicMax,
      builder: (column) => ColumnFilters(column));
}

class $$UserProfileTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pregnancyStartDate => $composableBuilder(
      column: $table.pregnancyStartDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get doctorName => $composableBuilder(
      column: $table.doctorName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get doctorPhone => $composableBuilder(
      column: $table.doctorPhone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetGlucoseFasting => $composableBuilder(
      column: $table.targetGlucoseFasting,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetGlucosePostMeal => $composableBuilder(
      column: $table.targetGlucosePostMeal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetSystolicMax => $composableBuilder(
      column: $table.targetSystolicMax,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetDiastolicMax => $composableBuilder(
      column: $table.targetDiastolicMax,
      builder: (column) => ColumnOrderings(column));
}

class $$UserProfileTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileTable> {
  $$UserProfileTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get pregnancyStartDate => $composableBuilder(
      column: $table.pregnancyStartDate, builder: (column) => column);

  GeneratedColumn<String> get doctorName => $composableBuilder(
      column: $table.doctorName, builder: (column) => column);

  GeneratedColumn<String> get doctorPhone => $composableBuilder(
      column: $table.doctorPhone, builder: (column) => column);

  GeneratedColumn<double> get targetGlucoseFasting => $composableBuilder(
      column: $table.targetGlucoseFasting, builder: (column) => column);

  GeneratedColumn<double> get targetGlucosePostMeal => $composableBuilder(
      column: $table.targetGlucosePostMeal, builder: (column) => column);

  GeneratedColumn<int> get targetSystolicMax => $composableBuilder(
      column: $table.targetSystolicMax, builder: (column) => column);

  GeneratedColumn<int> get targetDiastolicMax => $composableBuilder(
      column: $table.targetDiastolicMax, builder: (column) => column);
}

class $$UserProfileTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProfileTable,
    UserProfileData,
    $$UserProfileTableFilterComposer,
    $$UserProfileTableOrderingComposer,
    $$UserProfileTableAnnotationComposer,
    $$UserProfileTableCreateCompanionBuilder,
    $$UserProfileTableUpdateCompanionBuilder,
    (
      UserProfileData,
      BaseReferences<_$AppDatabase, $UserProfileTable, UserProfileData>
    ),
    UserProfileData,
    PrefetchHooks Function()> {
  $$UserProfileTableTableManager(_$AppDatabase db, $UserProfileTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> pregnancyStartDate = const Value.absent(),
            Value<String> doctorName = const Value.absent(),
            Value<String> doctorPhone = const Value.absent(),
            Value<double> targetGlucoseFasting = const Value.absent(),
            Value<double> targetGlucosePostMeal = const Value.absent(),
            Value<int> targetSystolicMax = const Value.absent(),
            Value<int> targetDiastolicMax = const Value.absent(),
          }) =>
              UserProfileCompanion(
            id: id,
            name: name,
            pregnancyStartDate: pregnancyStartDate,
            doctorName: doctorName,
            doctorPhone: doctorPhone,
            targetGlucoseFasting: targetGlucoseFasting,
            targetGlucosePostMeal: targetGlucosePostMeal,
            targetSystolicMax: targetSystolicMax,
            targetDiastolicMax: targetDiastolicMax,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required int pregnancyStartDate,
            Value<String> doctorName = const Value.absent(),
            Value<String> doctorPhone = const Value.absent(),
            Value<double> targetGlucoseFasting = const Value.absent(),
            Value<double> targetGlucosePostMeal = const Value.absent(),
            Value<int> targetSystolicMax = const Value.absent(),
            Value<int> targetDiastolicMax = const Value.absent(),
          }) =>
              UserProfileCompanion.insert(
            id: id,
            name: name,
            pregnancyStartDate: pregnancyStartDate,
            doctorName: doctorName,
            doctorPhone: doctorPhone,
            targetGlucoseFasting: targetGlucoseFasting,
            targetGlucosePostMeal: targetGlucosePostMeal,
            targetSystolicMax: targetSystolicMax,
            targetDiastolicMax: targetDiastolicMax,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProfileTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProfileTable,
    UserProfileData,
    $$UserProfileTableFilterComposer,
    $$UserProfileTableOrderingComposer,
    $$UserProfileTableAnnotationComposer,
    $$UserProfileTableCreateCompanionBuilder,
    $$UserProfileTableUpdateCompanionBuilder,
    (
      UserProfileData,
      BaseReferences<_$AppDatabase, $UserProfileTable, UserProfileData>
    ),
    UserProfileData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GlucoseReadingsTableTableManager get glucoseReadings =>
      $$GlucoseReadingsTableTableManager(_db, _db.glucoseReadings);
  $$BloodPressureReadingsTableTableManager get bloodPressureReadings =>
      $$BloodPressureReadingsTableTableManager(_db, _db.bloodPressureReadings);
  $$WeightReadingsTableTableManager get weightReadings =>
      $$WeightReadingsTableTableManager(_db, _db.weightReadings);
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$UserProfileTableTableManager get userProfile =>
      $$UserProfileTableTableManager(_db, _db.userProfile);
}
