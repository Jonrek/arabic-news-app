import 'package:arabic_news/core/database/connection.dart';
import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// قاعدة البيانات المحلية الواحدة: Native وWeb من نفس المخطط.
@DriftDatabase(include: {'tables.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// للاختبارات فقط (قاعدة في الذاكرة).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(articles, articles.titleOriginal);
            await migrator.addColumn(articles, articles.summaryOriginal);
            await migrator.addColumn(articles, articles.editorialTitle);
            await migrator.addColumn(articles, articles.editorialSummary);
            await migrator.addColumn(articles, articles.editorialStyle);
            await migrator.addColumn(articles, articles.editorialStatus);
            await migrator.addColumn(articles, articles.editorialUpdatedAt);
            await migrator.addColumn(articles, articles.language);
          }
          if (from < 3) {
            await migrator.createTable(appNotifications);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // لا نضبط sqlite3_temp_directory عبر FFI على Android (قد لا يوجد
          // الرمز في مكتبة النظام)، لذا نمنع SQLite من استخدام ملفات مؤقتة
          // في /tmp غير المتاح للتطبيق بدلًا من ذلك.
          await customStatement('PRAGMA temp_store = MEMORY');
        },
      );

  static QueryExecutor _openConnection() => createDatabaseConnection();
}
