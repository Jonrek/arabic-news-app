import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/database/connection.dart' as connection;
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/core/database/daos/notifications_dao.dart';
import 'package:arabic_news/core/database/daos/search_dao.dart';
import 'package:arabic_news/shared/models/app_notification.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/source_type.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late database.AppDatabase db;
  late ArticlesDao articlesDao;
  late SearchDao searchDao;
  late NotificationsDao notificationsDao;

  setUp(() async {
    db = database.AppDatabase.forTesting(NativeDatabase.memory());
    articlesDao = ArticlesDao(db);
    searchDao = SearchDao(db);
    notificationsDao = NotificationsDao(db);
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

    test('يُحفظ النص الأصلي والتحريري منفصلين', () async {
      final article = makeArticle(id: 'editorial-1');
      final withEditorial = Article(
        id: article.id,
        title: article.title,
        content: article.content,
        url: article.url,
        imageUrl: article.imageUrl,
        sourceId: article.sourceId,
        sourceName: article.sourceName,
        sourceType: article.sourceType,
        publishedAt: article.publishedAt,
        fetchedAt: article.fetchedAt,
        category: article.category,
        importanceScore: article.importanceScore,
        summaryAr: article.summaryAr,
        classificationProvider: article.classificationProvider,
        classificationStatus: article.classificationStatus,
        titleOriginal: 'عنوان المصدر الأصلي',
        summaryOriginal: 'ملخص المصدر الأصلي',
        editorialTitle: 'عنوان تحريري',
        editorialSummary: 'ملخص تحريري',
        editorialStyle: 'professional_arabic',
        language: 'ar',
      );
      await articlesDao.upsertCloudArticles(<Article>[withEditorial]);
      final row = await articlesDao.findById('editorial-1');
      expect(row, isNotNull);
      expect(row!.titleOriginal, 'عنوان المصدر الأصلي');
      expect(row.editorialTitle, 'عنوان تحريري');
      expect(row.editorialSummary, 'ملخص تحريري');
      expect(row.summaryOriginal, 'ملخص المصدر الأصلي');
      expect(row.language, 'ar');
    });

    test('التنظيف يحذف غير المحفوظ القديم فقط', () async {      await articlesDao.upsertCloudArticles(<Article>[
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

  group('NotificationsDao', () {
    AppNotification makeNotification({
      required String id,
      bool isRead = false,
      String kind = 'manual',
      String? articleId,
    }) {
      final created = DateTime.utc(2026, 12, 1, 10);
      return AppNotification(
        id: id,
        title: 'تنبيه $id',
        body: 'نص التنبيه',
        kind: kind,
        isRead: isRead,
        createdAt: created,
        receivedAt: created,
        category: 'سياسة',
        articleId: articleId,
      );
    }

    test('التخزين والعدّ وعلامة القراءة', () async {
      await notificationsDao.save(makeNotification(id: 'n1'));
      await notificationsDao.save(makeNotification(id: 'n2', isRead: true));
      final items = await notificationsDao.watchAll().first;
      expect(items.length, 2);
      expect(await notificationsDao.watchUnreadCount().first, 1);

      await notificationsDao.markRead('n1');
      expect(await notificationsDao.watchUnreadCount().first, 0);
    });

    test('تعليم الكل كمقروء ومسح السجل', () async {
      await notificationsDao.save(makeNotification(id: 'n1'));
      await notificationsDao.save(makeNotification(id: 'n2'));
      await notificationsDao.markAllRead();
      expect(await notificationsDao.watchUnreadCount().first, 0);
      await notificationsDao.deleteAll();
      expect(await notificationsDao.watchAll().first, isEmpty);
    });

    test('الحفظ المتكرر لا يضاعف الإشعار', () async {
      await notificationsDao.save(makeNotification(id: 'n1'));
      await notificationsDao.save(makeNotification(id: 'n1', isRead: true));
      final items = await notificationsDao.watchAll().first;
      expect(items.length, 1);
      expect(items.first.isRead, isTrue);
    });
  });

  group('تهيئة SQLite', () {
    test('temp_store في الذاكرة لتجنب الاعتماد على sqlite3_temp_directory', () async {
      final row = await db.customSelect('PRAGMA temp_store').getSingle();
      expect(row.read<int>('temp_store'), 2); // 2 = MEMORY
    });

    test('خيارات الاتصال الأصلي لا تلمس sqlite3_temp_directory عبر FFI', () async {
      final options = connection.nativeDatabaseOptions();
      expect(options.shareAcrossIsolates, isTrue);
      expect(await options.tempDirectoryPath?.call(), isNull);
    });
  });
}
