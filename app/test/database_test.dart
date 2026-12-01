import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/core/database/daos/search_dao.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/source_type.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late database.AppDatabase db;
  late ArticlesDao articlesDao;
  late SearchDao searchDao;

  setUp(() async {
    db = database.AppDatabase.forTesting(NativeDatabase.memory());
    articlesDao = ArticlesDao(db);
    searchDao = SearchDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  Article makeArticle({
    required String id,
    String title = 'ارتفاع أسعار النفط',
    String summary = 'سجلت أسعار النفط ارتفاعا',
    String category = 'اقتصاد',
    int importance = 5,
    DateTime? publishedAt,
    DateTime? fetchedAt,
  }) {
    final published = publishedAt ?? DateTime.utc(2026, 1, 15, 12);
    return Article(
      id: id,
      title: title,
      content: 'نص الخبر الكامل هنا',
      url: 'https://example.com/$id',
      imageUrl: null,
      sourceId: 'source-a',
      sourceName: 'مصدر',
      sourceType: SourceType.directRss,
      publishedAt: published,
      fetchedAt: fetchedAt ?? published,
      category: category,
      importanceScore: importance,
      summaryAr: summary,
      classificationProvider: 'gemini',
      classificationStatus: 'classified',
    );
  }

  group('ArticlesDao', () {
    test('إدراج الأخبار وقراءتها', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1'),
        makeArticle(id: 'a2'),
      ]);
      final rows = await articlesDao.getAll();
      expect(rows.length, 2);
      expect(rows.map((r) => r.id), containsAll(<String>['a1', 'a2']));
    });

    test('المزامنة لا تمسح حالة الحفظ والقراءة', () async {
      await articlesDao.upsertCloudArticles(<Article>[makeArticle(id: 'a1')]);
      await articlesDao.setBookmarked('a1', true);
      await articlesDao.markRead('a1');

      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1', title: 'عنوان محدّث من السحابة'),
      ]);

      final row = await articlesDao.findById('a1');
      expect(row, isNotNull);
      expect(row!.title, 'عنوان محدّث من السحابة');
      expect(row.isBookmarked, isTrue);
      expect(row.isRead, isTrue);
    });

    test('المحفوظات معزولة ومنظّمة', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1'),
        makeArticle(id: 'a2'),
      ]);
      await articlesDao.setBookmarked('a2', true);
      final rows = await articlesDao.watchBookmarks().first;
      expect(rows.length, 1);
      expect(rows.first.id, 'a2');
    });

    test('إخفاء الخبر لا يمسّ الأوزان ولا يحذفه', () async {
      await articlesDao.upsertCloudArticles(<Article>[makeArticle(id: 'a1')]);
      await articlesDao.hide('a1');
      final hidden = await articlesDao.hiddenIds();
      expect(hidden, contains('a1'));
      expect(await articlesDao.findById('a1'), isNotNull);
      await articlesDao.unhide('a1');
      expect(await articlesDao.hiddenIds(), isEmpty);
    });

    test('التنظيف يحذف غير المحفوظ القديم فقط', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(
          id: 'old',
          publishedAt: DateTime.now().toUtc().subtract(const Duration(days: 10)),
        ),
        makeArticle(
          id: 'fresh',
          publishedAt: DateTime.now().toUtc(),
          fetchedAt: DateTime.now().toUtc(),
        ),
        makeArticle(
          id: 'saved-old',
          publishedAt: DateTime.now().toUtc().subtract(const Duration(days: 10)),
        ),
      ]);
      await articlesDao.setBookmarked('saved-old', true);
      await articlesDao.cleanupOldArticles(days: 7);

      expect(await articlesDao.findById('old'), isNull);
      expect(await articlesDao.findById('fresh'), isNotNull);
      expect(await articlesDao.findById('saved-old'), isNotNull);
    });
  });

  group('SearchDao (FTS5 + LIKE)', () {
    setUp(() async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1', title: 'ارتفاع أسعار النفط', summary: 'سجلت أسعار النفط ارتفاعا'),
        makeArticle(id: 'a2', title: 'مباراة المنتخب الوطني', summary: 'فاز المنتخب في المباراة'),
      ]);
    });

    test('بحث FTS يعيد نتيجة صحيحة', () async {
      final results = await searchDao.search('النفط');
      expect(results.length, greaterThanOrEqualTo(1));
      expect(results.map((r) => r.id), contains('a1'));
    });

    test('الكلمات القصيرة تستخدم LIKE وتُطابق جزئياً', () async {
      final results = await searchDao.search('نفط');
      expect(results.map((r) => r.id), contains('a1'));
    });

    test('مدخل المستخدم لا يُمرَّر خاماً', () async {
      final results = await searchDao.search('النفط" OR *');
      expect(results, isA<List<database.Article>>());
    });

    test('البحث داخل المحفوظات يحترم العلامة', () async {
      await articlesDao.setBookmarked('a2', true);
      final results = await searchDao.searchBookmarks('المنتخب');
      expect(results.map((r) => r.id), contains('a2'));
      expect(results.map((r) => r.id), isNot(contains('a1')));
    });
  });
}
