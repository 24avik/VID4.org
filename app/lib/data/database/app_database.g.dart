// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MediaFilesTable extends MediaFiles
    with TableInfo<$MediaFilesTable, MediaFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaFilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  @override
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentUriMeta = const VerificationMeta(
    'contentUri',
  );
  @override
  late final GeneratedColumn<String> contentUri = GeneratedColumn<String>(
    'content_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _folderPathMeta = const VerificationMeta(
    'folderPath',
  );
  @override
  late final GeneratedColumn<String> folderPath = GeneratedColumn<String>(
    'folder_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderNameMeta = const VerificationMeta(
    'folderName',
  );
  @override
  late final GeneratedColumn<String> folderName = GeneratedColumn<String>(
    'folder_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dateModifiedMsMeta = const VerificationMeta(
    'dateModifiedMs',
  );
  @override
  late final GeneratedColumn<int> dateModifiedMs = GeneratedColumn<int>(
    'date_modified_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dateAddedMsMeta = const VerificationMeta(
    'dateAddedMs',
  );
  @override
  late final GeneratedColumn<int> dateAddedMs = GeneratedColumn<int>(
    'date_added_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _isDownloadMeta = const VerificationMeta(
    'isDownload',
  );
  @override
  late final GeneratedColumn<bool> isDownload = GeneratedColumn<bool>(
    'is_download',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_download" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isMissingMeta = const VerificationMeta(
    'isMissing',
  );
  @override
  late final GeneratedColumn<bool> isMissing = GeneratedColumn<bool>(
    'is_missing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_missing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    externalId,
    uri,
    contentUri,
    mediaType,
    fileName,
    title,
    format,
    mimeType,
    folderPath,
    folderName,
    fileSize,
    durationMs,
    width,
    height,
    dateModifiedMs,
    dateAddedMs,
    isPrivate,
    isDownload,
    isMissing,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_externalIdMeta);
    }
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('content_uri')) {
      context.handle(
        _contentUriMeta,
        contentUri.isAcceptableOrUnknown(data['content_uri']!, _contentUriMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('folder_path')) {
      context.handle(
        _folderPathMeta,
        folderPath.isAcceptableOrUnknown(data['folder_path']!, _folderPathMeta),
      );
    } else if (isInserting) {
      context.missing(_folderPathMeta);
    }
    if (data.containsKey('folder_name')) {
      context.handle(
        _folderNameMeta,
        folderName.isAcceptableOrUnknown(data['folder_name']!, _folderNameMeta),
      );
    } else if (isInserting) {
      context.missing(_folderNameMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('date_modified_ms')) {
      context.handle(
        _dateModifiedMsMeta,
        dateModifiedMs.isAcceptableOrUnknown(
          data['date_modified_ms']!,
          _dateModifiedMsMeta,
        ),
      );
    }
    if (data.containsKey('date_added_ms')) {
      context.handle(
        _dateAddedMsMeta,
        dateAddedMs.isAcceptableOrUnknown(
          data['date_added_ms']!,
          _dateAddedMsMeta,
        ),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('is_download')) {
      context.handle(
        _isDownloadMeta,
        isDownload.isAcceptableOrUnknown(data['is_download']!, _isDownloadMeta),
      );
    }
    if (data.containsKey('is_missing')) {
      context.handle(
        _isMissingMeta,
        isMissing.isAcceptableOrUnknown(data['is_missing']!, _isMissingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      )!,
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      contentUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_uri'],
      ),
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      folderPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_path'],
      )!,
      folderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_name'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      dateModifiedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_modified_ms'],
      )!,
      dateAddedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date_added_ms'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      isDownload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_download'],
      )!,
      isMissing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_missing'],
      )!,
    );
  }

  @override
  $MediaFilesTable createAlias(String alias) {
    return $MediaFilesTable(attachedDatabase, alias);
  }
}

class MediaFile extends DataClass implements Insertable<MediaFile> {
  final int id;
  final String externalId;
  final String uri;
  final String? contentUri;
  final String mediaType;
  final String fileName;
  final String title;
  final String format;
  final String mimeType;
  final String folderPath;
  final String folderName;
  final int fileSize;
  final int durationMs;
  final int width;
  final int height;
  final int dateModifiedMs;
  final int dateAddedMs;
  final bool isPrivate;
  final bool isDownload;
  final bool isMissing;
  const MediaFile({
    required this.id,
    required this.externalId,
    required this.uri,
    this.contentUri,
    required this.mediaType,
    required this.fileName,
    required this.title,
    required this.format,
    required this.mimeType,
    required this.folderPath,
    required this.folderName,
    required this.fileSize,
    required this.durationMs,
    required this.width,
    required this.height,
    required this.dateModifiedMs,
    required this.dateAddedMs,
    required this.isPrivate,
    required this.isDownload,
    required this.isMissing,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['external_id'] = Variable<String>(externalId);
    map['uri'] = Variable<String>(uri);
    if (!nullToAbsent || contentUri != null) {
      map['content_uri'] = Variable<String>(contentUri);
    }
    map['media_type'] = Variable<String>(mediaType);
    map['file_name'] = Variable<String>(fileName);
    map['title'] = Variable<String>(title);
    map['format'] = Variable<String>(format);
    map['mime_type'] = Variable<String>(mimeType);
    map['folder_path'] = Variable<String>(folderPath);
    map['folder_name'] = Variable<String>(folderName);
    map['file_size'] = Variable<int>(fileSize);
    map['duration_ms'] = Variable<int>(durationMs);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['date_modified_ms'] = Variable<int>(dateModifiedMs);
    map['date_added_ms'] = Variable<int>(dateAddedMs);
    map['is_private'] = Variable<bool>(isPrivate);
    map['is_download'] = Variable<bool>(isDownload);
    map['is_missing'] = Variable<bool>(isMissing);
    return map;
  }

  MediaFilesCompanion toCompanion(bool nullToAbsent) {
    return MediaFilesCompanion(
      id: Value(id),
      externalId: Value(externalId),
      uri: Value(uri),
      contentUri: contentUri == null && nullToAbsent
          ? const Value.absent()
          : Value(contentUri),
      mediaType: Value(mediaType),
      fileName: Value(fileName),
      title: Value(title),
      format: Value(format),
      mimeType: Value(mimeType),
      folderPath: Value(folderPath),
      folderName: Value(folderName),
      fileSize: Value(fileSize),
      durationMs: Value(durationMs),
      width: Value(width),
      height: Value(height),
      dateModifiedMs: Value(dateModifiedMs),
      dateAddedMs: Value(dateAddedMs),
      isPrivate: Value(isPrivate),
      isDownload: Value(isDownload),
      isMissing: Value(isMissing),
    );
  }

  factory MediaFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaFile(
      id: serializer.fromJson<int>(json['id']),
      externalId: serializer.fromJson<String>(json['externalId']),
      uri: serializer.fromJson<String>(json['uri']),
      contentUri: serializer.fromJson<String?>(json['contentUri']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      fileName: serializer.fromJson<String>(json['fileName']),
      title: serializer.fromJson<String>(json['title']),
      format: serializer.fromJson<String>(json['format']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      folderPath: serializer.fromJson<String>(json['folderPath']),
      folderName: serializer.fromJson<String>(json['folderName']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      dateModifiedMs: serializer.fromJson<int>(json['dateModifiedMs']),
      dateAddedMs: serializer.fromJson<int>(json['dateAddedMs']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      isDownload: serializer.fromJson<bool>(json['isDownload']),
      isMissing: serializer.fromJson<bool>(json['isMissing']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'externalId': serializer.toJson<String>(externalId),
      'uri': serializer.toJson<String>(uri),
      'contentUri': serializer.toJson<String?>(contentUri),
      'mediaType': serializer.toJson<String>(mediaType),
      'fileName': serializer.toJson<String>(fileName),
      'title': serializer.toJson<String>(title),
      'format': serializer.toJson<String>(format),
      'mimeType': serializer.toJson<String>(mimeType),
      'folderPath': serializer.toJson<String>(folderPath),
      'folderName': serializer.toJson<String>(folderName),
      'fileSize': serializer.toJson<int>(fileSize),
      'durationMs': serializer.toJson<int>(durationMs),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'dateModifiedMs': serializer.toJson<int>(dateModifiedMs),
      'dateAddedMs': serializer.toJson<int>(dateAddedMs),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'isDownload': serializer.toJson<bool>(isDownload),
      'isMissing': serializer.toJson<bool>(isMissing),
    };
  }

  MediaFile copyWith({
    int? id,
    String? externalId,
    String? uri,
    Value<String?> contentUri = const Value.absent(),
    String? mediaType,
    String? fileName,
    String? title,
    String? format,
    String? mimeType,
    String? folderPath,
    String? folderName,
    int? fileSize,
    int? durationMs,
    int? width,
    int? height,
    int? dateModifiedMs,
    int? dateAddedMs,
    bool? isPrivate,
    bool? isDownload,
    bool? isMissing,
  }) => MediaFile(
    id: id ?? this.id,
    externalId: externalId ?? this.externalId,
    uri: uri ?? this.uri,
    contentUri: contentUri.present ? contentUri.value : this.contentUri,
    mediaType: mediaType ?? this.mediaType,
    fileName: fileName ?? this.fileName,
    title: title ?? this.title,
    format: format ?? this.format,
    mimeType: mimeType ?? this.mimeType,
    folderPath: folderPath ?? this.folderPath,
    folderName: folderName ?? this.folderName,
    fileSize: fileSize ?? this.fileSize,
    durationMs: durationMs ?? this.durationMs,
    width: width ?? this.width,
    height: height ?? this.height,
    dateModifiedMs: dateModifiedMs ?? this.dateModifiedMs,
    dateAddedMs: dateAddedMs ?? this.dateAddedMs,
    isPrivate: isPrivate ?? this.isPrivate,
    isDownload: isDownload ?? this.isDownload,
    isMissing: isMissing ?? this.isMissing,
  );
  MediaFile copyWithCompanion(MediaFilesCompanion data) {
    return MediaFile(
      id: data.id.present ? data.id.value : this.id,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      uri: data.uri.present ? data.uri.value : this.uri,
      contentUri: data.contentUri.present
          ? data.contentUri.value
          : this.contentUri,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      title: data.title.present ? data.title.value : this.title,
      format: data.format.present ? data.format.value : this.format,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      folderPath: data.folderPath.present
          ? data.folderPath.value
          : this.folderPath,
      folderName: data.folderName.present
          ? data.folderName.value
          : this.folderName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      dateModifiedMs: data.dateModifiedMs.present
          ? data.dateModifiedMs.value
          : this.dateModifiedMs,
      dateAddedMs: data.dateAddedMs.present
          ? data.dateAddedMs.value
          : this.dateAddedMs,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      isDownload: data.isDownload.present
          ? data.isDownload.value
          : this.isDownload,
      isMissing: data.isMissing.present ? data.isMissing.value : this.isMissing,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaFile(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('uri: $uri, ')
          ..write('contentUri: $contentUri, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileName: $fileName, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('mimeType: $mimeType, ')
          ..write('folderPath: $folderPath, ')
          ..write('folderName: $folderName, ')
          ..write('fileSize: $fileSize, ')
          ..write('durationMs: $durationMs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('dateModifiedMs: $dateModifiedMs, ')
          ..write('dateAddedMs: $dateAddedMs, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isDownload: $isDownload, ')
          ..write('isMissing: $isMissing')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    externalId,
    uri,
    contentUri,
    mediaType,
    fileName,
    title,
    format,
    mimeType,
    folderPath,
    folderName,
    fileSize,
    durationMs,
    width,
    height,
    dateModifiedMs,
    dateAddedMs,
    isPrivate,
    isDownload,
    isMissing,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaFile &&
          other.id == this.id &&
          other.externalId == this.externalId &&
          other.uri == this.uri &&
          other.contentUri == this.contentUri &&
          other.mediaType == this.mediaType &&
          other.fileName == this.fileName &&
          other.title == this.title &&
          other.format == this.format &&
          other.mimeType == this.mimeType &&
          other.folderPath == this.folderPath &&
          other.folderName == this.folderName &&
          other.fileSize == this.fileSize &&
          other.durationMs == this.durationMs &&
          other.width == this.width &&
          other.height == this.height &&
          other.dateModifiedMs == this.dateModifiedMs &&
          other.dateAddedMs == this.dateAddedMs &&
          other.isPrivate == this.isPrivate &&
          other.isDownload == this.isDownload &&
          other.isMissing == this.isMissing);
}

class MediaFilesCompanion extends UpdateCompanion<MediaFile> {
  final Value<int> id;
  final Value<String> externalId;
  final Value<String> uri;
  final Value<String?> contentUri;
  final Value<String> mediaType;
  final Value<String> fileName;
  final Value<String> title;
  final Value<String> format;
  final Value<String> mimeType;
  final Value<String> folderPath;
  final Value<String> folderName;
  final Value<int> fileSize;
  final Value<int> durationMs;
  final Value<int> width;
  final Value<int> height;
  final Value<int> dateModifiedMs;
  final Value<int> dateAddedMs;
  final Value<bool> isPrivate;
  final Value<bool> isDownload;
  final Value<bool> isMissing;
  const MediaFilesCompanion({
    this.id = const Value.absent(),
    this.externalId = const Value.absent(),
    this.uri = const Value.absent(),
    this.contentUri = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fileName = const Value.absent(),
    this.title = const Value.absent(),
    this.format = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.folderName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.dateModifiedMs = const Value.absent(),
    this.dateAddedMs = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isDownload = const Value.absent(),
    this.isMissing = const Value.absent(),
  });
  MediaFilesCompanion.insert({
    this.id = const Value.absent(),
    required String externalId,
    required String uri,
    this.contentUri = const Value.absent(),
    required String mediaType,
    required String fileName,
    required String title,
    required String format,
    this.mimeType = const Value.absent(),
    required String folderPath,
    required String folderName,
    this.fileSize = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.dateModifiedMs = const Value.absent(),
    this.dateAddedMs = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isDownload = const Value.absent(),
    this.isMissing = const Value.absent(),
  }) : externalId = Value(externalId),
       uri = Value(uri),
       mediaType = Value(mediaType),
       fileName = Value(fileName),
       title = Value(title),
       format = Value(format),
       folderPath = Value(folderPath),
       folderName = Value(folderName);
  static Insertable<MediaFile> custom({
    Expression<int>? id,
    Expression<String>? externalId,
    Expression<String>? uri,
    Expression<String>? contentUri,
    Expression<String>? mediaType,
    Expression<String>? fileName,
    Expression<String>? title,
    Expression<String>? format,
    Expression<String>? mimeType,
    Expression<String>? folderPath,
    Expression<String>? folderName,
    Expression<int>? fileSize,
    Expression<int>? durationMs,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? dateModifiedMs,
    Expression<int>? dateAddedMs,
    Expression<bool>? isPrivate,
    Expression<bool>? isDownload,
    Expression<bool>? isMissing,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (externalId != null) 'external_id': externalId,
      if (uri != null) 'uri': uri,
      if (contentUri != null) 'content_uri': contentUri,
      if (mediaType != null) 'media_type': mediaType,
      if (fileName != null) 'file_name': fileName,
      if (title != null) 'title': title,
      if (format != null) 'format': format,
      if (mimeType != null) 'mime_type': mimeType,
      if (folderPath != null) 'folder_path': folderPath,
      if (folderName != null) 'folder_name': folderName,
      if (fileSize != null) 'file_size': fileSize,
      if (durationMs != null) 'duration_ms': durationMs,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (dateModifiedMs != null) 'date_modified_ms': dateModifiedMs,
      if (dateAddedMs != null) 'date_added_ms': dateAddedMs,
      if (isPrivate != null) 'is_private': isPrivate,
      if (isDownload != null) 'is_download': isDownload,
      if (isMissing != null) 'is_missing': isMissing,
    });
  }

  MediaFilesCompanion copyWith({
    Value<int>? id,
    Value<String>? externalId,
    Value<String>? uri,
    Value<String?>? contentUri,
    Value<String>? mediaType,
    Value<String>? fileName,
    Value<String>? title,
    Value<String>? format,
    Value<String>? mimeType,
    Value<String>? folderPath,
    Value<String>? folderName,
    Value<int>? fileSize,
    Value<int>? durationMs,
    Value<int>? width,
    Value<int>? height,
    Value<int>? dateModifiedMs,
    Value<int>? dateAddedMs,
    Value<bool>? isPrivate,
    Value<bool>? isDownload,
    Value<bool>? isMissing,
  }) {
    return MediaFilesCompanion(
      id: id ?? this.id,
      externalId: externalId ?? this.externalId,
      uri: uri ?? this.uri,
      contentUri: contentUri ?? this.contentUri,
      mediaType: mediaType ?? this.mediaType,
      fileName: fileName ?? this.fileName,
      title: title ?? this.title,
      format: format ?? this.format,
      mimeType: mimeType ?? this.mimeType,
      folderPath: folderPath ?? this.folderPath,
      folderName: folderName ?? this.folderName,
      fileSize: fileSize ?? this.fileSize,
      durationMs: durationMs ?? this.durationMs,
      width: width ?? this.width,
      height: height ?? this.height,
      dateModifiedMs: dateModifiedMs ?? this.dateModifiedMs,
      dateAddedMs: dateAddedMs ?? this.dateAddedMs,
      isPrivate: isPrivate ?? this.isPrivate,
      isDownload: isDownload ?? this.isDownload,
      isMissing: isMissing ?? this.isMissing,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (contentUri.present) {
      map['content_uri'] = Variable<String>(contentUri.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (folderPath.present) {
      map['folder_path'] = Variable<String>(folderPath.value);
    }
    if (folderName.present) {
      map['folder_name'] = Variable<String>(folderName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (dateModifiedMs.present) {
      map['date_modified_ms'] = Variable<int>(dateModifiedMs.value);
    }
    if (dateAddedMs.present) {
      map['date_added_ms'] = Variable<int>(dateAddedMs.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (isDownload.present) {
      map['is_download'] = Variable<bool>(isDownload.value);
    }
    if (isMissing.present) {
      map['is_missing'] = Variable<bool>(isMissing.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaFilesCompanion(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('uri: $uri, ')
          ..write('contentUri: $contentUri, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileName: $fileName, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('mimeType: $mimeType, ')
          ..write('folderPath: $folderPath, ')
          ..write('folderName: $folderName, ')
          ..write('fileSize: $fileSize, ')
          ..write('durationMs: $durationMs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('dateModifiedMs: $dateModifiedMs, ')
          ..write('dateAddedMs: $dateAddedMs, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isDownload: $isDownload, ')
          ..write('isMissing: $isMissing')
          ..write(')'))
        .toString();
  }
}

class $MediaMetadataTable extends MediaMetadata
    with TableInfo<$MediaMetadataTable, MediaMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  @override
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoCodecMeta = const VerificationMeta(
    'videoCodec',
  );
  @override
  late final GeneratedColumn<String> videoCodec = GeneratedColumn<String>(
    'video_codec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioCodecMeta = const VerificationMeta(
    'audioCodec',
  );
  @override
  late final GeneratedColumn<String> audioCodec = GeneratedColumn<String>(
    'audio_codec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitrateBpsMeta = const VerificationMeta(
    'bitrateBps',
  );
  @override
  late final GeneratedColumn<int> bitrateBps = GeneratedColumn<int>(
    'bitrate_bps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frameRateMeta = const VerificationMeta(
    'frameRate',
  );
  @override
  late final GeneratedColumn<double> frameRate = GeneratedColumn<double>(
    'frame_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleRateHzMeta = const VerificationMeta(
    'sampleRateHz',
  );
  @override
  late final GeneratedColumn<int> sampleRateHz = GeneratedColumn<int>(
    'sample_rate_hz',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioChannelsMeta = const VerificationMeta(
    'audioChannels',
  );
  @override
  late final GeneratedColumn<int> audioChannels = GeneratedColumn<int>(
    'audio_channels',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lyricsLrcMeta = const VerificationMeta(
    'lyricsLrc',
  );
  @override
  late final GeneratedColumn<String> lyricsLrc = GeneratedColumn<String>(
    'lyrics_lrc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    artist,
    album,
    genre,
    trackNumber,
    year,
    videoCodec,
    audioCodec,
    bitrateBps,
    frameRate,
    sampleRateHz,
    audioChannels,
    lyricsLrc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('video_codec')) {
      context.handle(
        _videoCodecMeta,
        videoCodec.isAcceptableOrUnknown(data['video_codec']!, _videoCodecMeta),
      );
    }
    if (data.containsKey('audio_codec')) {
      context.handle(
        _audioCodecMeta,
        audioCodec.isAcceptableOrUnknown(data['audio_codec']!, _audioCodecMeta),
      );
    }
    if (data.containsKey('bitrate_bps')) {
      context.handle(
        _bitrateBpsMeta,
        bitrateBps.isAcceptableOrUnknown(data['bitrate_bps']!, _bitrateBpsMeta),
      );
    }
    if (data.containsKey('frame_rate')) {
      context.handle(
        _frameRateMeta,
        frameRate.isAcceptableOrUnknown(data['frame_rate']!, _frameRateMeta),
      );
    }
    if (data.containsKey('sample_rate_hz')) {
      context.handle(
        _sampleRateHzMeta,
        sampleRateHz.isAcceptableOrUnknown(
          data['sample_rate_hz']!,
          _sampleRateHzMeta,
        ),
      );
    }
    if (data.containsKey('audio_channels')) {
      context.handle(
        _audioChannelsMeta,
        audioChannels.isAcceptableOrUnknown(
          data['audio_channels']!,
          _audioChannelsMeta,
        ),
      );
    }
    if (data.containsKey('lyrics_lrc')) {
      context.handle(
        _lyricsLrcMeta,
        lyricsLrc.isAcceptableOrUnknown(data['lyrics_lrc']!, _lyricsLrcMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  MediaMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaMetadataData(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      videoCodec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_codec'],
      ),
      audioCodec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_codec'],
      ),
      bitrateBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate_bps'],
      ),
      frameRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}frame_rate'],
      ),
      sampleRateHz: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate_hz'],
      ),
      audioChannels: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_channels'],
      ),
      lyricsLrc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lyrics_lrc'],
      ),
    );
  }

  @override
  $MediaMetadataTable createAlias(String alias) {
    return $MediaMetadataTable(attachedDatabase, alias);
  }
}

class MediaMetadataData extends DataClass
    implements Insertable<MediaMetadataData> {
  final int mediaId;
  final String? artist;
  final String? album;
  final String? genre;
  final int? trackNumber;
  final int? year;
  final String? videoCodec;
  final String? audioCodec;
  final int? bitrateBps;
  final double? frameRate;
  final int? sampleRateHz;
  final int? audioChannels;
  final String? lyricsLrc;
  const MediaMetadataData({
    required this.mediaId,
    this.artist,
    this.album,
    this.genre,
    this.trackNumber,
    this.year,
    this.videoCodec,
    this.audioCodec,
    this.bitrateBps,
    this.frameRate,
    this.sampleRateHz,
    this.audioChannels,
    this.lyricsLrc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || videoCodec != null) {
      map['video_codec'] = Variable<String>(videoCodec);
    }
    if (!nullToAbsent || audioCodec != null) {
      map['audio_codec'] = Variable<String>(audioCodec);
    }
    if (!nullToAbsent || bitrateBps != null) {
      map['bitrate_bps'] = Variable<int>(bitrateBps);
    }
    if (!nullToAbsent || frameRate != null) {
      map['frame_rate'] = Variable<double>(frameRate);
    }
    if (!nullToAbsent || sampleRateHz != null) {
      map['sample_rate_hz'] = Variable<int>(sampleRateHz);
    }
    if (!nullToAbsent || audioChannels != null) {
      map['audio_channels'] = Variable<int>(audioChannels);
    }
    if (!nullToAbsent || lyricsLrc != null) {
      map['lyrics_lrc'] = Variable<String>(lyricsLrc);
    }
    return map;
  }

  MediaMetadataCompanion toCompanion(bool nullToAbsent) {
    return MediaMetadataCompanion(
      mediaId: Value(mediaId),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      videoCodec: videoCodec == null && nullToAbsent
          ? const Value.absent()
          : Value(videoCodec),
      audioCodec: audioCodec == null && nullToAbsent
          ? const Value.absent()
          : Value(audioCodec),
      bitrateBps: bitrateBps == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrateBps),
      frameRate: frameRate == null && nullToAbsent
          ? const Value.absent()
          : Value(frameRate),
      sampleRateHz: sampleRateHz == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRateHz),
      audioChannels: audioChannels == null && nullToAbsent
          ? const Value.absent()
          : Value(audioChannels),
      lyricsLrc: lyricsLrc == null && nullToAbsent
          ? const Value.absent()
          : Value(lyricsLrc),
    );
  }

  factory MediaMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaMetadataData(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      artist: serializer.fromJson<String?>(json['artist']),
      album: serializer.fromJson<String?>(json['album']),
      genre: serializer.fromJson<String?>(json['genre']),
      trackNumber: serializer.fromJson<int?>(json['trackNumber']),
      year: serializer.fromJson<int?>(json['year']),
      videoCodec: serializer.fromJson<String?>(json['videoCodec']),
      audioCodec: serializer.fromJson<String?>(json['audioCodec']),
      bitrateBps: serializer.fromJson<int?>(json['bitrateBps']),
      frameRate: serializer.fromJson<double?>(json['frameRate']),
      sampleRateHz: serializer.fromJson<int?>(json['sampleRateHz']),
      audioChannels: serializer.fromJson<int?>(json['audioChannels']),
      lyricsLrc: serializer.fromJson<String?>(json['lyricsLrc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'artist': serializer.toJson<String?>(artist),
      'album': serializer.toJson<String?>(album),
      'genre': serializer.toJson<String?>(genre),
      'trackNumber': serializer.toJson<int?>(trackNumber),
      'year': serializer.toJson<int?>(year),
      'videoCodec': serializer.toJson<String?>(videoCodec),
      'audioCodec': serializer.toJson<String?>(audioCodec),
      'bitrateBps': serializer.toJson<int?>(bitrateBps),
      'frameRate': serializer.toJson<double?>(frameRate),
      'sampleRateHz': serializer.toJson<int?>(sampleRateHz),
      'audioChannels': serializer.toJson<int?>(audioChannels),
      'lyricsLrc': serializer.toJson<String?>(lyricsLrc),
    };
  }

  MediaMetadataData copyWith({
    int? mediaId,
    Value<String?> artist = const Value.absent(),
    Value<String?> album = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> videoCodec = const Value.absent(),
    Value<String?> audioCodec = const Value.absent(),
    Value<int?> bitrateBps = const Value.absent(),
    Value<double?> frameRate = const Value.absent(),
    Value<int?> sampleRateHz = const Value.absent(),
    Value<int?> audioChannels = const Value.absent(),
    Value<String?> lyricsLrc = const Value.absent(),
  }) => MediaMetadataData(
    mediaId: mediaId ?? this.mediaId,
    artist: artist.present ? artist.value : this.artist,
    album: album.present ? album.value : this.album,
    genre: genre.present ? genre.value : this.genre,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    year: year.present ? year.value : this.year,
    videoCodec: videoCodec.present ? videoCodec.value : this.videoCodec,
    audioCodec: audioCodec.present ? audioCodec.value : this.audioCodec,
    bitrateBps: bitrateBps.present ? bitrateBps.value : this.bitrateBps,
    frameRate: frameRate.present ? frameRate.value : this.frameRate,
    sampleRateHz: sampleRateHz.present ? sampleRateHz.value : this.sampleRateHz,
    audioChannels: audioChannels.present
        ? audioChannels.value
        : this.audioChannels,
    lyricsLrc: lyricsLrc.present ? lyricsLrc.value : this.lyricsLrc,
  );
  MediaMetadataData copyWithCompanion(MediaMetadataCompanion data) {
    return MediaMetadataData(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      genre: data.genre.present ? data.genre.value : this.genre,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      year: data.year.present ? data.year.value : this.year,
      videoCodec: data.videoCodec.present
          ? data.videoCodec.value
          : this.videoCodec,
      audioCodec: data.audioCodec.present
          ? data.audioCodec.value
          : this.audioCodec,
      bitrateBps: data.bitrateBps.present
          ? data.bitrateBps.value
          : this.bitrateBps,
      frameRate: data.frameRate.present ? data.frameRate.value : this.frameRate,
      sampleRateHz: data.sampleRateHz.present
          ? data.sampleRateHz.value
          : this.sampleRateHz,
      audioChannels: data.audioChannels.present
          ? data.audioChannels.value
          : this.audioChannels,
      lyricsLrc: data.lyricsLrc.present ? data.lyricsLrc.value : this.lyricsLrc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaMetadataData(')
          ..write('mediaId: $mediaId, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('genre: $genre, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('year: $year, ')
          ..write('videoCodec: $videoCodec, ')
          ..write('audioCodec: $audioCodec, ')
          ..write('bitrateBps: $bitrateBps, ')
          ..write('frameRate: $frameRate, ')
          ..write('sampleRateHz: $sampleRateHz, ')
          ..write('audioChannels: $audioChannels, ')
          ..write('lyricsLrc: $lyricsLrc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mediaId,
    artist,
    album,
    genre,
    trackNumber,
    year,
    videoCodec,
    audioCodec,
    bitrateBps,
    frameRate,
    sampleRateHz,
    audioChannels,
    lyricsLrc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaMetadataData &&
          other.mediaId == this.mediaId &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.genre == this.genre &&
          other.trackNumber == this.trackNumber &&
          other.year == this.year &&
          other.videoCodec == this.videoCodec &&
          other.audioCodec == this.audioCodec &&
          other.bitrateBps == this.bitrateBps &&
          other.frameRate == this.frameRate &&
          other.sampleRateHz == this.sampleRateHz &&
          other.audioChannels == this.audioChannels &&
          other.lyricsLrc == this.lyricsLrc);
}

class MediaMetadataCompanion extends UpdateCompanion<MediaMetadataData> {
  final Value<int> mediaId;
  final Value<String?> artist;
  final Value<String?> album;
  final Value<String?> genre;
  final Value<int?> trackNumber;
  final Value<int?> year;
  final Value<String?> videoCodec;
  final Value<String?> audioCodec;
  final Value<int?> bitrateBps;
  final Value<double?> frameRate;
  final Value<int?> sampleRateHz;
  final Value<int?> audioChannels;
  final Value<String?> lyricsLrc;
  const MediaMetadataCompanion({
    this.mediaId = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.genre = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.year = const Value.absent(),
    this.videoCodec = const Value.absent(),
    this.audioCodec = const Value.absent(),
    this.bitrateBps = const Value.absent(),
    this.frameRate = const Value.absent(),
    this.sampleRateHz = const Value.absent(),
    this.audioChannels = const Value.absent(),
    this.lyricsLrc = const Value.absent(),
  });
  MediaMetadataCompanion.insert({
    this.mediaId = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.genre = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.year = const Value.absent(),
    this.videoCodec = const Value.absent(),
    this.audioCodec = const Value.absent(),
    this.bitrateBps = const Value.absent(),
    this.frameRate = const Value.absent(),
    this.sampleRateHz = const Value.absent(),
    this.audioChannels = const Value.absent(),
    this.lyricsLrc = const Value.absent(),
  });
  static Insertable<MediaMetadataData> custom({
    Expression<int>? mediaId,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<String>? genre,
    Expression<int>? trackNumber,
    Expression<int>? year,
    Expression<String>? videoCodec,
    Expression<String>? audioCodec,
    Expression<int>? bitrateBps,
    Expression<double>? frameRate,
    Expression<int>? sampleRateHz,
    Expression<int>? audioChannels,
    Expression<String>? lyricsLrc,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (genre != null) 'genre': genre,
      if (trackNumber != null) 'track_number': trackNumber,
      if (year != null) 'year': year,
      if (videoCodec != null) 'video_codec': videoCodec,
      if (audioCodec != null) 'audio_codec': audioCodec,
      if (bitrateBps != null) 'bitrate_bps': bitrateBps,
      if (frameRate != null) 'frame_rate': frameRate,
      if (sampleRateHz != null) 'sample_rate_hz': sampleRateHz,
      if (audioChannels != null) 'audio_channels': audioChannels,
      if (lyricsLrc != null) 'lyrics_lrc': lyricsLrc,
    });
  }

  MediaMetadataCompanion copyWith({
    Value<int>? mediaId,
    Value<String?>? artist,
    Value<String?>? album,
    Value<String?>? genre,
    Value<int?>? trackNumber,
    Value<int?>? year,
    Value<String?>? videoCodec,
    Value<String?>? audioCodec,
    Value<int?>? bitrateBps,
    Value<double?>? frameRate,
    Value<int?>? sampleRateHz,
    Value<int?>? audioChannels,
    Value<String?>? lyricsLrc,
  }) {
    return MediaMetadataCompanion(
      mediaId: mediaId ?? this.mediaId,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      genre: genre ?? this.genre,
      trackNumber: trackNumber ?? this.trackNumber,
      year: year ?? this.year,
      videoCodec: videoCodec ?? this.videoCodec,
      audioCodec: audioCodec ?? this.audioCodec,
      bitrateBps: bitrateBps ?? this.bitrateBps,
      frameRate: frameRate ?? this.frameRate,
      sampleRateHz: sampleRateHz ?? this.sampleRateHz,
      audioChannels: audioChannels ?? this.audioChannels,
      lyricsLrc: lyricsLrc ?? this.lyricsLrc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (videoCodec.present) {
      map['video_codec'] = Variable<String>(videoCodec.value);
    }
    if (audioCodec.present) {
      map['audio_codec'] = Variable<String>(audioCodec.value);
    }
    if (bitrateBps.present) {
      map['bitrate_bps'] = Variable<int>(bitrateBps.value);
    }
    if (frameRate.present) {
      map['frame_rate'] = Variable<double>(frameRate.value);
    }
    if (sampleRateHz.present) {
      map['sample_rate_hz'] = Variable<int>(sampleRateHz.value);
    }
    if (audioChannels.present) {
      map['audio_channels'] = Variable<int>(audioChannels.value);
    }
    if (lyricsLrc.present) {
      map['lyrics_lrc'] = Variable<String>(lyricsLrc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaMetadataCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('genre: $genre, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('year: $year, ')
          ..write('videoCodec: $videoCodec, ')
          ..write('audioCodec: $audioCodec, ')
          ..write('bitrateBps: $bitrateBps, ')
          ..write('frameRate: $frameRate, ')
          ..write('sampleRateHz: $sampleRateHz, ')
          ..write('audioChannels: $audioChannels, ')
          ..write('lyricsLrc: $lyricsLrc')
          ..write(')'))
        .toString();
  }
}

class $MediaThumbnailsTable extends MediaThumbnails
    with TableInfo<$MediaThumbnailsTable, MediaThumbnail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaThumbnailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generatedAtMsMeta = const VerificationMeta(
    'generatedAtMs',
  );
  @override
  late final GeneratedColumn<int> generatedAtMs = GeneratedColumn<int>(
    'generated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    defaultValue: const Constant('native'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    localPath,
    generatedAtMs,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_thumbnails';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaThumbnail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('generated_at_ms')) {
      context.handle(
        _generatedAtMsMeta,
        generatedAtMs.isAcceptableOrUnknown(
          data['generated_at_ms']!,
          _generatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMsMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  MediaThumbnail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaThumbnail(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      generatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generated_at_ms'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $MediaThumbnailsTable createAlias(String alias) {
    return $MediaThumbnailsTable(attachedDatabase, alias);
  }
}

class MediaThumbnail extends DataClass implements Insertable<MediaThumbnail> {
  final int mediaId;
  final String localPath;
  final int generatedAtMs;
  final String source;
  const MediaThumbnail({
    required this.mediaId,
    required this.localPath,
    required this.generatedAtMs,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    map['local_path'] = Variable<String>(localPath);
    map['generated_at_ms'] = Variable<int>(generatedAtMs);
    map['source'] = Variable<String>(source);
    return map;
  }

  MediaThumbnailsCompanion toCompanion(bool nullToAbsent) {
    return MediaThumbnailsCompanion(
      mediaId: Value(mediaId),
      localPath: Value(localPath),
      generatedAtMs: Value(generatedAtMs),
      source: Value(source),
    );
  }

  factory MediaThumbnail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaThumbnail(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      localPath: serializer.fromJson<String>(json['localPath']),
      generatedAtMs: serializer.fromJson<int>(json['generatedAtMs']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'localPath': serializer.toJson<String>(localPath),
      'generatedAtMs': serializer.toJson<int>(generatedAtMs),
      'source': serializer.toJson<String>(source),
    };
  }

  MediaThumbnail copyWith({
    int? mediaId,
    String? localPath,
    int? generatedAtMs,
    String? source,
  }) => MediaThumbnail(
    mediaId: mediaId ?? this.mediaId,
    localPath: localPath ?? this.localPath,
    generatedAtMs: generatedAtMs ?? this.generatedAtMs,
    source: source ?? this.source,
  );
  MediaThumbnail copyWithCompanion(MediaThumbnailsCompanion data) {
    return MediaThumbnail(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      generatedAtMs: data.generatedAtMs.present
          ? data.generatedAtMs.value
          : this.generatedAtMs,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaThumbnail(')
          ..write('mediaId: $mediaId, ')
          ..write('localPath: $localPath, ')
          ..write('generatedAtMs: $generatedAtMs, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, localPath, generatedAtMs, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaThumbnail &&
          other.mediaId == this.mediaId &&
          other.localPath == this.localPath &&
          other.generatedAtMs == this.generatedAtMs &&
          other.source == this.source);
}

class MediaThumbnailsCompanion extends UpdateCompanion<MediaThumbnail> {
  final Value<int> mediaId;
  final Value<String> localPath;
  final Value<int> generatedAtMs;
  final Value<String> source;
  const MediaThumbnailsCompanion({
    this.mediaId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.generatedAtMs = const Value.absent(),
    this.source = const Value.absent(),
  });
  MediaThumbnailsCompanion.insert({
    this.mediaId = const Value.absent(),
    required String localPath,
    required int generatedAtMs,
    this.source = const Value.absent(),
  }) : localPath = Value(localPath),
       generatedAtMs = Value(generatedAtMs);
  static Insertable<MediaThumbnail> custom({
    Expression<int>? mediaId,
    Expression<String>? localPath,
    Expression<int>? generatedAtMs,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (localPath != null) 'local_path': localPath,
      if (generatedAtMs != null) 'generated_at_ms': generatedAtMs,
      if (source != null) 'source': source,
    });
  }

  MediaThumbnailsCompanion copyWith({
    Value<int>? mediaId,
    Value<String>? localPath,
    Value<int>? generatedAtMs,
    Value<String>? source,
  }) {
    return MediaThumbnailsCompanion(
      mediaId: mediaId ?? this.mediaId,
      localPath: localPath ?? this.localPath,
      generatedAtMs: generatedAtMs ?? this.generatedAtMs,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (generatedAtMs.present) {
      map['generated_at_ms'] = Variable<int>(generatedAtMs.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaThumbnailsCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('localPath: $localPath, ')
          ..write('generatedAtMs: $generatedAtMs, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $PlaybackHistoryTable extends PlaybackHistory
    with TableInfo<$PlaybackHistoryTable, PlaybackHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playedAtMsMeta = const VerificationMeta(
    'playedAtMs',
  );
  @override
  late final GeneratedColumn<int> playedAtMs = GeneratedColumn<int>(
    'played_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedDurationMsMeta = const VerificationMeta(
    'playedDurationMs',
  );
  @override
  late final GeneratedColumn<int> playedDurationMs = GeneratedColumn<int>(
    'played_duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mediaId,
    playedAtMs,
    playedDurationMs,
    completed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('played_at_ms')) {
      context.handle(
        _playedAtMsMeta,
        playedAtMs.isAcceptableOrUnknown(
          data['played_at_ms']!,
          _playedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playedAtMsMeta);
    }
    if (data.containsKey('played_duration_ms')) {
      context.handle(
        _playedDurationMsMeta,
        playedDurationMs.isAcceptableOrUnknown(
          data['played_duration_ms']!,
          _playedDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaybackHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      playedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}played_at_ms'],
      )!,
      playedDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}played_duration_ms'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
    );
  }

  @override
  $PlaybackHistoryTable createAlias(String alias) {
    return $PlaybackHistoryTable(attachedDatabase, alias);
  }
}

class PlaybackHistoryData extends DataClass
    implements Insertable<PlaybackHistoryData> {
  final int id;
  final int mediaId;
  final int playedAtMs;
  final int playedDurationMs;
  final bool completed;
  const PlaybackHistoryData({
    required this.id,
    required this.mediaId,
    required this.playedAtMs,
    required this.playedDurationMs,
    required this.completed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['media_id'] = Variable<int>(mediaId);
    map['played_at_ms'] = Variable<int>(playedAtMs);
    map['played_duration_ms'] = Variable<int>(playedDurationMs);
    map['completed'] = Variable<bool>(completed);
    return map;
  }

  PlaybackHistoryCompanion toCompanion(bool nullToAbsent) {
    return PlaybackHistoryCompanion(
      id: Value(id),
      mediaId: Value(mediaId),
      playedAtMs: Value(playedAtMs),
      playedDurationMs: Value(playedDurationMs),
      completed: Value(completed),
    );
  }

  factory PlaybackHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackHistoryData(
      id: serializer.fromJson<int>(json['id']),
      mediaId: serializer.fromJson<int>(json['mediaId']),
      playedAtMs: serializer.fromJson<int>(json['playedAtMs']),
      playedDurationMs: serializer.fromJson<int>(json['playedDurationMs']),
      completed: serializer.fromJson<bool>(json['completed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mediaId': serializer.toJson<int>(mediaId),
      'playedAtMs': serializer.toJson<int>(playedAtMs),
      'playedDurationMs': serializer.toJson<int>(playedDurationMs),
      'completed': serializer.toJson<bool>(completed),
    };
  }

  PlaybackHistoryData copyWith({
    int? id,
    int? mediaId,
    int? playedAtMs,
    int? playedDurationMs,
    bool? completed,
  }) => PlaybackHistoryData(
    id: id ?? this.id,
    mediaId: mediaId ?? this.mediaId,
    playedAtMs: playedAtMs ?? this.playedAtMs,
    playedDurationMs: playedDurationMs ?? this.playedDurationMs,
    completed: completed ?? this.completed,
  );
  PlaybackHistoryData copyWithCompanion(PlaybackHistoryCompanion data) {
    return PlaybackHistoryData(
      id: data.id.present ? data.id.value : this.id,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      playedAtMs: data.playedAtMs.present
          ? data.playedAtMs.value
          : this.playedAtMs,
      playedDurationMs: data.playedDurationMs.present
          ? data.playedDurationMs.value
          : this.playedDurationMs,
      completed: data.completed.present ? data.completed.value : this.completed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackHistoryData(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('playedAtMs: $playedAtMs, ')
          ..write('playedDurationMs: $playedDurationMs, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, mediaId, playedAtMs, playedDurationMs, completed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackHistoryData &&
          other.id == this.id &&
          other.mediaId == this.mediaId &&
          other.playedAtMs == this.playedAtMs &&
          other.playedDurationMs == this.playedDurationMs &&
          other.completed == this.completed);
}

class PlaybackHistoryCompanion extends UpdateCompanion<PlaybackHistoryData> {
  final Value<int> id;
  final Value<int> mediaId;
  final Value<int> playedAtMs;
  final Value<int> playedDurationMs;
  final Value<bool> completed;
  const PlaybackHistoryCompanion({
    this.id = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.playedAtMs = const Value.absent(),
    this.playedDurationMs = const Value.absent(),
    this.completed = const Value.absent(),
  });
  PlaybackHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int mediaId,
    required int playedAtMs,
    this.playedDurationMs = const Value.absent(),
    this.completed = const Value.absent(),
  }) : mediaId = Value(mediaId),
       playedAtMs = Value(playedAtMs);
  static Insertable<PlaybackHistoryData> custom({
    Expression<int>? id,
    Expression<int>? mediaId,
    Expression<int>? playedAtMs,
    Expression<int>? playedDurationMs,
    Expression<bool>? completed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaId != null) 'media_id': mediaId,
      if (playedAtMs != null) 'played_at_ms': playedAtMs,
      if (playedDurationMs != null) 'played_duration_ms': playedDurationMs,
      if (completed != null) 'completed': completed,
    });
  }

  PlaybackHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? mediaId,
    Value<int>? playedAtMs,
    Value<int>? playedDurationMs,
    Value<bool>? completed,
  }) {
    return PlaybackHistoryCompanion(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      playedAtMs: playedAtMs ?? this.playedAtMs,
      playedDurationMs: playedDurationMs ?? this.playedDurationMs,
      completed: completed ?? this.completed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (playedAtMs.present) {
      map['played_at_ms'] = Variable<int>(playedAtMs.value);
    }
    if (playedDurationMs.present) {
      map['played_duration_ms'] = Variable<int>(playedDurationMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackHistoryCompanion(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('playedAtMs: $playedAtMs, ')
          ..write('playedDurationMs: $playedDurationMs, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }
}

class $PlaybackProgressTable extends PlaybackProgress
    with TableInfo<$PlaybackProgressTable, PlaybackProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _playbackSpeedMeta = const VerificationMeta(
    'playbackSpeed',
  );
  @override
  late final GeneratedColumn<double> playbackSpeed = GeneratedColumn<double>(
    'playback_speed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playCountMeta = const VerificationMeta(
    'playCount',
  );
  @override
  late final GeneratedColumn<int> playCount = GeneratedColumn<int>(
    'play_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    positionMs,
    durationMs,
    playbackSpeed,
    updatedAtMs,
    playCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('playback_speed')) {
      context.handle(
        _playbackSpeedMeta,
        playbackSpeed.isAcceptableOrUnknown(
          data['playback_speed']!,
          _playbackSpeedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('play_count')) {
      context.handle(
        _playCountMeta,
        playCount.isAcceptableOrUnknown(data['play_count']!, _playCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  PlaybackProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackProgressData(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      playbackSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}playback_speed'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      playCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_count'],
      )!,
    );
  }

  @override
  $PlaybackProgressTable createAlias(String alias) {
    return $PlaybackProgressTable(attachedDatabase, alias);
  }
}

class PlaybackProgressData extends DataClass
    implements Insertable<PlaybackProgressData> {
  final int mediaId;
  final int positionMs;
  final int durationMs;
  final double playbackSpeed;
  final int updatedAtMs;
  final int playCount;
  const PlaybackProgressData({
    required this.mediaId,
    required this.positionMs,
    required this.durationMs,
    required this.playbackSpeed,
    required this.updatedAtMs,
    required this.playCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    map['position_ms'] = Variable<int>(positionMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['playback_speed'] = Variable<double>(playbackSpeed);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['play_count'] = Variable<int>(playCount);
    return map;
  }

  PlaybackProgressCompanion toCompanion(bool nullToAbsent) {
    return PlaybackProgressCompanion(
      mediaId: Value(mediaId),
      positionMs: Value(positionMs),
      durationMs: Value(durationMs),
      playbackSpeed: Value(playbackSpeed),
      updatedAtMs: Value(updatedAtMs),
      playCount: Value(playCount),
    );
  }

  factory PlaybackProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackProgressData(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      positionMs: serializer.fromJson<int>(json['positionMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      playbackSpeed: serializer.fromJson<double>(json['playbackSpeed']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      playCount: serializer.fromJson<int>(json['playCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'positionMs': serializer.toJson<int>(positionMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'playbackSpeed': serializer.toJson<double>(playbackSpeed),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'playCount': serializer.toJson<int>(playCount),
    };
  }

  PlaybackProgressData copyWith({
    int? mediaId,
    int? positionMs,
    int? durationMs,
    double? playbackSpeed,
    int? updatedAtMs,
    int? playCount,
  }) => PlaybackProgressData(
    mediaId: mediaId ?? this.mediaId,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    playbackSpeed: playbackSpeed ?? this.playbackSpeed,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    playCount: playCount ?? this.playCount,
  );
  PlaybackProgressData copyWithCompanion(PlaybackProgressCompanion data) {
    return PlaybackProgressData(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      playbackSpeed: data.playbackSpeed.present
          ? data.playbackSpeed.value
          : this.playbackSpeed,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      playCount: data.playCount.present ? data.playCount.value : this.playCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackProgressData(')
          ..write('mediaId: $mediaId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('playbackSpeed: $playbackSpeed, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('playCount: $playCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mediaId,
    positionMs,
    durationMs,
    playbackSpeed,
    updatedAtMs,
    playCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackProgressData &&
          other.mediaId == this.mediaId &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.playbackSpeed == this.playbackSpeed &&
          other.updatedAtMs == this.updatedAtMs &&
          other.playCount == this.playCount);
}

class PlaybackProgressCompanion extends UpdateCompanion<PlaybackProgressData> {
  final Value<int> mediaId;
  final Value<int> positionMs;
  final Value<int> durationMs;
  final Value<double> playbackSpeed;
  final Value<int> updatedAtMs;
  final Value<int> playCount;
  const PlaybackProgressCompanion({
    this.mediaId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.playbackSpeed = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.playCount = const Value.absent(),
  });
  PlaybackProgressCompanion.insert({
    this.mediaId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.playbackSpeed = const Value.absent(),
    required int updatedAtMs,
    this.playCount = const Value.absent(),
  }) : updatedAtMs = Value(updatedAtMs);
  static Insertable<PlaybackProgressData> custom({
    Expression<int>? mediaId,
    Expression<int>? positionMs,
    Expression<int>? durationMs,
    Expression<double>? playbackSpeed,
    Expression<int>? updatedAtMs,
    Expression<int>? playCount,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (playbackSpeed != null) 'playback_speed': playbackSpeed,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (playCount != null) 'play_count': playCount,
    });
  }

  PlaybackProgressCompanion copyWith({
    Value<int>? mediaId,
    Value<int>? positionMs,
    Value<int>? durationMs,
    Value<double>? playbackSpeed,
    Value<int>? updatedAtMs,
    Value<int>? playCount,
  }) {
    return PlaybackProgressCompanion(
      mediaId: mediaId ?? this.mediaId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      playCount: playCount ?? this.playCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (playbackSpeed.present) {
      map['playback_speed'] = Variable<double>(playbackSpeed.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (playCount.present) {
      map['play_count'] = Variable<int>(playCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackProgressCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('playbackSpeed: $playbackSpeed, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('playCount: $playCount')
          ..write(')'))
        .toString();
  }
}

class $PlaylistsTable extends Playlists
    with TableInfo<$PlaylistsTable, Playlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyForSyncMeta = const VerificationMeta(
    'isDirtyForSync',
  );
  @override
  late final GeneratedColumn<bool> isDirtyForSync = GeneratedColumn<bool>(
    'is_dirty_for_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty_for_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientId,
    name,
    description,
    createdAtMs,
    updatedAtMs,
    isDirtyForSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Playlist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('is_dirty_for_sync')) {
      context.handle(
        _isDirtyForSyncMeta,
        isDirtyForSync.isAcceptableOrUnknown(
          data['is_dirty_for_sync']!,
          _isDirtyForSyncMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Playlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playlist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      isDirtyForSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty_for_sync'],
      )!,
    );
  }

  @override
  $PlaylistsTable createAlias(String alias) {
    return $PlaylistsTable(attachedDatabase, alias);
  }
}

class Playlist extends DataClass implements Insertable<Playlist> {
  final int id;
  final String clientId;
  final String name;
  final String description;
  final int createdAtMs;
  final int updatedAtMs;
  final bool isDirtyForSync;
  const Playlist({
    required this.id,
    required this.clientId,
    required this.name,
    required this.description,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.isDirtyForSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_id'] = Variable<String>(clientId);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_dirty_for_sync'] = Variable<bool>(isDirtyForSync);
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      id: Value(id),
      clientId: Value(clientId),
      name: Value(name),
      description: Value(description),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      isDirtyForSync: Value(isDirtyForSync),
    );
  }

  factory Playlist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playlist(
      id: serializer.fromJson<int>(json['id']),
      clientId: serializer.fromJson<String>(json['clientId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isDirtyForSync: serializer.fromJson<bool>(json['isDirtyForSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientId': serializer.toJson<String>(clientId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isDirtyForSync': serializer.toJson<bool>(isDirtyForSync),
    };
  }

  Playlist copyWith({
    int? id,
    String? clientId,
    String? name,
    String? description,
    int? createdAtMs,
    int? updatedAtMs,
    bool? isDirtyForSync,
  }) => Playlist(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    name: name ?? this.name,
    description: description ?? this.description,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    isDirtyForSync: isDirtyForSync ?? this.isDirtyForSync,
  );
  Playlist copyWithCompanion(PlaylistsCompanion data) {
    return Playlist(
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      isDirtyForSync: data.isDirtyForSync.present
          ? data.isDirtyForSync.value
          : this.isDirtyForSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playlist(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDirtyForSync: $isDirtyForSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clientId,
    name,
    description,
    createdAtMs,
    updatedAtMs,
    isDirtyForSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playlist &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isDirtyForSync == this.isDirtyForSync);
}

class PlaylistsCompanion extends UpdateCompanion<Playlist> {
  final Value<int> id;
  final Value<String> clientId;
  final Value<String> name;
  final Value<String> description;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<bool> isDirtyForSync;
  const PlaylistsCompanion({
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDirtyForSync = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    this.id = const Value.absent(),
    required String clientId,
    required String name,
    this.description = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.isDirtyForSync = const Value.absent(),
  }) : clientId = Value(clientId),
       name = Value(name),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<Playlist> custom({
    Expression<int>? id,
    Expression<String>? clientId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<bool>? isDirtyForSync,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isDirtyForSync != null) 'is_dirty_for_sync': isDirtyForSync,
    });
  }

  PlaylistsCompanion copyWith({
    Value<int>? id,
    Value<String>? clientId,
    Value<String>? name,
    Value<String>? description,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<bool>? isDirtyForSync,
  }) {
    return PlaylistsCompanion(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isDirtyForSync: isDirtyForSync ?? this.isDirtyForSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isDirtyForSync.present) {
      map['is_dirty_for_sync'] = Variable<bool>(isDirtyForSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDirtyForSync: $isDirtyForSync')
          ..write(')'))
        .toString();
  }
}

class $PlaylistItemsTable extends PlaylistItems
    with TableInfo<$PlaylistItemsTable, PlaylistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addedAtMsMeta = const VerificationMeta(
    'addedAtMs',
  );
  @override
  late final GeneratedColumn<int> addedAtMs = GeneratedColumn<int>(
    'added_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playlistId,
    mediaId,
    orderIndex,
    addedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('added_at_ms')) {
      context.handle(
        _addedAtMsMeta,
        addedAtMs.isAcceptableOrUnknown(data['added_at_ms']!, _addedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      addedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at_ms'],
      )!,
    );
  }

  @override
  $PlaylistItemsTable createAlias(String alias) {
    return $PlaylistItemsTable(attachedDatabase, alias);
  }
}

class PlaylistItem extends DataClass implements Insertable<PlaylistItem> {
  final int id;
  final int playlistId;
  final int mediaId;
  final int orderIndex;
  final int addedAtMs;
  const PlaylistItem({
    required this.id,
    required this.playlistId,
    required this.mediaId,
    required this.orderIndex,
    required this.addedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<int>(playlistId);
    map['media_id'] = Variable<int>(mediaId);
    map['order_index'] = Variable<int>(orderIndex);
    map['added_at_ms'] = Variable<int>(addedAtMs);
    return map;
  }

  PlaylistItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistItemsCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      mediaId: Value(mediaId),
      orderIndex: Value(orderIndex),
      addedAtMs: Value(addedAtMs),
    );
  }

  factory PlaylistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistItem(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<int>(json['playlistId']),
      mediaId: serializer.fromJson<int>(json['mediaId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      addedAtMs: serializer.fromJson<int>(json['addedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<int>(playlistId),
      'mediaId': serializer.toJson<int>(mediaId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'addedAtMs': serializer.toJson<int>(addedAtMs),
    };
  }

  PlaylistItem copyWith({
    int? id,
    int? playlistId,
    int? mediaId,
    int? orderIndex,
    int? addedAtMs,
  }) => PlaylistItem(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    mediaId: mediaId ?? this.mediaId,
    orderIndex: orderIndex ?? this.orderIndex,
    addedAtMs: addedAtMs ?? this.addedAtMs,
  );
  PlaylistItem copyWithCompanion(PlaylistItemsCompanion data) {
    return PlaylistItem(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      addedAtMs: data.addedAtMs.present ? data.addedAtMs.value : this.addedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItem(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('mediaId: $mediaId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('addedAtMs: $addedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, playlistId, mediaId, orderIndex, addedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistItem &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.mediaId == this.mediaId &&
          other.orderIndex == this.orderIndex &&
          other.addedAtMs == this.addedAtMs);
}

class PlaylistItemsCompanion extends UpdateCompanion<PlaylistItem> {
  final Value<int> id;
  final Value<int> playlistId;
  final Value<int> mediaId;
  final Value<int> orderIndex;
  final Value<int> addedAtMs;
  const PlaylistItemsCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.addedAtMs = const Value.absent(),
  });
  PlaylistItemsCompanion.insert({
    this.id = const Value.absent(),
    required int playlistId,
    required int mediaId,
    this.orderIndex = const Value.absent(),
    required int addedAtMs,
  }) : playlistId = Value(playlistId),
       mediaId = Value(mediaId),
       addedAtMs = Value(addedAtMs);
  static Insertable<PlaylistItem> custom({
    Expression<int>? id,
    Expression<int>? playlistId,
    Expression<int>? mediaId,
    Expression<int>? orderIndex,
    Expression<int>? addedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (mediaId != null) 'media_id': mediaId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (addedAtMs != null) 'added_at_ms': addedAtMs,
    });
  }

  PlaylistItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? playlistId,
    Value<int>? mediaId,
    Value<int>? orderIndex,
    Value<int>? addedAtMs,
  }) {
    return PlaylistItemsCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      mediaId: mediaId ?? this.mediaId,
      orderIndex: orderIndex ?? this.orderIndex,
      addedAtMs: addedAtMs ?? this.addedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (addedAtMs.present) {
      map['added_at_ms'] = Variable<int>(addedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemsCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('mediaId: $mediaId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('addedAtMs: $addedAtMs')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_files (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMsMeta = const VerificationMeta(
    'addedAtMs',
  );
  @override
  late final GeneratedColumn<int> addedAtMs = GeneratedColumn<int>(
    'added_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mediaId, addedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('added_at_ms')) {
      context.handle(
        _addedAtMsMeta,
        addedAtMs.isAcceptableOrUnknown(data['added_at_ms']!, _addedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      addedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at_ms'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final int mediaId;
  final int addedAtMs;
  const Favorite({required this.mediaId, required this.addedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<int>(mediaId);
    map['added_at_ms'] = Variable<int>(addedAtMs);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      mediaId: Value(mediaId),
      addedAtMs: Value(addedAtMs),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      mediaId: serializer.fromJson<int>(json['mediaId']),
      addedAtMs: serializer.fromJson<int>(json['addedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<int>(mediaId),
      'addedAtMs': serializer.toJson<int>(addedAtMs),
    };
  }

  Favorite copyWith({int? mediaId, int? addedAtMs}) => Favorite(
    mediaId: mediaId ?? this.mediaId,
    addedAtMs: addedAtMs ?? this.addedAtMs,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      addedAtMs: data.addedAtMs.present ? data.addedAtMs.value : this.addedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('mediaId: $mediaId, ')
          ..write('addedAtMs: $addedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mediaId, addedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.mediaId == this.mediaId &&
          other.addedAtMs == this.addedAtMs);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<int> mediaId;
  final Value<int> addedAtMs;
  const FavoritesCompanion({
    this.mediaId = const Value.absent(),
    this.addedAtMs = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.mediaId = const Value.absent(),
    required int addedAtMs,
  }) : addedAtMs = Value(addedAtMs);
  static Insertable<Favorite> custom({
    Expression<int>? mediaId,
    Expression<int>? addedAtMs,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (addedAtMs != null) 'added_at_ms': addedAtMs,
    });
  }

  FavoritesCompanion copyWith({Value<int>? mediaId, Value<int>? addedAtMs}) {
    return FavoritesCompanion(
      mediaId: mediaId ?? this.mediaId,
      addedAtMs: addedAtMs ?? this.addedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (addedAtMs.present) {
      map['added_at_ms'] = Variable<int>(addedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('addedAtMs: $addedAtMs')
          ..write(')'))
        .toString();
  }
}

class $HiddenFoldersTable extends HiddenFolders
    with TableInfo<$HiddenFoldersTable, HiddenFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HiddenFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _folderPathMeta = const VerificationMeta(
    'folderPath',
  );
  @override
  late final GeneratedColumn<String> folderPath = GeneratedColumn<String>(
    'folder_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('hidden'),
  );
  static const VerificationMeta _isPrivateVaultMeta = const VerificationMeta(
    'isPrivateVault',
  );
  @override
  late final GeneratedColumn<bool> isPrivateVault = GeneratedColumn<bool>(
    'is_private_vault',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private_vault" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    folderPath,
    reason,
    isPrivateVault,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hidden_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<HiddenFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('folder_path')) {
      context.handle(
        _folderPathMeta,
        folderPath.isAcceptableOrUnknown(data['folder_path']!, _folderPathMeta),
      );
    } else if (isInserting) {
      context.missing(_folderPathMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('is_private_vault')) {
      context.handle(
        _isPrivateVaultMeta,
        isPrivateVault.isAcceptableOrUnknown(
          data['is_private_vault']!,
          _isPrivateVaultMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {folderPath};
  @override
  HiddenFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HiddenFolder(
      folderPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_path'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      isPrivateVault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private_vault'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $HiddenFoldersTable createAlias(String alias) {
    return $HiddenFoldersTable(attachedDatabase, alias);
  }
}

class HiddenFolder extends DataClass implements Insertable<HiddenFolder> {
  final String folderPath;
  final String reason;
  final bool isPrivateVault;
  final int createdAtMs;
  const HiddenFolder({
    required this.folderPath,
    required this.reason,
    required this.isPrivateVault,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['folder_path'] = Variable<String>(folderPath);
    map['reason'] = Variable<String>(reason);
    map['is_private_vault'] = Variable<bool>(isPrivateVault);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  HiddenFoldersCompanion toCompanion(bool nullToAbsent) {
    return HiddenFoldersCompanion(
      folderPath: Value(folderPath),
      reason: Value(reason),
      isPrivateVault: Value(isPrivateVault),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory HiddenFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HiddenFolder(
      folderPath: serializer.fromJson<String>(json['folderPath']),
      reason: serializer.fromJson<String>(json['reason']),
      isPrivateVault: serializer.fromJson<bool>(json['isPrivateVault']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'folderPath': serializer.toJson<String>(folderPath),
      'reason': serializer.toJson<String>(reason),
      'isPrivateVault': serializer.toJson<bool>(isPrivateVault),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  HiddenFolder copyWith({
    String? folderPath,
    String? reason,
    bool? isPrivateVault,
    int? createdAtMs,
  }) => HiddenFolder(
    folderPath: folderPath ?? this.folderPath,
    reason: reason ?? this.reason,
    isPrivateVault: isPrivateVault ?? this.isPrivateVault,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  HiddenFolder copyWithCompanion(HiddenFoldersCompanion data) {
    return HiddenFolder(
      folderPath: data.folderPath.present
          ? data.folderPath.value
          : this.folderPath,
      reason: data.reason.present ? data.reason.value : this.reason,
      isPrivateVault: data.isPrivateVault.present
          ? data.isPrivateVault.value
          : this.isPrivateVault,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HiddenFolder(')
          ..write('folderPath: $folderPath, ')
          ..write('reason: $reason, ')
          ..write('isPrivateVault: $isPrivateVault, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(folderPath, reason, isPrivateVault, createdAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HiddenFolder &&
          other.folderPath == this.folderPath &&
          other.reason == this.reason &&
          other.isPrivateVault == this.isPrivateVault &&
          other.createdAtMs == this.createdAtMs);
}

class HiddenFoldersCompanion extends UpdateCompanion<HiddenFolder> {
  final Value<String> folderPath;
  final Value<String> reason;
  final Value<bool> isPrivateVault;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const HiddenFoldersCompanion({
    this.folderPath = const Value.absent(),
    this.reason = const Value.absent(),
    this.isPrivateVault = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HiddenFoldersCompanion.insert({
    required String folderPath,
    this.reason = const Value.absent(),
    this.isPrivateVault = const Value.absent(),
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : folderPath = Value(folderPath),
       createdAtMs = Value(createdAtMs);
  static Insertable<HiddenFolder> custom({
    Expression<String>? folderPath,
    Expression<String>? reason,
    Expression<bool>? isPrivateVault,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (folderPath != null) 'folder_path': folderPath,
      if (reason != null) 'reason': reason,
      if (isPrivateVault != null) 'is_private_vault': isPrivateVault,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HiddenFoldersCompanion copyWith({
    Value<String>? folderPath,
    Value<String>? reason,
    Value<bool>? isPrivateVault,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return HiddenFoldersCompanion(
      folderPath: folderPath ?? this.folderPath,
      reason: reason ?? this.reason,
      isPrivateVault: isPrivateVault ?? this.isPrivateVault,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (folderPath.present) {
      map['folder_path'] = Variable<String>(folderPath.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (isPrivateVault.present) {
      map['is_private_vault'] = Variable<bool>(isPrivateVault.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HiddenFoldersCompanion(')
          ..write('folderPath: $folderPath, ')
          ..write('reason: $reason, ')
          ..write('isPrivateVault: $isPrivateVault, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EqualizerPresetsTable extends EqualizerPresets
    with TableInfo<$EqualizerPresetsTable, EqualizerPreset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EqualizerPresetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bandsJsonMeta = const VerificationMeta(
    'bandsJson',
  );
  @override
  late final GeneratedColumn<String> bandsJson = GeneratedColumn<String>(
    'bands_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preampDbMeta = const VerificationMeta(
    'preampDb',
  );
  @override
  late final GeneratedColumn<double> preampDb = GeneratedColumn<double>(
    'preamp_db',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bandsJson,
    preampDb,
    isBuiltIn,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equalizer_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<EqualizerPreset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bands_json')) {
      context.handle(
        _bandsJsonMeta,
        bandsJson.isAcceptableOrUnknown(data['bands_json']!, _bandsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_bandsJsonMeta);
    }
    if (data.containsKey('preamp_db')) {
      context.handle(
        _preampDbMeta,
        preampDb.isAcceptableOrUnknown(data['preamp_db']!, _preampDbMeta),
      );
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EqualizerPreset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EqualizerPreset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bandsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bands_json'],
      )!,
      preampDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}preamp_db'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $EqualizerPresetsTable createAlias(String alias) {
    return $EqualizerPresetsTable(attachedDatabase, alias);
  }
}

class EqualizerPreset extends DataClass implements Insertable<EqualizerPreset> {
  final int id;
  final String name;
  final String bandsJson;
  final double preampDb;
  final bool isBuiltIn;
  final int updatedAtMs;
  const EqualizerPreset({
    required this.id,
    required this.name,
    required this.bandsJson,
    required this.preampDb,
    required this.isBuiltIn,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['bands_json'] = Variable<String>(bandsJson);
    map['preamp_db'] = Variable<double>(preampDb);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  EqualizerPresetsCompanion toCompanion(bool nullToAbsent) {
    return EqualizerPresetsCompanion(
      id: Value(id),
      name: Value(name),
      bandsJson: Value(bandsJson),
      preampDb: Value(preampDb),
      isBuiltIn: Value(isBuiltIn),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory EqualizerPreset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EqualizerPreset(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bandsJson: serializer.fromJson<String>(json['bandsJson']),
      preampDb: serializer.fromJson<double>(json['preampDb']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bandsJson': serializer.toJson<String>(bandsJson),
      'preampDb': serializer.toJson<double>(preampDb),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  EqualizerPreset copyWith({
    int? id,
    String? name,
    String? bandsJson,
    double? preampDb,
    bool? isBuiltIn,
    int? updatedAtMs,
  }) => EqualizerPreset(
    id: id ?? this.id,
    name: name ?? this.name,
    bandsJson: bandsJson ?? this.bandsJson,
    preampDb: preampDb ?? this.preampDb,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  EqualizerPreset copyWithCompanion(EqualizerPresetsCompanion data) {
    return EqualizerPreset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bandsJson: data.bandsJson.present ? data.bandsJson.value : this.bandsJson,
      preampDb: data.preampDb.present ? data.preampDb.value : this.preampDb,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerPreset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bandsJson: $bandsJson, ')
          ..write('preampDb: $preampDb, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, bandsJson, preampDb, isBuiltIn, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EqualizerPreset &&
          other.id == this.id &&
          other.name == this.name &&
          other.bandsJson == this.bandsJson &&
          other.preampDb == this.preampDb &&
          other.isBuiltIn == this.isBuiltIn &&
          other.updatedAtMs == this.updatedAtMs);
}

class EqualizerPresetsCompanion extends UpdateCompanion<EqualizerPreset> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> bandsJson;
  final Value<double> preampDb;
  final Value<bool> isBuiltIn;
  final Value<int> updatedAtMs;
  const EqualizerPresetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bandsJson = const Value.absent(),
    this.preampDb = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
  });
  EqualizerPresetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String bandsJson,
    this.preampDb = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    required int updatedAtMs,
  }) : name = Value(name),
       bandsJson = Value(bandsJson),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<EqualizerPreset> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bandsJson,
    Expression<double>? preampDb,
    Expression<bool>? isBuiltIn,
    Expression<int>? updatedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bandsJson != null) 'bands_json': bandsJson,
      if (preampDb != null) 'preamp_db': preampDb,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
    });
  }

  EqualizerPresetsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? bandsJson,
    Value<double>? preampDb,
    Value<bool>? isBuiltIn,
    Value<int>? updatedAtMs,
  }) {
    return EqualizerPresetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bandsJson: bandsJson ?? this.bandsJson,
      preampDb: preampDb ?? this.preampDb,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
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
    if (bandsJson.present) {
      map['bands_json'] = Variable<String>(bandsJson.value);
    }
    if (preampDb.present) {
      map['preamp_db'] = Variable<double>(preampDb.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EqualizerPresetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bandsJson: $bandsJson, ')
          ..write('preampDb: $preampDb, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }
}

class $VideoSettingsTable extends VideoSettings
    with TableInfo<$VideoSettingsTable, VideoSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideoSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  @override
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [scopeKey, payloadJson, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'video_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<VideoSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scopeKey};
  @override
  VideoSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VideoSetting(
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $VideoSettingsTable createAlias(String alias) {
    return $VideoSettingsTable(attachedDatabase, alias);
  }
}

class VideoSetting extends DataClass implements Insertable<VideoSetting> {
  final String scopeKey;
  final String payloadJson;
  final int updatedAtMs;
  const VideoSetting({
    required this.scopeKey,
    required this.payloadJson,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope_key'] = Variable<String>(scopeKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  VideoSettingsCompanion toCompanion(bool nullToAbsent) {
    return VideoSettingsCompanion(
      scopeKey: Value(scopeKey),
      payloadJson: Value(payloadJson),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory VideoSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VideoSetting(
      scopeKey: serializer.fromJson<String>(json['scopeKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scopeKey': serializer.toJson<String>(scopeKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  VideoSetting copyWith({
    String? scopeKey,
    String? payloadJson,
    int? updatedAtMs,
  }) => VideoSetting(
    scopeKey: scopeKey ?? this.scopeKey,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  VideoSetting copyWithCompanion(VideoSettingsCompanion data) {
    return VideoSetting(
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VideoSetting(')
          ..write('scopeKey: $scopeKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scopeKey, payloadJson, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoSetting &&
          other.scopeKey == this.scopeKey &&
          other.payloadJson == this.payloadJson &&
          other.updatedAtMs == this.updatedAtMs);
}

class VideoSettingsCompanion extends UpdateCompanion<VideoSetting> {
  final Value<String> scopeKey;
  final Value<String> payloadJson;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const VideoSettingsCompanion({
    this.scopeKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideoSettingsCompanion.insert({
    required String scopeKey,
    required String payloadJson,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : scopeKey = Value(scopeKey),
       payloadJson = Value(payloadJson),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<VideoSetting> custom({
    Expression<String>? scopeKey,
    Expression<String>? payloadJson,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scopeKey != null) 'scope_key': scopeKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideoSettingsCompanion copyWith({
    Value<String>? scopeKey,
    Value<String>? payloadJson,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return VideoSettingsCompanion(
      scopeKey: scopeKey ?? this.scopeKey,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideoSettingsCompanion(')
          ..write('scopeKey: $scopeKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioSettingsTable extends AudioSettings
    with TableInfo<$AudioSettingsTable, AudioSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scopeKeyMeta = const VerificationMeta(
    'scopeKey',
  );
  @override
  late final GeneratedColumn<String> scopeKey = GeneratedColumn<String>(
    'scope_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [scopeKey, payloadJson, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scope_key')) {
      context.handle(
        _scopeKeyMeta,
        scopeKey.isAcceptableOrUnknown(data['scope_key']!, _scopeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scopeKey};
  @override
  AudioSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioSetting(
      scopeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $AudioSettingsTable createAlias(String alias) {
    return $AudioSettingsTable(attachedDatabase, alias);
  }
}

class AudioSetting extends DataClass implements Insertable<AudioSetting> {
  final String scopeKey;
  final String payloadJson;
  final int updatedAtMs;
  const AudioSetting({
    required this.scopeKey,
    required this.payloadJson,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scope_key'] = Variable<String>(scopeKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  AudioSettingsCompanion toCompanion(bool nullToAbsent) {
    return AudioSettingsCompanion(
      scopeKey: Value(scopeKey),
      payloadJson: Value(payloadJson),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory AudioSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioSetting(
      scopeKey: serializer.fromJson<String>(json['scopeKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scopeKey': serializer.toJson<String>(scopeKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  AudioSetting copyWith({
    String? scopeKey,
    String? payloadJson,
    int? updatedAtMs,
  }) => AudioSetting(
    scopeKey: scopeKey ?? this.scopeKey,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  AudioSetting copyWithCompanion(AudioSettingsCompanion data) {
    return AudioSetting(
      scopeKey: data.scopeKey.present ? data.scopeKey.value : this.scopeKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioSetting(')
          ..write('scopeKey: $scopeKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scopeKey, payloadJson, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioSetting &&
          other.scopeKey == this.scopeKey &&
          other.payloadJson == this.payloadJson &&
          other.updatedAtMs == this.updatedAtMs);
}

class AudioSettingsCompanion extends UpdateCompanion<AudioSetting> {
  final Value<String> scopeKey;
  final Value<String> payloadJson;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const AudioSettingsCompanion({
    this.scopeKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioSettingsCompanion.insert({
    required String scopeKey,
    required String payloadJson,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : scopeKey = Value(scopeKey),
       payloadJson = Value(payloadJson),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<AudioSetting> custom({
    Expression<String>? scopeKey,
    Expression<String>? payloadJson,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scopeKey != null) 'scope_key': scopeKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioSettingsCompanion copyWith({
    Value<String>? scopeKey,
    Value<String>? payloadJson,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return AudioSettingsCompanion(
      scopeKey: scopeKey ?? this.scopeKey,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scopeKey.present) {
      map['scope_key'] = Variable<String>(scopeKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioSettingsCompanion(')
          ..write('scopeKey: $scopeKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScanHistoryTable extends ScanHistory
    with TableInfo<$ScanHistoryTable, ScanHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScanHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMsMeta = const VerificationMeta(
    'finishedAtMs',
  );
  @override
  late final GeneratedColumn<int> finishedAtMs = GeneratedColumn<int>(
    'finished_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videosFoundMeta = const VerificationMeta(
    'videosFound',
  );
  @override
  late final GeneratedColumn<int> videosFound = GeneratedColumn<int>(
    'videos_found',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _audioFoundMeta = const VerificationMeta(
    'audioFound',
  );
  @override
  late final GeneratedColumn<int> audioFound = GeneratedColumn<int>(
    'audio_found',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isPartialAccessMeta = const VerificationMeta(
    'isPartialAccess',
  );
  @override
  late final GeneratedColumn<bool> isPartialAccess = GeneratedColumn<bool>(
    'is_partial_access',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_partial_access" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _inaccessibleJsonMeta = const VerificationMeta(
    'inaccessibleJson',
  );
  @override
  late final GeneratedColumn<String> inaccessibleJson = GeneratedColumn<String>(
    'inaccessible_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAtMs,
    finishedAtMs,
    videosFound,
    audioFound,
    isPartialAccess,
    inaccessibleJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scan_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScanHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('finished_at_ms')) {
      context.handle(
        _finishedAtMsMeta,
        finishedAtMs.isAcceptableOrUnknown(
          data['finished_at_ms']!,
          _finishedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMsMeta);
    }
    if (data.containsKey('videos_found')) {
      context.handle(
        _videosFoundMeta,
        videosFound.isAcceptableOrUnknown(
          data['videos_found']!,
          _videosFoundMeta,
        ),
      );
    }
    if (data.containsKey('audio_found')) {
      context.handle(
        _audioFoundMeta,
        audioFound.isAcceptableOrUnknown(data['audio_found']!, _audioFoundMeta),
      );
    }
    if (data.containsKey('is_partial_access')) {
      context.handle(
        _isPartialAccessMeta,
        isPartialAccess.isAcceptableOrUnknown(
          data['is_partial_access']!,
          _isPartialAccessMeta,
        ),
      );
    }
    if (data.containsKey('inaccessible_json')) {
      context.handle(
        _inaccessibleJsonMeta,
        inaccessibleJson.isAcceptableOrUnknown(
          data['inaccessible_json']!,
          _inaccessibleJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScanHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScanHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      finishedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at_ms'],
      )!,
      videosFound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}videos_found'],
      )!,
      audioFound: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_found'],
      )!,
      isPartialAccess: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_partial_access'],
      )!,
      inaccessibleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inaccessible_json'],
      )!,
    );
  }

  @override
  $ScanHistoryTable createAlias(String alias) {
    return $ScanHistoryTable(attachedDatabase, alias);
  }
}

class ScanHistoryData extends DataClass implements Insertable<ScanHistoryData> {
  final int id;
  final int startedAtMs;
  final int finishedAtMs;
  final int videosFound;
  final int audioFound;
  final bool isPartialAccess;
  final String inaccessibleJson;
  const ScanHistoryData({
    required this.id,
    required this.startedAtMs,
    required this.finishedAtMs,
    required this.videosFound,
    required this.audioFound,
    required this.isPartialAccess,
    required this.inaccessibleJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    map['finished_at_ms'] = Variable<int>(finishedAtMs);
    map['videos_found'] = Variable<int>(videosFound);
    map['audio_found'] = Variable<int>(audioFound);
    map['is_partial_access'] = Variable<bool>(isPartialAccess);
    map['inaccessible_json'] = Variable<String>(inaccessibleJson);
    return map;
  }

  ScanHistoryCompanion toCompanion(bool nullToAbsent) {
    return ScanHistoryCompanion(
      id: Value(id),
      startedAtMs: Value(startedAtMs),
      finishedAtMs: Value(finishedAtMs),
      videosFound: Value(videosFound),
      audioFound: Value(audioFound),
      isPartialAccess: Value(isPartialAccess),
      inaccessibleJson: Value(inaccessibleJson),
    );
  }

  factory ScanHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScanHistoryData(
      id: serializer.fromJson<int>(json['id']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      finishedAtMs: serializer.fromJson<int>(json['finishedAtMs']),
      videosFound: serializer.fromJson<int>(json['videosFound']),
      audioFound: serializer.fromJson<int>(json['audioFound']),
      isPartialAccess: serializer.fromJson<bool>(json['isPartialAccess']),
      inaccessibleJson: serializer.fromJson<String>(json['inaccessibleJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'finishedAtMs': serializer.toJson<int>(finishedAtMs),
      'videosFound': serializer.toJson<int>(videosFound),
      'audioFound': serializer.toJson<int>(audioFound),
      'isPartialAccess': serializer.toJson<bool>(isPartialAccess),
      'inaccessibleJson': serializer.toJson<String>(inaccessibleJson),
    };
  }

  ScanHistoryData copyWith({
    int? id,
    int? startedAtMs,
    int? finishedAtMs,
    int? videosFound,
    int? audioFound,
    bool? isPartialAccess,
    String? inaccessibleJson,
  }) => ScanHistoryData(
    id: id ?? this.id,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    finishedAtMs: finishedAtMs ?? this.finishedAtMs,
    videosFound: videosFound ?? this.videosFound,
    audioFound: audioFound ?? this.audioFound,
    isPartialAccess: isPartialAccess ?? this.isPartialAccess,
    inaccessibleJson: inaccessibleJson ?? this.inaccessibleJson,
  );
  ScanHistoryData copyWithCompanion(ScanHistoryCompanion data) {
    return ScanHistoryData(
      id: data.id.present ? data.id.value : this.id,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      finishedAtMs: data.finishedAtMs.present
          ? data.finishedAtMs.value
          : this.finishedAtMs,
      videosFound: data.videosFound.present
          ? data.videosFound.value
          : this.videosFound,
      audioFound: data.audioFound.present
          ? data.audioFound.value
          : this.audioFound,
      isPartialAccess: data.isPartialAccess.present
          ? data.isPartialAccess.value
          : this.isPartialAccess,
      inaccessibleJson: data.inaccessibleJson.present
          ? data.inaccessibleJson.value
          : this.inaccessibleJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryData(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('videosFound: $videosFound, ')
          ..write('audioFound: $audioFound, ')
          ..write('isPartialAccess: $isPartialAccess, ')
          ..write('inaccessibleJson: $inaccessibleJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAtMs,
    finishedAtMs,
    videosFound,
    audioFound,
    isPartialAccess,
    inaccessibleJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScanHistoryData &&
          other.id == this.id &&
          other.startedAtMs == this.startedAtMs &&
          other.finishedAtMs == this.finishedAtMs &&
          other.videosFound == this.videosFound &&
          other.audioFound == this.audioFound &&
          other.isPartialAccess == this.isPartialAccess &&
          other.inaccessibleJson == this.inaccessibleJson);
}

class ScanHistoryCompanion extends UpdateCompanion<ScanHistoryData> {
  final Value<int> id;
  final Value<int> startedAtMs;
  final Value<int> finishedAtMs;
  final Value<int> videosFound;
  final Value<int> audioFound;
  final Value<bool> isPartialAccess;
  final Value<String> inaccessibleJson;
  const ScanHistoryCompanion({
    this.id = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.finishedAtMs = const Value.absent(),
    this.videosFound = const Value.absent(),
    this.audioFound = const Value.absent(),
    this.isPartialAccess = const Value.absent(),
    this.inaccessibleJson = const Value.absent(),
  });
  ScanHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int startedAtMs,
    required int finishedAtMs,
    this.videosFound = const Value.absent(),
    this.audioFound = const Value.absent(),
    this.isPartialAccess = const Value.absent(),
    this.inaccessibleJson = const Value.absent(),
  }) : startedAtMs = Value(startedAtMs),
       finishedAtMs = Value(finishedAtMs);
  static Insertable<ScanHistoryData> custom({
    Expression<int>? id,
    Expression<int>? startedAtMs,
    Expression<int>? finishedAtMs,
    Expression<int>? videosFound,
    Expression<int>? audioFound,
    Expression<bool>? isPartialAccess,
    Expression<String>? inaccessibleJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (finishedAtMs != null) 'finished_at_ms': finishedAtMs,
      if (videosFound != null) 'videos_found': videosFound,
      if (audioFound != null) 'audio_found': audioFound,
      if (isPartialAccess != null) 'is_partial_access': isPartialAccess,
      if (inaccessibleJson != null) 'inaccessible_json': inaccessibleJson,
    });
  }

  ScanHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? startedAtMs,
    Value<int>? finishedAtMs,
    Value<int>? videosFound,
    Value<int>? audioFound,
    Value<bool>? isPartialAccess,
    Value<String>? inaccessibleJson,
  }) {
    return ScanHistoryCompanion(
      id: id ?? this.id,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      finishedAtMs: finishedAtMs ?? this.finishedAtMs,
      videosFound: videosFound ?? this.videosFound,
      audioFound: audioFound ?? this.audioFound,
      isPartialAccess: isPartialAccess ?? this.isPartialAccess,
      inaccessibleJson: inaccessibleJson ?? this.inaccessibleJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (finishedAtMs.present) {
      map['finished_at_ms'] = Variable<int>(finishedAtMs.value);
    }
    if (videosFound.present) {
      map['videos_found'] = Variable<int>(videosFound.value);
    }
    if (audioFound.present) {
      map['audio_found'] = Variable<int>(audioFound.value);
    }
    if (isPartialAccess.present) {
      map['is_partial_access'] = Variable<bool>(isPartialAccess.value);
    }
    if (inaccessibleJson.present) {
      map['inaccessible_json'] = Variable<String>(inaccessibleJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryCompanion(')
          ..write('id: $id, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('videosFound: $videosFound, ')
          ..write('audioFound: $audioFound, ')
          ..write('isPartialAccess: $isPartialAccess, ')
          ..write('inaccessibleJson: $inaccessibleJson')
          ..write(')'))
        .toString();
  }
}

class $DeletedItemsTable extends DeletedItems
    with TableInfo<$DeletedItemsTable, DeletedItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeletedItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalUriMeta = const VerificationMeta(
    'originalUri',
  );
  @override
  late final GeneratedColumn<String> originalUri = GeneratedColumn<String>(
    'original_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalContentUriMeta =
      const VerificationMeta('originalContentUri');
  @override
  late final GeneratedColumn<String> originalContentUri =
      GeneratedColumn<String>(
        'original_content_uri',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trashPathMeta = const VerificationMeta(
    'trashPath',
  );
  @override
  late final GeneratedColumn<String> trashPath = GeneratedColumn<String>(
    'trash_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _folderPathMeta = const VerificationMeta(
    'folderPath',
  );
  @override
  late final GeneratedColumn<String> folderPath = GeneratedColumn<String>(
    'folder_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderNameMeta = const VerificationMeta(
    'folderName',
  );
  @override
  late final GeneratedColumn<String> folderName = GeneratedColumn<String>(
    'folder_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    externalId,
    originalUri,
    originalContentUri,
    trashPath,
    mediaType,
    fileName,
    title,
    format,
    mimeType,
    folderPath,
    folderName,
    fileSize,
    durationMs,
    width,
    height,
    deletedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeletedItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_externalIdMeta);
    }
    if (data.containsKey('original_uri')) {
      context.handle(
        _originalUriMeta,
        originalUri.isAcceptableOrUnknown(
          data['original_uri']!,
          _originalUriMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalUriMeta);
    }
    if (data.containsKey('original_content_uri')) {
      context.handle(
        _originalContentUriMeta,
        originalContentUri.isAcceptableOrUnknown(
          data['original_content_uri']!,
          _originalContentUriMeta,
        ),
      );
    }
    if (data.containsKey('trash_path')) {
      context.handle(
        _trashPathMeta,
        trashPath.isAcceptableOrUnknown(data['trash_path']!, _trashPathMeta),
      );
    } else if (isInserting) {
      context.missing(_trashPathMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('folder_path')) {
      context.handle(
        _folderPathMeta,
        folderPath.isAcceptableOrUnknown(data['folder_path']!, _folderPathMeta),
      );
    } else if (isInserting) {
      context.missing(_folderPathMeta);
    }
    if (data.containsKey('folder_name')) {
      context.handle(
        _folderNameMeta,
        folderName.isAcceptableOrUnknown(data['folder_name']!, _folderNameMeta),
      );
    } else if (isInserting) {
      context.missing(_folderNameMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeletedItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      )!,
      originalUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_uri'],
      )!,
      originalContentUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_content_uri'],
      ),
      trashPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trash_path'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      folderPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_path'],
      )!,
      folderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_name'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      )!,
    );
  }

  @override
  $DeletedItemsTable createAlias(String alias) {
    return $DeletedItemsTable(attachedDatabase, alias);
  }
}

class DeletedItem extends DataClass implements Insertable<DeletedItem> {
  final int id;
  final String externalId;
  final String originalUri;
  final String? originalContentUri;
  final String trashPath;
  final String mediaType;
  final String fileName;
  final String title;
  final String format;
  final String mimeType;
  final String folderPath;
  final String folderName;
  final int fileSize;
  final int durationMs;
  final int width;
  final int height;
  final int deletedAtMs;
  const DeletedItem({
    required this.id,
    required this.externalId,
    required this.originalUri,
    this.originalContentUri,
    required this.trashPath,
    required this.mediaType,
    required this.fileName,
    required this.title,
    required this.format,
    required this.mimeType,
    required this.folderPath,
    required this.folderName,
    required this.fileSize,
    required this.durationMs,
    required this.width,
    required this.height,
    required this.deletedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['external_id'] = Variable<String>(externalId);
    map['original_uri'] = Variable<String>(originalUri);
    if (!nullToAbsent || originalContentUri != null) {
      map['original_content_uri'] = Variable<String>(originalContentUri);
    }
    map['trash_path'] = Variable<String>(trashPath);
    map['media_type'] = Variable<String>(mediaType);
    map['file_name'] = Variable<String>(fileName);
    map['title'] = Variable<String>(title);
    map['format'] = Variable<String>(format);
    map['mime_type'] = Variable<String>(mimeType);
    map['folder_path'] = Variable<String>(folderPath);
    map['folder_name'] = Variable<String>(folderName);
    map['file_size'] = Variable<int>(fileSize);
    map['duration_ms'] = Variable<int>(durationMs);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    return map;
  }

  DeletedItemsCompanion toCompanion(bool nullToAbsent) {
    return DeletedItemsCompanion(
      id: Value(id),
      externalId: Value(externalId),
      originalUri: Value(originalUri),
      originalContentUri: originalContentUri == null && nullToAbsent
          ? const Value.absent()
          : Value(originalContentUri),
      trashPath: Value(trashPath),
      mediaType: Value(mediaType),
      fileName: Value(fileName),
      title: Value(title),
      format: Value(format),
      mimeType: Value(mimeType),
      folderPath: Value(folderPath),
      folderName: Value(folderName),
      fileSize: Value(fileSize),
      durationMs: Value(durationMs),
      width: Value(width),
      height: Value(height),
      deletedAtMs: Value(deletedAtMs),
    );
  }

  factory DeletedItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedItem(
      id: serializer.fromJson<int>(json['id']),
      externalId: serializer.fromJson<String>(json['externalId']),
      originalUri: serializer.fromJson<String>(json['originalUri']),
      originalContentUri: serializer.fromJson<String?>(
        json['originalContentUri'],
      ),
      trashPath: serializer.fromJson<String>(json['trashPath']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      fileName: serializer.fromJson<String>(json['fileName']),
      title: serializer.fromJson<String>(json['title']),
      format: serializer.fromJson<String>(json['format']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      folderPath: serializer.fromJson<String>(json['folderPath']),
      folderName: serializer.fromJson<String>(json['folderName']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      deletedAtMs: serializer.fromJson<int>(json['deletedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'externalId': serializer.toJson<String>(externalId),
      'originalUri': serializer.toJson<String>(originalUri),
      'originalContentUri': serializer.toJson<String?>(originalContentUri),
      'trashPath': serializer.toJson<String>(trashPath),
      'mediaType': serializer.toJson<String>(mediaType),
      'fileName': serializer.toJson<String>(fileName),
      'title': serializer.toJson<String>(title),
      'format': serializer.toJson<String>(format),
      'mimeType': serializer.toJson<String>(mimeType),
      'folderPath': serializer.toJson<String>(folderPath),
      'folderName': serializer.toJson<String>(folderName),
      'fileSize': serializer.toJson<int>(fileSize),
      'durationMs': serializer.toJson<int>(durationMs),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'deletedAtMs': serializer.toJson<int>(deletedAtMs),
    };
  }

  DeletedItem copyWith({
    int? id,
    String? externalId,
    String? originalUri,
    Value<String?> originalContentUri = const Value.absent(),
    String? trashPath,
    String? mediaType,
    String? fileName,
    String? title,
    String? format,
    String? mimeType,
    String? folderPath,
    String? folderName,
    int? fileSize,
    int? durationMs,
    int? width,
    int? height,
    int? deletedAtMs,
  }) => DeletedItem(
    id: id ?? this.id,
    externalId: externalId ?? this.externalId,
    originalUri: originalUri ?? this.originalUri,
    originalContentUri: originalContentUri.present
        ? originalContentUri.value
        : this.originalContentUri,
    trashPath: trashPath ?? this.trashPath,
    mediaType: mediaType ?? this.mediaType,
    fileName: fileName ?? this.fileName,
    title: title ?? this.title,
    format: format ?? this.format,
    mimeType: mimeType ?? this.mimeType,
    folderPath: folderPath ?? this.folderPath,
    folderName: folderName ?? this.folderName,
    fileSize: fileSize ?? this.fileSize,
    durationMs: durationMs ?? this.durationMs,
    width: width ?? this.width,
    height: height ?? this.height,
    deletedAtMs: deletedAtMs ?? this.deletedAtMs,
  );
  DeletedItem copyWithCompanion(DeletedItemsCompanion data) {
    return DeletedItem(
      id: data.id.present ? data.id.value : this.id,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      originalUri: data.originalUri.present
          ? data.originalUri.value
          : this.originalUri,
      originalContentUri: data.originalContentUri.present
          ? data.originalContentUri.value
          : this.originalContentUri,
      trashPath: data.trashPath.present ? data.trashPath.value : this.trashPath,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      title: data.title.present ? data.title.value : this.title,
      format: data.format.present ? data.format.value : this.format,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      folderPath: data.folderPath.present
          ? data.folderPath.value
          : this.folderPath,
      folderName: data.folderName.present
          ? data.folderName.value
          : this.folderName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeletedItem(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('originalUri: $originalUri, ')
          ..write('originalContentUri: $originalContentUri, ')
          ..write('trashPath: $trashPath, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileName: $fileName, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('mimeType: $mimeType, ')
          ..write('folderPath: $folderPath, ')
          ..write('folderName: $folderName, ')
          ..write('fileSize: $fileSize, ')
          ..write('durationMs: $durationMs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('deletedAtMs: $deletedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    externalId,
    originalUri,
    originalContentUri,
    trashPath,
    mediaType,
    fileName,
    title,
    format,
    mimeType,
    folderPath,
    folderName,
    fileSize,
    durationMs,
    width,
    height,
    deletedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedItem &&
          other.id == this.id &&
          other.externalId == this.externalId &&
          other.originalUri == this.originalUri &&
          other.originalContentUri == this.originalContentUri &&
          other.trashPath == this.trashPath &&
          other.mediaType == this.mediaType &&
          other.fileName == this.fileName &&
          other.title == this.title &&
          other.format == this.format &&
          other.mimeType == this.mimeType &&
          other.folderPath == this.folderPath &&
          other.folderName == this.folderName &&
          other.fileSize == this.fileSize &&
          other.durationMs == this.durationMs &&
          other.width == this.width &&
          other.height == this.height &&
          other.deletedAtMs == this.deletedAtMs);
}

class DeletedItemsCompanion extends UpdateCompanion<DeletedItem> {
  final Value<int> id;
  final Value<String> externalId;
  final Value<String> originalUri;
  final Value<String?> originalContentUri;
  final Value<String> trashPath;
  final Value<String> mediaType;
  final Value<String> fileName;
  final Value<String> title;
  final Value<String> format;
  final Value<String> mimeType;
  final Value<String> folderPath;
  final Value<String> folderName;
  final Value<int> fileSize;
  final Value<int> durationMs;
  final Value<int> width;
  final Value<int> height;
  final Value<int> deletedAtMs;
  const DeletedItemsCompanion({
    this.id = const Value.absent(),
    this.externalId = const Value.absent(),
    this.originalUri = const Value.absent(),
    this.originalContentUri = const Value.absent(),
    this.trashPath = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fileName = const Value.absent(),
    this.title = const Value.absent(),
    this.format = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.folderPath = const Value.absent(),
    this.folderName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
  });
  DeletedItemsCompanion.insert({
    this.id = const Value.absent(),
    required String externalId,
    required String originalUri,
    this.originalContentUri = const Value.absent(),
    required String trashPath,
    required String mediaType,
    required String fileName,
    required String title,
    required String format,
    this.mimeType = const Value.absent(),
    required String folderPath,
    required String folderName,
    this.fileSize = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    required int deletedAtMs,
  }) : externalId = Value(externalId),
       originalUri = Value(originalUri),
       trashPath = Value(trashPath),
       mediaType = Value(mediaType),
       fileName = Value(fileName),
       title = Value(title),
       format = Value(format),
       folderPath = Value(folderPath),
       folderName = Value(folderName),
       deletedAtMs = Value(deletedAtMs);
  static Insertable<DeletedItem> custom({
    Expression<int>? id,
    Expression<String>? externalId,
    Expression<String>? originalUri,
    Expression<String>? originalContentUri,
    Expression<String>? trashPath,
    Expression<String>? mediaType,
    Expression<String>? fileName,
    Expression<String>? title,
    Expression<String>? format,
    Expression<String>? mimeType,
    Expression<String>? folderPath,
    Expression<String>? folderName,
    Expression<int>? fileSize,
    Expression<int>? durationMs,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? deletedAtMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (externalId != null) 'external_id': externalId,
      if (originalUri != null) 'original_uri': originalUri,
      if (originalContentUri != null)
        'original_content_uri': originalContentUri,
      if (trashPath != null) 'trash_path': trashPath,
      if (mediaType != null) 'media_type': mediaType,
      if (fileName != null) 'file_name': fileName,
      if (title != null) 'title': title,
      if (format != null) 'format': format,
      if (mimeType != null) 'mime_type': mimeType,
      if (folderPath != null) 'folder_path': folderPath,
      if (folderName != null) 'folder_name': folderName,
      if (fileSize != null) 'file_size': fileSize,
      if (durationMs != null) 'duration_ms': durationMs,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
    });
  }

  DeletedItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? externalId,
    Value<String>? originalUri,
    Value<String?>? originalContentUri,
    Value<String>? trashPath,
    Value<String>? mediaType,
    Value<String>? fileName,
    Value<String>? title,
    Value<String>? format,
    Value<String>? mimeType,
    Value<String>? folderPath,
    Value<String>? folderName,
    Value<int>? fileSize,
    Value<int>? durationMs,
    Value<int>? width,
    Value<int>? height,
    Value<int>? deletedAtMs,
  }) {
    return DeletedItemsCompanion(
      id: id ?? this.id,
      externalId: externalId ?? this.externalId,
      originalUri: originalUri ?? this.originalUri,
      originalContentUri: originalContentUri ?? this.originalContentUri,
      trashPath: trashPath ?? this.trashPath,
      mediaType: mediaType ?? this.mediaType,
      fileName: fileName ?? this.fileName,
      title: title ?? this.title,
      format: format ?? this.format,
      mimeType: mimeType ?? this.mimeType,
      folderPath: folderPath ?? this.folderPath,
      folderName: folderName ?? this.folderName,
      fileSize: fileSize ?? this.fileSize,
      durationMs: durationMs ?? this.durationMs,
      width: width ?? this.width,
      height: height ?? this.height,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (originalUri.present) {
      map['original_uri'] = Variable<String>(originalUri.value);
    }
    if (originalContentUri.present) {
      map['original_content_uri'] = Variable<String>(originalContentUri.value);
    }
    if (trashPath.present) {
      map['trash_path'] = Variable<String>(trashPath.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (folderPath.present) {
      map['folder_path'] = Variable<String>(folderPath.value);
    }
    if (folderName.present) {
      map['folder_name'] = Variable<String>(folderName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedItemsCompanion(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('originalUri: $originalUri, ')
          ..write('originalContentUri: $originalContentUri, ')
          ..write('trashPath: $trashPath, ')
          ..write('mediaType: $mediaType, ')
          ..write('fileName: $fileName, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('mimeType: $mimeType, ')
          ..write('folderPath: $folderPath, ')
          ..write('folderName: $folderName, ')
          ..write('fileSize: $fileSize, ')
          ..write('durationMs: $durationMs, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('deletedAtMs: $deletedAtMs')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MediaFilesTable mediaFiles = $MediaFilesTable(this);
  late final $MediaMetadataTable mediaMetadata = $MediaMetadataTable(this);
  late final $MediaThumbnailsTable mediaThumbnails = $MediaThumbnailsTable(
    this,
  );
  late final $PlaybackHistoryTable playbackHistory = $PlaybackHistoryTable(
    this,
  );
  late final $PlaybackProgressTable playbackProgress = $PlaybackProgressTable(
    this,
  );
  late final $PlaylistsTable playlists = $PlaylistsTable(this);
  late final $PlaylistItemsTable playlistItems = $PlaylistItemsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $HiddenFoldersTable hiddenFolders = $HiddenFoldersTable(this);
  late final $EqualizerPresetsTable equalizerPresets = $EqualizerPresetsTable(
    this,
  );
  late final $VideoSettingsTable videoSettings = $VideoSettingsTable(this);
  late final $AudioSettingsTable audioSettings = $AudioSettingsTable(this);
  late final $ScanHistoryTable scanHistory = $ScanHistoryTable(this);
  late final $DeletedItemsTable deletedItems = $DeletedItemsTable(this);
  late final Index idxMediaFilesType = Index(
    'idx_media_files_type',
    'CREATE INDEX idx_media_files_type ON media_files (media_type)',
  );
  late final Index idxMediaFilesFolder = Index(
    'idx_media_files_folder',
    'CREATE INDEX idx_media_files_folder ON media_files (folder_path)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    mediaFiles,
    mediaMetadata,
    mediaThumbnails,
    playbackHistory,
    playbackProgress,
    playlists,
    playlistItems,
    favorites,
    hiddenFolders,
    equalizerPresets,
    videoSettings,
    audioSettings,
    scanHistory,
    deletedItems,
    idxMediaFilesType,
    idxMediaFilesFolder,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_metadata', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_thumbnails', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MediaFilesTableCreateCompanionBuilder = MediaFilesCompanion Function({
  Value<int> id,
  required String externalId,
  required String uri,
  Value<String?> contentUri,
  required String mediaType,
  required String fileName,
  required String title,
  required String format,
  Value<String> mimeType,
  required String folderPath,
  required String folderName,
  Value<int> fileSize,
  Value<int> durationMs,
  Value<int> width,
  Value<int> height,
  Value<int> dateModifiedMs,
  Value<int> dateAddedMs,
  Value<bool> isPrivate,
  Value<bool> isDownload,
  Value<bool> isMissing,
});
typedef $$MediaFilesTableUpdateCompanionBuilder = MediaFilesCompanion Function({
  Value<int> id,
  Value<String> externalId,
  Value<String> uri,
  Value<String?> contentUri,
  Value<String> mediaType,
  Value<String> fileName,
  Value<String> title,
  Value<String> format,
  Value<String> mimeType,
  Value<String> folderPath,
  Value<String> folderName,
  Value<int> fileSize,
  Value<int> durationMs,
  Value<int> width,
  Value<int> height,
  Value<int> dateModifiedMs,
  Value<int> dateAddedMs,
  Value<bool> isPrivate,
  Value<bool> isDownload,
  Value<bool> isMissing,
});

final class $$MediaFilesTableReferences
    extends BaseReferences<_$AppDatabase, $MediaFilesTable, MediaFile> {
  $$MediaFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MediaMetadataTable, List<MediaMetadataData>>
  _mediaMetadataRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaMetadata,
    aliasName: 'media_files__id__media_metadata__media_id',
  );

  $$MediaMetadataTableProcessedTableManager get mediaMetadataRefs {
    final manager = $$MediaMetadataTableTableManager(
      $_db,
      $_db.mediaMetadata,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaMetadataRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaThumbnailsTable, List<MediaThumbnail>>
  _mediaThumbnailsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaThumbnails,
    aliasName: 'media_files__id__media_thumbnails__media_id',
  );

  $$MediaThumbnailsTableProcessedTableManager get mediaThumbnailsRefs {
    final manager = $$MediaThumbnailsTableTableManager(
      $_db,
      $_db.mediaThumbnails,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _mediaThumbnailsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaybackHistoryTable, List<PlaybackHistoryData>>
  _playbackHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playbackHistory,
    aliasName: 'media_files__id__playback_history__media_id',
  );

  $$PlaybackHistoryTableProcessedTableManager get playbackHistoryRefs {
    final manager = $$PlaybackHistoryTableTableManager(
      $_db,
      $_db.playbackHistory,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playbackHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaybackProgressTable, List<PlaybackProgressData>>
  _playbackProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playbackProgress,
    aliasName: 'media_files__id__playback_progress__media_id',
  );

  $$PlaybackProgressTableProcessedTableManager get playbackProgressRefs {
    final manager = $$PlaybackProgressTableTableManager(
      $_db,
      $_db.playbackProgress,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playbackProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaylistItemsTable, List<PlaylistItem>>
  _playlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistItems,
    aliasName: 'media_files__id__playlist_items__media_id',
  );

  $$PlaylistItemsTableProcessedTableManager get playlistItemsRefs {
    final manager = $$PlaylistItemsTableTableManager(
      $_db,
      $_db.playlistItems,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<Favorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'media_files__id__favorites__media_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaFilesTableFilterComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableFilterComposer({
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

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentUri => $composableBuilder(
    column: $table.contentUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateModifiedMs => $composableBuilder(
    column: $table.dateModifiedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dateAddedMs => $composableBuilder(
    column: $table.dateAddedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDownload => $composableBuilder(
    column: $table.isDownload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMissing => $composableBuilder(
    column: $table.isMissing,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mediaMetadataRefs(
    Expression<bool> Function($$MediaMetadataTableFilterComposer f) f,
  ) {
    final $$MediaMetadataTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaMetadata,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaMetadataTableFilterComposer(
            $db: $db,
            $table: $db.mediaMetadata,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaThumbnailsRefs(
    Expression<bool> Function($$MediaThumbnailsTableFilterComposer f) f,
  ) {
    final $$MediaThumbnailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaThumbnails,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaThumbnailsTableFilterComposer(
            $db: $db,
            $table: $db.mediaThumbnails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playbackHistoryRefs(
    Expression<bool> Function($$PlaybackHistoryTableFilterComposer f) f,
  ) {
    final $$PlaybackHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackHistory,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackHistoryTableFilterComposer(
            $db: $db,
            $table: $db.playbackHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playbackProgressRefs(
    Expression<bool> Function($$PlaybackProgressTableFilterComposer f) f,
  ) {
    final $$PlaybackProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackProgress,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackProgressTableFilterComposer(
            $db: $db,
            $table: $db.playbackProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playlistItemsRefs(
    Expression<bool> Function($$PlaylistItemsTableFilterComposer f) f,
  ) {
    final $$PlaylistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableFilterComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableOrderingComposer({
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

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentUri => $composableBuilder(
    column: $table.contentUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateModifiedMs => $composableBuilder(
    column: $table.dateModifiedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dateAddedMs => $composableBuilder(
    column: $table.dateAddedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDownload => $composableBuilder(
    column: $table.isDownload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMissing => $composableBuilder(
    column: $table.isMissing,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaFilesTable> {
  $$MediaFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<String> get contentUri => $composableBuilder(
    column: $table.contentUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get dateModifiedMs => $composableBuilder(
    column: $table.dateModifiedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dateAddedMs => $composableBuilder(
    column: $table.dateAddedMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<bool> get isDownload => $composableBuilder(
    column: $table.isDownload,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMissing =>
      $composableBuilder(column: $table.isMissing, builder: (column) => column);

  Expression<T> mediaMetadataRefs<T extends Object>(
    Expression<T> Function($$MediaMetadataTableAnnotationComposer a) f,
  ) {
    final $$MediaMetadataTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaMetadata,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaMetadataTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaMetadata,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mediaThumbnailsRefs<T extends Object>(
    Expression<T> Function($$MediaThumbnailsTableAnnotationComposer a) f,
  ) {
    final $$MediaThumbnailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaThumbnails,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaThumbnailsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaThumbnails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playbackHistoryRefs<T extends Object>(
    Expression<T> Function($$PlaybackHistoryTableAnnotationComposer a) f,
  ) {
    final $$PlaybackHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackHistory,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.playbackHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playbackProgressRefs<T extends Object>(
    Expression<T> Function($$PlaybackProgressTableAnnotationComposer a) f,
  ) {
    final $$PlaybackProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackProgress,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.playbackProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playlistItemsRefs<T extends Object>(
    Expression<T> Function($$PlaylistItemsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaFilesTable,
          MediaFile,
          $$MediaFilesTableFilterComposer,
          $$MediaFilesTableOrderingComposer,
          $$MediaFilesTableAnnotationComposer,
          $$MediaFilesTableCreateCompanionBuilder,
          $$MediaFilesTableUpdateCompanionBuilder,
          (MediaFile, $$MediaFilesTableReferences),
          MediaFile,
          PrefetchHooks Function({
            bool mediaMetadataRefs,
            bool mediaThumbnailsRefs,
            bool playbackHistoryRefs,
            bool playbackProgressRefs,
            bool playlistItemsRefs,
            bool favoritesRefs,
          })
        > {
  $$MediaFilesTableTableManager(_$AppDatabase db, $MediaFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> externalId = const Value.absent(),
                Value<String> uri = const Value.absent(),
                Value<String?> contentUri = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<String> folderName = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> dateModifiedMs = const Value.absent(),
                Value<int> dateAddedMs = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> isDownload = const Value.absent(),
                Value<bool> isMissing = const Value.absent(),
              }) => MediaFilesCompanion(
                id: id,
                externalId: externalId,
                uri: uri,
                contentUri: contentUri,
                mediaType: mediaType,
                fileName: fileName,
                title: title,
                format: format,
                mimeType: mimeType,
                folderPath: folderPath,
                folderName: folderName,
                fileSize: fileSize,
                durationMs: durationMs,
                width: width,
                height: height,
                dateModifiedMs: dateModifiedMs,
                dateAddedMs: dateAddedMs,
                isPrivate: isPrivate,
                isDownload: isDownload,
                isMissing: isMissing,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String externalId,
                required String uri,
                Value<String?> contentUri = const Value.absent(),
                required String mediaType,
                required String fileName,
                required String title,
                required String format,
                Value<String> mimeType = const Value.absent(),
                required String folderPath,
                required String folderName,
                Value<int> fileSize = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> dateModifiedMs = const Value.absent(),
                Value<int> dateAddedMs = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> isDownload = const Value.absent(),
                Value<bool> isMissing = const Value.absent(),
              }) => MediaFilesCompanion.insert(
                id: id,
                externalId: externalId,
                uri: uri,
                contentUri: contentUri,
                mediaType: mediaType,
                fileName: fileName,
                title: title,
                format: format,
                mimeType: mimeType,
                folderPath: folderPath,
                folderName: folderName,
                fileSize: fileSize,
                durationMs: durationMs,
                width: width,
                height: height,
                dateModifiedMs: dateModifiedMs,
                dateAddedMs: dateAddedMs,
                isPrivate: isPrivate,
                isDownload: isDownload,
                isMissing: isMissing,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaFilesTable, MediaFile>(table),
                  $$MediaFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                mediaMetadataRefs = false,
                mediaThumbnailsRefs = false,
                playbackHistoryRefs = false,
                playbackProgressRefs = false,
                playlistItemsRefs = false,
                favoritesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mediaMetadataRefs) db.mediaMetadata,
                    if (mediaThumbnailsRefs) db.mediaThumbnails,
                    if (playbackHistoryRefs) db.playbackHistory,
                    if (playbackProgressRefs) db.playbackProgress,
                    if (playlistItemsRefs) db.playlistItems,
                    if (favoritesRefs) db.favorites,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mediaMetadataRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          MediaMetadataData,
                          $MediaMetadataTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._mediaMetadataRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaMetadataRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (mediaThumbnailsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          MediaThumbnail,
                          $MediaThumbnailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._mediaThumbnailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaThumbnailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (playbackHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          PlaybackHistoryData,
                          $PlaybackHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._playbackHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).playbackHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (playbackProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          PlaybackProgressData,
                          $PlaybackProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._playbackProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).playbackProgressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (playlistItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          PlaylistItem,
                          $PlaylistItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._playlistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaFile,
                          $MediaFilesTable,
                          Favorite,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaFilesTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaFilesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'media_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MediaFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaFilesTable,
      MediaFile,
      $$MediaFilesTableFilterComposer,
      $$MediaFilesTableOrderingComposer,
      $$MediaFilesTableAnnotationComposer,
      $$MediaFilesTableCreateCompanionBuilder,
      $$MediaFilesTableUpdateCompanionBuilder,
      (MediaFile, $$MediaFilesTableReferences),
      MediaFile,
      PrefetchHooks Function({
        bool mediaMetadataRefs,
        bool mediaThumbnailsRefs,
        bool playbackHistoryRefs,
        bool playbackProgressRefs,
        bool playlistItemsRefs,
        bool favoritesRefs,
      })
    >;
typedef $$MediaMetadataTableCreateCompanionBuilder =
    MediaMetadataCompanion Function({
      Value<int> mediaId,
      Value<String?> artist,
      Value<String?> album,
      Value<String?> genre,
      Value<int?> trackNumber,
      Value<int?> year,
      Value<String?> videoCodec,
      Value<String?> audioCodec,
      Value<int?> bitrateBps,
      Value<double?> frameRate,
      Value<int?> sampleRateHz,
      Value<int?> audioChannels,
      Value<String?> lyricsLrc,
    });
typedef $$MediaMetadataTableUpdateCompanionBuilder =
    MediaMetadataCompanion Function({
      Value<int> mediaId,
      Value<String?> artist,
      Value<String?> album,
      Value<String?> genre,
      Value<int?> trackNumber,
      Value<int?> year,
      Value<String?> videoCodec,
      Value<String?> audioCodec,
      Value<int?> bitrateBps,
      Value<double?> frameRate,
      Value<int?> sampleRateHz,
      Value<int?> audioChannels,
      Value<String?> lyricsLrc,
    });

final class $$MediaMetadataTableReferences
    extends
        BaseReferences<_$AppDatabase, $MediaMetadataTable, MediaMetadataData> {
  $$MediaMetadataTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('media_metadata__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $MediaMetadataTable> {
  $$MediaMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoCodec => $composableBuilder(
    column: $table.videoCodec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioCodec => $composableBuilder(
    column: $table.audioCodec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrateBps => $composableBuilder(
    column: $table.bitrateBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get frameRate => $composableBuilder(
    column: $table.frameRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRateHz => $composableBuilder(
    column: $table.sampleRateHz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioChannels => $composableBuilder(
    column: $table.audioChannels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lyricsLrc => $composableBuilder(
    column: $table.lyricsLrc,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaMetadataTable> {
  $$MediaMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoCodec => $composableBuilder(
    column: $table.videoCodec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioCodec => $composableBuilder(
    column: $table.audioCodec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrateBps => $composableBuilder(
    column: $table.bitrateBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get frameRate => $composableBuilder(
    column: $table.frameRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRateHz => $composableBuilder(
    column: $table.sampleRateHz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioChannels => $composableBuilder(
    column: $table.audioChannels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lyricsLrc => $composableBuilder(
    column: $table.lyricsLrc,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaMetadataTable> {
  $$MediaMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get videoCodec => $composableBuilder(
    column: $table.videoCodec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioCodec => $composableBuilder(
    column: $table.audioCodec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitrateBps => $composableBuilder(
    column: $table.bitrateBps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get frameRate =>
      $composableBuilder(column: $table.frameRate, builder: (column) => column);

  GeneratedColumn<int> get sampleRateHz => $composableBuilder(
    column: $table.sampleRateHz,
    builder: (column) => column,
  );

  GeneratedColumn<int> get audioChannels => $composableBuilder(
    column: $table.audioChannels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lyricsLrc =>
      $composableBuilder(column: $table.lyricsLrc, builder: (column) => column);

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaMetadataTable,
          MediaMetadataData,
          $$MediaMetadataTableFilterComposer,
          $$MediaMetadataTableOrderingComposer,
          $$MediaMetadataTableAnnotationComposer,
          $$MediaMetadataTableCreateCompanionBuilder,
          $$MediaMetadataTableUpdateCompanionBuilder,
          (MediaMetadataData, $$MediaMetadataTableReferences),
          MediaMetadataData,
          PrefetchHooks Function({bool mediaId})
        > {
  $$MediaMetadataTableTableManager(_$AppDatabase db, $MediaMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> videoCodec = const Value.absent(),
                Value<String?> audioCodec = const Value.absent(),
                Value<int?> bitrateBps = const Value.absent(),
                Value<double?> frameRate = const Value.absent(),
                Value<int?> sampleRateHz = const Value.absent(),
                Value<int?> audioChannels = const Value.absent(),
                Value<String?> lyricsLrc = const Value.absent(),
              }) => MediaMetadataCompanion(
                mediaId: mediaId,
                artist: artist,
                album: album,
                genre: genre,
                trackNumber: trackNumber,
                year: year,
                videoCodec: videoCodec,
                audioCodec: audioCodec,
                bitrateBps: bitrateBps,
                frameRate: frameRate,
                sampleRateHz: sampleRateHz,
                audioChannels: audioChannels,
                lyricsLrc: lyricsLrc,
              ),
          createCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> videoCodec = const Value.absent(),
                Value<String?> audioCodec = const Value.absent(),
                Value<int?> bitrateBps = const Value.absent(),
                Value<double?> frameRate = const Value.absent(),
                Value<int?> sampleRateHz = const Value.absent(),
                Value<int?> audioChannels = const Value.absent(),
                Value<String?> lyricsLrc = const Value.absent(),
              }) => MediaMetadataCompanion.insert(
                mediaId: mediaId,
                artist: artist,
                album: album,
                genre: genre,
                trackNumber: trackNumber,
                year: year,
                videoCodec: videoCodec,
                audioCodec: audioCodec,
                bitrateBps: bitrateBps,
                frameRate: frameRate,
                sampleRateHz: sampleRateHz,
                audioChannels: audioChannels,
                lyricsLrc: lyricsLrc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaMetadataTable, MediaMetadataData>(table),
                  $$MediaMetadataTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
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
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$MediaMetadataTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$MediaMetadataTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$MediaMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaMetadataTable,
      MediaMetadataData,
      $$MediaMetadataTableFilterComposer,
      $$MediaMetadataTableOrderingComposer,
      $$MediaMetadataTableAnnotationComposer,
      $$MediaMetadataTableCreateCompanionBuilder,
      $$MediaMetadataTableUpdateCompanionBuilder,
      (MediaMetadataData, $$MediaMetadataTableReferences),
      MediaMetadataData,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$MediaThumbnailsTableCreateCompanionBuilder =
    MediaThumbnailsCompanion Function({
      Value<int> mediaId,
      required String localPath,
      required int generatedAtMs,
      Value<String> source,
    });
typedef $$MediaThumbnailsTableUpdateCompanionBuilder =
    MediaThumbnailsCompanion Function({
      Value<int> mediaId,
      Value<String> localPath,
      Value<int> generatedAtMs,
      Value<String> source,
    });

final class $$MediaThumbnailsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MediaThumbnailsTable, MediaThumbnail> {
  $$MediaThumbnailsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('media_thumbnails__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaThumbnailsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaThumbnailsTable> {
  $$MediaThumbnailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generatedAtMs => $composableBuilder(
    column: $table.generatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaThumbnailsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaThumbnailsTable> {
  $$MediaThumbnailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generatedAtMs => $composableBuilder(
    column: $table.generatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaThumbnailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaThumbnailsTable> {
  $$MediaThumbnailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get generatedAtMs => $composableBuilder(
    column: $table.generatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaThumbnailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaThumbnailsTable,
          MediaThumbnail,
          $$MediaThumbnailsTableFilterComposer,
          $$MediaThumbnailsTableOrderingComposer,
          $$MediaThumbnailsTableAnnotationComposer,
          $$MediaThumbnailsTableCreateCompanionBuilder,
          $$MediaThumbnailsTableUpdateCompanionBuilder,
          (MediaThumbnail, $$MediaThumbnailsTableReferences),
          MediaThumbnail,
          PrefetchHooks Function({bool mediaId})
        > {
  $$MediaThumbnailsTableTableManager(
    _$AppDatabase db,
    $MediaThumbnailsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaThumbnailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaThumbnailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaThumbnailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> generatedAtMs = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => MediaThumbnailsCompanion(
                mediaId: mediaId,
                localPath: localPath,
                generatedAtMs: generatedAtMs,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                required String localPath,
                required int generatedAtMs,
                Value<String> source = const Value.absent(),
              }) => MediaThumbnailsCompanion.insert(
                mediaId: mediaId,
                localPath: localPath,
                generatedAtMs: generatedAtMs,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaThumbnailsTable, MediaThumbnail>(table),
                  $$MediaThumbnailsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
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
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$MediaThumbnailsTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$MediaThumbnailsTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$MediaThumbnailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaThumbnailsTable,
      MediaThumbnail,
      $$MediaThumbnailsTableFilterComposer,
      $$MediaThumbnailsTableOrderingComposer,
      $$MediaThumbnailsTableAnnotationComposer,
      $$MediaThumbnailsTableCreateCompanionBuilder,
      $$MediaThumbnailsTableUpdateCompanionBuilder,
      (MediaThumbnail, $$MediaThumbnailsTableReferences),
      MediaThumbnail,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$PlaybackHistoryTableCreateCompanionBuilder =
    PlaybackHistoryCompanion Function({
      Value<int> id,
      required int mediaId,
      required int playedAtMs,
      Value<int> playedDurationMs,
      Value<bool> completed,
    });
typedef $$PlaybackHistoryTableUpdateCompanionBuilder =
    PlaybackHistoryCompanion Function({
      Value<int> id,
      Value<int> mediaId,
      Value<int> playedAtMs,
      Value<int> playedDurationMs,
      Value<bool> completed,
    });

final class $$PlaybackHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlaybackHistoryTable,
          PlaybackHistoryData
        > {
  $$PlaybackHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('playback_history__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaybackHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableFilterComposer({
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

  ColumnFilters<int> get playedAtMs => $composableBuilder(
    column: $table.playedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableOrderingComposer({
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

  ColumnOrderings<int> get playedAtMs => $composableBuilder(
    column: $table.playedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybackHistoryTable> {
  $$PlaybackHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get playedAtMs => $composableBuilder(
    column: $table.playedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playedDurationMs => $composableBuilder(
    column: $table.playedDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybackHistoryTable,
          PlaybackHistoryData,
          $$PlaybackHistoryTableFilterComposer,
          $$PlaybackHistoryTableOrderingComposer,
          $$PlaybackHistoryTableAnnotationComposer,
          $$PlaybackHistoryTableCreateCompanionBuilder,
          $$PlaybackHistoryTableUpdateCompanionBuilder,
          (PlaybackHistoryData, $$PlaybackHistoryTableReferences),
          PlaybackHistoryData,
          PrefetchHooks Function({bool mediaId})
        > {
  $$PlaybackHistoryTableTableManager(
    _$AppDatabase db,
    $PlaybackHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybackHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybackHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybackHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mediaId = const Value.absent(),
                Value<int> playedAtMs = const Value.absent(),
                Value<int> playedDurationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
              }) => PlaybackHistoryCompanion(
                id: id,
                mediaId: mediaId,
                playedAtMs: playedAtMs,
                playedDurationMs: playedDurationMs,
                completed: completed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mediaId,
                required int playedAtMs,
                Value<int> playedDurationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
              }) => PlaybackHistoryCompanion.insert(
                id: id,
                mediaId: mediaId,
                playedAtMs: playedAtMs,
                playedDurationMs: playedDurationMs,
                completed: completed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybackHistoryTable, PlaybackHistoryData>(
                    table,
                  ),
                  $$PlaybackHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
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
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$PlaybackHistoryTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$PlaybackHistoryTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$PlaybackHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybackHistoryTable,
      PlaybackHistoryData,
      $$PlaybackHistoryTableFilterComposer,
      $$PlaybackHistoryTableOrderingComposer,
      $$PlaybackHistoryTableAnnotationComposer,
      $$PlaybackHistoryTableCreateCompanionBuilder,
      $$PlaybackHistoryTableUpdateCompanionBuilder,
      (PlaybackHistoryData, $$PlaybackHistoryTableReferences),
      PlaybackHistoryData,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$PlaybackProgressTableCreateCompanionBuilder =
    PlaybackProgressCompanion Function({
      Value<int> mediaId,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<double> playbackSpeed,
      required int updatedAtMs,
      Value<int> playCount,
    });
typedef $$PlaybackProgressTableUpdateCompanionBuilder =
    PlaybackProgressCompanion Function({
      Value<int> mediaId,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<double> playbackSpeed,
      Value<int> updatedAtMs,
      Value<int> playCount,
    });

final class $$PlaybackProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlaybackProgressTable,
          PlaybackProgressData
        > {
  $$PlaybackProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('playback_progress__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaybackProgressTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get playbackSpeed => $composableBuilder(
    column: $table.playbackSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get playbackSpeed => $composableBuilder(
    column: $table.playbackSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get playbackSpeed => $composableBuilder(
    column: $table.playbackSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playCount =>
      $composableBuilder(column: $table.playCount, builder: (column) => column);

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaybackProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybackProgressTable,
          PlaybackProgressData,
          $$PlaybackProgressTableFilterComposer,
          $$PlaybackProgressTableOrderingComposer,
          $$PlaybackProgressTableAnnotationComposer,
          $$PlaybackProgressTableCreateCompanionBuilder,
          $$PlaybackProgressTableUpdateCompanionBuilder,
          (PlaybackProgressData, $$PlaybackProgressTableReferences),
          PlaybackProgressData,
          PrefetchHooks Function({bool mediaId})
        > {
  $$PlaybackProgressTableTableManager(
    _$AppDatabase db,
    $PlaybackProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybackProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybackProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybackProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> playbackSpeed = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> playCount = const Value.absent(),
              }) => PlaybackProgressCompanion(
                mediaId: mediaId,
                positionMs: positionMs,
                durationMs: durationMs,
                playbackSpeed: playbackSpeed,
                updatedAtMs: updatedAtMs,
                playCount: playCount,
              ),
          createCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<double> playbackSpeed = const Value.absent(),
                required int updatedAtMs,
                Value<int> playCount = const Value.absent(),
              }) => PlaybackProgressCompanion.insert(
                mediaId: mediaId,
                positionMs: positionMs,
                durationMs: durationMs,
                playbackSpeed: playbackSpeed,
                updatedAtMs: updatedAtMs,
                playCount: playCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybackProgressTable, PlaybackProgressData>(
                    table,
                  ),
                  $$PlaybackProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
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
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$PlaybackProgressTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$PlaybackProgressTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$PlaybackProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybackProgressTable,
      PlaybackProgressData,
      $$PlaybackProgressTableFilterComposer,
      $$PlaybackProgressTableOrderingComposer,
      $$PlaybackProgressTableAnnotationComposer,
      $$PlaybackProgressTableCreateCompanionBuilder,
      $$PlaybackProgressTableUpdateCompanionBuilder,
      (PlaybackProgressData, $$PlaybackProgressTableReferences),
      PlaybackProgressData,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$PlaylistsTableCreateCompanionBuilder = PlaylistsCompanion Function({
  Value<int> id,
  required String clientId,
  required String name,
  Value<String> description,
  required int createdAtMs,
  required int updatedAtMs,
  Value<bool> isDirtyForSync,
});
typedef $$PlaylistsTableUpdateCompanionBuilder = PlaylistsCompanion Function({
  Value<int> id,
  Value<String> clientId,
  Value<String> name,
  Value<String> description,
  Value<int> createdAtMs,
  Value<int> updatedAtMs,
  Value<bool> isDirtyForSync,
});

final class $$PlaylistsTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistsTable, Playlist> {
  $$PlaylistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaylistItemsTable, List<PlaylistItem>>
  _playlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistItems,
    aliasName: 'playlists__id__playlist_items__playlist_id',
  );

  $$PlaylistItemsTableProcessedTableManager get playlistItemsRefs {
    final manager = $$PlaylistItemsTableTableManager(
      $_db,
      $_db.playlistItems,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlaylistsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableFilterComposer({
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

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirtyForSync => $composableBuilder(
    column: $table.isDirtyForSync,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playlistItemsRefs(
    Expression<bool> Function($$PlaylistItemsTableFilterComposer f) f,
  ) {
    final $$PlaylistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableFilterComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaylistsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableOrderingComposer({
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

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirtyForSync => $composableBuilder(
    column: $table.isDirtyForSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDirtyForSync => $composableBuilder(
    column: $table.isDirtyForSync,
    builder: (column) => column,
  );

  Expression<T> playlistItemsRefs<T extends Object>(
    Expression<T> Function($$PlaylistItemsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistItems,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistsTable,
          Playlist,
          $$PlaylistsTableFilterComposer,
          $$PlaylistsTableOrderingComposer,
          $$PlaylistsTableAnnotationComposer,
          $$PlaylistsTableCreateCompanionBuilder,
          $$PlaylistsTableUpdateCompanionBuilder,
          (Playlist, $$PlaylistsTableReferences),
          Playlist,
          PrefetchHooks Function({bool playlistItemsRefs})
        > {
  $$PlaylistsTableTableManager(_$AppDatabase db, $PlaylistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<bool> isDirtyForSync = const Value.absent(),
              }) => PlaylistsCompanion(
                id: id,
                clientId: clientId,
                name: name,
                description: description,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                isDirtyForSync: isDirtyForSync,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientId,
                required String name,
                Value<String> description = const Value.absent(),
                required int createdAtMs,
                required int updatedAtMs,
                Value<bool> isDirtyForSync = const Value.absent(),
              }) => PlaylistsCompanion.insert(
                id: id,
                clientId: clientId,
                name: name,
                description: description,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                isDirtyForSync: isDirtyForSync,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistsTable, Playlist>(table),
                  $$PlaylistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (playlistItemsRefs) db.playlistItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (playlistItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Playlist,
                      $PlaylistsTable,
                      PlaylistItem,
                      $PlaylistItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlaylistsTableReferences
                          ._playlistItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PlaylistsTableReferences(
                            db,
                            table,
                            p0,
                          ).playlistItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'playlist_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistsTable,
      Playlist,
      $$PlaylistsTableFilterComposer,
      $$PlaylistsTableOrderingComposer,
      $$PlaylistsTableAnnotationComposer,
      $$PlaylistsTableCreateCompanionBuilder,
      $$PlaylistsTableUpdateCompanionBuilder,
      (Playlist, $$PlaylistsTableReferences),
      Playlist,
      PrefetchHooks Function({bool playlistItemsRefs})
    >;
typedef $$PlaylistItemsTableCreateCompanionBuilder =
    PlaylistItemsCompanion Function({
      Value<int> id,
      required int playlistId,
      required int mediaId,
      Value<int> orderIndex,
      required int addedAtMs,
    });
typedef $$PlaylistItemsTableUpdateCompanionBuilder =
    PlaylistItemsCompanion Function({
      Value<int> id,
      Value<int> playlistId,
      Value<int> mediaId,
      Value<int> orderIndex,
      Value<int> addedAtMs,
    });

final class $$PlaylistItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistItemsTable, PlaylistItem> {
  $$PlaylistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) =>
      db.playlists.createAlias('playlist_items__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('playlist_items__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableFilterComposer({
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

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAtMs => $composableBuilder(
    column: $table.addedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableOrderingComposer({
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

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAtMs => $composableBuilder(
    column: $table.addedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get addedAtMs =>
      $composableBuilder(column: $table.addedAtMs, builder: (column) => column);

  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistItemsTable,
          PlaylistItem,
          $$PlaylistItemsTableFilterComposer,
          $$PlaylistItemsTableOrderingComposer,
          $$PlaylistItemsTableAnnotationComposer,
          $$PlaylistItemsTableCreateCompanionBuilder,
          $$PlaylistItemsTableUpdateCompanionBuilder,
          (PlaylistItem, $$PlaylistItemsTableReferences),
          PlaylistItem,
          PrefetchHooks Function({bool playlistId, bool mediaId})
        > {
  $$PlaylistItemsTableTableManager(_$AppDatabase db, $PlaylistItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playlistId = const Value.absent(),
                Value<int> mediaId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> addedAtMs = const Value.absent(),
              }) => PlaylistItemsCompanion(
                id: id,
                playlistId: playlistId,
                mediaId: mediaId,
                orderIndex: orderIndex,
                addedAtMs: addedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playlistId,
                required int mediaId,
                Value<int> orderIndex = const Value.absent(),
                required int addedAtMs,
              }) => PlaylistItemsCompanion.insert(
                id: id,
                playlistId: playlistId,
                mediaId: mediaId,
                orderIndex: orderIndex,
                addedAtMs: addedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistItemsTable, PlaylistItem>(table),
                  $$PlaylistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false, mediaId = false}) {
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
                    if (playlistId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playlistId,
                        referencedTable: $$PlaylistItemsTableReferences
                            ._playlistIdTable(db),
                        referencedColumn: $$PlaylistItemsTableReferences
                            ._playlistIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$PlaylistItemsTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$PlaylistItemsTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$PlaylistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistItemsTable,
      PlaylistItem,
      $$PlaylistItemsTableFilterComposer,
      $$PlaylistItemsTableOrderingComposer,
      $$PlaylistItemsTableAnnotationComposer,
      $$PlaylistItemsTableCreateCompanionBuilder,
      $$PlaylistItemsTableUpdateCompanionBuilder,
      (PlaylistItem, $$PlaylistItemsTableReferences),
      PlaylistItem,
      PrefetchHooks Function({bool playlistId, bool mediaId})
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  Value<int> mediaId,
  required int addedAtMs,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> mediaId,
  Value<int> addedAtMs,
});

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, Favorite> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaFilesTable _mediaIdTable(_$AppDatabase db) =>
      db.mediaFiles.createAlias('favorites__media_id__media_files__id');

  $$MediaFilesTableProcessedTableManager get mediaId {
    final $_column = $_itemColumn<int>('media_id')!;

    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get addedAtMs => $composableBuilder(
    column: $table.addedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaFilesTableFilterComposer get mediaId {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get addedAtMs => $composableBuilder(
    column: $table.addedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaFilesTableOrderingComposer get mediaId {
    final $$MediaFilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get addedAtMs =>
      $composableBuilder(column: $table.addedAtMs, builder: (column) => column);

  $$MediaFilesTableAnnotationComposer get mediaId {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, $$FavoritesTableReferences),
          Favorite,
          PrefetchHooks Function({bool mediaId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> mediaId = const Value.absent(),
            Value<int> addedAtMs = const Value.absent(),
          }) => FavoritesCompanion(mediaId: mediaId, addedAtMs: addedAtMs),
          createCompanionCallback:
              ({
                Value<int> mediaId = const Value.absent(),
                required int addedAtMs,
              }) => FavoritesCompanion.insert(
                mediaId: mediaId,
                addedAtMs: addedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaId = false}) {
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
                    if (mediaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mediaId,
                        referencedTable: $$FavoritesTableReferences
                            ._mediaIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._mediaIdTable(db)
                            .id,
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

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, $$FavoritesTableReferences),
      Favorite,
      PrefetchHooks Function({bool mediaId})
    >;
typedef $$HiddenFoldersTableCreateCompanionBuilder =
    HiddenFoldersCompanion Function({
      required String folderPath,
      Value<String> reason,
      Value<bool> isPrivateVault,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$HiddenFoldersTableUpdateCompanionBuilder =
    HiddenFoldersCompanion Function({
      Value<String> folderPath,
      Value<String> reason,
      Value<bool> isPrivateVault,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$HiddenFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $HiddenFoldersTable> {
  $$HiddenFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivateVault => $composableBuilder(
    column: $table.isPrivateVault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HiddenFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $HiddenFoldersTable> {
  $$HiddenFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivateVault => $composableBuilder(
    column: $table.isPrivateVault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HiddenFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $HiddenFoldersTable> {
  $$HiddenFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<bool> get isPrivateVault => $composableBuilder(
    column: $table.isPrivateVault,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$HiddenFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HiddenFoldersTable,
          HiddenFolder,
          $$HiddenFoldersTableFilterComposer,
          $$HiddenFoldersTableOrderingComposer,
          $$HiddenFoldersTableAnnotationComposer,
          $$HiddenFoldersTableCreateCompanionBuilder,
          $$HiddenFoldersTableUpdateCompanionBuilder,
          (
            HiddenFolder,
            BaseReferences<_$AppDatabase, $HiddenFoldersTable, HiddenFolder>,
          ),
          HiddenFolder,
          PrefetchHooks Function()
        > {
  $$HiddenFoldersTableTableManager(_$AppDatabase db, $HiddenFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HiddenFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HiddenFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HiddenFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> folderPath = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<bool> isPrivateVault = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HiddenFoldersCompanion(
                folderPath: folderPath,
                reason: reason,
                isPrivateVault: isPrivateVault,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String folderPath,
                Value<String> reason = const Value.absent(),
                Value<bool> isPrivateVault = const Value.absent(),
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => HiddenFoldersCompanion.insert(
                folderPath: folderPath,
                reason: reason,
                isPrivateVault: isPrivateVault,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HiddenFoldersTable, HiddenFolder>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HiddenFoldersTable,
                    HiddenFolder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HiddenFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HiddenFoldersTable,
      HiddenFolder,
      $$HiddenFoldersTableFilterComposer,
      $$HiddenFoldersTableOrderingComposer,
      $$HiddenFoldersTableAnnotationComposer,
      $$HiddenFoldersTableCreateCompanionBuilder,
      $$HiddenFoldersTableUpdateCompanionBuilder,
      (
        HiddenFolder,
        BaseReferences<_$AppDatabase, $HiddenFoldersTable, HiddenFolder>,
      ),
      HiddenFolder,
      PrefetchHooks Function()
    >;
typedef $$EqualizerPresetsTableCreateCompanionBuilder =
    EqualizerPresetsCompanion Function({
      Value<int> id,
      required String name,
      required String bandsJson,
      Value<double> preampDb,
      Value<bool> isBuiltIn,
      required int updatedAtMs,
    });
typedef $$EqualizerPresetsTableUpdateCompanionBuilder =
    EqualizerPresetsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> bandsJson,
      Value<double> preampDb,
      Value<bool> isBuiltIn,
      Value<int> updatedAtMs,
    });

class $$EqualizerPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $EqualizerPresetsTable> {
  $$EqualizerPresetsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bandsJson => $composableBuilder(
    column: $table.bandsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get preampDb => $composableBuilder(
    column: $table.preampDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EqualizerPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $EqualizerPresetsTable> {
  $$EqualizerPresetsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bandsJson => $composableBuilder(
    column: $table.bandsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get preampDb => $composableBuilder(
    column: $table.preampDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EqualizerPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EqualizerPresetsTable> {
  $$EqualizerPresetsTableAnnotationComposer({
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

  GeneratedColumn<String> get bandsJson =>
      $composableBuilder(column: $table.bandsJson, builder: (column) => column);

  GeneratedColumn<double> get preampDb =>
      $composableBuilder(column: $table.preampDb, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$EqualizerPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EqualizerPresetsTable,
          EqualizerPreset,
          $$EqualizerPresetsTableFilterComposer,
          $$EqualizerPresetsTableOrderingComposer,
          $$EqualizerPresetsTableAnnotationComposer,
          $$EqualizerPresetsTableCreateCompanionBuilder,
          $$EqualizerPresetsTableUpdateCompanionBuilder,
          (
            EqualizerPreset,
            BaseReferences<
              _$AppDatabase,
              $EqualizerPresetsTable,
              EqualizerPreset
            >,
          ),
          EqualizerPreset,
          PrefetchHooks Function()
        > {
  $$EqualizerPresetsTableTableManager(
    _$AppDatabase db,
    $EqualizerPresetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EqualizerPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EqualizerPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EqualizerPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> bandsJson = const Value.absent(),
                Value<double> preampDb = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
              }) => EqualizerPresetsCompanion(
                id: id,
                name: name,
                bandsJson: bandsJson,
                preampDb: preampDb,
                isBuiltIn: isBuiltIn,
                updatedAtMs: updatedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String bandsJson,
                Value<double> preampDb = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                required int updatedAtMs,
              }) => EqualizerPresetsCompanion.insert(
                id: id,
                name: name,
                bandsJson: bandsJson,
                preampDb: preampDb,
                isBuiltIn: isBuiltIn,
                updatedAtMs: updatedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EqualizerPresetsTable, EqualizerPreset>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EqualizerPresetsTable,
                    EqualizerPreset
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EqualizerPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EqualizerPresetsTable,
      EqualizerPreset,
      $$EqualizerPresetsTableFilterComposer,
      $$EqualizerPresetsTableOrderingComposer,
      $$EqualizerPresetsTableAnnotationComposer,
      $$EqualizerPresetsTableCreateCompanionBuilder,
      $$EqualizerPresetsTableUpdateCompanionBuilder,
      (
        EqualizerPreset,
        BaseReferences<_$AppDatabase, $EqualizerPresetsTable, EqualizerPreset>,
      ),
      EqualizerPreset,
      PrefetchHooks Function()
    >;
typedef $$VideoSettingsTableCreateCompanionBuilder =
    VideoSettingsCompanion Function({
      required String scopeKey,
      required String payloadJson,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$VideoSettingsTableUpdateCompanionBuilder =
    VideoSettingsCompanion Function({
      Value<String> scopeKey,
      Value<String> payloadJson,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$VideoSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $VideoSettingsTable> {
  $$VideoSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VideoSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $VideoSettingsTable> {
  $$VideoSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VideoSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VideoSettingsTable> {
  $$VideoSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scopeKey =>
      $composableBuilder(column: $table.scopeKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$VideoSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VideoSettingsTable,
          VideoSetting,
          $$VideoSettingsTableFilterComposer,
          $$VideoSettingsTableOrderingComposer,
          $$VideoSettingsTableAnnotationComposer,
          $$VideoSettingsTableCreateCompanionBuilder,
          $$VideoSettingsTableUpdateCompanionBuilder,
          (
            VideoSetting,
            BaseReferences<_$AppDatabase, $VideoSettingsTable, VideoSetting>,
          ),
          VideoSetting,
          PrefetchHooks Function()
        > {
  $$VideoSettingsTableTableManager(_$AppDatabase db, $VideoSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideoSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideoSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideoSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scopeKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideoSettingsCompanion(
                scopeKey: scopeKey,
                payloadJson: payloadJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scopeKey,
                required String payloadJson,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => VideoSettingsCompanion.insert(
                scopeKey: scopeKey,
                payloadJson: payloadJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VideoSettingsTable, VideoSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VideoSettingsTable,
                    VideoSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VideoSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VideoSettingsTable,
      VideoSetting,
      $$VideoSettingsTableFilterComposer,
      $$VideoSettingsTableOrderingComposer,
      $$VideoSettingsTableAnnotationComposer,
      $$VideoSettingsTableCreateCompanionBuilder,
      $$VideoSettingsTableUpdateCompanionBuilder,
      (
        VideoSetting,
        BaseReferences<_$AppDatabase, $VideoSettingsTable, VideoSetting>,
      ),
      VideoSetting,
      PrefetchHooks Function()
    >;
typedef $$AudioSettingsTableCreateCompanionBuilder =
    AudioSettingsCompanion Function({
      required String scopeKey,
      required String payloadJson,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$AudioSettingsTableUpdateCompanionBuilder =
    AudioSettingsCompanion Function({
      Value<String> scopeKey,
      Value<String> payloadJson,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$AudioSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioSettingsTable> {
  $$AudioSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioSettingsTable> {
  $$AudioSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scopeKey => $composableBuilder(
    column: $table.scopeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioSettingsTable> {
  $$AudioSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scopeKey =>
      $composableBuilder(column: $table.scopeKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$AudioSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioSettingsTable,
          AudioSetting,
          $$AudioSettingsTableFilterComposer,
          $$AudioSettingsTableOrderingComposer,
          $$AudioSettingsTableAnnotationComposer,
          $$AudioSettingsTableCreateCompanionBuilder,
          $$AudioSettingsTableUpdateCompanionBuilder,
          (
            AudioSetting,
            BaseReferences<_$AppDatabase, $AudioSettingsTable, AudioSetting>,
          ),
          AudioSetting,
          PrefetchHooks Function()
        > {
  $$AudioSettingsTableTableManager(_$AppDatabase db, $AudioSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scopeKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioSettingsCompanion(
                scopeKey: scopeKey,
                payloadJson: payloadJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scopeKey,
                required String payloadJson,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => AudioSettingsCompanion.insert(
                scopeKey: scopeKey,
                payloadJson: payloadJson,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioSettingsTable, AudioSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AudioSettingsTable,
                    AudioSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioSettingsTable,
      AudioSetting,
      $$AudioSettingsTableFilterComposer,
      $$AudioSettingsTableOrderingComposer,
      $$AudioSettingsTableAnnotationComposer,
      $$AudioSettingsTableCreateCompanionBuilder,
      $$AudioSettingsTableUpdateCompanionBuilder,
      (
        AudioSetting,
        BaseReferences<_$AppDatabase, $AudioSettingsTable, AudioSetting>,
      ),
      AudioSetting,
      PrefetchHooks Function()
    >;
typedef $$ScanHistoryTableCreateCompanionBuilder =
    ScanHistoryCompanion Function({
      Value<int> id,
      required int startedAtMs,
      required int finishedAtMs,
      Value<int> videosFound,
      Value<int> audioFound,
      Value<bool> isPartialAccess,
      Value<String> inaccessibleJson,
    });
typedef $$ScanHistoryTableUpdateCompanionBuilder =
    ScanHistoryCompanion Function({
      Value<int> id,
      Value<int> startedAtMs,
      Value<int> finishedAtMs,
      Value<int> videosFound,
      Value<int> audioFound,
      Value<bool> isPartialAccess,
      Value<String> inaccessibleJson,
    });

class $$ScanHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableFilterComposer({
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

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get videosFound => $composableBuilder(
    column: $table.videosFound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioFound => $composableBuilder(
    column: $table.audioFound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPartialAccess => $composableBuilder(
    column: $table.isPartialAccess,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inaccessibleJson => $composableBuilder(
    column: $table.inaccessibleJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScanHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableOrderingComposer({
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

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get videosFound => $composableBuilder(
    column: $table.videosFound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioFound => $composableBuilder(
    column: $table.audioFound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPartialAccess => $composableBuilder(
    column: $table.isPartialAccess,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inaccessibleJson => $composableBuilder(
    column: $table.inaccessibleJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScanHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScanHistoryTable> {
  $$ScanHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get videosFound => $composableBuilder(
    column: $table.videosFound,
    builder: (column) => column,
  );

  GeneratedColumn<int> get audioFound => $composableBuilder(
    column: $table.audioFound,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPartialAccess => $composableBuilder(
    column: $table.isPartialAccess,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inaccessibleJson => $composableBuilder(
    column: $table.inaccessibleJson,
    builder: (column) => column,
  );
}

class $$ScanHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScanHistoryTable,
          ScanHistoryData,
          $$ScanHistoryTableFilterComposer,
          $$ScanHistoryTableOrderingComposer,
          $$ScanHistoryTableAnnotationComposer,
          $$ScanHistoryTableCreateCompanionBuilder,
          $$ScanHistoryTableUpdateCompanionBuilder,
          (
            ScanHistoryData,
            BaseReferences<_$AppDatabase, $ScanHistoryTable, ScanHistoryData>,
          ),
          ScanHistoryData,
          PrefetchHooks Function()
        > {
  $$ScanHistoryTableTableManager(_$AppDatabase db, $ScanHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScanHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScanHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScanHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int> finishedAtMs = const Value.absent(),
                Value<int> videosFound = const Value.absent(),
                Value<int> audioFound = const Value.absent(),
                Value<bool> isPartialAccess = const Value.absent(),
                Value<String> inaccessibleJson = const Value.absent(),
              }) => ScanHistoryCompanion(
                id: id,
                startedAtMs: startedAtMs,
                finishedAtMs: finishedAtMs,
                videosFound: videosFound,
                audioFound: audioFound,
                isPartialAccess: isPartialAccess,
                inaccessibleJson: inaccessibleJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startedAtMs,
                required int finishedAtMs,
                Value<int> videosFound = const Value.absent(),
                Value<int> audioFound = const Value.absent(),
                Value<bool> isPartialAccess = const Value.absent(),
                Value<String> inaccessibleJson = const Value.absent(),
              }) => ScanHistoryCompanion.insert(
                id: id,
                startedAtMs: startedAtMs,
                finishedAtMs: finishedAtMs,
                videosFound: videosFound,
                audioFound: audioFound,
                isPartialAccess: isPartialAccess,
                inaccessibleJson: inaccessibleJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScanHistoryTable, ScanHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScanHistoryTable,
                    ScanHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScanHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScanHistoryTable,
      ScanHistoryData,
      $$ScanHistoryTableFilterComposer,
      $$ScanHistoryTableOrderingComposer,
      $$ScanHistoryTableAnnotationComposer,
      $$ScanHistoryTableCreateCompanionBuilder,
      $$ScanHistoryTableUpdateCompanionBuilder,
      (
        ScanHistoryData,
        BaseReferences<_$AppDatabase, $ScanHistoryTable, ScanHistoryData>,
      ),
      ScanHistoryData,
      PrefetchHooks Function()
    >;
typedef $$DeletedItemsTableCreateCompanionBuilder =
    DeletedItemsCompanion Function({
      Value<int> id,
      required String externalId,
      required String originalUri,
      Value<String?> originalContentUri,
      required String trashPath,
      required String mediaType,
      required String fileName,
      required String title,
      required String format,
      Value<String> mimeType,
      required String folderPath,
      required String folderName,
      Value<int> fileSize,
      Value<int> durationMs,
      Value<int> width,
      Value<int> height,
      required int deletedAtMs,
    });
typedef $$DeletedItemsTableUpdateCompanionBuilder =
    DeletedItemsCompanion Function({
      Value<int> id,
      Value<String> externalId,
      Value<String> originalUri,
      Value<String?> originalContentUri,
      Value<String> trashPath,
      Value<String> mediaType,
      Value<String> fileName,
      Value<String> title,
      Value<String> format,
      Value<String> mimeType,
      Value<String> folderPath,
      Value<String> folderName,
      Value<int> fileSize,
      Value<int> durationMs,
      Value<int> width,
      Value<int> height,
      Value<int> deletedAtMs,
    });

class $$DeletedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $DeletedItemsTable> {
  $$DeletedItemsTableFilterComposer({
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

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalUri => $composableBuilder(
    column: $table.originalUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalContentUri => $composableBuilder(
    column: $table.originalContentUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trashPath => $composableBuilder(
    column: $table.trashPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeletedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeletedItemsTable> {
  $$DeletedItemsTableOrderingComposer({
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

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalUri => $composableBuilder(
    column: $table.originalUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalContentUri => $composableBuilder(
    column: $table.originalContentUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trashPath => $composableBuilder(
    column: $table.trashPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeletedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeletedItemsTable> {
  $$DeletedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalUri => $composableBuilder(
    column: $table.originalUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalContentUri => $composableBuilder(
    column: $table.originalContentUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trashPath =>
      $composableBuilder(column: $table.trashPath, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get folderPath => $composableBuilder(
    column: $table.folderPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );
}

class $$DeletedItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeletedItemsTable,
          DeletedItem,
          $$DeletedItemsTableFilterComposer,
          $$DeletedItemsTableOrderingComposer,
          $$DeletedItemsTableAnnotationComposer,
          $$DeletedItemsTableCreateCompanionBuilder,
          $$DeletedItemsTableUpdateCompanionBuilder,
          (
            DeletedItem,
            BaseReferences<_$AppDatabase, $DeletedItemsTable, DeletedItem>,
          ),
          DeletedItem,
          PrefetchHooks Function()
        > {
  $$DeletedItemsTableTableManager(_$AppDatabase db, $DeletedItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeletedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeletedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeletedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> externalId = const Value.absent(),
                Value<String> originalUri = const Value.absent(),
                Value<String?> originalContentUri = const Value.absent(),
                Value<String> trashPath = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> folderPath = const Value.absent(),
                Value<String> folderName = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> deletedAtMs = const Value.absent(),
              }) => DeletedItemsCompanion(
                id: id,
                externalId: externalId,
                originalUri: originalUri,
                originalContentUri: originalContentUri,
                trashPath: trashPath,
                mediaType: mediaType,
                fileName: fileName,
                title: title,
                format: format,
                mimeType: mimeType,
                folderPath: folderPath,
                folderName: folderName,
                fileSize: fileSize,
                durationMs: durationMs,
                width: width,
                height: height,
                deletedAtMs: deletedAtMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String externalId,
                required String originalUri,
                Value<String?> originalContentUri = const Value.absent(),
                required String trashPath,
                required String mediaType,
                required String fileName,
                required String title,
                required String format,
                Value<String> mimeType = const Value.absent(),
                required String folderPath,
                required String folderName,
                Value<int> fileSize = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                required int deletedAtMs,
              }) => DeletedItemsCompanion.insert(
                id: id,
                externalId: externalId,
                originalUri: originalUri,
                originalContentUri: originalContentUri,
                trashPath: trashPath,
                mediaType: mediaType,
                fileName: fileName,
                title: title,
                format: format,
                mimeType: mimeType,
                folderPath: folderPath,
                folderName: folderName,
                fileSize: fileSize,
                durationMs: durationMs,
                width: width,
                height: height,
                deletedAtMs: deletedAtMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeletedItemsTable, DeletedItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeletedItemsTable,
                    DeletedItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeletedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeletedItemsTable,
      DeletedItem,
      $$DeletedItemsTableFilterComposer,
      $$DeletedItemsTableOrderingComposer,
      $$DeletedItemsTableAnnotationComposer,
      $$DeletedItemsTableCreateCompanionBuilder,
      $$DeletedItemsTableUpdateCompanionBuilder,
      (
        DeletedItem,
        BaseReferences<_$AppDatabase, $DeletedItemsTable, DeletedItem>,
      ),
      DeletedItem,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MediaFilesTableTableManager get mediaFiles =>
      $$MediaFilesTableTableManager(_db, _db.mediaFiles);
  $$MediaMetadataTableTableManager get mediaMetadata =>
      $$MediaMetadataTableTableManager(_db, _db.mediaMetadata);
  $$MediaThumbnailsTableTableManager get mediaThumbnails =>
      $$MediaThumbnailsTableTableManager(_db, _db.mediaThumbnails);
  $$PlaybackHistoryTableTableManager get playbackHistory =>
      $$PlaybackHistoryTableTableManager(_db, _db.playbackHistory);
  $$PlaybackProgressTableTableManager get playbackProgress =>
      $$PlaybackProgressTableTableManager(_db, _db.playbackProgress);
  $$PlaylistsTableTableManager get playlists =>
      $$PlaylistsTableTableManager(_db, _db.playlists);
  $$PlaylistItemsTableTableManager get playlistItems =>
      $$PlaylistItemsTableTableManager(_db, _db.playlistItems);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$HiddenFoldersTableTableManager get hiddenFolders =>
      $$HiddenFoldersTableTableManager(_db, _db.hiddenFolders);
  $$EqualizerPresetsTableTableManager get equalizerPresets =>
      $$EqualizerPresetsTableTableManager(_db, _db.equalizerPresets);
  $$VideoSettingsTableTableManager get videoSettings =>
      $$VideoSettingsTableTableManager(_db, _db.videoSettings);
  $$AudioSettingsTableTableManager get audioSettings =>
      $$AudioSettingsTableTableManager(_db, _db.audioSettings);
  $$ScanHistoryTableTableManager get scanHistory =>
      $$ScanHistoryTableTableManager(_db, _db.scanHistory);
  $$DeletedItemsTableTableManager get deletedItems =>
      $$DeletedItemsTableTableManager(_db, _db.deletedItems);
}
