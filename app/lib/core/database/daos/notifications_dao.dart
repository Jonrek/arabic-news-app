import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/models/app_notification.dart';
import 'package:drift/drift.dart';

/// قراءة/كتابة مركز الإشعارات المحلي.
class NotificationsDao {
  NotificationsDao(this._db);

  final database.AppDatabase _db;

  Stream<List<AppNotification>> watchAll({int limit = 200}) {
    final query = _db.select(_db.appNotifications)
      ..orderBy([
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.receivedAt),
      ])
      ..limit(limit);
    return query.watch().map(
          (rows) => rows.map(_fromRow).toList(growable: false),
        );
  }

  Stream<int> watchUnreadCount() {
    final query = _db.selectOnly(_db.appNotifications)
      ..addColumns(<Expression<int>>[countAll()])
      ..where(_db.appNotifications.isRead.equals(false));
    return query.watchSingle().map((row) => row.read(countAll()) ?? 0);
  }

  Future<void> save(AppNotification notification) async {
    await _db.into(_db.appNotifications).insert(
          database.AppNotificationsCompanion.insert(
            id: notification.id,
            title: notification.title,
            body: Value(notification.body),
            category: Value(notification.category),
            articleId: Value(notification.articleId),
            link: Value(notification.link),
            kind: Value(notification.kind),
            isRead: Value(notification.isRead),
            createdAt: notification.createdAt.millisecondsSinceEpoch,
            receivedAt: notification.receivedAt.millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> markRead(String id) async {
    await (_db.update(_db.appNotifications)
          ..where((table) => table.id.equals(id)))
        .write(const database.AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<void> markAllRead() async {
    await (_db.update(_db.appNotifications)
          ..where((table) => table.isRead.equals(false)))
        .write(const database.AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<void> deleteAll() => _db.delete(_db.appNotifications).go();

  AppNotification _fromRow(database.AppNotification row) {
    return AppNotification(
      id: row.id,
      title: row.title,
      body: row.body,
      kind: row.kind,
      isRead: row.isRead,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(row.createdAt, isUtc: true),
      receivedAt:
          DateTime.fromMillisecondsSinceEpoch(row.receivedAt, isUtc: true),
      category: row.category,
      articleId: row.articleId,
      link: row.link,
    );
  }
}
