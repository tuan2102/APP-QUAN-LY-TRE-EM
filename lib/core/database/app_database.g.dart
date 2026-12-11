// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsageDaysTable extends UsageDays
    with TableInfo<$UsageDaysTable, UsageDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMsMeta = const VerificationMeta(
    'totalMs',
  );
  @override
  late final GeneratedColumn<int> totalMs = GeneratedColumn<int>(
    'total_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _opensJsonMeta = const VerificationMeta(
    'opensJson',
  );
  @override
  late final GeneratedColumn<String> opensJson = GeneratedColumn<String>(
    'opens_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eyeTooCloseMeta = const VerificationMeta(
    'eyeTooClose',
  );
  @override
  late final GeneratedColumn<int> eyeTooClose = GeneratedColumn<int>(
    'eye_too_close',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _eyeSleepyMeta = const VerificationMeta(
    'eyeSleepy',
  );
  @override
  late final GeneratedColumn<int> eyeSleepy = GeneratedColumn<int>(
    'eye_sleepy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    totalMs,
    updatedAt,
    checkedAt,
    syncedAt,
    opensJson,
    eyeTooClose,
    eyeSleepy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('total_ms')) {
      context.handle(
        _totalMsMeta,
        totalMs.isAcceptableOrUnknown(data['total_ms']!, _totalMsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('opens_json')) {
      context.handle(
        _opensJsonMeta,
        opensJson.isAcceptableOrUnknown(data['opens_json']!, _opensJsonMeta),
      );
    }
    if (data.containsKey('eye_too_close')) {
      context.handle(
        _eyeTooCloseMeta,
        eyeTooClose.isAcceptableOrUnknown(
          data['eye_too_close']!,
          _eyeTooCloseMeta,
        ),
      );
    }
    if (data.containsKey('eye_sleepy')) {
      context.handle(
        _eyeSleepyMeta,
        eyeSleepy.isAcceptableOrUnknown(data['eye_sleepy']!, _eyeSleepyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  UsageDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      totalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      opensJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opens_json'],
      ),
      eyeTooClose: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eye_too_close'],
      )!,
      eyeSleepy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eye_sleepy'],
      )!,
    );
  }

  @override
  $UsageDaysTable createAlias(String alias) {
    return $UsageDaysTable(attachedDatabase, alias);
  }
}

class UsageDayRow extends DataClass implements Insertable<UsageDayRow> {
  /// Ngày dạng yyyy-MM-dd.
  final String day;
  final int totalMs;

  /// Lần cuối số liệu thay đổi.
  final DateTime updatedAt;

  /// Lần cuối đọc lại từ Android (kể cả khi số liệu không đổi).
  final DateTime checkedAt;

  /// Lần cuối đẩy lên Firestore thành công; null = chưa đồng bộ.
  final DateTime? syncedAt;

  /// Bước 10: số lần mở từng app theo giờ, JSON `[{"p": package, "h": giờ, "n": số lần}]`.
  final String? opensJson;

  /// Bước 12: số lần nhắc "ngồi xa màn hình" trong ngày (chỉ đếm, không lưu ảnh).
  final int eyeTooClose;

  /// Bước 12: số lần nhắc "mắt mỏi, đi ngủ" trong ngày.
  final int eyeSleepy;
  const UsageDayRow({
    required this.day,
    required this.totalMs,
    required this.updatedAt,
    required this.checkedAt,
    this.syncedAt,
    this.opensJson,
    required this.eyeTooClose,
    required this.eyeSleepy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['total_ms'] = Variable<int>(totalMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['checked_at'] = Variable<DateTime>(checkedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    if (!nullToAbsent || opensJson != null) {
      map['opens_json'] = Variable<String>(opensJson);
    }
    map['eye_too_close'] = Variable<int>(eyeTooClose);
    map['eye_sleepy'] = Variable<int>(eyeSleepy);
    return map;
  }

  UsageDaysCompanion toCompanion(bool nullToAbsent) {
    return UsageDaysCompanion(
      day: Value(day),
      totalMs: Value(totalMs),
      updatedAt: Value(updatedAt),
      checkedAt: Value(checkedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      opensJson: opensJson == null && nullToAbsent
          ? const Value.absent()
          : Value(opensJson),
      eyeTooClose: Value(eyeTooClose),
      eyeSleepy: Value(eyeSleepy),
    );
  }

  factory UsageDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageDayRow(
      day: serializer.fromJson<String>(json['day']),
      totalMs: serializer.fromJson<int>(json['totalMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      checkedAt: serializer.fromJson<DateTime>(json['checkedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      opensJson: serializer.fromJson<String?>(json['opensJson']),
      eyeTooClose: serializer.fromJson<int>(json['eyeTooClose']),
      eyeSleepy: serializer.fromJson<int>(json['eyeSleepy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'totalMs': serializer.toJson<int>(totalMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'checkedAt': serializer.toJson<DateTime>(checkedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'opensJson': serializer.toJson<String?>(opensJson),
      'eyeTooClose': serializer.toJson<int>(eyeTooClose),
      'eyeSleepy': serializer.toJson<int>(eyeSleepy),
    };
  }

  UsageDayRow copyWith({
    String? day,
    int? totalMs,
    DateTime? updatedAt,
    DateTime? checkedAt,
    Value<DateTime?> syncedAt = const Value.absent(),
    Value<String?> opensJson = const Value.absent(),
    int? eyeTooClose,
    int? eyeSleepy,
  }) => UsageDayRow(
    day: day ?? this.day,
    totalMs: totalMs ?? this.totalMs,
    updatedAt: updatedAt ?? this.updatedAt,
    checkedAt: checkedAt ?? this.checkedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    opensJson: opensJson.present ? opensJson.value : this.opensJson,
    eyeTooClose: eyeTooClose ?? this.eyeTooClose,
    eyeSleepy: eyeSleepy ?? this.eyeSleepy,
  );
  UsageDayRow copyWithCompanion(UsageDaysCompanion data) {
    return UsageDayRow(
      day: data.day.present ? data.day.value : this.day,
      totalMs: data.totalMs.present ? data.totalMs.value : this.totalMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      opensJson: data.opensJson.present ? data.opensJson.value : this.opensJson,
      eyeTooClose: data.eyeTooClose.present
          ? data.eyeTooClose.value
          : this.eyeTooClose,
      eyeSleepy: data.eyeSleepy.present ? data.eyeSleepy.value : this.eyeSleepy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageDayRow(')
          ..write('day: $day, ')
          ..write('totalMs: $totalMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('opensJson: $opensJson, ')
          ..write('eyeTooClose: $eyeTooClose, ')
          ..write('eyeSleepy: $eyeSleepy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    totalMs,
    updatedAt,
    checkedAt,
    syncedAt,
    opensJson,
    eyeTooClose,
    eyeSleepy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageDayRow &&
          other.day == this.day &&
          other.totalMs == this.totalMs &&
          other.updatedAt == this.updatedAt &&
          other.checkedAt == this.checkedAt &&
          other.syncedAt == this.syncedAt &&
          other.opensJson == this.opensJson &&
          other.eyeTooClose == this.eyeTooClose &&
          other.eyeSleepy == this.eyeSleepy);
}

class UsageDaysCompanion extends UpdateCompanion<UsageDayRow> {
  final Value<String> day;
  final Value<int> totalMs;
  final Value<DateTime> updatedAt;
  final Value<DateTime> checkedAt;
  final Value<DateTime?> syncedAt;
  final Value<String?> opensJson;
  final Value<int> eyeTooClose;
  final Value<int> eyeSleepy;
  final Value<int> rowid;
  const UsageDaysCompanion({
    this.day = const Value.absent(),
    this.totalMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.opensJson = const Value.absent(),
    this.eyeTooClose = const Value.absent(),
    this.eyeSleepy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageDaysCompanion.insert({
    required String day,
    required int totalMs,
    required DateTime updatedAt,
    required DateTime checkedAt,
    this.syncedAt = const Value.absent(),
    this.opensJson = const Value.absent(),
    this.eyeTooClose = const Value.absent(),
    this.eyeSleepy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       totalMs = Value(totalMs),
       updatedAt = Value(updatedAt),
       checkedAt = Value(checkedAt);
  static Insertable<UsageDayRow> custom({
    Expression<String>? day,
    Expression<int>? totalMs,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? checkedAt,
    Expression<DateTime>? syncedAt,
    Expression<String>? opensJson,
    Expression<int>? eyeTooClose,
    Expression<int>? eyeSleepy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (totalMs != null) 'total_ms': totalMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (opensJson != null) 'opens_json': opensJson,
      if (eyeTooClose != null) 'eye_too_close': eyeTooClose,
      if (eyeSleepy != null) 'eye_sleepy': eyeSleepy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageDaysCompanion copyWith({
    Value<String>? day,
    Value<int>? totalMs,
    Value<DateTime>? updatedAt,
    Value<DateTime>? checkedAt,
    Value<DateTime?>? syncedAt,
    Value<String?>? opensJson,
    Value<int>? eyeTooClose,
    Value<int>? eyeSleepy,
    Value<int>? rowid,
  }) {
    return UsageDaysCompanion(
      day: day ?? this.day,
      totalMs: totalMs ?? this.totalMs,
      updatedAt: updatedAt ?? this.updatedAt,
      checkedAt: checkedAt ?? this.checkedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      opensJson: opensJson ?? this.opensJson,
      eyeTooClose: eyeTooClose ?? this.eyeTooClose,
      eyeSleepy: eyeSleepy ?? this.eyeSleepy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (totalMs.present) {
      map['total_ms'] = Variable<int>(totalMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (opensJson.present) {
      map['opens_json'] = Variable<String>(opensJson.value);
    }
    if (eyeTooClose.present) {
      map['eye_too_close'] = Variable<int>(eyeTooClose.value);
    }
    if (eyeSleepy.present) {
      map['eye_sleepy'] = Variable<int>(eyeSleepy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageDaysCompanion(')
          ..write('day: $day, ')
          ..write('totalMs: $totalMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('opensJson: $opensJson, ')
          ..write('eyeTooClose: $eyeTooClose, ')
          ..write('eyeSleepy: $eyeSleepy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsageAppsTable extends UsageApps
    with TableInfo<$UsageAppsTable, UsageAppRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usage_days (day) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appNameMeta = const VerificationMeta(
    'appName',
  );
  @override
  late final GeneratedColumn<String> appName = GeneratedColumn<String>(
    'app_name',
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
  static const VerificationMeta _totalMsMeta = const VerificationMeta(
    'totalMs',
  );
  @override
  late final GeneratedColumn<int> totalMs = GeneratedColumn<int>(
    'total_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    packageName,
    appName,
    category,
    totalMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageAppRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('app_name')) {
      context.handle(
        _appNameMeta,
        appName.isAcceptableOrUnknown(data['app_name']!, _appNameMeta),
      );
    } else if (isInserting) {
      context.missing(_appNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('total_ms')) {
      context.handle(
        _totalMsMeta,
        totalMs.isAcceptableOrUnknown(data['total_ms']!, _totalMsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, packageName};
  @override
  UsageAppRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageAppRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      totalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ms'],
      )!,
    );
  }

  @override
  $UsageAppsTable createAlias(String alias) {
    return $UsageAppsTable(attachedDatabase, alias);
  }
}

class UsageAppRow extends DataClass implements Insertable<UsageAppRow> {
  final String day;
  final String packageName;
  final String appName;
  final String category;
  final int totalMs;
  const UsageAppRow({
    required this.day,
    required this.packageName,
    required this.appName,
    required this.category,
    required this.totalMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['package_name'] = Variable<String>(packageName);
    map['app_name'] = Variable<String>(appName);
    map['category'] = Variable<String>(category);
    map['total_ms'] = Variable<int>(totalMs);
    return map;
  }

  UsageAppsCompanion toCompanion(bool nullToAbsent) {
    return UsageAppsCompanion(
      day: Value(day),
      packageName: Value(packageName),
      appName: Value(appName),
      category: Value(category),
      totalMs: Value(totalMs),
    );
  }

  factory UsageAppRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageAppRow(
      day: serializer.fromJson<String>(json['day']),
      packageName: serializer.fromJson<String>(json['packageName']),
      appName: serializer.fromJson<String>(json['appName']),
      category: serializer.fromJson<String>(json['category']),
      totalMs: serializer.fromJson<int>(json['totalMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'packageName': serializer.toJson<String>(packageName),
      'appName': serializer.toJson<String>(appName),
      'category': serializer.toJson<String>(category),
      'totalMs': serializer.toJson<int>(totalMs),
    };
  }

  UsageAppRow copyWith({
    String? day,
    String? packageName,
    String? appName,
    String? category,
    int? totalMs,
  }) => UsageAppRow(
    day: day ?? this.day,
    packageName: packageName ?? this.packageName,
    appName: appName ?? this.appName,
    category: category ?? this.category,
    totalMs: totalMs ?? this.totalMs,
  );
  UsageAppRow copyWithCompanion(UsageAppsCompanion data) {
    return UsageAppRow(
      day: data.day.present ? data.day.value : this.day,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appName: data.appName.present ? data.appName.value : this.appName,
      category: data.category.present ? data.category.value : this.category,
      totalMs: data.totalMs.present ? data.totalMs.value : this.totalMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageAppRow(')
          ..write('day: $day, ')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('category: $category, ')
          ..write('totalMs: $totalMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, packageName, appName, category, totalMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageAppRow &&
          other.day == this.day &&
          other.packageName == this.packageName &&
          other.appName == this.appName &&
          other.category == this.category &&
          other.totalMs == this.totalMs);
}

class UsageAppsCompanion extends UpdateCompanion<UsageAppRow> {
  final Value<String> day;
  final Value<String> packageName;
  final Value<String> appName;
  final Value<String> category;
  final Value<int> totalMs;
  final Value<int> rowid;
  const UsageAppsCompanion({
    this.day = const Value.absent(),
    this.packageName = const Value.absent(),
    this.appName = const Value.absent(),
    this.category = const Value.absent(),
    this.totalMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageAppsCompanion.insert({
    required String day,
    required String packageName,
    required String appName,
    required String category,
    required int totalMs,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       packageName = Value(packageName),
       appName = Value(appName),
       category = Value(category),
       totalMs = Value(totalMs);
  static Insertable<UsageAppRow> custom({
    Expression<String>? day,
    Expression<String>? packageName,
    Expression<String>? appName,
    Expression<String>? category,
    Expression<int>? totalMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (packageName != null) 'package_name': packageName,
      if (appName != null) 'app_name': appName,
      if (category != null) 'category': category,
      if (totalMs != null) 'total_ms': totalMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageAppsCompanion copyWith({
    Value<String>? day,
    Value<String>? packageName,
    Value<String>? appName,
    Value<String>? category,
    Value<int>? totalMs,
    Value<int>? rowid,
  }) {
    return UsageAppsCompanion(
      day: day ?? this.day,
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      category: category ?? this.category,
      totalMs: totalMs ?? this.totalMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appName.present) {
      map['app_name'] = Variable<String>(appName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (totalMs.present) {
      map['total_ms'] = Variable<int>(totalMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageAppsCompanion(')
          ..write('day: $day, ')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('category: $category, ')
          ..write('totalMs: $totalMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuardCacheTable extends GuardCache
    with TableInfo<$GuardCacheTable, GuardCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuardCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesJsonMeta = const VerificationMeta(
    'rulesJson',
  );
  @override
  late final GeneratedColumn<String> rulesJson = GeneratedColumn<String>(
    'rules_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appsJsonMeta = const VerificationMeta(
    'appsJson',
  );
  @override
  late final GeneratedColumn<String> appsJson = GeneratedColumn<String>(
    'apps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestsJsonMeta = const VerificationMeta(
    'requestsJson',
  );
  @override
  late final GeneratedColumn<String> requestsJson = GeneratedColumn<String>(
    'requests_json',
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
  List<GeneratedColumn> get $columns => [
    childId,
    rulesJson,
    appsJson,
    requestsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guard_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuardCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('rules_json')) {
      context.handle(
        _rulesJsonMeta,
        rulesJson.isAcceptableOrUnknown(data['rules_json']!, _rulesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rulesJsonMeta);
    }
    if (data.containsKey('apps_json')) {
      context.handle(
        _appsJsonMeta,
        appsJson.isAcceptableOrUnknown(data['apps_json']!, _appsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_appsJsonMeta);
    }
    if (data.containsKey('requests_json')) {
      context.handle(
        _requestsJsonMeta,
        requestsJson.isAcceptableOrUnknown(
          data['requests_json']!,
          _requestsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestsJsonMeta);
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
  Set<GeneratedColumn> get $primaryKey => {childId};
  @override
  GuardCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuardCacheRow(
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      rulesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_json'],
      )!,
      appsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apps_json'],
      )!,
      requestsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requests_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GuardCacheTable createAlias(String alias) {
    return $GuardCacheTable(attachedDatabase, alias);
  }
}

class GuardCacheRow extends DataClass implements Insertable<GuardCacheRow> {
  final String childId;

  /// `rules/current` dạng JSON (ChildRules).
  final String rulesJson;

  /// Trạng thái từng app (`apps/{package}`, không gồm icon) dạng JSON.
  final String appsJson;

  /// Yêu cầu xin thêm giờ của hôm nay dạng JSON.
  final String requestsJson;
  final DateTime updatedAt;
  const GuardCacheRow({
    required this.childId,
    required this.rulesJson,
    required this.appsJson,
    required this.requestsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['child_id'] = Variable<String>(childId);
    map['rules_json'] = Variable<String>(rulesJson);
    map['apps_json'] = Variable<String>(appsJson);
    map['requests_json'] = Variable<String>(requestsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GuardCacheCompanion toCompanion(bool nullToAbsent) {
    return GuardCacheCompanion(
      childId: Value(childId),
      rulesJson: Value(rulesJson),
      appsJson: Value(appsJson),
      requestsJson: Value(requestsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory GuardCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuardCacheRow(
      childId: serializer.fromJson<String>(json['childId']),
      rulesJson: serializer.fromJson<String>(json['rulesJson']),
      appsJson: serializer.fromJson<String>(json['appsJson']),
      requestsJson: serializer.fromJson<String>(json['requestsJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'childId': serializer.toJson<String>(childId),
      'rulesJson': serializer.toJson<String>(rulesJson),
      'appsJson': serializer.toJson<String>(appsJson),
      'requestsJson': serializer.toJson<String>(requestsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GuardCacheRow copyWith({
    String? childId,
    String? rulesJson,
    String? appsJson,
    String? requestsJson,
    DateTime? updatedAt,
  }) => GuardCacheRow(
    childId: childId ?? this.childId,
    rulesJson: rulesJson ?? this.rulesJson,
    appsJson: appsJson ?? this.appsJson,
    requestsJson: requestsJson ?? this.requestsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GuardCacheRow copyWithCompanion(GuardCacheCompanion data) {
    return GuardCacheRow(
      childId: data.childId.present ? data.childId.value : this.childId,
      rulesJson: data.rulesJson.present ? data.rulesJson.value : this.rulesJson,
      appsJson: data.appsJson.present ? data.appsJson.value : this.appsJson,
      requestsJson: data.requestsJson.present
          ? data.requestsJson.value
          : this.requestsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuardCacheRow(')
          ..write('childId: $childId, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('appsJson: $appsJson, ')
          ..write('requestsJson: $requestsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(childId, rulesJson, appsJson, requestsJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuardCacheRow &&
          other.childId == this.childId &&
          other.rulesJson == this.rulesJson &&
          other.appsJson == this.appsJson &&
          other.requestsJson == this.requestsJson &&
          other.updatedAt == this.updatedAt);
}

class GuardCacheCompanion extends UpdateCompanion<GuardCacheRow> {
  final Value<String> childId;
  final Value<String> rulesJson;
  final Value<String> appsJson;
  final Value<String> requestsJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const GuardCacheCompanion({
    this.childId = const Value.absent(),
    this.rulesJson = const Value.absent(),
    this.appsJson = const Value.absent(),
    this.requestsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuardCacheCompanion.insert({
    required String childId,
    required String rulesJson,
    required String appsJson,
    required String requestsJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : childId = Value(childId),
       rulesJson = Value(rulesJson),
       appsJson = Value(appsJson),
       requestsJson = Value(requestsJson),
       updatedAt = Value(updatedAt);
  static Insertable<GuardCacheRow> custom({
    Expression<String>? childId,
    Expression<String>? rulesJson,
    Expression<String>? appsJson,
    Expression<String>? requestsJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (childId != null) 'child_id': childId,
      if (rulesJson != null) 'rules_json': rulesJson,
      if (appsJson != null) 'apps_json': appsJson,
      if (requestsJson != null) 'requests_json': requestsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuardCacheCompanion copyWith({
    Value<String>? childId,
    Value<String>? rulesJson,
    Value<String>? appsJson,
    Value<String>? requestsJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return GuardCacheCompanion(
      childId: childId ?? this.childId,
      rulesJson: rulesJson ?? this.rulesJson,
      appsJson: appsJson ?? this.appsJson,
      requestsJson: requestsJson ?? this.requestsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (rulesJson.present) {
      map['rules_json'] = Variable<String>(rulesJson.value);
    }
    if (appsJson.present) {
      map['apps_json'] = Variable<String>(appsJson.value);
    }
    if (requestsJson.present) {
      map['requests_json'] = Variable<String>(requestsJson.value);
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
    return (StringBuffer('GuardCacheCompanion(')
          ..write('childId: $childId, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('appsJson: $appsJson, ')
          ..write('requestsJson: $requestsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsageDaysTable usageDays = $UsageDaysTable(this);
  late final $UsageAppsTable usageApps = $UsageAppsTable(this);
  late final $GuardCacheTable guardCache = $GuardCacheTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usageDays,
    usageApps,
    guardCache,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usage_days',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('usage_apps', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsageDaysTableCreateCompanionBuilder = UsageDaysCompanion Function({
  required String day,
  required int totalMs,
  required DateTime updatedAt,
  required DateTime checkedAt,
  Value<DateTime?> syncedAt,
  Value<String?> opensJson,
  Value<int> eyeTooClose,
  Value<int> eyeSleepy,
  Value<int> rowid,
});
typedef $$UsageDaysTableUpdateCompanionBuilder = UsageDaysCompanion Function({
  Value<String> day,
  Value<int> totalMs,
  Value<DateTime> updatedAt,
  Value<DateTime> checkedAt,
  Value<DateTime?> syncedAt,
  Value<String?> opensJson,
  Value<int> eyeTooClose,
  Value<int> eyeSleepy,
  Value<int> rowid,
});

final class $$UsageDaysTableReferences
    extends BaseReferences<_$AppDatabase, $UsageDaysTable, UsageDayRow> {
  $$UsageDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UsageAppsTable, List<UsageAppRow>>
  _usageAppsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.usageApps,
    aliasName: 'usage_days__day__usage_apps__day',
  );

  $$UsageAppsTableProcessedTableManager get usageAppsRefs {
    final manager = $$UsageAppsTableTableManager(
      $_db,
      $_db.usageApps,
    ).filter((f) => f.day.day.sqlEquals($_itemColumn<String>('day')!));

    final cache = $_typedResult.readTableOrNull(_usageAppsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsageDaysTableFilterComposer
    extends Composer<_$AppDatabase, $UsageDaysTable> {
  $$UsageDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opensJson => $composableBuilder(
    column: $table.opensJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eyeTooClose => $composableBuilder(
    column: $table.eyeTooClose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eyeSleepy => $composableBuilder(
    column: $table.eyeSleepy,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> usageAppsRefs(
    Expression<bool> Function($$UsageAppsTableFilterComposer f) f,
  ) {
    final $$UsageAppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.usageApps,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsageAppsTableFilterComposer(
            $db: $db,
            $table: $db.usageApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsageDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $UsageDaysTable> {
  $$UsageDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opensJson => $composableBuilder(
    column: $table.opensJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eyeTooClose => $composableBuilder(
    column: $table.eyeTooClose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eyeSleepy => $composableBuilder(
    column: $table.eyeSleepy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsageDaysTable> {
  $$UsageDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get totalMs =>
      $composableBuilder(column: $table.totalMs, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get opensJson =>
      $composableBuilder(column: $table.opensJson, builder: (column) => column);

  GeneratedColumn<int> get eyeTooClose => $composableBuilder(
    column: $table.eyeTooClose,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eyeSleepy =>
      $composableBuilder(column: $table.eyeSleepy, builder: (column) => column);

  Expression<T> usageAppsRefs<T extends Object>(
    Expression<T> Function($$UsageAppsTableAnnotationComposer a) f,
  ) {
    final $$UsageAppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.usageApps,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsageAppsTableAnnotationComposer(
            $db: $db,
            $table: $db.usageApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsageDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsageDaysTable,
          UsageDayRow,
          $$UsageDaysTableFilterComposer,
          $$UsageDaysTableOrderingComposer,
          $$UsageDaysTableAnnotationComposer,
          $$UsageDaysTableCreateCompanionBuilder,
          $$UsageDaysTableUpdateCompanionBuilder,
          (UsageDayRow, $$UsageDaysTableReferences),
          UsageDayRow,
          PrefetchHooks Function({bool usageAppsRefs})
        > {
  $$UsageDaysTableTableManager(_$AppDatabase db, $UsageDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> totalMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> checkedAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> opensJson = const Value.absent(),
                Value<int> eyeTooClose = const Value.absent(),
                Value<int> eyeSleepy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageDaysCompanion(
                day: day,
                totalMs: totalMs,
                updatedAt: updatedAt,
                checkedAt: checkedAt,
                syncedAt: syncedAt,
                opensJson: opensJson,
                eyeTooClose: eyeTooClose,
                eyeSleepy: eyeSleepy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int totalMs,
                required DateTime updatedAt,
                required DateTime checkedAt,
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> opensJson = const Value.absent(),
                Value<int> eyeTooClose = const Value.absent(),
                Value<int> eyeSleepy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageDaysCompanion.insert(
                day: day,
                totalMs: totalMs,
                updatedAt: updatedAt,
                checkedAt: checkedAt,
                syncedAt: syncedAt,
                opensJson: opensJson,
                eyeTooClose: eyeTooClose,
                eyeSleepy: eyeSleepy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageDaysTable, UsageDayRow>(table),
                  $$UsageDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usageAppsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (usageAppsRefs) db.usageApps],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (usageAppsRefs)
                    await $_getPrefetchedDataByColumns<
                      UsageDayRow,
                      $UsageDaysTable,
                      UsageAppRow,
                      $UsageAppsTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsageDaysTableReferences
                          ._usageAppsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsageDaysTableReferences(
                            db,
                            table,
                            p0,
                          ).usageAppsRefs,
                      currentColumn: 'day',
                      referencedColumn: 'day',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsageDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsageDaysTable,
      UsageDayRow,
      $$UsageDaysTableFilterComposer,
      $$UsageDaysTableOrderingComposer,
      $$UsageDaysTableAnnotationComposer,
      $$UsageDaysTableCreateCompanionBuilder,
      $$UsageDaysTableUpdateCompanionBuilder,
      (UsageDayRow, $$UsageDaysTableReferences),
      UsageDayRow,
      PrefetchHooks Function({bool usageAppsRefs})
    >;
typedef $$UsageAppsTableCreateCompanionBuilder = UsageAppsCompanion Function({
  required String day,
  required String packageName,
  required String appName,
  required String category,
  required int totalMs,
  Value<int> rowid,
});
typedef $$UsageAppsTableUpdateCompanionBuilder = UsageAppsCompanion Function({
  Value<String> day,
  Value<String> packageName,
  Value<String> appName,
  Value<String> category,
  Value<int> totalMs,
  Value<int> rowid,
});

final class $$UsageAppsTableReferences
    extends BaseReferences<_$AppDatabase, $UsageAppsTable, UsageAppRow> {
  $$UsageAppsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsageDaysTable _dayTable(_$AppDatabase db) =>
      db.usageDays.createAlias('usage_apps__day__usage_days__day');

  $$UsageDaysTableProcessedTableManager get day {
    final $_column = $_itemColumn<String>('day')!;

    final manager = $$UsageDaysTableTableManager(
      $_db,
      $_db.usageDays,
    ).filter((f) => f.day.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UsageAppsTableFilterComposer
    extends Composer<_$AppDatabase, $UsageAppsTable> {
  $$UsageAppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnFilters(column),
  );

  $$UsageDaysTableFilterComposer get day {
    final $$UsageDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.usageDays,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsageDaysTableFilterComposer(
            $db: $db,
            $table: $db.usageDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsageAppsTableOrderingComposer
    extends Composer<_$AppDatabase, $UsageAppsTable> {
  $$UsageAppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMs => $composableBuilder(
    column: $table.totalMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsageDaysTableOrderingComposer get day {
    final $$UsageDaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.usageDays,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsageDaysTableOrderingComposer(
            $db: $db,
            $table: $db.usageDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsageAppsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsageAppsTable> {
  $$UsageAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appName =>
      $composableBuilder(column: $table.appName, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get totalMs =>
      $composableBuilder(column: $table.totalMs, builder: (column) => column);

  $$UsageDaysTableAnnotationComposer get day {
    final $$UsageDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.usageDays,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsageDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.usageDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsageAppsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsageAppsTable,
          UsageAppRow,
          $$UsageAppsTableFilterComposer,
          $$UsageAppsTableOrderingComposer,
          $$UsageAppsTableAnnotationComposer,
          $$UsageAppsTableCreateCompanionBuilder,
          $$UsageAppsTableUpdateCompanionBuilder,
          (UsageAppRow, $$UsageAppsTableReferences),
          UsageAppRow,
          PrefetchHooks Function({bool day})
        > {
  $$UsageAppsTableTableManager(_$AppDatabase db, $UsageAppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> appName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> totalMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageAppsCompanion(
                day: day,
                packageName: packageName,
                appName: appName,
                category: category,
                totalMs: totalMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String packageName,
                required String appName,
                required String category,
                required int totalMs,
                Value<int> rowid = const Value.absent(),
              }) => UsageAppsCompanion.insert(
                day: day,
                packageName: packageName,
                appName: appName,
                category: category,
                totalMs: totalMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageAppsTable, UsageAppRow>(table),
                  $$UsageAppsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({day = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (day) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.day,
                        referencedTable: $$UsageAppsTableReferences._dayTable(
                          db,
                        ),
                        referencedColumn: $$UsageAppsTableReferences
                            ._dayTable(db)
                            .day,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UsageAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsageAppsTable,
      UsageAppRow,
      $$UsageAppsTableFilterComposer,
      $$UsageAppsTableOrderingComposer,
      $$UsageAppsTableAnnotationComposer,
      $$UsageAppsTableCreateCompanionBuilder,
      $$UsageAppsTableUpdateCompanionBuilder,
      (UsageAppRow, $$UsageAppsTableReferences),
      UsageAppRow,
      PrefetchHooks Function({bool day})
    >;
typedef $$GuardCacheTableCreateCompanionBuilder = GuardCacheCompanion Function({
  required String childId,
  required String rulesJson,
  required String appsJson,
  required String requestsJson,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$GuardCacheTableUpdateCompanionBuilder = GuardCacheCompanion Function({
  Value<String> childId,
  Value<String> rulesJson,
  Value<String> appsJson,
  Value<String> requestsJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$GuardCacheTableFilterComposer
    extends Composer<_$AppDatabase, $GuardCacheTable> {
  $$GuardCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appsJson => $composableBuilder(
    column: $table.appsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestsJson => $composableBuilder(
    column: $table.requestsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuardCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $GuardCacheTable> {
  $$GuardCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appsJson => $composableBuilder(
    column: $table.appsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestsJson => $composableBuilder(
    column: $table.requestsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuardCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuardCacheTable> {
  $$GuardCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get rulesJson =>
      $composableBuilder(column: $table.rulesJson, builder: (column) => column);

  GeneratedColumn<String> get appsJson =>
      $composableBuilder(column: $table.appsJson, builder: (column) => column);

  GeneratedColumn<String> get requestsJson => $composableBuilder(
    column: $table.requestsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GuardCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuardCacheTable,
          GuardCacheRow,
          $$GuardCacheTableFilterComposer,
          $$GuardCacheTableOrderingComposer,
          $$GuardCacheTableAnnotationComposer,
          $$GuardCacheTableCreateCompanionBuilder,
          $$GuardCacheTableUpdateCompanionBuilder,
          (
            GuardCacheRow,
            BaseReferences<_$AppDatabase, $GuardCacheTable, GuardCacheRow>,
          ),
          GuardCacheRow,
          PrefetchHooks Function()
        > {
  $$GuardCacheTableTableManager(_$AppDatabase db, $GuardCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuardCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuardCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuardCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> childId = const Value.absent(),
                Value<String> rulesJson = const Value.absent(),
                Value<String> appsJson = const Value.absent(),
                Value<String> requestsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuardCacheCompanion(
                childId: childId,
                rulesJson: rulesJson,
                appsJson: appsJson,
                requestsJson: requestsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String childId,
                required String rulesJson,
                required String appsJson,
                required String requestsJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => GuardCacheCompanion.insert(
                childId: childId,
                rulesJson: rulesJson,
                appsJson: appsJson,
                requestsJson: requestsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuardCacheTable, GuardCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GuardCacheTable,
                    GuardCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuardCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuardCacheTable,
      GuardCacheRow,
      $$GuardCacheTableFilterComposer,
      $$GuardCacheTableOrderingComposer,
      $$GuardCacheTableAnnotationComposer,
      $$GuardCacheTableCreateCompanionBuilder,
      $$GuardCacheTableUpdateCompanionBuilder,
      (
        GuardCacheRow,
        BaseReferences<_$AppDatabase, $GuardCacheTable, GuardCacheRow>,
      ),
      GuardCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsageDaysTableTableManager get usageDays =>
      $$UsageDaysTableTableManager(_db, _db.usageDays);
  $$UsageAppsTableTableManager get usageApps =>
      $$UsageAppsTableTableManager(_db, _db.usageApps);
  $$GuardCacheTableTableManager get guardCache =>
      $$GuardCacheTableTableManager(_db, _db.guardCache);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'44154e51c3f3079ee293d8ad0ebd1e17cca871ed';
