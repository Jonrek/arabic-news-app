import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/utils/arabic_nlp_helper.dart';
import 'package:drift/drift.dart';
import 'package:drift_fts5_query/drift_fts5_query.dart';

/// بحث محلي بالكامل: FTS5 أولاً، وLIKE بديل مدروس ومطبّع.
///
/// مدخل المستخدم لا يُمرَّر إلى MATCH خاماً: [ArabicNlpHelper.normalizeForSearch]
/// يزيل التشكيل والرموز الخطرة، و[FtsFilter] يقتبس كل كلمة بدوره.
class SearchDao {
  SearchDao(this._db)
      : _fts = FtsFilter(
          table: 'articles_fts',
          columns: const <String>['title', 'summary', 'content'],
        );

  final database.AppDatabase _db;
  final FtsFilter _fts;

  /// حد أدنى لطول الكلمة قبل استخدام FTS. الأقصر تذهب إلى LIKE مباشرة.
  static const int _minFtsLength = 3;

  Future<List<database.Article>> search(
    String rawQuery, {
    List<String>? categories,
    int limit = 100,
  }) async {
    final tokens = kArabicNlp
        .normalizeForSearch(rawQuery)
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toList(growable: false);

    if (tokens.isEmpty) return const <database.Article>[];

    final useFts = tokens.every((token) => token.length >= _minFtsLength);
    final safeQuery = tokens.join(' ');

    if (useFts) {
      final byFts = await _queryFts(safeQuery, categories, limit);
      if (byFts.isNotEmpty) return byFts;
    }

    return _queryLike(tokens, categories, limit);
  }

  Future<List<database.Article>> _queryFts(
    String safeQuery,
    List<String>? categories,
    int limit,
  ) async {
    final query = _db.select(_db.articles);
    query.where((table) => _fts.matches(safeQuery, rowid: table.rowId));
    if (categories != null && categories.isNotEmpty) {
      query.where((table) => table.category.isIn(categories));
    }
    query.orderBy([(table) => OrderingTerm.desc(table.publishedAt)]);
    query.limit(limit);
    try {
      return await query.get();
    } on Object {
      // فشل الفهرس (مثلاً استعلام لا يقبله المحرك) → LIKE.
      return const <database.Article>[];
    }
  }

  Future<List<database.Article>> _queryLike(
    List<String> tokens,
    List<String>? categories,
    int limit,
  ) async {
    final query = _db.select(_db.articles);
    for (final token in tokens) {
      final pattern = '%$token%';
      query.where(
        (table) =>
            table.title.like(pattern) |
            table.summary.like(pattern) |
            table.content.like(pattern),
      );
    }
    if (categories != null && categories.isNotEmpty) {
      query.where((table) => table.category.isIn(categories));
    }
    query.orderBy([(table) => OrderingTerm.desc(table.publishedAt)]);
    query.limit(limit);
    return query.get();
  }

  /// بحث داخل المحفوظات فقط.
  Future<List<database.Article>> searchBookmarks(
    String rawQuery, {
    int limit = 100,
  }) async {
    final tokens = kArabicNlp
        .normalizeForSearch(rawQuery)
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
    if (tokens.isEmpty) return const <database.Article>[];

    final query = _db.select(_db.articles);
    query.where((table) => table.isBookmarked.equals(true));
    for (final token in tokens) {
      final pattern = '%$token%';
      query.where(
        (table) =>
            table.title.like(pattern) |
            table.summary.like(pattern),
      );
    }
    query.orderBy([(table) => OrderingTerm.desc(table.publishedAt)]);
    query.limit(limit);
    return query.get();
  }
}
