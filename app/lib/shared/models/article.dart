import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/shared/models/categories.dart';
import 'package:arabic_news/shared/models/source_type.dart';

/// خبر واحد كما يصل من `latest.json`.
///
/// التحويل متسامح: الحقول الاختيارية أو الفاسدة لا تُسقط الخبر،
/// إلا ما لا يمكن عرض خبر بدونه (`id`, `title`, `url`, `published_at`).
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.content,
    required this.url,
    required this.imageUrl,
    required this.sourceId,
    required this.sourceName,
    required this.sourceType,
    required this.publishedAt,
    required this.fetchedAt,
    required this.category,
    required this.importanceScore,
    required this.summaryAr,
    required this.classificationProvider,
    required this.classificationStatus,
    this.titleOriginal,
    this.summaryOriginal,
    this.editorialTitle,
    this.editorialSummary,
    this.editorialStyle,
    this.language,
  });

  /// معرّف SHA-256 ثابت من السحابة.
  final String id;
  final String title;

  /// نص الخبر المتاح. قد يكون سلسلة فارغة.
  final String content;

  /// رابط المصدر الأصلي.
  final String url;

  /// صورة الخبر أو `null`.
  final String? imageUrl;

  final String sourceId;
  final String sourceName;
  final SourceType sourceType;
  final DateTime publishedAt;
  final DateTime fetchedAt;
  final String category;

  /// درجة الأهمية من السحابة (1..10).
  final int importanceScore;

  /// ملخص عربي من جملة واحدة.
  final String summaryAr;

  /// `gemini` | `groq` | `openrouter` | `local_fallback`.
  final String classificationProvider;

  /// `classified` | `fallback`.
  final String classificationStatus;

  final String? titleOriginal;
  final String? summaryOriginal;
  final String? editorialTitle;
  final String? editorialSummary;
  final String? editorialStyle;
  final String? language;

  bool get hasImage => imageUrl != null;

  /// هل النص المتاح قصير لدرجة تستدعي توضيح «النص المتاح من المصدر»؟
  bool get hasLimitedContent => content.trim().length < 240;

  /// صنّفه المصنّف المحلي لا نموذج AI.
  bool get isLocalFallback => classificationStatus == 'fallback';

  /// يرمي [FormatException] إذا كان الخبر غير قابل للعرض.
  factory Article.fromJson(Map<String, dynamic> json) {
    final parsed = tryFromJson(json);
    if (parsed == null) {
      throw const FormatException('Article: حقول إلزامية مفقودة أو غير صالحة');
    }
    return parsed;
  }

  /// يعيد `null` بدل رمي استثناء. يُستخدم في المزامنة لاستبعاد خبر واحد فقط.
  static Article? tryFromJson(Object? raw) {
    final json = asMap(raw);
    final id = asStringOrNull(json['id']);
    final title = asStringOrNull(json['title']);
    final url = asStringOrNull(json['url']);
    final sourceId = asStringOrNull(json['source_id']);
    final sourceName = asStringOrNull(json['source_name']);

    if (id == null || title == null || url == null) return null;
    if (!isHttpUrl(url)) return null;
    if (sourceId == null || sourceName == null) return null;

    final publishedAt = parseUtcDateTimeWithFallback(
      json['published_at'],
      json['fetched_at'],
    );
    if (publishedAt == null) return null;

    final fetchedAt = parseUtcDateTime(json['fetched_at']) ?? publishedAt;
    final sourceType = SourceType.tryParse(json['source_type']);
    if (sourceType == null || !sourceType.isNews) return null;

    return Article(
      id: id,
      title: asString(json['title']),
      content: asString(json['content']),
      url: url,
      imageUrl: sanitizeImageUrl(json['image_url']),
      sourceId: sourceId,
      sourceName: sourceName,
      sourceType: sourceType,
      publishedAt: publishedAt,
      fetchedAt: fetchedAt,
      category: normalizeCategory(json['category']),
      importanceScore: asInt(json['importance_score'], fallback: 5, min: 1, max: 10),
      summaryAr: asString(json['summary_ar']),
      classificationProvider: asString(json['classification_provider'], fallback: 'local_fallback'),
      classificationStatus: asString(json['classification_status'], fallback: 'fallback'),
      titleOriginal: asStringOrNull(json['title_original']),
      summaryOriginal: asStringOrNull(json['summary_original']),
      editorialTitle: asStringOrNull(json['editorial_title']),
      editorialSummary: asStringOrNull(json['editorial_summary']),
      editorialStyle: asStringOrNull(json['editorial_style']),
      language: asStringOrNull(json['language']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'url': url,
      'image_url': imageUrl,
      'source_id': sourceId,
      'source_name': sourceName,
      'source_type': sourceType.wireValue,
      'published_at': publishedAt.toUtc().toIso8601String(),
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
      'category': category,
      'importance_score': importanceScore,
      'summary_ar': summaryAr,
      'classification_provider': classificationProvider,
      'classification_status': classificationStatus,
      'title_original': titleOriginal,
      'summary_original': summaryOriginal,
      'editorial_title': editorialTitle,
      'editorial_summary': editorialSummary,
      'editorial_style': editorialStyle,
      'language': language,
    };
  }

  Article copyWith({
    String? title,
    String? content,
    String? url,
    String? imageUrl,
    bool clearImageUrl = false,
    String? sourceName,
    DateTime? publishedAt,
    DateTime? fetchedAt,
    String? category,
    int? importanceScore,
    String? summaryAr,
    String? titleOriginal,
    String? summaryOriginal,
    String? editorialTitle,
    String? editorialSummary,
    String? editorialStyle,
    String? language,
  }) {
    return Article(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      url: url ?? this.url,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      sourceId: sourceId,
      sourceName: sourceName ?? this.sourceName,
      sourceType: sourceType,
      publishedAt: publishedAt ?? this.publishedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      category: category ?? this.category,
      importanceScore: importanceScore ?? this.importanceScore,
      summaryAr: summaryAr ?? this.summaryAr,
      classificationProvider: classificationProvider,
      classificationStatus: classificationStatus,
      titleOriginal: titleOriginal ?? this.titleOriginal,
      summaryOriginal: summaryOriginal ?? this.summaryOriginal,
      editorialTitle: editorialTitle ?? this.editorialTitle,
      editorialSummary: editorialSummary ?? this.editorialSummary,
      editorialStyle: editorialStyle ?? this.editorialStyle,
      language: language ?? this.language,
    );
  }

  /// هل يختلف النص التحريري عن نص المصدر الأصل؟
  bool get hasEditorialDifference {
    final original = titleOriginal?.trim();
    if (original == null || original.isEmpty) return false;
    return original != title.trim();
  }

  @override
  bool operator ==(Object other) => other is Article && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Article($id, $sourceName)';
}
