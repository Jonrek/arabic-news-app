// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Articles extends Table with TableInfo<Articles, Article> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Articles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleOriginalMeta = const VerificationMeta(
    'titleOriginal',
  );
  late final GeneratedColumn<String> titleOriginal = GeneratedColumn<String>(
    'title_original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _summaryOriginalMeta = const VerificationMeta(
    'summaryOriginal',
  );
  late final GeneratedColumn<String> summaryOriginal = GeneratedColumn<String>(
    'summary_original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _editorialTitleMeta = const VerificationMeta(
    'editorialTitle',
  );
  late final GeneratedColumn<String> editorialTitle = GeneratedColumn<String>(
    'editorial_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _editorialSummaryMeta = const VerificationMeta(
    'editorialSummary',
  );
  late final GeneratedColumn<String> editorialSummary = GeneratedColumn<String>(
    'editorial_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _editorialStyleMeta = const VerificationMeta(
    'editorialStyle',
  );
  late final GeneratedColumn<String> editorialStyle = GeneratedColumn<String>(
    'editorial_style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _editorialStatusMeta = const VerificationMeta(
    'editorialStatus',
  );
  late final GeneratedColumn<String> editorialStatus = GeneratedColumn<String>(
    'editorial_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _editorialUpdatedAtMeta =
      const VerificationMeta('editorialUpdatedAt');
  late final GeneratedColumn<int> editorialUpdatedAt = GeneratedColumn<int>(
    'editorial_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _importanceScoreMeta = const VerificationMeta(
    'importanceScore',
  );
  late final GeneratedColumn<int> importanceScore = GeneratedColumn<int>(
    'importance_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 5',
    defaultValue: const CustomExpression('5'),
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  late final GeneratedColumn<int> publishedAt = GeneratedColumn<int>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isBookmarkedMeta = const VerificationMeta(
    'isBookmarked',
  );
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
    'is_bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    titleOriginal,
    summary,
    summaryOriginal,
    content,
    editorialTitle,
    editorialSummary,
    editorialStyle,
    editorialStatus,
    editorialUpdatedAt,
    language,
    url,
    imageUrl,
    sourceId,
    sourceName,
    sourceType,
    category,
    importanceScore,
    publishedAt,
    fetchedAt,
    isBookmarked,
    isRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Article> instance, {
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
    if (data.containsKey('title_original')) {
      context.handle(
        _titleOriginalMeta,
        titleOriginal.isAcceptableOrUnknown(
          data['title_original']!,
          _titleOriginalMeta,
        ),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('summary_original')) {
      context.handle(
        _summaryOriginalMeta,
        summaryOriginal.isAcceptableOrUnknown(
          data['summary_original']!,
          _summaryOriginalMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('editorial_title')) {
      context.handle(
        _editorialTitleMeta,
        editorialTitle.isAcceptableOrUnknown(
          data['editorial_title']!,
          _editorialTitleMeta,
        ),
      );
    }
    if (data.containsKey('editorial_summary')) {
      context.handle(
        _editorialSummaryMeta,
        editorialSummary.isAcceptableOrUnknown(
          data['editorial_summary']!,
          _editorialSummaryMeta,
        ),
      );
    }
    if (data.containsKey('editorial_style')) {
      context.handle(
        _editorialStyleMeta,
        editorialStyle.isAcceptableOrUnknown(
          data['editorial_style']!,
          _editorialStyleMeta,
        ),
      );
    }
    if (data.containsKey('editorial_status')) {
      context.handle(
        _editorialStatusMeta,
        editorialStatus.isAcceptableOrUnknown(
          data['editorial_status']!,
          _editorialStatusMeta,
        ),
      );
    }
    if (data.containsKey('editorial_updated_at')) {
      context.handle(
        _editorialUpdatedAtMeta,
        editorialUpdatedAt.isAcceptableOrUnknown(
          data['editorial_updated_at']!,
          _editorialUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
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
    if (data.containsKey('importance_score')) {
      context.handle(
        _importanceScoreMeta,
        importanceScore.isAcceptableOrUnknown(
          data['importance_score']!,
          _importanceScoreMeta,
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
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
        _isBookmarkedMeta,
        isBookmarked.isAcceptableOrUnknown(
          data['is_bookmarked']!,
          _isBookmarkedMeta,
        ),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Article map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Article(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_original'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      summaryOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_original'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      editorialTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editorial_title'],
      ),
      editorialSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editorial_summary'],
      ),
      editorialStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editorial_style'],
      ),
      editorialStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editorial_status'],
      ),
      editorialUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}editorial_updated_at'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      importanceScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}importance_score'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}published_at'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
      isBookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmarked'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
    );
  }

  @override
  Articles createAlias(String alias) {
    return Articles(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Article extends DataClass implements Insertable<Article> {
  final String id;
  final String title;
  final String? titleOriginal;
  final String summary;
  final String? summaryOriginal;
  final String content;
  final String? editorialTitle;
  final String? editorialSummary;
  final String? editorialStyle;
  final String? editorialStatus;
  final int? editorialUpdatedAt;
  final String? language;
  final String url;
  final String? imageUrl;
  final String sourceId;
  final String sourceName;
  final String sourceType;
  final String category;
  final int importanceScore;
  final int publishedAt;
  final int fetchedAt;
  final bool isBookmarked;
  final bool isRead;
  const Article({
    required this.id,
    required this.title,
    this.titleOriginal,
    required this.summary,
    this.summaryOriginal,
    required this.content,
    this.editorialTitle,
    this.editorialSummary,
    this.editorialStyle,
    this.editorialStatus,
    this.editorialUpdatedAt,
    this.language,
    required this.url,
    this.imageUrl,
    required this.sourceId,
    required this.sourceName,
    required this.sourceType,
    required this.category,
    required this.importanceScore,
    required this.publishedAt,
    required this.fetchedAt,
    required this.isBookmarked,
    required this.isRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || titleOriginal != null) {
      map['title_original'] = Variable<String>(titleOriginal);
    }
    map['summary'] = Variable<String>(summary);
    if (!nullToAbsent || summaryOriginal != null) {
      map['summary_original'] = Variable<String>(summaryOriginal);
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || editorialTitle != null) {
      map['editorial_title'] = Variable<String>(editorialTitle);
    }
    if (!nullToAbsent || editorialSummary != null) {
      map['editorial_summary'] = Variable<String>(editorialSummary);
    }
    if (!nullToAbsent || editorialStyle != null) {
      map['editorial_style'] = Variable<String>(editorialStyle);
    }
    if (!nullToAbsent || editorialStatus != null) {
      map['editorial_status'] = Variable<String>(editorialStatus);
    }
    if (!nullToAbsent || editorialUpdatedAt != null) {
      map['editorial_updated_at'] = Variable<int>(editorialUpdatedAt);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['source_id'] = Variable<String>(sourceId);
    map['source_name'] = Variable<String>(sourceName);
    map['source_type'] = Variable<String>(sourceType);
    map['category'] = Variable<String>(category);
    map['importance_score'] = Variable<int>(importanceScore);
    map['published_at'] = Variable<int>(publishedAt);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    map['is_read'] = Variable<bool>(isRead);
    return map;
  }

  ArticlesCompanion toCompanion(bool nullToAbsent) {
    return ArticlesCompanion(
      id: Value(id),
      title: Value(title),
      titleOriginal: titleOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(titleOriginal),
      summary: Value(summary),
      summaryOriginal: summaryOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryOriginal),
      content: Value(content),
      editorialTitle: editorialTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialTitle),
      editorialSummary: editorialSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialSummary),
      editorialStyle: editorialStyle == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialStyle),
      editorialStatus: editorialStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialStatus),
      editorialUpdatedAt: editorialUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialUpdatedAt),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      url: Value(url),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      sourceId: Value(sourceId),
      sourceName: Value(sourceName),
      sourceType: Value(sourceType),
      category: Value(category),
      importanceScore: Value(importanceScore),
      publishedAt: Value(publishedAt),
      fetchedAt: Value(fetchedAt),
      isBookmarked: Value(isBookmarked),
      isRead: Value(isRead),
    );
  }

  factory Article.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Article(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      titleOriginal: serializer.fromJson<String?>(json['title_original']),
      summary: serializer.fromJson<String>(json['summary']),
      summaryOriginal: serializer.fromJson<String?>(json['summary_original']),
      content: serializer.fromJson<String>(json['content']),
      editorialTitle: serializer.fromJson<String?>(json['editorial_title']),
      editorialSummary: serializer.fromJson<String?>(json['editorial_summary']),
      editorialStyle: serializer.fromJson<String?>(json['editorial_style']),
      editorialStatus: serializer.fromJson<String?>(json['editorial_status']),
      editorialUpdatedAt: serializer.fromJson<int?>(
        json['editorial_updated_at'],
      ),
      language: serializer.fromJson<String?>(json['language']),
      url: serializer.fromJson<String>(json['url']),
      imageUrl: serializer.fromJson<String?>(json['image_url']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      sourceName: serializer.fromJson<String>(json['source_name']),
      sourceType: serializer.fromJson<String>(json['source_type']),
      category: serializer.fromJson<String>(json['category']),
      importanceScore: serializer.fromJson<int>(json['importance_score']),
      publishedAt: serializer.fromJson<int>(json['published_at']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
      isBookmarked: serializer.fromJson<bool>(json['is_bookmarked']),
      isRead: serializer.fromJson<bool>(json['is_read']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'title_original': serializer.toJson<String?>(titleOriginal),
      'summary': serializer.toJson<String>(summary),
      'summary_original': serializer.toJson<String?>(summaryOriginal),
      'content': serializer.toJson<String>(content),
      'editorial_title': serializer.toJson<String?>(editorialTitle),
      'editorial_summary': serializer.toJson<String?>(editorialSummary),
      'editorial_style': serializer.toJson<String?>(editorialStyle),
      'editorial_status': serializer.toJson<String?>(editorialStatus),
      'editorial_updated_at': serializer.toJson<int?>(editorialUpdatedAt),
      'language': serializer.toJson<String?>(language),
      'url': serializer.toJson<String>(url),
      'image_url': serializer.toJson<String?>(imageUrl),
      'source_id': serializer.toJson<String>(sourceId),
      'source_name': serializer.toJson<String>(sourceName),
      'source_type': serializer.toJson<String>(sourceType),
      'category': serializer.toJson<String>(category),
      'importance_score': serializer.toJson<int>(importanceScore),
      'published_at': serializer.toJson<int>(publishedAt),
      'fetched_at': serializer.toJson<int>(fetchedAt),
      'is_bookmarked': serializer.toJson<bool>(isBookmarked),
      'is_read': serializer.toJson<bool>(isRead),
    };
  }

  Article copyWith({
    String? id,
    String? title,
    Value<String?> titleOriginal = const Value.absent(),
    String? summary,
    Value<String?> summaryOriginal = const Value.absent(),
    String? content,
    Value<String?> editorialTitle = const Value.absent(),
    Value<String?> editorialSummary = const Value.absent(),
    Value<String?> editorialStyle = const Value.absent(),
    Value<String?> editorialStatus = const Value.absent(),
    Value<int?> editorialUpdatedAt = const Value.absent(),
    Value<String?> language = const Value.absent(),
    String? url,
    Value<String?> imageUrl = const Value.absent(),
    String? sourceId,
    String? sourceName,
    String? sourceType,
    String? category,
    int? importanceScore,
    int? publishedAt,
    int? fetchedAt,
    bool? isBookmarked,
    bool? isRead,
  }) => Article(
    id: id ?? this.id,
    title: title ?? this.title,
    titleOriginal: titleOriginal.present
        ? titleOriginal.value
        : this.titleOriginal,
    summary: summary ?? this.summary,
    summaryOriginal: summaryOriginal.present
        ? summaryOriginal.value
        : this.summaryOriginal,
    content: content ?? this.content,
    editorialTitle: editorialTitle.present
        ? editorialTitle.value
        : this.editorialTitle,
    editorialSummary: editorialSummary.present
        ? editorialSummary.value
        : this.editorialSummary,
    editorialStyle: editorialStyle.present
        ? editorialStyle.value
        : this.editorialStyle,
    editorialStatus: editorialStatus.present
        ? editorialStatus.value
        : this.editorialStatus,
    editorialUpdatedAt: editorialUpdatedAt.present
        ? editorialUpdatedAt.value
        : this.editorialUpdatedAt,
    language: language.present ? language.value : this.language,
    url: url ?? this.url,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    sourceId: sourceId ?? this.sourceId,
    sourceName: sourceName ?? this.sourceName,
    sourceType: sourceType ?? this.sourceType,
    category: category ?? this.category,
    importanceScore: importanceScore ?? this.importanceScore,
    publishedAt: publishedAt ?? this.publishedAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    isRead: isRead ?? this.isRead,
  );
  Article copyWithCompanion(ArticlesCompanion data) {
    return Article(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      titleOriginal: data.titleOriginal.present
          ? data.titleOriginal.value
          : this.titleOriginal,
      summary: data.summary.present ? data.summary.value : this.summary,
      summaryOriginal: data.summaryOriginal.present
          ? data.summaryOriginal.value
          : this.summaryOriginal,
      content: data.content.present ? data.content.value : this.content,
      editorialTitle: data.editorialTitle.present
          ? data.editorialTitle.value
          : this.editorialTitle,
      editorialSummary: data.editorialSummary.present
          ? data.editorialSummary.value
          : this.editorialSummary,
      editorialStyle: data.editorialStyle.present
          ? data.editorialStyle.value
          : this.editorialStyle,
      editorialStatus: data.editorialStatus.present
          ? data.editorialStatus.value
          : this.editorialStatus,
      editorialUpdatedAt: data.editorialUpdatedAt.present
          ? data.editorialUpdatedAt.value
          : this.editorialUpdatedAt,
      language: data.language.present ? data.language.value : this.language,
      url: data.url.present ? data.url.value : this.url,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      category: data.category.present ? data.category.value : this.category,
      importanceScore: data.importanceScore.present
          ? data.importanceScore.value
          : this.importanceScore,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Article(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleOriginal: $titleOriginal, ')
          ..write('summary: $summary, ')
          ..write('summaryOriginal: $summaryOriginal, ')
          ..write('content: $content, ')
          ..write('editorialTitle: $editorialTitle, ')
          ..write('editorialSummary: $editorialSummary, ')
          ..write('editorialStyle: $editorialStyle, ')
          ..write('editorialStatus: $editorialStatus, ')
          ..write('editorialUpdatedAt: $editorialUpdatedAt, ')
          ..write('language: $language, ')
          ..write('url: $url, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceType: $sourceType, ')
          ..write('category: $category, ')
          ..write('importanceScore: $importanceScore, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('isRead: $isRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    titleOriginal,
    summary,
    summaryOriginal,
    content,
    editorialTitle,
    editorialSummary,
    editorialStyle,
    editorialStatus,
    editorialUpdatedAt,
    language,
    url,
    imageUrl,
    sourceId,
    sourceName,
    sourceType,
    category,
    importanceScore,
    publishedAt,
    fetchedAt,
    isBookmarked,
    isRead,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Article &&
          other.id == this.id &&
          other.title == this.title &&
          other.titleOriginal == this.titleOriginal &&
          other.summary == this.summary &&
          other.summaryOriginal == this.summaryOriginal &&
          other.content == this.content &&
          other.editorialTitle == this.editorialTitle &&
          other.editorialSummary == this.editorialSummary &&
          other.editorialStyle == this.editorialStyle &&
          other.editorialStatus == this.editorialStatus &&
          other.editorialUpdatedAt == this.editorialUpdatedAt &&
          other.language == this.language &&
          other.url == this.url &&
          other.imageUrl == this.imageUrl &&
          other.sourceId == this.sourceId &&
          other.sourceName == this.sourceName &&
          other.sourceType == this.sourceType &&
          other.category == this.category &&
          other.importanceScore == this.importanceScore &&
          other.publishedAt == this.publishedAt &&
          other.fetchedAt == this.fetchedAt &&
          other.isBookmarked == this.isBookmarked &&
          other.isRead == this.isRead);
}

class ArticlesCompanion extends UpdateCompanion<Article> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> titleOriginal;
  final Value<String> summary;
  final Value<String?> summaryOriginal;
  final Value<String> content;
  final Value<String?> editorialTitle;
  final Value<String?> editorialSummary;
  final Value<String?> editorialStyle;
  final Value<String?> editorialStatus;
  final Value<int?> editorialUpdatedAt;
  final Value<String?> language;
  final Value<String> url;
  final Value<String?> imageUrl;
  final Value<String> sourceId;
  final Value<String> sourceName;
  final Value<String> sourceType;
  final Value<String> category;
  final Value<int> importanceScore;
  final Value<int> publishedAt;
  final Value<int> fetchedAt;
  final Value<bool> isBookmarked;
  final Value<bool> isRead;
  final Value<int> rowid;
  const ArticlesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.titleOriginal = const Value.absent(),
    this.summary = const Value.absent(),
    this.summaryOriginal = const Value.absent(),
    this.content = const Value.absent(),
    this.editorialTitle = const Value.absent(),
    this.editorialSummary = const Value.absent(),
    this.editorialStyle = const Value.absent(),
    this.editorialStatus = const Value.absent(),
    this.editorialUpdatedAt = const Value.absent(),
    this.language = const Value.absent(),
    this.url = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.category = const Value.absent(),
    this.importanceScore = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.isRead = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticlesCompanion.insert({
    required String id,
    required String title,
    this.titleOriginal = const Value.absent(),
    this.summary = const Value.absent(),
    this.summaryOriginal = const Value.absent(),
    this.content = const Value.absent(),
    this.editorialTitle = const Value.absent(),
    this.editorialSummary = const Value.absent(),
    this.editorialStyle = const Value.absent(),
    this.editorialStatus = const Value.absent(),
    this.editorialUpdatedAt = const Value.absent(),
    this.language = const Value.absent(),
    required String url,
    this.imageUrl = const Value.absent(),
    required String sourceId,
    required String sourceName,
    required String sourceType,
    required String category,
    this.importanceScore = const Value.absent(),
    required int publishedAt,
    required int fetchedAt,
    this.isBookmarked = const Value.absent(),
    this.isRead = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       url = Value(url),
       sourceId = Value(sourceId),
       sourceName = Value(sourceName),
       sourceType = Value(sourceType),
       category = Value(category),
       publishedAt = Value(publishedAt),
       fetchedAt = Value(fetchedAt);
  static Insertable<Article> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? titleOriginal,
    Expression<String>? summary,
    Expression<String>? summaryOriginal,
    Expression<String>? content,
    Expression<String>? editorialTitle,
    Expression<String>? editorialSummary,
    Expression<String>? editorialStyle,
    Expression<String>? editorialStatus,
    Expression<int>? editorialUpdatedAt,
    Expression<String>? language,
    Expression<String>? url,
    Expression<String>? imageUrl,
    Expression<String>? sourceId,
    Expression<String>? sourceName,
    Expression<String>? sourceType,
    Expression<String>? category,
    Expression<int>? importanceScore,
    Expression<int>? publishedAt,
    Expression<int>? fetchedAt,
    Expression<bool>? isBookmarked,
    Expression<bool>? isRead,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (titleOriginal != null) 'title_original': titleOriginal,
      if (summary != null) 'summary': summary,
      if (summaryOriginal != null) 'summary_original': summaryOriginal,
      if (content != null) 'content': content,
      if (editorialTitle != null) 'editorial_title': editorialTitle,
      if (editorialSummary != null) 'editorial_summary': editorialSummary,
      if (editorialStyle != null) 'editorial_style': editorialStyle,
      if (editorialStatus != null) 'editorial_status': editorialStatus,
      if (editorialUpdatedAt != null)
        'editorial_updated_at': editorialUpdatedAt,
      if (language != null) 'language': language,
      if (url != null) 'url': url,
      if (imageUrl != null) 'image_url': imageUrl,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceType != null) 'source_type': sourceType,
      if (category != null) 'category': category,
      if (importanceScore != null) 'importance_score': importanceScore,
      if (publishedAt != null) 'published_at': publishedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (isRead != null) 'is_read': isRead,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticlesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? titleOriginal,
    Value<String>? summary,
    Value<String?>? summaryOriginal,
    Value<String>? content,
    Value<String?>? editorialTitle,
    Value<String?>? editorialSummary,
    Value<String?>? editorialStyle,
    Value<String?>? editorialStatus,
    Value<int?>? editorialUpdatedAt,
    Value<String?>? language,
    Value<String>? url,
    Value<String?>? imageUrl,
    Value<String>? sourceId,
    Value<String>? sourceName,
    Value<String>? sourceType,
    Value<String>? category,
    Value<int>? importanceScore,
    Value<int>? publishedAt,
    Value<int>? fetchedAt,
    Value<bool>? isBookmarked,
    Value<bool>? isRead,
    Value<int>? rowid,
  }) {
    return ArticlesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      titleOriginal: titleOriginal ?? this.titleOriginal,
      summary: summary ?? this.summary,
      summaryOriginal: summaryOriginal ?? this.summaryOriginal,
      content: content ?? this.content,
      editorialTitle: editorialTitle ?? this.editorialTitle,
      editorialSummary: editorialSummary ?? this.editorialSummary,
      editorialStyle: editorialStyle ?? this.editorialStyle,
      editorialStatus: editorialStatus ?? this.editorialStatus,
      editorialUpdatedAt: editorialUpdatedAt ?? this.editorialUpdatedAt,
      language: language ?? this.language,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      sourceId: sourceId ?? this.sourceId,
      sourceName: sourceName ?? this.sourceName,
      sourceType: sourceType ?? this.sourceType,
      category: category ?? this.category,
      importanceScore: importanceScore ?? this.importanceScore,
      publishedAt: publishedAt ?? this.publishedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isRead: isRead ?? this.isRead,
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
    if (titleOriginal.present) {
      map['title_original'] = Variable<String>(titleOriginal.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (summaryOriginal.present) {
      map['summary_original'] = Variable<String>(summaryOriginal.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (editorialTitle.present) {
      map['editorial_title'] = Variable<String>(editorialTitle.value);
    }
    if (editorialSummary.present) {
      map['editorial_summary'] = Variable<String>(editorialSummary.value);
    }
    if (editorialStyle.present) {
      map['editorial_style'] = Variable<String>(editorialStyle.value);
    }
    if (editorialStatus.present) {
      map['editorial_status'] = Variable<String>(editorialStatus.value);
    }
    if (editorialUpdatedAt.present) {
      map['editorial_updated_at'] = Variable<int>(editorialUpdatedAt.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (importanceScore.present) {
      map['importance_score'] = Variable<int>(importanceScore.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<int>(publishedAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleOriginal: $titleOriginal, ')
          ..write('summary: $summary, ')
          ..write('summaryOriginal: $summaryOriginal, ')
          ..write('content: $content, ')
          ..write('editorialTitle: $editorialTitle, ')
          ..write('editorialSummary: $editorialSummary, ')
          ..write('editorialStyle: $editorialStyle, ')
          ..write('editorialStatus: $editorialStatus, ')
          ..write('editorialUpdatedAt: $editorialUpdatedAt, ')
          ..write('language: $language, ')
          ..write('url: $url, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceType: $sourceType, ')
          ..write('category: $category, ')
          ..write('importanceScore: $importanceScore, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('isRead: $isRead, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ArticlesFts extends Table
    with
        TableInfo<ArticlesFts, ArticlesFt>,
        VirtualTableInfo<ArticlesFts, ArticlesFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ArticlesFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [title, summary, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'articles_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArticlesFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ArticlesFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArticlesFt(
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  ArticlesFts createAlias(String alias) {
    return ArticlesFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(title, summary, content, content=\'articles\', content_rowid=\'rowid\', tokenize=\'unicode61\')';
}

class ArticlesFt extends DataClass implements Insertable<ArticlesFt> {
  final String title;
  final String summary;
  final String content;
  const ArticlesFt({
    required this.title,
    required this.summary,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['content'] = Variable<String>(content);
    return map;
  }

  ArticlesFtsCompanion toCompanion(bool nullToAbsent) {
    return ArticlesFtsCompanion(
      title: Value(title),
      summary: Value(summary),
      content: Value(content),
    );
  }

  factory ArticlesFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArticlesFt(
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'content': serializer.toJson<String>(content),
    };
  }

  ArticlesFt copyWith({String? title, String? summary, String? content}) =>
      ArticlesFt(
        title: title ?? this.title,
        summary: summary ?? this.summary,
        content: content ?? this.content,
      );
  ArticlesFt copyWithCompanion(ArticlesFtsCompanion data) {
    return ArticlesFt(
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesFt(')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(title, summary, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArticlesFt &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.content == this.content);
}

class ArticlesFtsCompanion extends UpdateCompanion<ArticlesFt> {
  final Value<String> title;
  final Value<String> summary;
  final Value<String> content;
  final Value<int> rowid;
  const ArticlesFtsCompanion({
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArticlesFtsCompanion.insert({
    required String title,
    required String summary,
    required String content,
    this.rowid = const Value.absent(),
  }) : title = Value(title),
       summary = Value(summary),
       content = Value(content);
  static Insertable<ArticlesFt> custom({
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArticlesFtsCompanion copyWith({
    Value<String>? title,
    Value<String>? summary,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return ArticlesFtsCompanion(
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArticlesFtsCompanion(')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SocialPosts extends Table with TableInfo<SocialPosts, SocialPost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SocialPosts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  late final GeneratedColumn<int> publishedAt = GeneratedColumn<int>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    url,
    imageUrl,
    sourceId,
    sourceName,
    sourceType,
    publishedAt,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'social_posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SocialPost> instance, {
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
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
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
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SocialPost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SocialPost(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}published_at'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  SocialPosts createAlias(String alias) {
    return SocialPosts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SocialPost extends DataClass implements Insertable<SocialPost> {
  final String id;
  final String title;
  final String content;
  final String url;
  final String? imageUrl;
  final String sourceId;
  final String sourceName;
  final String sourceType;
  final int publishedAt;
  final int fetchedAt;
  const SocialPost({
    required this.id,
    required this.title,
    required this.content,
    required this.url,
    this.imageUrl,
    required this.sourceId,
    required this.sourceName,
    required this.sourceType,
    required this.publishedAt,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['source_id'] = Variable<String>(sourceId);
    map['source_name'] = Variable<String>(sourceName);
    map['source_type'] = Variable<String>(sourceType);
    map['published_at'] = Variable<int>(publishedAt);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  SocialPostsCompanion toCompanion(bool nullToAbsent) {
    return SocialPostsCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      url: Value(url),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      sourceId: Value(sourceId),
      sourceName: Value(sourceName),
      sourceType: Value(sourceType),
      publishedAt: Value(publishedAt),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory SocialPost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SocialPost(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      url: serializer.fromJson<String>(json['url']),
      imageUrl: serializer.fromJson<String?>(json['image_url']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      sourceName: serializer.fromJson<String>(json['source_name']),
      sourceType: serializer.fromJson<String>(json['source_type']),
      publishedAt: serializer.fromJson<int>(json['published_at']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'url': serializer.toJson<String>(url),
      'image_url': serializer.toJson<String?>(imageUrl),
      'source_id': serializer.toJson<String>(sourceId),
      'source_name': serializer.toJson<String>(sourceName),
      'source_type': serializer.toJson<String>(sourceType),
      'published_at': serializer.toJson<int>(publishedAt),
      'fetched_at': serializer.toJson<int>(fetchedAt),
    };
  }

  SocialPost copyWith({
    String? id,
    String? title,
    String? content,
    String? url,
    Value<String?> imageUrl = const Value.absent(),
    String? sourceId,
    String? sourceName,
    String? sourceType,
    int? publishedAt,
    int? fetchedAt,
  }) => SocialPost(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    url: url ?? this.url,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    sourceId: sourceId ?? this.sourceId,
    sourceName: sourceName ?? this.sourceName,
    sourceType: sourceType ?? this.sourceType,
    publishedAt: publishedAt ?? this.publishedAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  SocialPost copyWithCompanion(SocialPostsCompanion data) {
    return SocialPost(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      url: data.url.present ? data.url.value : this.url,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SocialPost(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('url: $url, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceType: $sourceType, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    url,
    imageUrl,
    sourceId,
    sourceName,
    sourceType,
    publishedAt,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SocialPost &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.url == this.url &&
          other.imageUrl == this.imageUrl &&
          other.sourceId == this.sourceId &&
          other.sourceName == this.sourceName &&
          other.sourceType == this.sourceType &&
          other.publishedAt == this.publishedAt &&
          other.fetchedAt == this.fetchedAt);
}

class SocialPostsCompanion extends UpdateCompanion<SocialPost> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> content;
  final Value<String> url;
  final Value<String?> imageUrl;
  final Value<String> sourceId;
  final Value<String> sourceName;
  final Value<String> sourceType;
  final Value<int> publishedAt;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const SocialPostsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.url = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SocialPostsCompanion.insert({
    required String id,
    required String title,
    this.content = const Value.absent(),
    required String url,
    this.imageUrl = const Value.absent(),
    required String sourceId,
    required String sourceName,
    required String sourceType,
    required int publishedAt,
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       url = Value(url),
       sourceId = Value(sourceId),
       sourceName = Value(sourceName),
       sourceType = Value(sourceType),
       publishedAt = Value(publishedAt),
       fetchedAt = Value(fetchedAt);
  static Insertable<SocialPost> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? url,
    Expression<String>? imageUrl,
    Expression<String>? sourceId,
    Expression<String>? sourceName,
    Expression<String>? sourceType,
    Expression<int>? publishedAt,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (url != null) 'url': url,
      if (imageUrl != null) 'image_url': imageUrl,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceName != null) 'source_name': sourceName,
      if (sourceType != null) 'source_type': sourceType,
      if (publishedAt != null) 'published_at': publishedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SocialPostsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? content,
    Value<String>? url,
    Value<String?>? imageUrl,
    Value<String>? sourceId,
    Value<String>? sourceName,
    Value<String>? sourceType,
    Value<int>? publishedAt,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return SocialPostsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      sourceId: sourceId ?? this.sourceId,
      sourceName: sourceName ?? this.sourceName,
      sourceType: sourceType ?? this.sourceType,
      publishedAt: publishedAt ?? this.publishedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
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
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<int>(publishedAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SocialPostsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('url: $url, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceName: $sourceName, ')
          ..write('sourceType: $sourceType, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sources extends Table with TableInfo<Sources, Source> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _cloudEnabledMeta = const VerificationMeta(
    'cloudEnabled',
  );
  late final GeneratedColumn<bool> cloudEnabled = GeneratedColumn<bool>(
    'cloud_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _localEnabledMeta = const VerificationMeta(
    'localEnabled',
  );
  late final GeneratedColumn<bool> localEnabled = GeneratedColumn<bool>(
    'local_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    name,
    type,
    url,
    region,
    language,
    cloudEnabled,
    localEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<Source> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('cloud_enabled')) {
      context.handle(
        _cloudEnabledMeta,
        cloudEnabled.isAcceptableOrUnknown(
          data['cloud_enabled']!,
          _cloudEnabledMeta,
        ),
      );
    }
    if (data.containsKey('local_enabled')) {
      context.handle(
        _localEnabledMeta,
        localEnabled.isAcceptableOrUnknown(
          data['local_enabled']!,
          _localEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  Source map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Source(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      cloudEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cloud_enabled'],
      )!,
      localEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local_enabled'],
      )!,
    );
  }

  @override
  Sources createAlias(String alias) {
    return Sources(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Source extends DataClass implements Insertable<Source> {
  final String sourceId;
  final String name;
  final String type;
  final String url;
  final String? region;
  final String? language;
  final bool cloudEnabled;
  final bool localEnabled;
  const Source({
    required this.sourceId,
    required this.name,
    required this.type,
    required this.url,
    this.region,
    this.language,
    required this.cloudEnabled,
    required this.localEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    map['cloud_enabled'] = Variable<bool>(cloudEnabled);
    map['local_enabled'] = Variable<bool>(localEnabled);
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      sourceId: Value(sourceId),
      name: Value(name),
      type: Value(type),
      url: Value(url),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      cloudEnabled: Value(cloudEnabled),
      localEnabled: Value(localEnabled),
    );
  }

  factory Source.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Source(
      sourceId: serializer.fromJson<String>(json['source_id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      url: serializer.fromJson<String>(json['url']),
      region: serializer.fromJson<String?>(json['region']),
      language: serializer.fromJson<String?>(json['language']),
      cloudEnabled: serializer.fromJson<bool>(json['cloud_enabled']),
      localEnabled: serializer.fromJson<bool>(json['local_enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'url': serializer.toJson<String>(url),
      'region': serializer.toJson<String?>(region),
      'language': serializer.toJson<String?>(language),
      'cloud_enabled': serializer.toJson<bool>(cloudEnabled),
      'local_enabled': serializer.toJson<bool>(localEnabled),
    };
  }

  Source copyWith({
    String? sourceId,
    String? name,
    String? type,
    String? url,
    Value<String?> region = const Value.absent(),
    Value<String?> language = const Value.absent(),
    bool? cloudEnabled,
    bool? localEnabled,
  }) => Source(
    sourceId: sourceId ?? this.sourceId,
    name: name ?? this.name,
    type: type ?? this.type,
    url: url ?? this.url,
    region: region.present ? region.value : this.region,
    language: language.present ? language.value : this.language,
    cloudEnabled: cloudEnabled ?? this.cloudEnabled,
    localEnabled: localEnabled ?? this.localEnabled,
  );
  Source copyWithCompanion(SourcesCompanion data) {
    return Source(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      url: data.url.present ? data.url.value : this.url,
      region: data.region.present ? data.region.value : this.region,
      language: data.language.present ? data.language.value : this.language,
      cloudEnabled: data.cloudEnabled.present
          ? data.cloudEnabled.value
          : this.cloudEnabled,
      localEnabled: data.localEnabled.present
          ? data.localEnabled.value
          : this.localEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Source(')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('url: $url, ')
          ..write('region: $region, ')
          ..write('language: $language, ')
          ..write('cloudEnabled: $cloudEnabled, ')
          ..write('localEnabled: $localEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    name,
    type,
    url,
    region,
    language,
    cloudEnabled,
    localEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Source &&
          other.sourceId == this.sourceId &&
          other.name == this.name &&
          other.type == this.type &&
          other.url == this.url &&
          other.region == this.region &&
          other.language == this.language &&
          other.cloudEnabled == this.cloudEnabled &&
          other.localEnabled == this.localEnabled);
}

class SourcesCompanion extends UpdateCompanion<Source> {
  final Value<String> sourceId;
  final Value<String> name;
  final Value<String> type;
  final Value<String> url;
  final Value<String?> region;
  final Value<String?> language;
  final Value<bool> cloudEnabled;
  final Value<bool> localEnabled;
  final Value<int> rowid;
  const SourcesCompanion({
    this.sourceId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.url = const Value.absent(),
    this.region = const Value.absent(),
    this.language = const Value.absent(),
    this.cloudEnabled = const Value.absent(),
    this.localEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourcesCompanion.insert({
    required String sourceId,
    required String name,
    required String type,
    required String url,
    this.region = const Value.absent(),
    this.language = const Value.absent(),
    this.cloudEnabled = const Value.absent(),
    this.localEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       name = Value(name),
       type = Value(type),
       url = Value(url);
  static Insertable<Source> custom({
    Expression<String>? sourceId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? url,
    Expression<String>? region,
    Expression<String>? language,
    Expression<bool>? cloudEnabled,
    Expression<bool>? localEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (url != null) 'url': url,
      if (region != null) 'region': region,
      if (language != null) 'language': language,
      if (cloudEnabled != null) 'cloud_enabled': cloudEnabled,
      if (localEnabled != null) 'local_enabled': localEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourcesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? name,
    Value<String>? type,
    Value<String>? url,
    Value<String?>? region,
    Value<String?>? language,
    Value<bool>? cloudEnabled,
    Value<bool>? localEnabled,
    Value<int>? rowid,
  }) {
    return SourcesCompanion(
      sourceId: sourceId ?? this.sourceId,
      name: name ?? this.name,
      type: type ?? this.type,
      url: url ?? this.url,
      region: region ?? this.region,
      language: language ?? this.language,
      cloudEnabled: cloudEnabled ?? this.cloudEnabled,
      localEnabled: localEnabled ?? this.localEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (cloudEnabled.present) {
      map['cloud_enabled'] = Variable<bool>(cloudEnabled.value);
    }
    if (localEnabled.present) {
      map['local_enabled'] = Variable<bool>(localEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('url: $url, ')
          ..write('region: $region, ')
          ..write('language: $language, ')
          ..write('cloudEnabled: $cloudEnabled, ')
          ..write('localEnabled: $localEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CustomSources extends Table with TableInfo<CustomSources, CustomSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CustomSources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, name, url, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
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
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  CustomSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomSource(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  CustomSources createAlias(String alias) {
    return CustomSources(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CustomSource extends DataClass implements Insertable<CustomSource> {
  final String sourceId;
  final String name;
  final String url;
  final int createdAt;
  const CustomSource({
    required this.sourceId,
    required this.name,
    required this.url,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CustomSourcesCompanion toCompanion(bool nullToAbsent) {
    return CustomSourcesCompanion(
      sourceId: Value(sourceId),
      name: Value(name),
      url: Value(url),
      createdAt: Value(createdAt),
    );
  }

  factory CustomSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomSource(
      sourceId: serializer.fromJson<String>(json['source_id']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  CustomSource copyWith({
    String? sourceId,
    String? name,
    String? url,
    int? createdAt,
  }) => CustomSource(
    sourceId: sourceId ?? this.sourceId,
    name: name ?? this.name,
    url: url ?? this.url,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomSource copyWithCompanion(CustomSourcesCompanion data) {
    return CustomSource(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomSource(')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, name, url, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomSource &&
          other.sourceId == this.sourceId &&
          other.name == this.name &&
          other.url == this.url &&
          other.createdAt == this.createdAt);
}

class CustomSourcesCompanion extends UpdateCompanion<CustomSource> {
  final Value<String> sourceId;
  final Value<String> name;
  final Value<String> url;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CustomSourcesCompanion({
    this.sourceId = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomSourcesCompanion.insert({
    required String sourceId,
    required String name,
    required String url,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       name = Value(name),
       url = Value(url),
       createdAt = Value(createdAt);
  static Insertable<CustomSource> custom({
    Expression<String>? sourceId,
    Expression<String>? name,
    Expression<String>? url,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomSourcesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? name,
    Value<String>? url,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomSourcesCompanion(
      sourceId: sourceId ?? this.sourceId,
      name: name ?? this.name,
      url: url ?? this.url,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomSourcesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PriorityKeywords extends Table
    with TableInfo<PriorityKeywords, PriorityKeyword> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PriorityKeywords(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _boostScoreMeta = const VerificationMeta(
    'boostScore',
  );
  late final GeneratedColumn<double> boostScore = GeneratedColumn<double>(
    'boost_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1.0',
    defaultValue: const CustomExpression('1.0'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, term, boostScore, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'priority_keywords';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriorityKeyword> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('boost_score')) {
      context.handle(
        _boostScoreMeta,
        boostScore.isAcceptableOrUnknown(data['boost_score']!, _boostScoreMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {term},
  ];
  @override
  PriorityKeyword map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriorityKeyword(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      boostScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}boost_score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  PriorityKeywords createAlias(String alias) {
    return PriorityKeywords(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(term)'];
  @override
  bool get dontWriteConstraints => true;
}

class PriorityKeyword extends DataClass implements Insertable<PriorityKeyword> {
  final int id;
  final String term;
  final double boostScore;
  final int createdAt;
  const PriorityKeyword({
    required this.id,
    required this.term,
    required this.boostScore,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['term'] = Variable<String>(term);
    map['boost_score'] = Variable<double>(boostScore);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PriorityKeywordsCompanion toCompanion(bool nullToAbsent) {
    return PriorityKeywordsCompanion(
      id: Value(id),
      term: Value(term),
      boostScore: Value(boostScore),
      createdAt: Value(createdAt),
    );
  }

  factory PriorityKeyword.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriorityKeyword(
      id: serializer.fromJson<int>(json['id']),
      term: serializer.fromJson<String>(json['term']),
      boostScore: serializer.fromJson<double>(json['boost_score']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'term': serializer.toJson<String>(term),
      'boost_score': serializer.toJson<double>(boostScore),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  PriorityKeyword copyWith({
    int? id,
    String? term,
    double? boostScore,
    int? createdAt,
  }) => PriorityKeyword(
    id: id ?? this.id,
    term: term ?? this.term,
    boostScore: boostScore ?? this.boostScore,
    createdAt: createdAt ?? this.createdAt,
  );
  PriorityKeyword copyWithCompanion(PriorityKeywordsCompanion data) {
    return PriorityKeyword(
      id: data.id.present ? data.id.value : this.id,
      term: data.term.present ? data.term.value : this.term,
      boostScore: data.boostScore.present
          ? data.boostScore.value
          : this.boostScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriorityKeyword(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('boostScore: $boostScore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, term, boostScore, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriorityKeyword &&
          other.id == this.id &&
          other.term == this.term &&
          other.boostScore == this.boostScore &&
          other.createdAt == this.createdAt);
}

class PriorityKeywordsCompanion extends UpdateCompanion<PriorityKeyword> {
  final Value<int> id;
  final Value<String> term;
  final Value<double> boostScore;
  final Value<int> createdAt;
  const PriorityKeywordsCompanion({
    this.id = const Value.absent(),
    this.term = const Value.absent(),
    this.boostScore = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PriorityKeywordsCompanion.insert({
    this.id = const Value.absent(),
    required String term,
    this.boostScore = const Value.absent(),
    required int createdAt,
  }) : term = Value(term),
       createdAt = Value(createdAt);
  static Insertable<PriorityKeyword> custom({
    Expression<int>? id,
    Expression<String>? term,
    Expression<double>? boostScore,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (term != null) 'term': term,
      if (boostScore != null) 'boost_score': boostScore,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PriorityKeywordsCompanion copyWith({
    Value<int>? id,
    Value<String>? term,
    Value<double>? boostScore,
    Value<int>? createdAt,
  }) {
    return PriorityKeywordsCompanion(
      id: id ?? this.id,
      term: term ?? this.term,
      boostScore: boostScore ?? this.boostScore,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (boostScore.present) {
      map['boost_score'] = Variable<double>(boostScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriorityKeywordsCompanion(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('boostScore: $boostScore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class UserInterestWeights extends Table
    with TableInfo<UserInterestWeights, UserInterestWeight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UserInterestWeights(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _termTypeMeta = const VerificationMeta(
    'termType',
  );
  late final GeneratedColumn<String> termType = GeneratedColumn<String>(
    'term_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [term, termType, weight, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_interest_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserInterestWeight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('term_type')) {
      context.handle(
        _termTypeMeta,
        termType.isAcceptableOrUnknown(data['term_type']!, _termTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_termTypeMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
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
  Set<GeneratedColumn> get $primaryKey => {term, termType};
  @override
  UserInterestWeight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserInterestWeight(
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      termType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_type'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  UserInterestWeights createAlias(String alias) {
    return UserInterestWeights(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(term, term_type)'];
  @override
  bool get dontWriteConstraints => true;
}

class UserInterestWeight extends DataClass
    implements Insertable<UserInterestWeight> {
  final String term;
  final String termType;
  final double weight;
  final int updatedAt;
  const UserInterestWeight({
    required this.term,
    required this.termType,
    required this.weight,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['term'] = Variable<String>(term);
    map['term_type'] = Variable<String>(termType);
    map['weight'] = Variable<double>(weight);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserInterestWeightsCompanion toCompanion(bool nullToAbsent) {
    return UserInterestWeightsCompanion(
      term: Value(term),
      termType: Value(termType),
      weight: Value(weight),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserInterestWeight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserInterestWeight(
      term: serializer.fromJson<String>(json['term']),
      termType: serializer.fromJson<String>(json['term_type']),
      weight: serializer.fromJson<double>(json['weight']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'term': serializer.toJson<String>(term),
      'term_type': serializer.toJson<String>(termType),
      'weight': serializer.toJson<double>(weight),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  UserInterestWeight copyWith({
    String? term,
    String? termType,
    double? weight,
    int? updatedAt,
  }) => UserInterestWeight(
    term: term ?? this.term,
    termType: termType ?? this.termType,
    weight: weight ?? this.weight,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserInterestWeight copyWithCompanion(UserInterestWeightsCompanion data) {
    return UserInterestWeight(
      term: data.term.present ? data.term.value : this.term,
      termType: data.termType.present ? data.termType.value : this.termType,
      weight: data.weight.present ? data.weight.value : this.weight,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserInterestWeight(')
          ..write('term: $term, ')
          ..write('termType: $termType, ')
          ..write('weight: $weight, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(term, termType, weight, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserInterestWeight &&
          other.term == this.term &&
          other.termType == this.termType &&
          other.weight == this.weight &&
          other.updatedAt == this.updatedAt);
}

class UserInterestWeightsCompanion extends UpdateCompanion<UserInterestWeight> {
  final Value<String> term;
  final Value<String> termType;
  final Value<double> weight;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const UserInterestWeightsCompanion({
    this.term = const Value.absent(),
    this.termType = const Value.absent(),
    this.weight = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserInterestWeightsCompanion.insert({
    required String term,
    required String termType,
    this.weight = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : term = Value(term),
       termType = Value(termType),
       updatedAt = Value(updatedAt);
  static Insertable<UserInterestWeight> custom({
    Expression<String>? term,
    Expression<String>? termType,
    Expression<double>? weight,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (term != null) 'term': term,
      if (termType != null) 'term_type': termType,
      if (weight != null) 'weight': weight,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserInterestWeightsCompanion copyWith({
    Value<String>? term,
    Value<String>? termType,
    Value<double>? weight,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserInterestWeightsCompanion(
      term: term ?? this.term,
      termType: termType ?? this.termType,
      weight: weight ?? this.weight,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (termType.present) {
      map['term_type'] = Variable<String>(termType.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserInterestWeightsCompanion(')
          ..write('term: $term, ')
          ..write('termType: $termType, ')
          ..write('weight: $weight, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class UserFeedbackEvents extends Table
    with TableInfo<UserFeedbackEvents, UserFeedbackEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UserFeedbackEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _eventKeyMeta = const VerificationMeta(
    'eventKey',
  );
  late final GeneratedColumn<String> eventKey = GeneratedColumn<String>(
    'event_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _termTypeMeta = const VerificationMeta(
    'termType',
  );
  late final GeneratedColumn<String> termType = GeneratedColumn<String>(
    'term_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _weightDeltaMeta = const VerificationMeta(
    'weightDelta',
  );
  late final GeneratedColumn<double> weightDelta = GeneratedColumn<double>(
    'weight_delta',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _reversedAtMeta = const VerificationMeta(
    'reversedAt',
  );
  late final GeneratedColumn<int> reversedAt = GeneratedColumn<int>(
    'reversed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isReversedMeta = const VerificationMeta(
    'isReversed',
  );
  late final GeneratedColumn<bool> isReversed = GeneratedColumn<bool>(
    'is_reversed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventKey,
    articleId,
    eventType,
    term,
    termType,
    weightDelta,
    createdAt,
    reversedAt,
    isReversed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_feedback_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserFeedbackEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_key')) {
      context.handle(
        _eventKeyMeta,
        eventKey.isAcceptableOrUnknown(data['event_key']!, _eventKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_eventKeyMeta);
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    }
    if (data.containsKey('term_type')) {
      context.handle(
        _termTypeMeta,
        termType.isAcceptableOrUnknown(data['term_type']!, _termTypeMeta),
      );
    }
    if (data.containsKey('weight_delta')) {
      context.handle(
        _weightDeltaMeta,
        weightDelta.isAcceptableOrUnknown(
          data['weight_delta']!,
          _weightDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightDeltaMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reversed_at')) {
      context.handle(
        _reversedAtMeta,
        reversedAt.isAcceptableOrUnknown(data['reversed_at']!, _reversedAtMeta),
      );
    }
    if (data.containsKey('is_reversed')) {
      context.handle(
        _isReversedMeta,
        isReversed.isAcceptableOrUnknown(data['is_reversed']!, _isReversedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {eventKey},
  ];
  @override
  UserFeedbackEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserFeedbackEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_key'],
      )!,
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      ),
      termType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_type'],
      ),
      weightDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_delta'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      reversedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reversed_at'],
      ),
      isReversed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_reversed'],
      )!,
    );
  }

  @override
  UserFeedbackEvents createAlias(String alias) {
    return UserFeedbackEvents(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(event_key)'];
  @override
  bool get dontWriteConstraints => true;
}

class UserFeedbackEvent extends DataClass
    implements Insertable<UserFeedbackEvent> {
  final int id;
  final String eventKey;
  final String articleId;
  final String eventType;
  final String? term;
  final String? termType;
  final double weightDelta;
  final int createdAt;
  final int? reversedAt;
  final bool isReversed;
  const UserFeedbackEvent({
    required this.id,
    required this.eventKey,
    required this.articleId,
    required this.eventType,
    this.term,
    this.termType,
    required this.weightDelta,
    required this.createdAt,
    this.reversedAt,
    required this.isReversed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_key'] = Variable<String>(eventKey);
    map['article_id'] = Variable<String>(articleId);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || term != null) {
      map['term'] = Variable<String>(term);
    }
    if (!nullToAbsent || termType != null) {
      map['term_type'] = Variable<String>(termType);
    }
    map['weight_delta'] = Variable<double>(weightDelta);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || reversedAt != null) {
      map['reversed_at'] = Variable<int>(reversedAt);
    }
    map['is_reversed'] = Variable<bool>(isReversed);
    return map;
  }

  UserFeedbackEventsCompanion toCompanion(bool nullToAbsent) {
    return UserFeedbackEventsCompanion(
      id: Value(id),
      eventKey: Value(eventKey),
      articleId: Value(articleId),
      eventType: Value(eventType),
      term: term == null && nullToAbsent ? const Value.absent() : Value(term),
      termType: termType == null && nullToAbsent
          ? const Value.absent()
          : Value(termType),
      weightDelta: Value(weightDelta),
      createdAt: Value(createdAt),
      reversedAt: reversedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reversedAt),
      isReversed: Value(isReversed),
    );
  }

  factory UserFeedbackEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserFeedbackEvent(
      id: serializer.fromJson<int>(json['id']),
      eventKey: serializer.fromJson<String>(json['event_key']),
      articleId: serializer.fromJson<String>(json['article_id']),
      eventType: serializer.fromJson<String>(json['event_type']),
      term: serializer.fromJson<String?>(json['term']),
      termType: serializer.fromJson<String?>(json['term_type']),
      weightDelta: serializer.fromJson<double>(json['weight_delta']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      reversedAt: serializer.fromJson<int?>(json['reversed_at']),
      isReversed: serializer.fromJson<bool>(json['is_reversed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'event_key': serializer.toJson<String>(eventKey),
      'article_id': serializer.toJson<String>(articleId),
      'event_type': serializer.toJson<String>(eventType),
      'term': serializer.toJson<String?>(term),
      'term_type': serializer.toJson<String?>(termType),
      'weight_delta': serializer.toJson<double>(weightDelta),
      'created_at': serializer.toJson<int>(createdAt),
      'reversed_at': serializer.toJson<int?>(reversedAt),
      'is_reversed': serializer.toJson<bool>(isReversed),
    };
  }

  UserFeedbackEvent copyWith({
    int? id,
    String? eventKey,
    String? articleId,
    String? eventType,
    Value<String?> term = const Value.absent(),
    Value<String?> termType = const Value.absent(),
    double? weightDelta,
    int? createdAt,
    Value<int?> reversedAt = const Value.absent(),
    bool? isReversed,
  }) => UserFeedbackEvent(
    id: id ?? this.id,
    eventKey: eventKey ?? this.eventKey,
    articleId: articleId ?? this.articleId,
    eventType: eventType ?? this.eventType,
    term: term.present ? term.value : this.term,
    termType: termType.present ? termType.value : this.termType,
    weightDelta: weightDelta ?? this.weightDelta,
    createdAt: createdAt ?? this.createdAt,
    reversedAt: reversedAt.present ? reversedAt.value : this.reversedAt,
    isReversed: isReversed ?? this.isReversed,
  );
  UserFeedbackEvent copyWithCompanion(UserFeedbackEventsCompanion data) {
    return UserFeedbackEvent(
      id: data.id.present ? data.id.value : this.id,
      eventKey: data.eventKey.present ? data.eventKey.value : this.eventKey,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      term: data.term.present ? data.term.value : this.term,
      termType: data.termType.present ? data.termType.value : this.termType,
      weightDelta: data.weightDelta.present
          ? data.weightDelta.value
          : this.weightDelta,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reversedAt: data.reversedAt.present
          ? data.reversedAt.value
          : this.reversedAt,
      isReversed: data.isReversed.present
          ? data.isReversed.value
          : this.isReversed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserFeedbackEvent(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('articleId: $articleId, ')
          ..write('eventType: $eventType, ')
          ..write('term: $term, ')
          ..write('termType: $termType, ')
          ..write('weightDelta: $weightDelta, ')
          ..write('createdAt: $createdAt, ')
          ..write('reversedAt: $reversedAt, ')
          ..write('isReversed: $isReversed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventKey,
    articleId,
    eventType,
    term,
    termType,
    weightDelta,
    createdAt,
    reversedAt,
    isReversed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserFeedbackEvent &&
          other.id == this.id &&
          other.eventKey == this.eventKey &&
          other.articleId == this.articleId &&
          other.eventType == this.eventType &&
          other.term == this.term &&
          other.termType == this.termType &&
          other.weightDelta == this.weightDelta &&
          other.createdAt == this.createdAt &&
          other.reversedAt == this.reversedAt &&
          other.isReversed == this.isReversed);
}

class UserFeedbackEventsCompanion extends UpdateCompanion<UserFeedbackEvent> {
  final Value<int> id;
  final Value<String> eventKey;
  final Value<String> articleId;
  final Value<String> eventType;
  final Value<String?> term;
  final Value<String?> termType;
  final Value<double> weightDelta;
  final Value<int> createdAt;
  final Value<int?> reversedAt;
  final Value<bool> isReversed;
  const UserFeedbackEventsCompanion({
    this.id = const Value.absent(),
    this.eventKey = const Value.absent(),
    this.articleId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.term = const Value.absent(),
    this.termType = const Value.absent(),
    this.weightDelta = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reversedAt = const Value.absent(),
    this.isReversed = const Value.absent(),
  });
  UserFeedbackEventsCompanion.insert({
    this.id = const Value.absent(),
    required String eventKey,
    required String articleId,
    required String eventType,
    this.term = const Value.absent(),
    this.termType = const Value.absent(),
    required double weightDelta,
    required int createdAt,
    this.reversedAt = const Value.absent(),
    this.isReversed = const Value.absent(),
  }) : eventKey = Value(eventKey),
       articleId = Value(articleId),
       eventType = Value(eventType),
       weightDelta = Value(weightDelta),
       createdAt = Value(createdAt);
  static Insertable<UserFeedbackEvent> custom({
    Expression<int>? id,
    Expression<String>? eventKey,
    Expression<String>? articleId,
    Expression<String>? eventType,
    Expression<String>? term,
    Expression<String>? termType,
    Expression<double>? weightDelta,
    Expression<int>? createdAt,
    Expression<int>? reversedAt,
    Expression<bool>? isReversed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventKey != null) 'event_key': eventKey,
      if (articleId != null) 'article_id': articleId,
      if (eventType != null) 'event_type': eventType,
      if (term != null) 'term': term,
      if (termType != null) 'term_type': termType,
      if (weightDelta != null) 'weight_delta': weightDelta,
      if (createdAt != null) 'created_at': createdAt,
      if (reversedAt != null) 'reversed_at': reversedAt,
      if (isReversed != null) 'is_reversed': isReversed,
    });
  }

  UserFeedbackEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventKey,
    Value<String>? articleId,
    Value<String>? eventType,
    Value<String?>? term,
    Value<String?>? termType,
    Value<double>? weightDelta,
    Value<int>? createdAt,
    Value<int?>? reversedAt,
    Value<bool>? isReversed,
  }) {
    return UserFeedbackEventsCompanion(
      id: id ?? this.id,
      eventKey: eventKey ?? this.eventKey,
      articleId: articleId ?? this.articleId,
      eventType: eventType ?? this.eventType,
      term: term ?? this.term,
      termType: termType ?? this.termType,
      weightDelta: weightDelta ?? this.weightDelta,
      createdAt: createdAt ?? this.createdAt,
      reversedAt: reversedAt ?? this.reversedAt,
      isReversed: isReversed ?? this.isReversed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventKey.present) {
      map['event_key'] = Variable<String>(eventKey.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (termType.present) {
      map['term_type'] = Variable<String>(termType.value);
    }
    if (weightDelta.present) {
      map['weight_delta'] = Variable<double>(weightDelta.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (reversedAt.present) {
      map['reversed_at'] = Variable<int>(reversedAt.value);
    }
    if (isReversed.present) {
      map['is_reversed'] = Variable<bool>(isReversed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserFeedbackEventsCompanion(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('articleId: $articleId, ')
          ..write('eventType: $eventType, ')
          ..write('term: $term, ')
          ..write('termType: $termType, ')
          ..write('weightDelta: $weightDelta, ')
          ..write('createdAt: $createdAt, ')
          ..write('reversedAt: $reversedAt, ')
          ..write('isReversed: $isReversed')
          ..write(')'))
        .toString();
  }
}

class HiddenArticles extends Table
    with TableInfo<HiddenArticles, HiddenArticle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HiddenArticles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [articleId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hidden_articles';
  @override
  VerificationContext validateIntegrity(
    Insertable<HiddenArticle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_articleIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {articleId};
  @override
  HiddenArticle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HiddenArticle(
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  HiddenArticles createAlias(String alias) {
    return HiddenArticles(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class HiddenArticle extends DataClass implements Insertable<HiddenArticle> {
  final String articleId;
  final int createdAt;
  const HiddenArticle({required this.articleId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['article_id'] = Variable<String>(articleId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  HiddenArticlesCompanion toCompanion(bool nullToAbsent) {
    return HiddenArticlesCompanion(
      articleId: Value(articleId),
      createdAt: Value(createdAt),
    );
  }

  factory HiddenArticle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HiddenArticle(
      articleId: serializer.fromJson<String>(json['article_id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'article_id': serializer.toJson<String>(articleId),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  HiddenArticle copyWith({String? articleId, int? createdAt}) => HiddenArticle(
    articleId: articleId ?? this.articleId,
    createdAt: createdAt ?? this.createdAt,
  );
  HiddenArticle copyWithCompanion(HiddenArticlesCompanion data) {
    return HiddenArticle(
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HiddenArticle(')
          ..write('articleId: $articleId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(articleId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HiddenArticle &&
          other.articleId == this.articleId &&
          other.createdAt == this.createdAt);
}

class HiddenArticlesCompanion extends UpdateCompanion<HiddenArticle> {
  final Value<String> articleId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const HiddenArticlesCompanion({
    this.articleId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HiddenArticlesCompanion.insert({
    required String articleId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : articleId = Value(articleId),
       createdAt = Value(createdAt);
  static Insertable<HiddenArticle> custom({
    Expression<String>? articleId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (articleId != null) 'article_id': articleId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HiddenArticlesCompanion copyWith({
    Value<String>? articleId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return HiddenArticlesCompanion(
      articleId: articleId ?? this.articleId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HiddenArticlesCompanion(')
          ..write('articleId: $articleId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppNotifications extends Table
    with TableInfo<AppNotifications, AppNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppNotifications(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _articleIdMeta = const VerificationMeta(
    'articleId',
  );
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
    'article_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'manual\'',
    defaultValue: const CustomExpression('\'manual\''),
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    category,
    articleId,
    link,
    kind,
    isRead,
    createdAt,
    receivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppNotification> instance, {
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
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('article_id')) {
      context.handle(
        _articleIdMeta,
        articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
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
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppNotification(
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
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      articleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}article_id'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
    );
  }

  @override
  AppNotifications createAlias(String alias) {
    return AppNotifications(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AppNotification extends DataClass implements Insertable<AppNotification> {
  final String id;
  final String title;
  final String body;
  final String? category;
  final String? articleId;
  final String? link;
  final String kind;
  final bool isRead;
  final int createdAt;
  final int receivedAt;
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.category,
    this.articleId,
    this.link,
    required this.kind,
    required this.isRead,
    required this.createdAt,
    required this.receivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || articleId != null) {
      map['article_id'] = Variable<String>(articleId);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    map['kind'] = Variable<String>(kind);
    map['is_read'] = Variable<bool>(isRead);
    map['created_at'] = Variable<int>(createdAt);
    map['received_at'] = Variable<int>(receivedAt);
    return map;
  }

  AppNotificationsCompanion toCompanion(bool nullToAbsent) {
    return AppNotificationsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      articleId: articleId == null && nullToAbsent
          ? const Value.absent()
          : Value(articleId),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      kind: Value(kind),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
      receivedAt: Value(receivedAt),
    );
  }

  factory AppNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppNotification(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      category: serializer.fromJson<String?>(json['category']),
      articleId: serializer.fromJson<String?>(json['article_id']),
      link: serializer.fromJson<String?>(json['link']),
      kind: serializer.fromJson<String>(json['kind']),
      isRead: serializer.fromJson<bool>(json['is_read']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      receivedAt: serializer.fromJson<int>(json['received_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'category': serializer.toJson<String?>(category),
      'article_id': serializer.toJson<String?>(articleId),
      'link': serializer.toJson<String?>(link),
      'kind': serializer.toJson<String>(kind),
      'is_read': serializer.toJson<bool>(isRead),
      'created_at': serializer.toJson<int>(createdAt),
      'received_at': serializer.toJson<int>(receivedAt),
    };
  }

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    Value<String?> category = const Value.absent(),
    Value<String?> articleId = const Value.absent(),
    Value<String?> link = const Value.absent(),
    String? kind,
    bool? isRead,
    int? createdAt,
    int? receivedAt,
  }) => AppNotification(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category.present ? category.value : this.category,
    articleId: articleId.present ? articleId.value : this.articleId,
    link: link.present ? link.value : this.link,
    kind: kind ?? this.kind,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt ?? this.createdAt,
    receivedAt: receivedAt ?? this.receivedAt,
  );
  AppNotification copyWithCompanion(AppNotificationsCompanion data) {
    return AppNotification(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      category: data.category.present ? data.category.value : this.category,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      link: data.link.present ? data.link.value : this.link,
      kind: data.kind.present ? data.kind.value : this.kind,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppNotification(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('articleId: $articleId, ')
          ..write('link: $link, ')
          ..write('kind: $kind, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivedAt: $receivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    body,
    category,
    articleId,
    link,
    kind,
    isRead,
    createdAt,
    receivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppNotification &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.category == this.category &&
          other.articleId == this.articleId &&
          other.link == this.link &&
          other.kind == this.kind &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt &&
          other.receivedAt == this.receivedAt);
}

class AppNotificationsCompanion extends UpdateCompanion<AppNotification> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> category;
  final Value<String?> articleId;
  final Value<String?> link;
  final Value<String> kind;
  final Value<bool> isRead;
  final Value<int> createdAt;
  final Value<int> receivedAt;
  final Value<int> rowid;
  const AppNotificationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.articleId = const Value.absent(),
    this.link = const Value.absent(),
    this.kind = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppNotificationsCompanion.insert({
    required String id,
    required String title,
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.articleId = const Value.absent(),
    this.link = const Value.absent(),
    this.kind = const Value.absent(),
    this.isRead = const Value.absent(),
    required int createdAt,
    required int receivedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       receivedAt = Value(receivedAt);
  static Insertable<AppNotification> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? category,
    Expression<String>? articleId,
    Expression<String>? link,
    Expression<String>? kind,
    Expression<bool>? isRead,
    Expression<int>? createdAt,
    Expression<int>? receivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (category != null) 'category': category,
      if (articleId != null) 'article_id': articleId,
      if (link != null) 'link': link,
      if (kind != null) 'kind': kind,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
      if (receivedAt != null) 'received_at': receivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppNotificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? category,
    Value<String?>? articleId,
    Value<String?>? link,
    Value<String>? kind,
    Value<bool>? isRead,
    Value<int>? createdAt,
    Value<int>? receivedAt,
    Value<int>? rowid,
  }) {
    return AppNotificationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      articleId: articleId ?? this.articleId,
      link: link ?? this.link,
      kind: kind ?? this.kind,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      receivedAt: receivedAt ?? this.receivedAt,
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
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('articleId: $articleId, ')
          ..write('link: $link, ')
          ..write('kind: $kind, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Articles articles = Articles(this);
  late final Index articlesCategoryIdx = Index(
    'articles_category_idx',
    'CREATE INDEX articles_category_idx ON articles (category)',
  );
  late final Index articlesPublishedIdx = Index(
    'articles_published_idx',
    'CREATE INDEX articles_published_idx ON articles (published_at)',
  );
  late final Index articlesSourceIdx = Index(
    'articles_source_idx',
    'CREATE INDEX articles_source_idx ON articles (source_name)',
  );
  late final Index articlesBookmarkedIdx = Index(
    'articles_bookmarked_idx',
    'CREATE INDEX articles_bookmarked_idx ON articles (is_bookmarked)',
  );
  late final Index articlesReadIdx = Index(
    'articles_read_idx',
    'CREATE INDEX articles_read_idx ON articles (is_read)',
  );
  late final ArticlesFts articlesFts = ArticlesFts(this);
  late final Trigger articlesAi = Trigger(
    'CREATE TRIGGER articles_ai AFTER INSERT ON articles BEGIN INSERT INTO articles_fts ("rowid", title, summary, content) VALUES (new."rowid", new.title, new.summary, new.content);END',
    'articles_ai',
  );
  late final Trigger articlesAd = Trigger(
    'CREATE TRIGGER articles_ad AFTER DELETE ON articles BEGIN INSERT INTO articles_fts (articles_fts, "rowid", title, summary, content) VALUES (\'delete\', old."rowid", old.title, old.summary, old.content);END',
    'articles_ad',
  );
  late final Trigger articlesAu = Trigger(
    'CREATE TRIGGER articles_au AFTER UPDATE ON articles BEGIN INSERT INTO articles_fts (articles_fts, "rowid", title, summary, content) VALUES (\'delete\', old."rowid", old.title, old.summary, old.content);INSERT INTO articles_fts ("rowid", title, summary, content) VALUES (new."rowid", new.title, new.summary, new.content);END',
    'articles_au',
  );
  late final SocialPosts socialPosts = SocialPosts(this);
  late final Index socialPublishedIdx = Index(
    'social_published_idx',
    'CREATE INDEX social_published_idx ON social_posts (published_at)',
  );
  late final Index socialTypeIdx = Index(
    'social_type_idx',
    'CREATE INDEX social_type_idx ON social_posts (source_type)',
  );
  late final Sources sources = Sources(this);
  late final CustomSources customSources = CustomSources(this);
  late final PriorityKeywords priorityKeywords = PriorityKeywords(this);
  late final UserInterestWeights userInterestWeights = UserInterestWeights(
    this,
  );
  late final Index interestsWeightIdx = Index(
    'interests_weight_idx',
    'CREATE INDEX interests_weight_idx ON user_interest_weights (weight)',
  );
  late final UserFeedbackEvents userFeedbackEvents = UserFeedbackEvents(this);
  late final Index feedbackArticleIdx = Index(
    'feedback_article_idx',
    'CREATE INDEX feedback_article_idx ON user_feedback_events (article_id)',
  );
  late final Index feedbackCreatedIdx = Index(
    'feedback_created_idx',
    'CREATE INDEX feedback_created_idx ON user_feedback_events (created_at)',
  );
  late final HiddenArticles hiddenArticles = HiddenArticles(this);
  late final AppNotifications appNotifications = AppNotifications(this);
  late final Index appNotificationsCreatedIdx = Index(
    'app_notifications_created_idx',
    'CREATE INDEX app_notifications_created_idx ON app_notifications (created_at)',
  );
  late final Index appNotificationsReadIdx = Index(
    'app_notifications_read_idx',
    'CREATE INDEX app_notifications_read_idx ON app_notifications (is_read)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    articles,
    articlesCategoryIdx,
    articlesPublishedIdx,
    articlesSourceIdx,
    articlesBookmarkedIdx,
    articlesReadIdx,
    articlesFts,
    articlesAi,
    articlesAd,
    articlesAu,
    socialPosts,
    socialPublishedIdx,
    socialTypeIdx,
    sources,
    customSources,
    priorityKeywords,
    userInterestWeights,
    interestsWeightIdx,
    userFeedbackEvents,
    feedbackArticleIdx,
    feedbackCreatedIdx,
    hiddenArticles,
    appNotifications,
    appNotificationsCreatedIdx,
    appNotificationsReadIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('articles_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('articles_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'articles',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('articles_fts', kind: UpdateKind.insert)],
    ),
  ]);
}

typedef $ArticlesCreateCompanionBuilder =
    ArticlesCompanion Function({
      required String id,
      required String title,
      Value<String?> titleOriginal,
      Value<String> summary,
      Value<String?> summaryOriginal,
      Value<String> content,
      Value<String?> editorialTitle,
      Value<String?> editorialSummary,
      Value<String?> editorialStyle,
      Value<String?> editorialStatus,
      Value<int?> editorialUpdatedAt,
      Value<String?> language,
      required String url,
      Value<String?> imageUrl,
      required String sourceId,
      required String sourceName,
      required String sourceType,
      required String category,
      Value<int> importanceScore,
      required int publishedAt,
      required int fetchedAt,
      Value<bool> isBookmarked,
      Value<bool> isRead,
      Value<int> rowid,
    });
typedef $ArticlesUpdateCompanionBuilder =
    ArticlesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> titleOriginal,
      Value<String> summary,
      Value<String?> summaryOriginal,
      Value<String> content,
      Value<String?> editorialTitle,
      Value<String?> editorialSummary,
      Value<String?> editorialStyle,
      Value<String?> editorialStatus,
      Value<int?> editorialUpdatedAt,
      Value<String?> language,
      Value<String> url,
      Value<String?> imageUrl,
      Value<String> sourceId,
      Value<String> sourceName,
      Value<String> sourceType,
      Value<String> category,
      Value<int> importanceScore,
      Value<int> publishedAt,
      Value<int> fetchedAt,
      Value<bool> isBookmarked,
      Value<bool> isRead,
      Value<int> rowid,
    });

class $ArticlesFilterComposer extends Composer<_$AppDatabase, Articles> {
  $ArticlesFilterComposer({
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

  ColumnFilters<String> get titleOriginal => $composableBuilder(
    column: $table.titleOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryOriginal => $composableBuilder(
    column: $table.summaryOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editorialTitle => $composableBuilder(
    column: $table.editorialTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editorialSummary => $composableBuilder(
    column: $table.editorialSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editorialStyle => $composableBuilder(
    column: $table.editorialStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editorialStatus => $composableBuilder(
    column: $table.editorialStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editorialUpdatedAt => $composableBuilder(
    column: $table.editorialUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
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

  ColumnFilters<int> get importanceScore => $composableBuilder(
    column: $table.importanceScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $ArticlesOrderingComposer extends Composer<_$AppDatabase, Articles> {
  $ArticlesOrderingComposer({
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

  ColumnOrderings<String> get titleOriginal => $composableBuilder(
    column: $table.titleOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryOriginal => $composableBuilder(
    column: $table.summaryOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editorialTitle => $composableBuilder(
    column: $table.editorialTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editorialSummary => $composableBuilder(
    column: $table.editorialSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editorialStyle => $composableBuilder(
    column: $table.editorialStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editorialStatus => $composableBuilder(
    column: $table.editorialStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editorialUpdatedAt => $composableBuilder(
    column: $table.editorialUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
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

  ColumnOrderings<int> get importanceScore => $composableBuilder(
    column: $table.importanceScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ArticlesAnnotationComposer extends Composer<_$AppDatabase, Articles> {
  $ArticlesAnnotationComposer({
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

  GeneratedColumn<String> get titleOriginal => $composableBuilder(
    column: $table.titleOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get summaryOriginal => $composableBuilder(
    column: $table.summaryOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get editorialTitle => $composableBuilder(
    column: $table.editorialTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editorialSummary => $composableBuilder(
    column: $table.editorialSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editorialStyle => $composableBuilder(
    column: $table.editorialStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editorialStatus => $composableBuilder(
    column: $table.editorialStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get editorialUpdatedAt => $composableBuilder(
    column: $table.editorialUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get importanceScore => $composableBuilder(
    column: $table.importanceScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);
}

class $ArticlesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Articles,
          Article,
          $ArticlesFilterComposer,
          $ArticlesOrderingComposer,
          $ArticlesAnnotationComposer,
          $ArticlesCreateCompanionBuilder,
          $ArticlesUpdateCompanionBuilder,
          (Article, BaseReferences<_$AppDatabase, Articles, Article>),
          Article,
          PrefetchHooks Function()
        > {
  $ArticlesTableManager(_$AppDatabase db, Articles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ArticlesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ArticlesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ArticlesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> titleOriginal = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> summaryOriginal = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> editorialTitle = const Value.absent(),
                Value<String?> editorialSummary = const Value.absent(),
                Value<String?> editorialStyle = const Value.absent(),
                Value<String?> editorialStatus = const Value.absent(),
                Value<int?> editorialUpdatedAt = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> importanceScore = const Value.absent(),
                Value<int> publishedAt = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion(
                id: id,
                title: title,
                titleOriginal: titleOriginal,
                summary: summary,
                summaryOriginal: summaryOriginal,
                content: content,
                editorialTitle: editorialTitle,
                editorialSummary: editorialSummary,
                editorialStyle: editorialStyle,
                editorialStatus: editorialStatus,
                editorialUpdatedAt: editorialUpdatedAt,
                language: language,
                url: url,
                imageUrl: imageUrl,
                sourceId: sourceId,
                sourceName: sourceName,
                sourceType: sourceType,
                category: category,
                importanceScore: importanceScore,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
                isBookmarked: isBookmarked,
                isRead: isRead,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> titleOriginal = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> summaryOriginal = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> editorialTitle = const Value.absent(),
                Value<String?> editorialSummary = const Value.absent(),
                Value<String?> editorialStyle = const Value.absent(),
                Value<String?> editorialStatus = const Value.absent(),
                Value<int?> editorialUpdatedAt = const Value.absent(),
                Value<String?> language = const Value.absent(),
                required String url,
                Value<String?> imageUrl = const Value.absent(),
                required String sourceId,
                required String sourceName,
                required String sourceType,
                required String category,
                Value<int> importanceScore = const Value.absent(),
                required int publishedAt,
                required int fetchedAt,
                Value<bool> isBookmarked = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesCompanion.insert(
                id: id,
                title: title,
                titleOriginal: titleOriginal,
                summary: summary,
                summaryOriginal: summaryOriginal,
                content: content,
                editorialTitle: editorialTitle,
                editorialSummary: editorialSummary,
                editorialStyle: editorialStyle,
                editorialStatus: editorialStatus,
                editorialUpdatedAt: editorialUpdatedAt,
                language: language,
                url: url,
                imageUrl: imageUrl,
                sourceId: sourceId,
                sourceName: sourceName,
                sourceType: sourceType,
                category: category,
                importanceScore: importanceScore,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
                isBookmarked: isBookmarked,
                isRead: isRead,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Articles, Article>(table),
                  BaseReferences<_$AppDatabase, Articles, Article>(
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

typedef $ArticlesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Articles,
      Article,
      $ArticlesFilterComposer,
      $ArticlesOrderingComposer,
      $ArticlesAnnotationComposer,
      $ArticlesCreateCompanionBuilder,
      $ArticlesUpdateCompanionBuilder,
      (Article, BaseReferences<_$AppDatabase, Articles, Article>),
      Article,
      PrefetchHooks Function()
    >;
typedef $ArticlesFtsCreateCompanionBuilder =
    ArticlesFtsCompanion Function({
      required String title,
      required String summary,
      required String content,
      Value<int> rowid,
    });
typedef $ArticlesFtsUpdateCompanionBuilder =
    ArticlesFtsCompanion Function({
      Value<String> title,
      Value<String> summary,
      Value<String> content,
      Value<int> rowid,
    });

class $ArticlesFtsFilterComposer extends Composer<_$AppDatabase, ArticlesFts> {
  $ArticlesFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $ArticlesFtsOrderingComposer
    extends Composer<_$AppDatabase, ArticlesFts> {
  $ArticlesFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ArticlesFtsAnnotationComposer
    extends Composer<_$AppDatabase, ArticlesFts> {
  $ArticlesFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $ArticlesFtsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          ArticlesFts,
          ArticlesFt,
          $ArticlesFtsFilterComposer,
          $ArticlesFtsOrderingComposer,
          $ArticlesFtsAnnotationComposer,
          $ArticlesFtsCreateCompanionBuilder,
          $ArticlesFtsUpdateCompanionBuilder,
          (ArticlesFt, BaseReferences<_$AppDatabase, ArticlesFts, ArticlesFt>),
          ArticlesFt,
          PrefetchHooks Function()
        > {
  $ArticlesFtsTableManager(_$AppDatabase db, ArticlesFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ArticlesFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ArticlesFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ArticlesFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArticlesFtsCompanion(
                title: title,
                summary: summary,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String title,
                required String summary,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => ArticlesFtsCompanion.insert(
                title: title,
                summary: summary,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ArticlesFts, ArticlesFt>(table),
                  BaseReferences<_$AppDatabase, ArticlesFts, ArticlesFt>(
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

typedef $ArticlesFtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ArticlesFts,
      ArticlesFt,
      $ArticlesFtsFilterComposer,
      $ArticlesFtsOrderingComposer,
      $ArticlesFtsAnnotationComposer,
      $ArticlesFtsCreateCompanionBuilder,
      $ArticlesFtsUpdateCompanionBuilder,
      (ArticlesFt, BaseReferences<_$AppDatabase, ArticlesFts, ArticlesFt>),
      ArticlesFt,
      PrefetchHooks Function()
    >;
typedef $SocialPostsCreateCompanionBuilder =
    SocialPostsCompanion Function({
      required String id,
      required String title,
      Value<String> content,
      required String url,
      Value<String?> imageUrl,
      required String sourceId,
      required String sourceName,
      required String sourceType,
      required int publishedAt,
      required int fetchedAt,
      Value<int> rowid,
    });
typedef $SocialPostsUpdateCompanionBuilder =
    SocialPostsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> content,
      Value<String> url,
      Value<String?> imageUrl,
      Value<String> sourceId,
      Value<String> sourceName,
      Value<String> sourceType,
      Value<int> publishedAt,
      Value<int> fetchedAt,
      Value<int> rowid,
    });

class $SocialPostsFilterComposer extends Composer<_$AppDatabase, SocialPosts> {
  $SocialPostsFilterComposer({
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

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SocialPostsOrderingComposer
    extends Composer<_$AppDatabase, SocialPosts> {
  $SocialPostsOrderingComposer({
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

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SocialPostsAnnotationComposer
    extends Composer<_$AppDatabase, SocialPosts> {
  $SocialPostsAnnotationComposer({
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

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $SocialPostsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          SocialPosts,
          SocialPost,
          $SocialPostsFilterComposer,
          $SocialPostsOrderingComposer,
          $SocialPostsAnnotationComposer,
          $SocialPostsCreateCompanionBuilder,
          $SocialPostsUpdateCompanionBuilder,
          (SocialPost, BaseReferences<_$AppDatabase, SocialPosts, SocialPost>),
          SocialPost,
          PrefetchHooks Function()
        > {
  $SocialPostsTableManager(_$AppDatabase db, SocialPosts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SocialPostsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SocialPostsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SocialPostsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<int> publishedAt = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SocialPostsCompanion(
                id: id,
                title: title,
                content: content,
                url: url,
                imageUrl: imageUrl,
                sourceId: sourceId,
                sourceName: sourceName,
                sourceType: sourceType,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> content = const Value.absent(),
                required String url,
                Value<String?> imageUrl = const Value.absent(),
                required String sourceId,
                required String sourceName,
                required String sourceType,
                required int publishedAt,
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => SocialPostsCompanion.insert(
                id: id,
                title: title,
                content: content,
                url: url,
                imageUrl: imageUrl,
                sourceId: sourceId,
                sourceName: sourceName,
                sourceType: sourceType,
                publishedAt: publishedAt,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SocialPosts, SocialPost>(table),
                  BaseReferences<_$AppDatabase, SocialPosts, SocialPost>(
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

typedef $SocialPostsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      SocialPosts,
      SocialPost,
      $SocialPostsFilterComposer,
      $SocialPostsOrderingComposer,
      $SocialPostsAnnotationComposer,
      $SocialPostsCreateCompanionBuilder,
      $SocialPostsUpdateCompanionBuilder,
      (SocialPost, BaseReferences<_$AppDatabase, SocialPosts, SocialPost>),
      SocialPost,
      PrefetchHooks Function()
    >;
typedef $SourcesCreateCompanionBuilder =
    SourcesCompanion Function({
      required String sourceId,
      required String name,
      required String type,
      required String url,
      Value<String?> region,
      Value<String?> language,
      Value<bool> cloudEnabled,
      Value<bool> localEnabled,
      Value<int> rowid,
    });
typedef $SourcesUpdateCompanionBuilder =
    SourcesCompanion Function({
      Value<String> sourceId,
      Value<String> name,
      Value<String> type,
      Value<String> url,
      Value<String?> region,
      Value<String?> language,
      Value<bool> cloudEnabled,
      Value<bool> localEnabled,
      Value<int> rowid,
    });

class $SourcesFilterComposer extends Composer<_$AppDatabase, Sources> {
  $SourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cloudEnabled => $composableBuilder(
    column: $table.cloudEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get localEnabled => $composableBuilder(
    column: $table.localEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourcesOrderingComposer extends Composer<_$AppDatabase, Sources> {
  $SourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cloudEnabled => $composableBuilder(
    column: $table.cloudEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get localEnabled => $composableBuilder(
    column: $table.localEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourcesAnnotationComposer extends Composer<_$AppDatabase, Sources> {
  $SourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get cloudEnabled => $composableBuilder(
    column: $table.cloudEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get localEnabled => $composableBuilder(
    column: $table.localEnabled,
    builder: (column) => column,
  );
}

class $SourcesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Sources,
          Source,
          $SourcesFilterComposer,
          $SourcesOrderingComposer,
          $SourcesAnnotationComposer,
          $SourcesCreateCompanionBuilder,
          $SourcesUpdateCompanionBuilder,
          (Source, BaseReferences<_$AppDatabase, Sources, Source>),
          Source,
          PrefetchHooks Function()
        > {
  $SourcesTableManager(_$AppDatabase db, Sources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<bool> cloudEnabled = const Value.absent(),
                Value<bool> localEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion(
                sourceId: sourceId,
                name: name,
                type: type,
                url: url,
                region: region,
                language: language,
                cloudEnabled: cloudEnabled,
                localEnabled: localEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String name,
                required String type,
                required String url,
                Value<String?> region = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<bool> cloudEnabled = const Value.absent(),
                Value<bool> localEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion.insert(
                sourceId: sourceId,
                name: name,
                type: type,
                url: url,
                region: region,
                language: language,
                cloudEnabled: cloudEnabled,
                localEnabled: localEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sources, Source>(table),
                  BaseReferences<_$AppDatabase, Sources, Source>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourcesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Sources,
      Source,
      $SourcesFilterComposer,
      $SourcesOrderingComposer,
      $SourcesAnnotationComposer,
      $SourcesCreateCompanionBuilder,
      $SourcesUpdateCompanionBuilder,
      (Source, BaseReferences<_$AppDatabase, Sources, Source>),
      Source,
      PrefetchHooks Function()
    >;
typedef $CustomSourcesCreateCompanionBuilder =
    CustomSourcesCompanion Function({
      required String sourceId,
      required String name,
      required String url,
      required int createdAt,
      Value<int> rowid,
    });
typedef $CustomSourcesUpdateCompanionBuilder =
    CustomSourcesCompanion Function({
      Value<String> sourceId,
      Value<String> name,
      Value<String> url,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $CustomSourcesFilterComposer
    extends Composer<_$AppDatabase, CustomSources> {
  $CustomSourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $CustomSourcesOrderingComposer
    extends Composer<_$AppDatabase, CustomSources> {
  $CustomSourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CustomSourcesAnnotationComposer
    extends Composer<_$AppDatabase, CustomSources> {
  $CustomSourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $CustomSourcesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CustomSources,
          CustomSource,
          $CustomSourcesFilterComposer,
          $CustomSourcesOrderingComposer,
          $CustomSourcesAnnotationComposer,
          $CustomSourcesCreateCompanionBuilder,
          $CustomSourcesUpdateCompanionBuilder,
          (
            CustomSource,
            BaseReferences<_$AppDatabase, CustomSources, CustomSource>,
          ),
          CustomSource,
          PrefetchHooks Function()
        > {
  $CustomSourcesTableManager(_$AppDatabase db, CustomSources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CustomSourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CustomSourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CustomSourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomSourcesCompanion(
                sourceId: sourceId,
                name: name,
                url: url,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String name,
                required String url,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomSourcesCompanion.insert(
                sourceId: sourceId,
                name: name,
                url: url,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CustomSources, CustomSource>(table),
                  BaseReferences<_$AppDatabase, CustomSources, CustomSource>(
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

typedef $CustomSourcesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CustomSources,
      CustomSource,
      $CustomSourcesFilterComposer,
      $CustomSourcesOrderingComposer,
      $CustomSourcesAnnotationComposer,
      $CustomSourcesCreateCompanionBuilder,
      $CustomSourcesUpdateCompanionBuilder,
      (
        CustomSource,
        BaseReferences<_$AppDatabase, CustomSources, CustomSource>,
      ),
      CustomSource,
      PrefetchHooks Function()
    >;
typedef $PriorityKeywordsCreateCompanionBuilder =
    PriorityKeywordsCompanion Function({
      Value<int> id,
      required String term,
      Value<double> boostScore,
      required int createdAt,
    });
typedef $PriorityKeywordsUpdateCompanionBuilder =
    PriorityKeywordsCompanion Function({
      Value<int> id,
      Value<String> term,
      Value<double> boostScore,
      Value<int> createdAt,
    });

class $PriorityKeywordsFilterComposer
    extends Composer<_$AppDatabase, PriorityKeywords> {
  $PriorityKeywordsFilterComposer({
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

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get boostScore => $composableBuilder(
    column: $table.boostScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PriorityKeywordsOrderingComposer
    extends Composer<_$AppDatabase, PriorityKeywords> {
  $PriorityKeywordsOrderingComposer({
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

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get boostScore => $composableBuilder(
    column: $table.boostScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PriorityKeywordsAnnotationComposer
    extends Composer<_$AppDatabase, PriorityKeywords> {
  $PriorityKeywordsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<double> get boostScore => $composableBuilder(
    column: $table.boostScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $PriorityKeywordsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          PriorityKeywords,
          PriorityKeyword,
          $PriorityKeywordsFilterComposer,
          $PriorityKeywordsOrderingComposer,
          $PriorityKeywordsAnnotationComposer,
          $PriorityKeywordsCreateCompanionBuilder,
          $PriorityKeywordsUpdateCompanionBuilder,
          (
            PriorityKeyword,
            BaseReferences<_$AppDatabase, PriorityKeywords, PriorityKeyword>,
          ),
          PriorityKeyword,
          PrefetchHooks Function()
        > {
  $PriorityKeywordsTableManager(_$AppDatabase db, PriorityKeywords table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PriorityKeywordsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PriorityKeywordsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PriorityKeywordsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<double> boostScore = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => PriorityKeywordsCompanion(
                id: id,
                term: term,
                boostScore: boostScore,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String term,
                Value<double> boostScore = const Value.absent(),
                required int createdAt,
              }) => PriorityKeywordsCompanion.insert(
                id: id,
                term: term,
                boostScore: boostScore,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PriorityKeywords, PriorityKeyword>(table),
                  BaseReferences<
                    _$AppDatabase,
                    PriorityKeywords,
                    PriorityKeyword
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PriorityKeywordsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      PriorityKeywords,
      PriorityKeyword,
      $PriorityKeywordsFilterComposer,
      $PriorityKeywordsOrderingComposer,
      $PriorityKeywordsAnnotationComposer,
      $PriorityKeywordsCreateCompanionBuilder,
      $PriorityKeywordsUpdateCompanionBuilder,
      (
        PriorityKeyword,
        BaseReferences<_$AppDatabase, PriorityKeywords, PriorityKeyword>,
      ),
      PriorityKeyword,
      PrefetchHooks Function()
    >;
typedef $UserInterestWeightsCreateCompanionBuilder =
    UserInterestWeightsCompanion Function({
      required String term,
      required String termType,
      Value<double> weight,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $UserInterestWeightsUpdateCompanionBuilder =
    UserInterestWeightsCompanion Function({
      Value<String> term,
      Value<String> termType,
      Value<double> weight,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $UserInterestWeightsFilterComposer
    extends Composer<_$AppDatabase, UserInterestWeights> {
  $UserInterestWeightsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termType => $composableBuilder(
    column: $table.termType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $UserInterestWeightsOrderingComposer
    extends Composer<_$AppDatabase, UserInterestWeights> {
  $UserInterestWeightsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termType => $composableBuilder(
    column: $table.termType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UserInterestWeightsAnnotationComposer
    extends Composer<_$AppDatabase, UserInterestWeights> {
  $UserInterestWeightsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get termType =>
      $composableBuilder(column: $table.termType, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $UserInterestWeightsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          UserInterestWeights,
          UserInterestWeight,
          $UserInterestWeightsFilterComposer,
          $UserInterestWeightsOrderingComposer,
          $UserInterestWeightsAnnotationComposer,
          $UserInterestWeightsCreateCompanionBuilder,
          $UserInterestWeightsUpdateCompanionBuilder,
          (
            UserInterestWeight,
            BaseReferences<
              _$AppDatabase,
              UserInterestWeights,
              UserInterestWeight
            >,
          ),
          UserInterestWeight,
          PrefetchHooks Function()
        > {
  $UserInterestWeightsTableManager(_$AppDatabase db, UserInterestWeights table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UserInterestWeightsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UserInterestWeightsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UserInterestWeightsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> term = const Value.absent(),
                Value<String> termType = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserInterestWeightsCompanion(
                term: term,
                termType: termType,
                weight: weight,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String term,
                required String termType,
                Value<double> weight = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserInterestWeightsCompanion.insert(
                term: term,
                termType: termType,
                weight: weight,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<UserInterestWeights, UserInterestWeight>(table),
                  BaseReferences<
                    _$AppDatabase,
                    UserInterestWeights,
                    UserInterestWeight
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UserInterestWeightsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      UserInterestWeights,
      UserInterestWeight,
      $UserInterestWeightsFilterComposer,
      $UserInterestWeightsOrderingComposer,
      $UserInterestWeightsAnnotationComposer,
      $UserInterestWeightsCreateCompanionBuilder,
      $UserInterestWeightsUpdateCompanionBuilder,
      (
        UserInterestWeight,
        BaseReferences<_$AppDatabase, UserInterestWeights, UserInterestWeight>,
      ),
      UserInterestWeight,
      PrefetchHooks Function()
    >;
typedef $UserFeedbackEventsCreateCompanionBuilder =
    UserFeedbackEventsCompanion Function({
      Value<int> id,
      required String eventKey,
      required String articleId,
      required String eventType,
      Value<String?> term,
      Value<String?> termType,
      required double weightDelta,
      required int createdAt,
      Value<int?> reversedAt,
      Value<bool> isReversed,
    });
typedef $UserFeedbackEventsUpdateCompanionBuilder =
    UserFeedbackEventsCompanion Function({
      Value<int> id,
      Value<String> eventKey,
      Value<String> articleId,
      Value<String> eventType,
      Value<String?> term,
      Value<String?> termType,
      Value<double> weightDelta,
      Value<int> createdAt,
      Value<int?> reversedAt,
      Value<bool> isReversed,
    });

class $UserFeedbackEventsFilterComposer
    extends Composer<_$AppDatabase, UserFeedbackEvents> {
  $UserFeedbackEventsFilterComposer({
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

  ColumnFilters<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termType => $composableBuilder(
    column: $table.termType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightDelta => $composableBuilder(
    column: $table.weightDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReversed => $composableBuilder(
    column: $table.isReversed,
    builder: (column) => ColumnFilters(column),
  );
}

class $UserFeedbackEventsOrderingComposer
    extends Composer<_$AppDatabase, UserFeedbackEvents> {
  $UserFeedbackEventsOrderingComposer({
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

  ColumnOrderings<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termType => $composableBuilder(
    column: $table.termType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightDelta => $composableBuilder(
    column: $table.weightDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReversed => $composableBuilder(
    column: $table.isReversed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UserFeedbackEventsAnnotationComposer
    extends Composer<_$AppDatabase, UserFeedbackEvents> {
  $UserFeedbackEventsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventKey =>
      $composableBuilder(column: $table.eventKey, builder: (column) => column);

  GeneratedColumn<String> get articleId =>
      $composableBuilder(column: $table.articleId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get termType =>
      $composableBuilder(column: $table.termType, builder: (column) => column);

  GeneratedColumn<double> get weightDelta => $composableBuilder(
    column: $table.weightDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReversed => $composableBuilder(
    column: $table.isReversed,
    builder: (column) => column,
  );
}

class $UserFeedbackEventsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          UserFeedbackEvents,
          UserFeedbackEvent,
          $UserFeedbackEventsFilterComposer,
          $UserFeedbackEventsOrderingComposer,
          $UserFeedbackEventsAnnotationComposer,
          $UserFeedbackEventsCreateCompanionBuilder,
          $UserFeedbackEventsUpdateCompanionBuilder,
          (
            UserFeedbackEvent,
            BaseReferences<
              _$AppDatabase,
              UserFeedbackEvents,
              UserFeedbackEvent
            >,
          ),
          UserFeedbackEvent,
          PrefetchHooks Function()
        > {
  $UserFeedbackEventsTableManager(_$AppDatabase db, UserFeedbackEvents table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UserFeedbackEventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UserFeedbackEventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UserFeedbackEventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventKey = const Value.absent(),
                Value<String> articleId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> term = const Value.absent(),
                Value<String?> termType = const Value.absent(),
                Value<double> weightDelta = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> reversedAt = const Value.absent(),
                Value<bool> isReversed = const Value.absent(),
              }) => UserFeedbackEventsCompanion(
                id: id,
                eventKey: eventKey,
                articleId: articleId,
                eventType: eventType,
                term: term,
                termType: termType,
                weightDelta: weightDelta,
                createdAt: createdAt,
                reversedAt: reversedAt,
                isReversed: isReversed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventKey,
                required String articleId,
                required String eventType,
                Value<String?> term = const Value.absent(),
                Value<String?> termType = const Value.absent(),
                required double weightDelta,
                required int createdAt,
                Value<int?> reversedAt = const Value.absent(),
                Value<bool> isReversed = const Value.absent(),
              }) => UserFeedbackEventsCompanion.insert(
                id: id,
                eventKey: eventKey,
                articleId: articleId,
                eventType: eventType,
                term: term,
                termType: termType,
                weightDelta: weightDelta,
                createdAt: createdAt,
                reversedAt: reversedAt,
                isReversed: isReversed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<UserFeedbackEvents, UserFeedbackEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    UserFeedbackEvents,
                    UserFeedbackEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UserFeedbackEventsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      UserFeedbackEvents,
      UserFeedbackEvent,
      $UserFeedbackEventsFilterComposer,
      $UserFeedbackEventsOrderingComposer,
      $UserFeedbackEventsAnnotationComposer,
      $UserFeedbackEventsCreateCompanionBuilder,
      $UserFeedbackEventsUpdateCompanionBuilder,
      (
        UserFeedbackEvent,
        BaseReferences<_$AppDatabase, UserFeedbackEvents, UserFeedbackEvent>,
      ),
      UserFeedbackEvent,
      PrefetchHooks Function()
    >;
typedef $HiddenArticlesCreateCompanionBuilder =
    HiddenArticlesCompanion Function({
      required String articleId,
      required int createdAt,
      Value<int> rowid,
    });
typedef $HiddenArticlesUpdateCompanionBuilder =
    HiddenArticlesCompanion Function({
      Value<String> articleId,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $HiddenArticlesFilterComposer
    extends Composer<_$AppDatabase, HiddenArticles> {
  $HiddenArticlesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $HiddenArticlesOrderingComposer
    extends Composer<_$AppDatabase, HiddenArticles> {
  $HiddenArticlesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $HiddenArticlesAnnotationComposer
    extends Composer<_$AppDatabase, HiddenArticles> {
  $HiddenArticlesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get articleId =>
      $composableBuilder(column: $table.articleId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $HiddenArticlesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          HiddenArticles,
          HiddenArticle,
          $HiddenArticlesFilterComposer,
          $HiddenArticlesOrderingComposer,
          $HiddenArticlesAnnotationComposer,
          $HiddenArticlesCreateCompanionBuilder,
          $HiddenArticlesUpdateCompanionBuilder,
          (
            HiddenArticle,
            BaseReferences<_$AppDatabase, HiddenArticles, HiddenArticle>,
          ),
          HiddenArticle,
          PrefetchHooks Function()
        > {
  $HiddenArticlesTableManager(_$AppDatabase db, HiddenArticles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $HiddenArticlesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $HiddenArticlesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $HiddenArticlesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> articleId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HiddenArticlesCompanion(
                articleId: articleId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String articleId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HiddenArticlesCompanion.insert(
                articleId: articleId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<HiddenArticles, HiddenArticle>(table),
                  BaseReferences<_$AppDatabase, HiddenArticles, HiddenArticle>(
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

typedef $HiddenArticlesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      HiddenArticles,
      HiddenArticle,
      $HiddenArticlesFilterComposer,
      $HiddenArticlesOrderingComposer,
      $HiddenArticlesAnnotationComposer,
      $HiddenArticlesCreateCompanionBuilder,
      $HiddenArticlesUpdateCompanionBuilder,
      (
        HiddenArticle,
        BaseReferences<_$AppDatabase, HiddenArticles, HiddenArticle>,
      ),
      HiddenArticle,
      PrefetchHooks Function()
    >;
typedef $AppNotificationsCreateCompanionBuilder =
    AppNotificationsCompanion Function({
      required String id,
      required String title,
      Value<String> body,
      Value<String?> category,
      Value<String?> articleId,
      Value<String?> link,
      Value<String> kind,
      Value<bool> isRead,
      required int createdAt,
      required int receivedAt,
      Value<int> rowid,
    });
typedef $AppNotificationsUpdateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> body,
      Value<String?> category,
      Value<String?> articleId,
      Value<String?> link,
      Value<String> kind,
      Value<bool> isRead,
      Value<int> createdAt,
      Value<int> receivedAt,
      Value<int> rowid,
    });

class $AppNotificationsFilterComposer
    extends Composer<_$AppDatabase, AppNotifications> {
  $AppNotificationsFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppNotificationsOrderingComposer
    extends Composer<_$AppDatabase, AppNotifications> {
  $AppNotificationsOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articleId => $composableBuilder(
    column: $table.articleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppNotificationsAnnotationComposer
    extends Composer<_$AppDatabase, AppNotifications> {
  $AppNotificationsAnnotationComposer({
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

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get articleId =>
      $composableBuilder(column: $table.articleId, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );
}

class $AppNotificationsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AppNotifications,
          AppNotification,
          $AppNotificationsFilterComposer,
          $AppNotificationsOrderingComposer,
          $AppNotificationsAnnotationComposer,
          $AppNotificationsCreateCompanionBuilder,
          $AppNotificationsUpdateCompanionBuilder,
          (
            AppNotification,
            BaseReferences<_$AppDatabase, AppNotifications, AppNotification>,
          ),
          AppNotification,
          PrefetchHooks Function()
        > {
  $AppNotificationsTableManager(_$AppDatabase db, AppNotifications table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppNotificationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppNotificationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppNotificationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> articleId = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppNotificationsCompanion(
                id: id,
                title: title,
                body: body,
                category: category,
                articleId: articleId,
                link: link,
                kind: kind,
                isRead: isRead,
                createdAt: createdAt,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> body = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> articleId = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                required int createdAt,
                required int receivedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppNotificationsCompanion.insert(
                id: id,
                title: title,
                body: body,
                category: category,
                articleId: articleId,
                link: link,
                kind: kind,
                isRead: isRead,
                createdAt: createdAt,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AppNotifications, AppNotification>(table),
                  BaseReferences<
                    _$AppDatabase,
                    AppNotifications,
                    AppNotification
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AppNotificationsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AppNotifications,
      AppNotification,
      $AppNotificationsFilterComposer,
      $AppNotificationsOrderingComposer,
      $AppNotificationsAnnotationComposer,
      $AppNotificationsCreateCompanionBuilder,
      $AppNotificationsUpdateCompanionBuilder,
      (
        AppNotification,
        BaseReferences<_$AppDatabase, AppNotifications, AppNotification>,
      ),
      AppNotification,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $ArticlesTableManager get articles =>
      $ArticlesTableManager(_db, _db.articles);
  $ArticlesFtsTableManager get articlesFts =>
      $ArticlesFtsTableManager(_db, _db.articlesFts);
  $SocialPostsTableManager get socialPosts =>
      $SocialPostsTableManager(_db, _db.socialPosts);
  $SourcesTableManager get sources => $SourcesTableManager(_db, _db.sources);
  $CustomSourcesTableManager get customSources =>
      $CustomSourcesTableManager(_db, _db.customSources);
  $PriorityKeywordsTableManager get priorityKeywords =>
      $PriorityKeywordsTableManager(_db, _db.priorityKeywords);
  $UserInterestWeightsTableManager get userInterestWeights =>
      $UserInterestWeightsTableManager(_db, _db.userInterestWeights);
  $UserFeedbackEventsTableManager get userFeedbackEvents =>
      $UserFeedbackEventsTableManager(_db, _db.userFeedbackEvents);
  $HiddenArticlesTableManager get hiddenArticles =>
      $HiddenArticlesTableManager(_db, _db.hiddenArticles);
  $AppNotificationsTableManager get appNotifications =>
      $AppNotificationsTableManager(_db, _db.appNotifications);
}
