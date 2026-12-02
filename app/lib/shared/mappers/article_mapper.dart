import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/source_type.dart';

/// تحويل صف Drift إلى نموذج مجال دون إعادة قراءة أي شيء من الشبكة.
Article articleFromRow(database.Article row) {
  return Article(
    id: row.id,
    title: row.title,
    content: row.content,
    url: row.url,
    imageUrl: row.imageUrl,
    sourceId: row.sourceId,
    sourceName: row.sourceName,
    sourceType: SourceType.tryParse(row.sourceType) ?? SourceType.directRss,
    publishedAt: DateTime.fromMillisecondsSinceEpoch(
      row.publishedAt,
      isUtc: true,
    ),
    fetchedAt: DateTime.fromMillisecondsSinceEpoch(row.fetchedAt, isUtc: true),
    category: row.category,
    importanceScore: row.importanceScore,
    summaryAr: row.summary,
    classificationProvider: 'local_fallback',
    classificationStatus: 'fallback',
    titleOriginal: row.titleOriginal,
    summaryOriginal: row.summaryOriginal,
    editorialTitle: row.editorialTitle,
    editorialSummary: row.editorialSummary,
    editorialStyle: row.editorialStyle,
    language: row.language,
  );
}
