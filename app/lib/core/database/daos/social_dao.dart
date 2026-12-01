import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/models/social_post.dart' as model;
import 'package:drift/drift.dart';

/// منشورات المصادر العامة — مخزّنة محلياً للعرض دون اتصال.
class SocialDao {
  SocialDao(this._db);

  final database.AppDatabase _db;

  /// الاستبدال الكامل آمن هنا: المنشورات لا تحمل حالة مستخدم.
  Future<void> replaceAll(List<model.SocialPost> posts) async {
    await _db.transaction(() async {
      await _db.delete(_db.socialPosts).go();
      if (posts.isEmpty) return;

      final companions = posts
          .map(
            (post) => database.SocialPostsCompanion.insert(
              id: post.id,
              title: post.title,
              content: Value(post.content),
              url: post.url,
              imageUrl: Value(post.imageUrl),
              sourceId: post.sourceId,
              sourceName: post.sourceName,
              sourceType: post.sourceType.wireValue,
              publishedAt: post.publishedAt.millisecondsSinceEpoch,
              fetchedAt: post.fetchedAt.millisecondsSinceEpoch,
            ),
          )
          .toList(growable: false);

      await _db.batch((batch) {
        batch.insertAll(_db.socialPosts, companions);
      });
    });
  }

  Stream<List<database.SocialPost>> watchAll({String? sourceType}) {
    final query = _db.select(_db.socialPosts);
    if (sourceType != null && sourceType.isNotEmpty) {
      query.where((table) => table.sourceType.equals(sourceType));
    }
    query.orderBy([(table) => OrderingTerm.desc(table.publishedAt)]);
    return query.watch();
  }

  Future<List<database.SocialPost>> getAll() =>
      _db.select(_db.socialPosts).get();

  Future<int> cleanupOld({int days = 30}) async {
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;
    return (_db.delete(_db.socialPosts)
          ..where((table) => table.fetchedAt.isSmallerThanValue(cutoff)))
        .go();
  }
}
