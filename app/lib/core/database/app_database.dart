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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {},
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() => createDatabaseConnection();
}
