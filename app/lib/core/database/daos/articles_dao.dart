import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/models/article.dart' as model;
import 'package:drift/drift.dart';

/// عمليات الأخبار المحلية.
///
/// قاعدة ذهبية: مزامنة السحابة **لا تمس** `is_bookmarked` و`is_read`
/// ولا حالة الإخفاء المحلية.
class ArticlesDao {
  ArticlesDao(this._db);

  final database.AppDatabase _db;

  /// يُحدَّث من السحابة مع الحفاظ الكامل على حالة المستخدم.
  Future<void> upsertCloudArticles(List<model.Article> incoming) async {
    if (incoming.isEmpty) return;

    await _db.transaction(() async {
      final companions = incoming.map(_toCompanion).toList(growable: false);

      await _db.batch((batch) {
        // الإدراج يتجاهل المكرر، فلا تُمسح حالة القراءة/Hide للموجود.
        batch.insertAll(
          _db.articles,
          companions,
          mode: InsertMode.insertOrIgnore,
        );

        // تحديث الحقول السحابية فقط للمقالات الموجودة.
        for (final article in incoming) {
          batch.update(
            _db.articles,
            database.ArticlesCompanion(
              title: Value(article.title),
              titleOriginal: Value(article.titleOriginal),
              content: Value(article.content),
              summaryOriginal: Value(article.summaryOriginal),
              editorialTitle: Value(article.editorialTitle),
              editorialSummary: Value(article.editorialSummary),
              editorialStyle: Value(article.editorialStyle),
              language: Value(article.language),
              url: Value(article.url),
              imageUrl: Value(article.imageUrl),
              sourceId: Value(article.sourceId),
              sourceName: Value(article.sourceName),
              sourceType: Value(article.sourceType.wireValue),
              category: Value(article.category),
              importanceScore: Value(article.importanceScore),
              publishedAt: Value(article.publishedAt.millisecondsSinceEpoch),
              fetchedAt: Value(article.fetchedAt.millisecondsSinceEpoch),
            ),
            where: (table) => table.id.equals(article.id),
          );
        }
      });
    });
  }

  database.ArticlesCompanion _toCompanion(model.Article article) {
    return database.ArticlesCompanion.insert(
      id: article.id,
      title: article.title,
      titleOriginal: Value(article.titleOriginal),
      summary: Value(article.summaryAr),
      summaryOriginal: Value(article.summaryOriginal),
      content: Value(article.content),
      editorialTitle: Value(article.editorialTitle),
      editorialSummary: Value(article.editorialSummary),
      editorialStyle: Value(article.editorialStyle),
      language: Value(article.language),
      url: article.url,
      imageUrl: Value(article.imageUrl),
      sourceId: article.sourceId,
      sourceName: article.sourceName,
      sourceType: article.sourceType.wireValue,
      category: article.category,
      importanceScore: Value(article.importanceScore),
      publishedAt: article.publishedAt.millisecondsSinceEpoch,
      fetchedAt: article.fetchedAt.millisecondsSinceEpoch,
    );
  }

  /// كل الأخبار غير المخفية، مرتبة من الأحدث.
  Stream<List<database.Article>> watchAll({
    String? category,
    int limit = 200,
  }) {
    final query = _db.select(_db.articles);
    if (category != null && category.isNotEmpty) {
      query.where((table) => table.category.equals(category));
    }
    query.orderBy([
      (table) => OrderingTerm.desc(table.publishedAt),
      (table) => OrderingTerm.desc(table.fetchedAt),
    ]);
    query.limit(limit);
    return query.watch();
  }

  Stream<List<database.Article>> watchCategory(String category) =>
      watchAll(category: category);

  /// المحفوظات فقط، مرتبة من الأحدث.
  Stream<List<database.Article>> watchBookmarks({int limit = 300}) {
    final query = _db.select(_db.articles)
      ..where((table) => table.isBookmarked.equals(true))
      ..orderBy([(table) => OrderingTerm.desc(table.publishedAt)])
      ..limit(limit);
    return query.watch();
  }

  Stream<List<database.Article>> watchFeatured() {
    final query = _db.select(_db.articles)
      ..where((table) => table.importanceScore.isBiggerOrEqualValue(5))
      ..orderBy([(table) => OrderingTerm.desc(table.publishedAt)])
      ..limit(60);
    return query.watch();
  }

  /// أخبار التصنيفات التي تسمح بها الإعدادات البعيدة.
  Stream<List<database.Article>> watchCategories(
    List<String> categories, {
    int limit = 200,
  }) {
    if (categories.isEmpty) return watchAll(limit: limit);
    final query = _db.select(_db.articles)
      ..where((table) => table.category.isIn(categories))
      ..orderBy([(table) => OrderingTerm.desc(table.publishedAt)])
      ..limit(limit);
    return query.watch();
  }

  Future<List<database.Article>> getAll() => _db.select(_db.articles).get();

  Future<database.Article?> findById(String id) {
    return (_db.select(_db.articles)..where((table) => table.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> count() async {
    final row = await _db.customSelect(
      'SELECT COUNT(*) AS count FROM articles',
      readsFrom: {_db.articles},
    ).getSingle();
    return row.read<int>('count');
  }

  Future<void> setBookmarked(String id, bool value) async {
    final statement = _db.update(_db.articles);
    statement.where((table) => table.id.equals(id));
    await statement.write(
      database.ArticlesCompanion(isBookmarked: Value(value)),
    );
  }

  Future<void> markRead(String id) async {
    final statement = _db.update(_db.articles);
    statement.where((table) => table.id.equals(id));
    await statement.write(
      const database.ArticlesCompanion(isRead: Value(true)),
    );
  }

  Future<void> hide(String id) async {
    await _db.transaction(() async {
      await _db.into(_db.hiddenArticles).insert(
            database.HiddenArticlesCompanion.insert(
              articleId: id,
              createdAt: DateTime.now().toUtc().millisecondsSinceEpoch,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    });
  }

  Future<void> unhide(String id) async {
    final statement = _db.delete(_db.hiddenArticles);
    statement.where((table) => table.articleId.equals(id));
    await statement.go();
  }

  /// معرّفات الأخبار المخفية (تُستخدم للاستبعاد في «الأهم الآن» والقائمة).
  Future<Set<String>> hiddenIds() async {
    final rows = await _db.select(_db.hiddenArticles).get();
    return rows.map((row) => row.articleId).toSet();
  }

  Stream<Set<String>> watchHiddenIds() {
    return _db.select(_db.hiddenArticles).watch().map(
          (rows) => rows.map((row) => row.articleId).toSet(),
        );
  }

  /// حذف غير المحفوظ فقط، الأقدم من [days]، دون مسّ الأوزان والسجل.
  Future<int> cleanupOldArticles({int days = 7}) async {
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;

    return _db.transaction(() async {
      final rows = await (_db.select(_db.articles)
            ..where((table) {
              return table.isBookmarked.equals(false) &
                  table.fetchedAt.isSmallerThanValue(cutoff);
            }))
          .get();

      final ids = rows.map((row) => row.id).toList(growable: false);
      if (ids.isEmpty) return 0;

      await _db.batch((batch) {
        for (final id in ids) {
          batch.deleteWhere(
            _db.articles,
            (table) => table.id.equals(id),
          );
          batch.deleteWhere(
            _db.hiddenArticles,
            (table) => table.articleId.equals(id),
          );
        }
      });
      return ids.length;
    });
  }
}
