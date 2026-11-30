// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DownloadTasksTable extends DownloadTasks
    with TableInfo<$DownloadTasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directoryMeta = const VerificationMeta(
    'directory',
  );
  @override
  late final GeneratedColumn<String> directory = GeneratedColumn<String>(
    'directory',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesReceivedMeta = const VerificationMeta(
    'bytesReceived',
  );
  @override
  late final GeneratedColumn<int> bytesReceived = GeneratedColumn<int>(
    'bytes_received',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
    'last_modified',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resumableMeta = const VerificationMeta(
    'resumable',
  );
  @override
  late final GeneratedColumn<bool> resumable = GeneratedColumn<bool>(
    'resumable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resumable" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(defaultCategoryId),
  );
  static const VerificationMeta _queueOrderMeta = const VerificationMeta(
    'queueOrder',
  );
  @override
  late final GeneratedColumn<int> queueOrder = GeneratedColumn<int>(
    'queue_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('http'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    fileName,
    directory,
    status,
    bytesReceived,
    totalBytes,
    etag,
    lastModified,
    resumable,
    errorMessage,
    categoryId,
    queueOrder,
    createdAt,
    updatedAt,
    source,
    startedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('directory')) {
      context.handle(
        _directoryMeta,
        directory.isAcceptableOrUnknown(data['directory']!, _directoryMeta),
      );
    } else if (isInserting) {
      context.missing(_directoryMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('bytes_received')) {
      context.handle(
        _bytesReceivedMeta,
        bytesReceived.isAcceptableOrUnknown(
          data['bytes_received']!,
          _bytesReceivedMeta,
        ),
      );
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    }
    if (data.containsKey('resumable')) {
      context.handle(
        _resumableMeta,
        resumable.isAcceptableOrUnknown(data['resumable']!, _resumableMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('queue_order')) {
      context.handle(
        _queueOrderMeta,
        queueOrder.isAcceptableOrUnknown(data['queue_order']!, _queueOrderMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      directory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}directory'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      bytesReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_received'],
      )!,
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      ),
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_modified'],
      ),
      resumable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resumable'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      queueOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queue_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $DownloadTasksTable createAlias(String alias) {
    return $DownloadTasksTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final String url;
  final String fileName;
  final String directory;
  final String status;
  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;
  final String? errorMessage;
  final String categoryId;
  final int queueOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String source;
  final DateTime? startedAt;
  final DateTime? completedAt;
  const TaskRow({
    required this.id,
    required this.url,
    required this.fileName,
    required this.directory,
    required this.status,
    required this.bytesReceived,
    this.totalBytes,
    this.etag,
    this.lastModified,
    required this.resumable,
    this.errorMessage,
    required this.categoryId,
    required this.queueOrder,
    required this.createdAt,
    required this.updatedAt,
    required this.source,
    this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['url'] = Variable<String>(url);
    map['file_name'] = Variable<String>(fileName);
    map['directory'] = Variable<String>(directory);
    map['status'] = Variable<String>(status);
    map['bytes_received'] = Variable<int>(bytesReceived);
    if (!nullToAbsent || totalBytes != null) {
      map['total_bytes'] = Variable<int>(totalBytes);
    }
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    map['resumable'] = Variable<bool>(resumable);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['category_id'] = Variable<String>(categoryId);
    map['queue_order'] = Variable<int>(queueOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  DownloadTasksCompanion toCompanion(bool nullToAbsent) {
    return DownloadTasksCompanion(
      id: Value(id),
      url: Value(url),
      fileName: Value(fileName),
      directory: Value(directory),
      status: Value(status),
      bytesReceived: Value(bytesReceived),
      totalBytes: totalBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalBytes),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified: lastModified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModified),
      resumable: Value(resumable),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      categoryId: Value(categoryId),
      queueOrder: Value(queueOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      source: Value(source),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      fileName: serializer.fromJson<String>(json['fileName']),
      directory: serializer.fromJson<String>(json['directory']),
      status: serializer.fromJson<String>(json['status']),
      bytesReceived: serializer.fromJson<int>(json['bytesReceived']),
      totalBytes: serializer.fromJson<int?>(json['totalBytes']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      resumable: serializer.fromJson<bool>(json['resumable']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      queueOrder: serializer.fromJson<int>(json['queueOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      source: serializer.fromJson<String>(json['source']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'url': serializer.toJson<String>(url),
      'fileName': serializer.toJson<String>(fileName),
      'directory': serializer.toJson<String>(directory),
      'status': serializer.toJson<String>(status),
      'bytesReceived': serializer.toJson<int>(bytesReceived),
      'totalBytes': serializer.toJson<int?>(totalBytes),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'resumable': serializer.toJson<bool>(resumable),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'categoryId': serializer.toJson<String>(categoryId),
      'queueOrder': serializer.toJson<int>(queueOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'source': serializer.toJson<String>(source),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  TaskRow copyWith({
    String? id,
    String? url,
    String? fileName,
    String? directory,
    String? status,
    int? bytesReceived,
    Value<int?> totalBytes = const Value.absent(),
    Value<String?> etag = const Value.absent(),
    Value<String?> lastModified = const Value.absent(),
    bool? resumable,
    Value<String?> errorMessage = const Value.absent(),
    String? categoryId,
    int? queueOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? source,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
  }) => TaskRow(
    id: id ?? this.id,
    url: url ?? this.url,
    fileName: fileName ?? this.fileName,
    directory: directory ?? this.directory,
    status: status ?? this.status,
    bytesReceived: bytesReceived ?? this.bytesReceived,
    totalBytes: totalBytes.present ? totalBytes.value : this.totalBytes,
    etag: etag.present ? etag.value : this.etag,
    lastModified: lastModified.present ? lastModified.value : this.lastModified,
    resumable: resumable ?? this.resumable,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    categoryId: categoryId ?? this.categoryId,
    queueOrder: queueOrder ?? this.queueOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    source: source ?? this.source,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  TaskRow copyWithCompanion(DownloadTasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      directory: data.directory.present ? data.directory.value : this.directory,
      status: data.status.present ? data.status.value : this.status,
      bytesReceived: data.bytesReceived.present
          ? data.bytesReceived.value
          : this.bytesReceived,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
      resumable: data.resumable.present ? data.resumable.value : this.resumable,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      queueOrder: data.queueOrder.present
          ? data.queueOrder.value
          : this.queueOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      source: data.source.present ? data.source.value : this.source,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('fileName: $fileName, ')
          ..write('directory: $directory, ')
          ..write('status: $status, ')
          ..write('bytesReceived: $bytesReceived, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('resumable: $resumable, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('categoryId: $categoryId, ')
          ..write('queueOrder: $queueOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    fileName,
    directory,
    status,
    bytesReceived,
    totalBytes,
    etag,
    lastModified,
    resumable,
    errorMessage,
    categoryId,
    queueOrder,
    createdAt,
    updatedAt,
    source,
    startedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.url == this.url &&
          other.fileName == this.fileName &&
          other.directory == this.directory &&
          other.status == this.status &&
          other.bytesReceived == this.bytesReceived &&
          other.totalBytes == this.totalBytes &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.resumable == this.resumable &&
          other.errorMessage == this.errorMessage &&
          other.categoryId == this.categoryId &&
          other.queueOrder == this.queueOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.source == this.source &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class DownloadTasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String> url;
  final Value<String> fileName;
  final Value<String> directory;
  final Value<String> status;
  final Value<int> bytesReceived;
  final Value<int?> totalBytes;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<bool> resumable;
  final Value<String?> errorMessage;
  final Value<String> categoryId;
  final Value<int> queueOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> source;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const DownloadTasksCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.fileName = const Value.absent(),
    this.directory = const Value.absent(),
    this.status = const Value.absent(),
    this.bytesReceived = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.resumable = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.queueOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadTasksCompanion.insert({
    required String id,
    required String url,
    required String fileName,
    required String directory,
    required String status,
    this.bytesReceived = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.resumable = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.queueOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.source = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       url = Value(url),
       fileName = Value(fileName),
       directory = Value(directory),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? url,
    Expression<String>? fileName,
    Expression<String>? directory,
    Expression<String>? status,
    Expression<int>? bytesReceived,
    Expression<int>? totalBytes,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<bool>? resumable,
    Expression<String>? errorMessage,
    Expression<String>? categoryId,
    Expression<int>? queueOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? source,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (fileName != null) 'file_name': fileName,
      if (directory != null) 'directory': directory,
      if (status != null) 'status': status,
      if (bytesReceived != null) 'bytes_received': bytesReceived,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (resumable != null) 'resumable': resumable,
      if (errorMessage != null) 'error_message': errorMessage,
      if (categoryId != null) 'category_id': categoryId,
      if (queueOrder != null) 'queue_order': queueOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (source != null) 'source': source,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? url,
    Value<String>? fileName,
    Value<String>? directory,
    Value<String>? status,
    Value<int>? bytesReceived,
    Value<int?>? totalBytes,
    Value<String?>? etag,
    Value<String?>? lastModified,
    Value<bool>? resumable,
    Value<String?>? errorMessage,
    Value<String>? categoryId,
    Value<int>? queueOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? source,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return DownloadTasksCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      fileName: fileName ?? this.fileName,
      directory: directory ?? this.directory,
      status: status ?? this.status,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      totalBytes: totalBytes ?? this.totalBytes,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      resumable: resumable ?? this.resumable,
      errorMessage: errorMessage ?? this.errorMessage,
      categoryId: categoryId ?? this.categoryId,
      queueOrder: queueOrder ?? this.queueOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (directory.present) {
      map['directory'] = Variable<String>(directory.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (bytesReceived.present) {
      map['bytes_received'] = Variable<int>(bytesReceived.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (resumable.present) {
      map['resumable'] = Variable<bool>(resumable.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (queueOrder.present) {
      map['queue_order'] = Variable<int>(queueOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTasksCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('fileName: $fileName, ')
          ..write('directory: $directory, ')
          ..write('status: $status, ')
          ..write('bytesReceived: $bytesReceived, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('resumable: $resumable, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('categoryId: $categoryId, ')
          ..write('queueOrder: $queueOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxConcurrentMeta = const VerificationMeta(
    'maxConcurrent',
  );
  @override
  late final GeneratedColumn<int> maxConcurrent = GeneratedColumn<int>(
    'max_concurrent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _connectionsPerFileMeta =
      const VerificationMeta('connectionsPerFile');
  @override
  late final GeneratedColumn<int> connectionsPerFile = GeneratedColumn<int>(
    'connections_per_file',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _saveLocatorMeta = const VerificationMeta(
    'saveLocator',
  );
  @override
  late final GeneratedColumn<String> saveLocator = GeneratedColumn<String>(
    'save_locator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saveLabelMeta = const VerificationMeta(
    'saveLabel',
  );
  @override
  late final GeneratedColumn<String> saveLabel = GeneratedColumn<String>(
    'save_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedLimitKbpsMeta = const VerificationMeta(
    'speedLimitKbps',
  );
  @override
  late final GeneratedColumn<int> speedLimitKbps = GeneratedColumn<int>(
    'speed_limit_kbps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fa'),
  );
  static const VerificationMeta _acceptBrowserMeta = const VerificationMeta(
    'acceptBrowser',
  );
  @override
  late final GeneratedColumn<bool> acceptBrowser = GeneratedColumn<bool>(
    'accept_browser',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("accept_browser" IN (0, 1))',
    ),
  );
  static const VerificationMeta _browserTokenMeta = const VerificationMeta(
    'browserToken',
  );
  @override
  late final GeneratedColumn<String> browserToken = GeneratedColumn<String>(
    'browser_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    maxConcurrent,
    connectionsPerFile,
    saveLocator,
    saveLabel,
    speedLimitKbps,
    language,
    acceptBrowser,
    browserToken,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('max_concurrent')) {
      context.handle(
        _maxConcurrentMeta,
        maxConcurrent.isAcceptableOrUnknown(
          data['max_concurrent']!,
          _maxConcurrentMeta,
        ),
      );
    }
    if (data.containsKey('connections_per_file')) {
      context.handle(
        _connectionsPerFileMeta,
        connectionsPerFile.isAcceptableOrUnknown(
          data['connections_per_file']!,
          _connectionsPerFileMeta,
        ),
      );
    }
    if (data.containsKey('save_locator')) {
      context.handle(
        _saveLocatorMeta,
        saveLocator.isAcceptableOrUnknown(
          data['save_locator']!,
          _saveLocatorMeta,
        ),
      );
    }
    if (data.containsKey('save_label')) {
      context.handle(
        _saveLabelMeta,
        saveLabel.isAcceptableOrUnknown(data['save_label']!, _saveLabelMeta),
      );
    }
    if (data.containsKey('speed_limit_kbps')) {
      context.handle(
        _speedLimitKbpsMeta,
        speedLimitKbps.isAcceptableOrUnknown(
          data['speed_limit_kbps']!,
          _speedLimitKbpsMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('accept_browser')) {
      context.handle(
        _acceptBrowserMeta,
        acceptBrowser.isAcceptableOrUnknown(
          data['accept_browser']!,
          _acceptBrowserMeta,
        ),
      );
    }
    if (data.containsKey('browser_token')) {
      context.handle(
        _browserTokenMeta,
        browserToken.isAcceptableOrUnknown(
          data['browser_token']!,
          _browserTokenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      maxConcurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_concurrent'],
      )!,
      connectionsPerFile: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connections_per_file'],
      )!,
      saveLocator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}save_locator'],
      ),
      saveLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}save_label'],
      ),
      speedLimitKbps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speed_limit_kbps'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      acceptBrowser: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}accept_browser'],
      ),
      browserToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}browser_token'],
      ),
    );
  }

  @override
  $SettingsEntriesTable createAlias(String alias) {
    return $SettingsEntriesTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final int maxConcurrent;
  final int connectionsPerFile;
  final String? saveLocator;
  final String? saveLabel;
  final int speedLimitKbps;
  final String language;
  final bool? acceptBrowser;
  final String? browserToken;
  const SettingsRow({
    required this.id,
    required this.maxConcurrent,
    required this.connectionsPerFile,
    this.saveLocator,
    this.saveLabel,
    required this.speedLimitKbps,
    required this.language,
    this.acceptBrowser,
    this.browserToken,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['max_concurrent'] = Variable<int>(maxConcurrent);
    map['connections_per_file'] = Variable<int>(connectionsPerFile);
    if (!nullToAbsent || saveLocator != null) {
      map['save_locator'] = Variable<String>(saveLocator);
    }
    if (!nullToAbsent || saveLabel != null) {
      map['save_label'] = Variable<String>(saveLabel);
    }
    map['speed_limit_kbps'] = Variable<int>(speedLimitKbps);
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || acceptBrowser != null) {
      map['accept_browser'] = Variable<bool>(acceptBrowser);
    }
    if (!nullToAbsent || browserToken != null) {
      map['browser_token'] = Variable<String>(browserToken);
    }
    return map;
  }

  SettingsEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingsEntriesCompanion(
      id: Value(id),
      maxConcurrent: Value(maxConcurrent),
      connectionsPerFile: Value(connectionsPerFile),
      saveLocator: saveLocator == null && nullToAbsent
          ? const Value.absent()
          : Value(saveLocator),
      saveLabel: saveLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(saveLabel),
      speedLimitKbps: Value(speedLimitKbps),
      language: Value(language),
      acceptBrowser: acceptBrowser == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptBrowser),
      browserToken: browserToken == null && nullToAbsent
          ? const Value.absent()
          : Value(browserToken),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      maxConcurrent: serializer.fromJson<int>(json['maxConcurrent']),
      connectionsPerFile: serializer.fromJson<int>(json['connectionsPerFile']),
      saveLocator: serializer.fromJson<String?>(json['saveLocator']),
      saveLabel: serializer.fromJson<String?>(json['saveLabel']),
      speedLimitKbps: serializer.fromJson<int>(json['speedLimitKbps']),
      language: serializer.fromJson<String>(json['language']),
      acceptBrowser: serializer.fromJson<bool?>(json['acceptBrowser']),
      browserToken: serializer.fromJson<String?>(json['browserToken']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'maxConcurrent': serializer.toJson<int>(maxConcurrent),
      'connectionsPerFile': serializer.toJson<int>(connectionsPerFile),
      'saveLocator': serializer.toJson<String?>(saveLocator),
      'saveLabel': serializer.toJson<String?>(saveLabel),
      'speedLimitKbps': serializer.toJson<int>(speedLimitKbps),
      'language': serializer.toJson<String>(language),
      'acceptBrowser': serializer.toJson<bool?>(acceptBrowser),
      'browserToken': serializer.toJson<String?>(browserToken),
    };
  }

  SettingsRow copyWith({
    int? id,
    int? maxConcurrent,
    int? connectionsPerFile,
    Value<String?> saveLocator = const Value.absent(),
    Value<String?> saveLabel = const Value.absent(),
    int? speedLimitKbps,
    String? language,
    Value<bool?> acceptBrowser = const Value.absent(),
    Value<String?> browserToken = const Value.absent(),
  }) => SettingsRow(
    id: id ?? this.id,
    maxConcurrent: maxConcurrent ?? this.maxConcurrent,
    connectionsPerFile: connectionsPerFile ?? this.connectionsPerFile,
    saveLocator: saveLocator.present ? saveLocator.value : this.saveLocator,
    saveLabel: saveLabel.present ? saveLabel.value : this.saveLabel,
    speedLimitKbps: speedLimitKbps ?? this.speedLimitKbps,
    language: language ?? this.language,
    acceptBrowser: acceptBrowser.present
        ? acceptBrowser.value
        : this.acceptBrowser,
    browserToken: browserToken.present ? browserToken.value : this.browserToken,
  );
  SettingsRow copyWithCompanion(SettingsEntriesCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      maxConcurrent: data.maxConcurrent.present
          ? data.maxConcurrent.value
          : this.maxConcurrent,
      connectionsPerFile: data.connectionsPerFile.present
          ? data.connectionsPerFile.value
          : this.connectionsPerFile,
      saveLocator: data.saveLocator.present
          ? data.saveLocator.value
          : this.saveLocator,
      saveLabel: data.saveLabel.present ? data.saveLabel.value : this.saveLabel,
      speedLimitKbps: data.speedLimitKbps.present
          ? data.speedLimitKbps.value
          : this.speedLimitKbps,
      language: data.language.present ? data.language.value : this.language,
      acceptBrowser: data.acceptBrowser.present
          ? data.acceptBrowser.value
          : this.acceptBrowser,
      browserToken: data.browserToken.present
          ? data.browserToken.value
          : this.browserToken,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('maxConcurrent: $maxConcurrent, ')
          ..write('connectionsPerFile: $connectionsPerFile, ')
          ..write('saveLocator: $saveLocator, ')
          ..write('saveLabel: $saveLabel, ')
          ..write('speedLimitKbps: $speedLimitKbps, ')
          ..write('language: $language, ')
          ..write('acceptBrowser: $acceptBrowser, ')
          ..write('browserToken: $browserToken')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    maxConcurrent,
    connectionsPerFile,
    saveLocator,
    saveLabel,
    speedLimitKbps,
    language,
    acceptBrowser,
    browserToken,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.maxConcurrent == this.maxConcurrent &&
          other.connectionsPerFile == this.connectionsPerFile &&
          other.saveLocator == this.saveLocator &&
          other.saveLabel == this.saveLabel &&
          other.speedLimitKbps == this.speedLimitKbps &&
          other.language == this.language &&
          other.acceptBrowser == this.acceptBrowser &&
          other.browserToken == this.browserToken);
}

class SettingsEntriesCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<int> maxConcurrent;
  final Value<int> connectionsPerFile;
  final Value<String?> saveLocator;
  final Value<String?> saveLabel;
  final Value<int> speedLimitKbps;
  final Value<String> language;
  final Value<bool?> acceptBrowser;
  final Value<String?> browserToken;
  const SettingsEntriesCompanion({
    this.id = const Value.absent(),
    this.maxConcurrent = const Value.absent(),
    this.connectionsPerFile = const Value.absent(),
    this.saveLocator = const Value.absent(),
    this.saveLabel = const Value.absent(),
    this.speedLimitKbps = const Value.absent(),
    this.language = const Value.absent(),
    this.acceptBrowser = const Value.absent(),
    this.browserToken = const Value.absent(),
  });
  SettingsEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.maxConcurrent = const Value.absent(),
    this.connectionsPerFile = const Value.absent(),
    this.saveLocator = const Value.absent(),
    this.saveLabel = const Value.absent(),
    this.speedLimitKbps = const Value.absent(),
    this.language = const Value.absent(),
    this.acceptBrowser = const Value.absent(),
    this.browserToken = const Value.absent(),
  });
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<int>? maxConcurrent,
    Expression<int>? connectionsPerFile,
    Expression<String>? saveLocator,
    Expression<String>? saveLabel,
    Expression<int>? speedLimitKbps,
    Expression<String>? language,
    Expression<bool>? acceptBrowser,
    Expression<String>? browserToken,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (maxConcurrent != null) 'max_concurrent': maxConcurrent,
      if (connectionsPerFile != null)
        'connections_per_file': connectionsPerFile,
      if (saveLocator != null) 'save_locator': saveLocator,
      if (saveLabel != null) 'save_label': saveLabel,
      if (speedLimitKbps != null) 'speed_limit_kbps': speedLimitKbps,
      if (language != null) 'language': language,
      if (acceptBrowser != null) 'accept_browser': acceptBrowser,
      if (browserToken != null) 'browser_token': browserToken,
    });
  }

  SettingsEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? maxConcurrent,
    Value<int>? connectionsPerFile,
    Value<String?>? saveLocator,
    Value<String?>? saveLabel,
    Value<int>? speedLimitKbps,
    Value<String>? language,
    Value<bool?>? acceptBrowser,
    Value<String?>? browserToken,
  }) {
    return SettingsEntriesCompanion(
      id: id ?? this.id,
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      connectionsPerFile: connectionsPerFile ?? this.connectionsPerFile,
      saveLocator: saveLocator ?? this.saveLocator,
      saveLabel: saveLabel ?? this.saveLabel,
      speedLimitKbps: speedLimitKbps ?? this.speedLimitKbps,
      language: language ?? this.language,
      acceptBrowser: acceptBrowser ?? this.acceptBrowser,
      browserToken: browserToken ?? this.browserToken,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (maxConcurrent.present) {
      map['max_concurrent'] = Variable<int>(maxConcurrent.value);
    }
    if (connectionsPerFile.present) {
      map['connections_per_file'] = Variable<int>(connectionsPerFile.value);
    }
    if (saveLocator.present) {
      map['save_locator'] = Variable<String>(saveLocator.value);
    }
    if (saveLabel.present) {
      map['save_label'] = Variable<String>(saveLabel.value);
    }
    if (speedLimitKbps.present) {
      map['speed_limit_kbps'] = Variable<int>(speedLimitKbps.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (acceptBrowser.present) {
      map['accept_browser'] = Variable<bool>(acceptBrowser.value);
    }
    if (browserToken.present) {
      map['browser_token'] = Variable<String>(browserToken.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('maxConcurrent: $maxConcurrent, ')
          ..write('connectionsPerFile: $connectionsPerFile, ')
          ..write('saveLocator: $saveLocator, ')
          ..write('saveLabel: $saveLabel, ')
          ..write('speedLimitKbps: $speedLimitKbps, ')
          ..write('language: $language, ')
          ..write('acceptBrowser: $acceptBrowser, ')
          ..write('browserToken: $browserToken')
          ..write(')'))
        .toString();
  }
}

class $DownloadSegmentsTable extends DownloadSegments
    with TableInfo<$DownloadSegmentsTable, SegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadSegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segmentIndexMeta = const VerificationMeta(
    'segmentIndex',
  );
  @override
  late final GeneratedColumn<int> segmentIndex = GeneratedColumn<int>(
    'segment_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeStartMeta = const VerificationMeta(
    'rangeStart',
  );
  @override
  late final GeneratedColumn<int> rangeStart = GeneratedColumn<int>(
    'range_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeEndMeta = const VerificationMeta(
    'rangeEnd',
  );
  @override
  late final GeneratedColumn<int> rangeEnd = GeneratedColumn<int>(
    'range_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesWrittenMeta = const VerificationMeta(
    'bytesWritten',
  );
  @override
  late final GeneratedColumn<int> bytesWritten = GeneratedColumn<int>(
    'bytes_written',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    taskId,
    segmentIndex,
    rangeStart,
    rangeEnd,
    bytesWritten,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('segment_index')) {
      context.handle(
        _segmentIndexMeta,
        segmentIndex.isAcceptableOrUnknown(
          data['segment_index']!,
          _segmentIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_segmentIndexMeta);
    }
    if (data.containsKey('range_start')) {
      context.handle(
        _rangeStartMeta,
        rangeStart.isAcceptableOrUnknown(data['range_start']!, _rangeStartMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeStartMeta);
    }
    if (data.containsKey('range_end')) {
      context.handle(
        _rangeEndMeta,
        rangeEnd.isAcceptableOrUnknown(data['range_end']!, _rangeEndMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeEndMeta);
    }
    if (data.containsKey('bytes_written')) {
      context.handle(
        _bytesWrittenMeta,
        bytesWritten.isAcceptableOrUnknown(
          data['bytes_written']!,
          _bytesWrittenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, segmentIndex};
  @override
  SegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentRow(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      segmentIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segment_index'],
      )!,
      rangeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_start'],
      )!,
      rangeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_end'],
      )!,
      bytesWritten: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_written'],
      )!,
    );
  }

  @override
  $DownloadSegmentsTable createAlias(String alias) {
    return $DownloadSegmentsTable(attachedDatabase, alias);
  }
}

class SegmentRow extends DataClass implements Insertable<SegmentRow> {
  final String taskId;
  final int segmentIndex;
  final int rangeStart;
  final int rangeEnd;
  final int bytesWritten;
  const SegmentRow({
    required this.taskId,
    required this.segmentIndex,
    required this.rangeStart,
    required this.rangeEnd,
    required this.bytesWritten,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['segment_index'] = Variable<int>(segmentIndex);
    map['range_start'] = Variable<int>(rangeStart);
    map['range_end'] = Variable<int>(rangeEnd);
    map['bytes_written'] = Variable<int>(bytesWritten);
    return map;
  }

  DownloadSegmentsCompanion toCompanion(bool nullToAbsent) {
    return DownloadSegmentsCompanion(
      taskId: Value(taskId),
      segmentIndex: Value(segmentIndex),
      rangeStart: Value(rangeStart),
      rangeEnd: Value(rangeEnd),
      bytesWritten: Value(bytesWritten),
    );
  }

  factory SegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentRow(
      taskId: serializer.fromJson<String>(json['taskId']),
      segmentIndex: serializer.fromJson<int>(json['segmentIndex']),
      rangeStart: serializer.fromJson<int>(json['rangeStart']),
      rangeEnd: serializer.fromJson<int>(json['rangeEnd']),
      bytesWritten: serializer.fromJson<int>(json['bytesWritten']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'segmentIndex': serializer.toJson<int>(segmentIndex),
      'rangeStart': serializer.toJson<int>(rangeStart),
      'rangeEnd': serializer.toJson<int>(rangeEnd),
      'bytesWritten': serializer.toJson<int>(bytesWritten),
    };
  }

  SegmentRow copyWith({
    String? taskId,
    int? segmentIndex,
    int? rangeStart,
    int? rangeEnd,
    int? bytesWritten,
  }) => SegmentRow(
    taskId: taskId ?? this.taskId,
    segmentIndex: segmentIndex ?? this.segmentIndex,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    bytesWritten: bytesWritten ?? this.bytesWritten,
  );
  SegmentRow copyWithCompanion(DownloadSegmentsCompanion data) {
    return SegmentRow(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      segmentIndex: data.segmentIndex.present
          ? data.segmentIndex.value
          : this.segmentIndex,
      rangeStart: data.rangeStart.present
          ? data.rangeStart.value
          : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      bytesWritten: data.bytesWritten.present
          ? data.bytesWritten.value
          : this.bytesWritten,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRow(')
          ..write('taskId: $taskId, ')
          ..write('segmentIndex: $segmentIndex, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('bytesWritten: $bytesWritten')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(taskId, segmentIndex, rangeStart, rangeEnd, bytesWritten);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentRow &&
          other.taskId == this.taskId &&
          other.segmentIndex == this.segmentIndex &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.bytesWritten == this.bytesWritten);
}

class DownloadSegmentsCompanion extends UpdateCompanion<SegmentRow> {
  final Value<String> taskId;
  final Value<int> segmentIndex;
  final Value<int> rangeStart;
  final Value<int> rangeEnd;
  final Value<int> bytesWritten;
  final Value<int> rowid;
  const DownloadSegmentsCompanion({
    this.taskId = const Value.absent(),
    this.segmentIndex = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.bytesWritten = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadSegmentsCompanion.insert({
    required String taskId,
    required int segmentIndex,
    required int rangeStart,
    required int rangeEnd,
    this.bytesWritten = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       segmentIndex = Value(segmentIndex),
       rangeStart = Value(rangeStart),
       rangeEnd = Value(rangeEnd);
  static Insertable<SegmentRow> custom({
    Expression<String>? taskId,
    Expression<int>? segmentIndex,
    Expression<int>? rangeStart,
    Expression<int>? rangeEnd,
    Expression<int>? bytesWritten,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (segmentIndex != null) 'segment_index': segmentIndex,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (bytesWritten != null) 'bytes_written': bytesWritten,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadSegmentsCompanion copyWith({
    Value<String>? taskId,
    Value<int>? segmentIndex,
    Value<int>? rangeStart,
    Value<int>? rangeEnd,
    Value<int>? bytesWritten,
    Value<int>? rowid,
  }) {
    return DownloadSegmentsCompanion(
      taskId: taskId ?? this.taskId,
      segmentIndex: segmentIndex ?? this.segmentIndex,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      bytesWritten: bytesWritten ?? this.bytesWritten,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (segmentIndex.present) {
      map['segment_index'] = Variable<int>(segmentIndex.value);
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<int>(rangeStart.value);
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<int>(rangeEnd.value);
    }
    if (bytesWritten.present) {
      map['bytes_written'] = Variable<int>(bytesWritten.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadSegmentsCompanion(')
          ..write('taskId: $taskId, ')
          ..write('segmentIndex: $segmentIndex, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('bytesWritten: $bytesWritten, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String name;
  final int sortOrder;
  const CategoryRow({
    required this.id,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CategoryRow copyWith({String? id, String? name, int? sortOrder}) =>
      CategoryRow(
        id: id ?? this.id,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NearbyIdentitiesTable extends NearbyIdentities
    with TableInfo<$NearbyIdentitiesTable, NearbyIdentityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NearbyIdentitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairingCodeMeta = const VerificationMeta(
    'pairingCode',
  );
  @override
  late final GeneratedColumn<String> pairingCode = GeneratedColumn<String>(
    'pairing_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discoverableMeta = const VerificationMeta(
    'discoverable',
  );
  @override
  late final GeneratedColumn<bool> discoverable = GeneratedColumn<bool>(
    'discoverable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discoverable" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    deviceName,
    pairingCode,
    discoverable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nearby_identities';
  @override
  VerificationContext validateIntegrity(
    Insertable<NearbyIdentityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('pairing_code')) {
      context.handle(
        _pairingCodeMeta,
        pairingCode.isAcceptableOrUnknown(
          data['pairing_code']!,
          _pairingCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pairingCodeMeta);
    }
    if (data.containsKey('discoverable')) {
      context.handle(
        _discoverableMeta,
        discoverable.isAcceptableOrUnknown(
          data['discoverable']!,
          _discoverableMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NearbyIdentityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NearbyIdentityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      pairingCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pairing_code'],
      )!,
      discoverable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discoverable'],
      )!,
    );
  }

  @override
  $NearbyIdentitiesTable createAlias(String alias) {
    return $NearbyIdentitiesTable(attachedDatabase, alias);
  }
}

class NearbyIdentityRow extends DataClass
    implements Insertable<NearbyIdentityRow> {
  final int id;
  final String deviceId;
  final String deviceName;
  final String pairingCode;
  final bool discoverable;
  const NearbyIdentityRow({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.pairingCode,
    required this.discoverable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['device_name'] = Variable<String>(deviceName);
    map['pairing_code'] = Variable<String>(pairingCode);
    map['discoverable'] = Variable<bool>(discoverable);
    return map;
  }

  NearbyIdentitiesCompanion toCompanion(bool nullToAbsent) {
    return NearbyIdentitiesCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      deviceName: Value(deviceName),
      pairingCode: Value(pairingCode),
      discoverable: Value(discoverable),
    );
  }

  factory NearbyIdentityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NearbyIdentityRow(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      pairingCode: serializer.fromJson<String>(json['pairingCode']),
      discoverable: serializer.fromJson<bool>(json['discoverable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceName': serializer.toJson<String>(deviceName),
      'pairingCode': serializer.toJson<String>(pairingCode),
      'discoverable': serializer.toJson<bool>(discoverable),
    };
  }

  NearbyIdentityRow copyWith({
    int? id,
    String? deviceId,
    String? deviceName,
    String? pairingCode,
    bool? discoverable,
  }) => NearbyIdentityRow(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    deviceName: deviceName ?? this.deviceName,
    pairingCode: pairingCode ?? this.pairingCode,
    discoverable: discoverable ?? this.discoverable,
  );
  NearbyIdentityRow copyWithCompanion(NearbyIdentitiesCompanion data) {
    return NearbyIdentityRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      pairingCode: data.pairingCode.present
          ? data.pairingCode.value
          : this.pairingCode,
      discoverable: data.discoverable.present
          ? data.discoverable.value
          : this.discoverable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NearbyIdentityRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('pairingCode: $pairingCode, ')
          ..write('discoverable: $discoverable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deviceId, deviceName, pairingCode, discoverable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NearbyIdentityRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.deviceName == this.deviceName &&
          other.pairingCode == this.pairingCode &&
          other.discoverable == this.discoverable);
}

class NearbyIdentitiesCompanion extends UpdateCompanion<NearbyIdentityRow> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<String> deviceName;
  final Value<String> pairingCode;
  final Value<bool> discoverable;
  const NearbyIdentitiesCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.pairingCode = const Value.absent(),
    this.discoverable = const Value.absent(),
  });
  NearbyIdentitiesCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    required String deviceName,
    required String pairingCode,
    this.discoverable = const Value.absent(),
  }) : deviceId = Value(deviceId),
       deviceName = Value(deviceName),
       pairingCode = Value(pairingCode);
  static Insertable<NearbyIdentityRow> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? deviceName,
    Expression<String>? pairingCode,
    Expression<bool>? discoverable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceName != null) 'device_name': deviceName,
      if (pairingCode != null) 'pairing_code': pairingCode,
      if (discoverable != null) 'discoverable': discoverable,
    });
  }

  NearbyIdentitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<String>? deviceName,
    Value<String>? pairingCode,
    Value<bool>? discoverable,
  }) {
    return NearbyIdentitiesCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      pairingCode: pairingCode ?? this.pairingCode,
      discoverable: discoverable ?? this.discoverable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (pairingCode.present) {
      map['pairing_code'] = Variable<String>(pairingCode.value);
    }
    if (discoverable.present) {
      map['discoverable'] = Variable<bool>(discoverable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NearbyIdentitiesCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('pairingCode: $pairingCode, ')
          ..write('discoverable: $discoverable')
          ..write(')'))
        .toString();
  }
}

class $PairedDevicesTable extends PairedDevices
    with TableInfo<$PairedDevicesTable, PairedDeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PairedDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairingCodeMeta = const VerificationMeta(
    'pairingCode',
  );
  @override
  late final GeneratedColumn<String> pairingCode = GeneratedColumn<String>(
    'pairing_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairedAtMeta = const VerificationMeta(
    'pairedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pairedAt = GeneratedColumn<DateTime>(
    'paired_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    host,
    port,
    pairingCode,
    pairedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paired_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PairedDeviceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    } else if (isInserting) {
      context.missing(_portMeta);
    }
    if (data.containsKey('pairing_code')) {
      context.handle(
        _pairingCodeMeta,
        pairingCode.isAcceptableOrUnknown(
          data['pairing_code']!,
          _pairingCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pairingCodeMeta);
    }
    if (data.containsKey('paired_at')) {
      context.handle(
        _pairedAtMeta,
        pairedAt.isAcceptableOrUnknown(data['paired_at']!, _pairedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pairedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PairedDeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PairedDeviceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      pairingCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pairing_code'],
      )!,
      pairedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paired_at'],
      )!,
    );
  }

  @override
  $PairedDevicesTable createAlias(String alias) {
    return $PairedDevicesTable(attachedDatabase, alias);
  }
}

class PairedDeviceRow extends DataClass implements Insertable<PairedDeviceRow> {
  final String id;
  final String name;
  final String host;
  final int port;
  final String pairingCode;
  final DateTime pairedAt;
  const PairedDeviceRow({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.pairingCode,
    required this.pairedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    map['pairing_code'] = Variable<String>(pairingCode);
    map['paired_at'] = Variable<DateTime>(pairedAt);
    return map;
  }

  PairedDevicesCompanion toCompanion(bool nullToAbsent) {
    return PairedDevicesCompanion(
      id: Value(id),
      name: Value(name),
      host: Value(host),
      port: Value(port),
      pairingCode: Value(pairingCode),
      pairedAt: Value(pairedAt),
    );
  }

  factory PairedDeviceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PairedDeviceRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      pairingCode: serializer.fromJson<String>(json['pairingCode']),
      pairedAt: serializer.fromJson<DateTime>(json['pairedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'pairingCode': serializer.toJson<String>(pairingCode),
      'pairedAt': serializer.toJson<DateTime>(pairedAt),
    };
  }

  PairedDeviceRow copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? pairingCode,
    DateTime? pairedAt,
  }) => PairedDeviceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    host: host ?? this.host,
    port: port ?? this.port,
    pairingCode: pairingCode ?? this.pairingCode,
    pairedAt: pairedAt ?? this.pairedAt,
  );
  PairedDeviceRow copyWithCompanion(PairedDevicesCompanion data) {
    return PairedDeviceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      pairingCode: data.pairingCode.present
          ? data.pairingCode.value
          : this.pairingCode,
      pairedAt: data.pairedAt.present ? data.pairedAt.value : this.pairedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PairedDeviceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('pairingCode: $pairingCode, ')
          ..write('pairedAt: $pairedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, host, port, pairingCode, pairedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PairedDeviceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.host == this.host &&
          other.port == this.port &&
          other.pairingCode == this.pairingCode &&
          other.pairedAt == this.pairedAt);
}

class PairedDevicesCompanion extends UpdateCompanion<PairedDeviceRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> host;
  final Value<int> port;
  final Value<String> pairingCode;
  final Value<DateTime> pairedAt;
  final Value<int> rowid;
  const PairedDevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.pairingCode = const Value.absent(),
    this.pairedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PairedDevicesCompanion.insert({
    required String id,
    required String name,
    required String host,
    required int port,
    required String pairingCode,
    required DateTime pairedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       host = Value(host),
       port = Value(port),
       pairingCode = Value(pairingCode),
       pairedAt = Value(pairedAt);
  static Insertable<PairedDeviceRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? pairingCode,
    Expression<DateTime>? pairedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (pairingCode != null) 'pairing_code': pairingCode,
      if (pairedAt != null) 'paired_at': pairedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PairedDevicesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? host,
    Value<int>? port,
    Value<String>? pairingCode,
    Value<DateTime>? pairedAt,
    Value<int>? rowid,
  }) {
    return PairedDevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      pairingCode: pairingCode ?? this.pairingCode,
      pairedAt: pairedAt ?? this.pairedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (pairingCode.present) {
      map['pairing_code'] = Variable<String>(pairingCode.value);
    }
    if (pairedAt.present) {
      map['paired_at'] = Variable<DateTime>(pairedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PairedDevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('pairingCode: $pairingCode, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DownloadTasksTable downloadTasks = $DownloadTasksTable(this);
  late final $SettingsEntriesTable settingsEntries = $SettingsEntriesTable(
    this,
  );
  late final $DownloadSegmentsTable downloadSegments = $DownloadSegmentsTable(
    this,
  );
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $NearbyIdentitiesTable nearbyIdentities = $NearbyIdentitiesTable(
    this,
  );
  late final $PairedDevicesTable pairedDevices = $PairedDevicesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    downloadTasks,
    settingsEntries,
    downloadSegments,
    categories,
    nearbyIdentities,
    pairedDevices,
  ];
}

typedef $$DownloadTasksTableCreateCompanionBuilder =
    DownloadTasksCompanion Function({
      required String id,
      required String url,
      required String fileName,
      required String directory,
      required String status,
      Value<int> bytesReceived,
      Value<int?> totalBytes,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<bool> resumable,
      Value<String?> errorMessage,
      Value<String> categoryId,
      Value<int> queueOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> source,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$DownloadTasksTableUpdateCompanionBuilder =
    DownloadTasksCompanion Function({
      Value<String> id,
      Value<String> url,
      Value<String> fileName,
      Value<String> directory,
      Value<String> status,
      Value<int> bytesReceived,
      Value<int?> totalBytes,
      Value<String?> etag,
      Value<String?> lastModified,
      Value<bool> resumable,
      Value<String?> errorMessage,
      Value<String> categoryId,
      Value<int> queueOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> source,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$DownloadTasksTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableFilterComposer({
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

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get directory => $composableBuilder(
    column: $table.directory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resumable => $composableBuilder(
    column: $table.resumable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queueOrder => $composableBuilder(
    column: $table.queueOrder,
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableOrderingComposer({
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

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get directory => $composableBuilder(
    column: $table.directory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resumable => $composableBuilder(
    column: $table.resumable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queueOrder => $composableBuilder(
    column: $table.queueOrder,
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get directory =>
      $composableBuilder(column: $table.directory, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get bytesReceived => $composableBuilder(
    column: $table.bytesReceived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get resumable =>
      $composableBuilder(column: $table.resumable, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get queueOrder => $composableBuilder(
    column: $table.queueOrder,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$DownloadTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadTasksTable,
          TaskRow,
          $$DownloadTasksTableFilterComposer,
          $$DownloadTasksTableOrderingComposer,
          $$DownloadTasksTableAnnotationComposer,
          $$DownloadTasksTableCreateCompanionBuilder,
          $$DownloadTasksTableUpdateCompanionBuilder,
          (
            TaskRow,
            BaseReferences<_$AppDatabase, $DownloadTasksTable, TaskRow>,
          ),
          TaskRow,
          PrefetchHooks Function()
        > {
  $$DownloadTasksTableTableManager(_$AppDatabase db, $DownloadTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> directory = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> bytesReceived = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<bool> resumable = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> queueOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion(
                id: id,
                url: url,
                fileName: fileName,
                directory: directory,
                status: status,
                bytesReceived: bytesReceived,
                totalBytes: totalBytes,
                etag: etag,
                lastModified: lastModified,
                resumable: resumable,
                errorMessage: errorMessage,
                categoryId: categoryId,
                queueOrder: queueOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                source: source,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String url,
                required String fileName,
                required String directory,
                required String status,
                Value<int> bytesReceived = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> lastModified = const Value.absent(),
                Value<bool> resumable = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> queueOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> source = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion.insert(
                id: id,
                url: url,
                fileName: fileName,
                directory: directory,
                status: status,
                bytesReceived: bytesReceived,
                totalBytes: totalBytes,
                etag: etag,
                lastModified: lastModified,
                resumable: resumable,
                errorMessage: errorMessage,
                categoryId: categoryId,
                queueOrder: queueOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                source: source,
                startedAt: startedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadTasksTable, TaskRow>(table),
                  BaseReferences<_$AppDatabase, $DownloadTasksTable, TaskRow>(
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

typedef $$DownloadTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadTasksTable,
      TaskRow,
      $$DownloadTasksTableFilterComposer,
      $$DownloadTasksTableOrderingComposer,
      $$DownloadTasksTableAnnotationComposer,
      $$DownloadTasksTableCreateCompanionBuilder,
      $$DownloadTasksTableUpdateCompanionBuilder,
      (TaskRow, BaseReferences<_$AppDatabase, $DownloadTasksTable, TaskRow>),
      TaskRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsEntriesTableCreateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      Value<int> maxConcurrent,
      Value<int> connectionsPerFile,
      Value<String?> saveLocator,
      Value<String?> saveLabel,
      Value<int> speedLimitKbps,
      Value<String> language,
      Value<bool?> acceptBrowser,
      Value<String?> browserToken,
    });
typedef $$SettingsEntriesTableUpdateCompanionBuilder =
    SettingsEntriesCompanion Function({
      Value<int> id,
      Value<int> maxConcurrent,
      Value<int> connectionsPerFile,
      Value<String?> saveLocator,
      Value<String?> saveLabel,
      Value<int> speedLimitKbps,
      Value<String> language,
      Value<bool?> acceptBrowser,
      Value<String?> browserToken,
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
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connectionsPerFile => $composableBuilder(
    column: $table.connectionsPerFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saveLocator => $composableBuilder(
    column: $table.saveLocator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saveLabel => $composableBuilder(
    column: $table.saveLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speedLimitKbps => $composableBuilder(
    column: $table.speedLimitKbps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acceptBrowser => $composableBuilder(
    column: $table.acceptBrowser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get browserToken => $composableBuilder(
    column: $table.browserToken,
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connectionsPerFile => $composableBuilder(
    column: $table.connectionsPerFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saveLocator => $composableBuilder(
    column: $table.saveLocator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saveLabel => $composableBuilder(
    column: $table.saveLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speedLimitKbps => $composableBuilder(
    column: $table.speedLimitKbps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acceptBrowser => $composableBuilder(
    column: $table.acceptBrowser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get browserToken => $composableBuilder(
    column: $table.browserToken,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get maxConcurrent => $composableBuilder(
    column: $table.maxConcurrent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get connectionsPerFile => $composableBuilder(
    column: $table.connectionsPerFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get saveLocator => $composableBuilder(
    column: $table.saveLocator,
    builder: (column) => column,
  );

  GeneratedColumn<String> get saveLabel =>
      $composableBuilder(column: $table.saveLabel, builder: (column) => column);

  GeneratedColumn<int> get speedLimitKbps => $composableBuilder(
    column: $table.speedLimitKbps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get acceptBrowser => $composableBuilder(
    column: $table.acceptBrowser,
    builder: (column) => column,
  );

  GeneratedColumn<String> get browserToken => $composableBuilder(
    column: $table.browserToken,
    builder: (column) => column,
  );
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
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> maxConcurrent = const Value.absent(),
                Value<int> connectionsPerFile = const Value.absent(),
                Value<String?> saveLocator = const Value.absent(),
                Value<String?> saveLabel = const Value.absent(),
                Value<int> speedLimitKbps = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool?> acceptBrowser = const Value.absent(),
                Value<String?> browserToken = const Value.absent(),
              }) => SettingsEntriesCompanion(
                id: id,
                maxConcurrent: maxConcurrent,
                connectionsPerFile: connectionsPerFile,
                saveLocator: saveLocator,
                saveLabel: saveLabel,
                speedLimitKbps: speedLimitKbps,
                language: language,
                acceptBrowser: acceptBrowser,
                browserToken: browserToken,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> maxConcurrent = const Value.absent(),
                Value<int> connectionsPerFile = const Value.absent(),
                Value<String?> saveLocator = const Value.absent(),
                Value<String?> saveLabel = const Value.absent(),
                Value<int> speedLimitKbps = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool?> acceptBrowser = const Value.absent(),
                Value<String?> browserToken = const Value.absent(),
              }) => SettingsEntriesCompanion.insert(
                id: id,
                maxConcurrent: maxConcurrent,
                connectionsPerFile: connectionsPerFile,
                saveLocator: saveLocator,
                saveLabel: saveLabel,
                speedLimitKbps: speedLimitKbps,
                language: language,
                acceptBrowser: acceptBrowser,
                browserToken: browserToken,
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
typedef $$DownloadSegmentsTableCreateCompanionBuilder =
    DownloadSegmentsCompanion Function({
      required String taskId,
      required int segmentIndex,
      required int rangeStart,
      required int rangeEnd,
      Value<int> bytesWritten,
      Value<int> rowid,
    });
typedef $$DownloadSegmentsTableUpdateCompanionBuilder =
    DownloadSegmentsCompanion Function({
      Value<String> taskId,
      Value<int> segmentIndex,
      Value<int> rangeStart,
      Value<int> rangeEnd,
      Value<int> bytesWritten,
      Value<int> rowid,
    });

class $$DownloadSegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadSegmentsTable> {
  $$DownloadSegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesWritten => $composableBuilder(
    column: $table.bytesWritten,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadSegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadSegmentsTable> {
  $$DownloadSegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesWritten => $composableBuilder(
    column: $table.bytesWritten,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadSegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadSegmentsTable> {
  $$DownloadSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get segmentIndex => $composableBuilder(
    column: $table.segmentIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumn<int> get bytesWritten => $composableBuilder(
    column: $table.bytesWritten,
    builder: (column) => column,
  );
}

class $$DownloadSegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadSegmentsTable,
          SegmentRow,
          $$DownloadSegmentsTableFilterComposer,
          $$DownloadSegmentsTableOrderingComposer,
          $$DownloadSegmentsTableAnnotationComposer,
          $$DownloadSegmentsTableCreateCompanionBuilder,
          $$DownloadSegmentsTableUpdateCompanionBuilder,
          (
            SegmentRow,
            BaseReferences<_$AppDatabase, $DownloadSegmentsTable, SegmentRow>,
          ),
          SegmentRow,
          PrefetchHooks Function()
        > {
  $$DownloadSegmentsTableTableManager(
    _$AppDatabase db,
    $DownloadSegmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadSegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<int> segmentIndex = const Value.absent(),
                Value<int> rangeStart = const Value.absent(),
                Value<int> rangeEnd = const Value.absent(),
                Value<int> bytesWritten = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadSegmentsCompanion(
                taskId: taskId,
                segmentIndex: segmentIndex,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                bytesWritten: bytesWritten,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required int segmentIndex,
                required int rangeStart,
                required int rangeEnd,
                Value<int> bytesWritten = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadSegmentsCompanion.insert(
                taskId: taskId,
                segmentIndex: segmentIndex,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                bytesWritten: bytesWritten,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadSegmentsTable, SegmentRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadSegmentsTable,
                    SegmentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadSegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadSegmentsTable,
      SegmentRow,
      $$DownloadSegmentsTableFilterComposer,
      $$DownloadSegmentsTableOrderingComposer,
      $$DownloadSegmentsTableAnnotationComposer,
      $$DownloadSegmentsTableCreateCompanionBuilder,
      $$DownloadSegmentsTableUpdateCompanionBuilder,
      (
        SegmentRow,
        BaseReferences<_$AppDatabase, $DownloadSegmentsTable, SegmentRow>,
      ),
      SegmentRow,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (
            CategoryRow,
            BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>,
          ),
          CategoryRow,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>(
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

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (
        CategoryRow,
        BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow>,
      ),
      CategoryRow,
      PrefetchHooks Function()
    >;
typedef $$NearbyIdentitiesTableCreateCompanionBuilder =
    NearbyIdentitiesCompanion Function({
      Value<int> id,
      required String deviceId,
      required String deviceName,
      required String pairingCode,
      Value<bool> discoverable,
    });
typedef $$NearbyIdentitiesTableUpdateCompanionBuilder =
    NearbyIdentitiesCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<String> deviceName,
      Value<String> pairingCode,
      Value<bool> discoverable,
    });

class $$NearbyIdentitiesTableFilterComposer
    extends Composer<_$AppDatabase, $NearbyIdentitiesTable> {
  $$NearbyIdentitiesTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get discoverable => $composableBuilder(
    column: $table.discoverable,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NearbyIdentitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $NearbyIdentitiesTable> {
  $$NearbyIdentitiesTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discoverable => $composableBuilder(
    column: $table.discoverable,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NearbyIdentitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NearbyIdentitiesTable> {
  $$NearbyIdentitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get discoverable => $composableBuilder(
    column: $table.discoverable,
    builder: (column) => column,
  );
}

class $$NearbyIdentitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NearbyIdentitiesTable,
          NearbyIdentityRow,
          $$NearbyIdentitiesTableFilterComposer,
          $$NearbyIdentitiesTableOrderingComposer,
          $$NearbyIdentitiesTableAnnotationComposer,
          $$NearbyIdentitiesTableCreateCompanionBuilder,
          $$NearbyIdentitiesTableUpdateCompanionBuilder,
          (
            NearbyIdentityRow,
            BaseReferences<
              _$AppDatabase,
              $NearbyIdentitiesTable,
              NearbyIdentityRow
            >,
          ),
          NearbyIdentityRow,
          PrefetchHooks Function()
        > {
  $$NearbyIdentitiesTableTableManager(
    _$AppDatabase db,
    $NearbyIdentitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NearbyIdentitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NearbyIdentitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NearbyIdentitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<String> pairingCode = const Value.absent(),
                Value<bool> discoverable = const Value.absent(),
              }) => NearbyIdentitiesCompanion(
                id: id,
                deviceId: deviceId,
                deviceName: deviceName,
                pairingCode: pairingCode,
                discoverable: discoverable,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                required String deviceName,
                required String pairingCode,
                Value<bool> discoverable = const Value.absent(),
              }) => NearbyIdentitiesCompanion.insert(
                id: id,
                deviceId: deviceId,
                deviceName: deviceName,
                pairingCode: pairingCode,
                discoverable: discoverable,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NearbyIdentitiesTable, NearbyIdentityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NearbyIdentitiesTable,
                    NearbyIdentityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NearbyIdentitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NearbyIdentitiesTable,
      NearbyIdentityRow,
      $$NearbyIdentitiesTableFilterComposer,
      $$NearbyIdentitiesTableOrderingComposer,
      $$NearbyIdentitiesTableAnnotationComposer,
      $$NearbyIdentitiesTableCreateCompanionBuilder,
      $$NearbyIdentitiesTableUpdateCompanionBuilder,
      (
        NearbyIdentityRow,
        BaseReferences<
          _$AppDatabase,
          $NearbyIdentitiesTable,
          NearbyIdentityRow
        >,
      ),
      NearbyIdentityRow,
      PrefetchHooks Function()
    >;
typedef $$PairedDevicesTableCreateCompanionBuilder =
    PairedDevicesCompanion Function({
      required String id,
      required String name,
      required String host,
      required int port,
      required String pairingCode,
      required DateTime pairedAt,
      Value<int> rowid,
    });
typedef $$PairedDevicesTableUpdateCompanionBuilder =
    PairedDevicesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> host,
      Value<int> port,
      Value<String> pairingCode,
      Value<DateTime> pairedAt,
      Value<int> rowid,
    });

class $$PairedDevicesTableFilterComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PairedDevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PairedDevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get pairingCode => $composableBuilder(
    column: $table.pairingCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pairedAt =>
      $composableBuilder(column: $table.pairedAt, builder: (column) => column);
}

class $$PairedDevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PairedDevicesTable,
          PairedDeviceRow,
          $$PairedDevicesTableFilterComposer,
          $$PairedDevicesTableOrderingComposer,
          $$PairedDevicesTableAnnotationComposer,
          $$PairedDevicesTableCreateCompanionBuilder,
          $$PairedDevicesTableUpdateCompanionBuilder,
          (
            PairedDeviceRow,
            BaseReferences<_$AppDatabase, $PairedDevicesTable, PairedDeviceRow>,
          ),
          PairedDeviceRow,
          PrefetchHooks Function()
        > {
  $$PairedDevicesTableTableManager(_$AppDatabase db, $PairedDevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PairedDevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PairedDevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PairedDevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> pairingCode = const Value.absent(),
                Value<DateTime> pairedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion(
                id: id,
                name: name,
                host: host,
                port: port,
                pairingCode: pairingCode,
                pairedAt: pairedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String host,
                required int port,
                required String pairingCode,
                required DateTime pairedAt,
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion.insert(
                id: id,
                name: name,
                host: host,
                port: port,
                pairingCode: pairingCode,
                pairedAt: pairedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PairedDevicesTable, PairedDeviceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PairedDevicesTable,
                    PairedDeviceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PairedDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PairedDevicesTable,
      PairedDeviceRow,
      $$PairedDevicesTableFilterComposer,
      $$PairedDevicesTableOrderingComposer,
      $$PairedDevicesTableAnnotationComposer,
      $$PairedDevicesTableCreateCompanionBuilder,
      $$PairedDevicesTableUpdateCompanionBuilder,
      (
        PairedDeviceRow,
        BaseReferences<_$AppDatabase, $PairedDevicesTable, PairedDeviceRow>,
      ),
      PairedDeviceRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DownloadTasksTableTableManager get downloadTasks =>
      $$DownloadTasksTableTableManager(_db, _db.downloadTasks);
  $$SettingsEntriesTableTableManager get settingsEntries =>
      $$SettingsEntriesTableTableManager(_db, _db.settingsEntries);
  $$DownloadSegmentsTableTableManager get downloadSegments =>
      $$DownloadSegmentsTableTableManager(_db, _db.downloadSegments);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$NearbyIdentitiesTableTableManager get nearbyIdentities =>
      $$NearbyIdentitiesTableTableManager(_db, _db.nearbyIdentities);
  $$PairedDevicesTableTableManager get pairedDevices =>
      $$PairedDevicesTableTableManager(_db, _db.pairedDevices);
}
