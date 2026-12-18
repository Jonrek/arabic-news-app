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
    String title = 'خبر عاجل لامتحان البحث',
    String summary = 'ملخص قصير لخبر اختباري',
    String category = 'اقتصاد',
    int importance = 5,
    DateTime? publishedAt,
    DateTime? fetchedAt,
  }) {
    final published = publishedAt ?? DateTime.utc(2026, 11, 27, 10);
    return Article(
      id: id,
      title: title,
      content: '',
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
      expect(row!.isBookmarked, isTrue);
      expect(row.isRead, isTrue);
      expect(row.title, 'عنوان محدّث من السحابة');
    });

    test('المحفوظات معزولة ومنظّمة', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1'),
        makeArticle(id: 'a2'),
      ]);
      await articlesDao.setBookmarked('a2', true);
      await articlesDao.setBookmarked('a1', true);
      final bookmarks = await articlesDao.watchBookmarks().first;
      expect(bookmarks.map((r) => r.id), <String>['a1', 'a2']);
    });

    test('إخفاء الخبر لا يمسّ الأوزان ولا يحذفه', () async {
      await articlesDao.upsertCloudArticles(<Article>[makeArticle(id: 'a1')]);
      await articlesDao.hide('a1');
      final hidden = await articlesDao.hiddenIds();
      expect(hidden, contains('a1'));
      // السجل يبقى في DB (لا حذف/لا تأثير على الأوزان)؛ الإخفاء يُطبَّق في العرض.
      expect(await articlesDao.findById('a1'), isNotNull);
      await articlesDao.unhide('a1');
      expect(await articlesDao.hiddenIds(), isEmpty);
    });

    test('يُحفظ النص الأصلي والتحريري منفصلين', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(
          id: 'a-editorial',
          title: 'عنوان تحريري',
        ).copyWith(
          titleOriginal: 'Original headline',
          summaryOriginal: 'Original summary',
          editorialTitle: 'عنوان تحريري',
          editorialSummary: 'ملخص تحريري',
          editorialStyle: 'formal',
          language: 'en',
        ),
      ]);
      final row = await articlesDao.findById('a-editorial');
      expect(row, isNotNull);
      expect(row!.titleOriginal, 'Original headline');
      expect(row.editorialSummary, 'ملخص تحريري');
      expect(row.language, 'en');
    });

    test('التنظيف يحذف غير المحفوظ القديم فقط', () async {
      final now = DateTime.now().toUtc();
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(
          id: 'old',
          fetchedAt: now.subtract(const Duration(days: 10)),
        ),
        makeArticle(
          id: 'old-bookmarked',
          fetchedAt: now.subtract(const Duration(days: 10)),
        ),
        makeArticle(id: 'recent', fetchedAt: now),
      ]);
      await articlesDao.setBookmarked('old-bookmarked', true);
      final deleted = await articlesDao.cleanupOldArticles(days: 7);
      expect(deleted, 1);
      final rows = await articlesDao.getAll();
      expect(rows.map((r) => r.id).toSet(), <String>{'old-bookmarked', 'recent'});
    });
  });

  group('SearchDao (FTS5 + LIKE)', () {
    test('بحث FTS يعيد نتيجة صحيحة', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1', title: 'الذهب يرتفع عالمياً'),
        makeArticle(id: 'a2', title: 'طقس لطيف اليوم'),
      ]);
      final results = await searchDao.search('الذهب');
      expect(results.map((r) => r.id), contains('a1'));
      expect(results.map((r) => r.id), isNot(contains('a2')));
    });

    test('الكلمات القصيرة تستخدم LIKE وتُطابق جزئياً', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1', title: 'مصر تعلن خطة جديدة'),
      ]);
      final results = await searchDao.search('مصر');
      expect(results.map((r) => r.id), contains('a1'));
    });

    test('مدخل المستخدم لا يُمرَّر خاماً', () async {
      await articlesDao.upsertCloudArticles(<Article>[makeArticle(id: 'a1')]);
      final results = await searchDao.search('" ; DROP TABLE articles; --');
      expect(results, isA<List<Object?>>());
      final all = await articlesDao.getAll();
      expect(all.length, 1);
    });

    test('البحث داخل المحفوظات يحترم العلامة', () async {
      await articlesDao.upsertCloudArticles(<Article>[
        makeArticle(id: 'a1', title: 'النفط يرتفع'),
        makeArticle(id: 'a2', title: 'النفط ينخفض'),
      ]);
      await articlesDao.setBookmarked('a2', true);
      final results = await searchDao.searchBookmarks('النفط');
      expect(results.map((r) => r.id), <String>['a2']);
    });
  });

  group('NotificationsDao', () {
    AppNotification makeNotification({
      required String id,
      String kind = 'article',
      bool isRead = false,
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
    test('temp_store في الذاكرة لتجنب ملفات مؤقتة غير متاحة على Android', () async {
      final row = await db.customSelect('PRAGMA temp_store').getSingle();
      expect(row.read<int>('temp_store'), 2); // 2 = MEMORY
    });

    test('خيارات الاتصال الأصلية تستخدم إعداد drift_flutter الآمن', () async {
      final options = connection.nativeDatabaseOptions();
      expect(options.shareAcrossIsolates, isTrue);
      // لا نفرض null لمسار temp (كان يعطل إعداد temp directory الآمن على Android).
      expect(options.tempDirectoryPath, isNull);
    });
  });
}
