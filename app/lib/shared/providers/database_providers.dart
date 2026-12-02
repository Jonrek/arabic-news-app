import 'package:arabic_news/core/database/app_database.dart';
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/core/database/daos/interests_dao.dart';
import 'package:arabic_news/core/database/daos/notifications_dao.dart';
import 'package:arabic_news/core/database/daos/search_dao.dart';
import 'package:arabic_news/core/database/daos/social_dao.dart';
import 'package:arabic_news/core/database/daos/sources_dao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// قاعدة البيانات تُفتح مرة واحدة لدورة حياة التطبيق.
AppDatabase _createDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}

final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>(
  _createDatabase,
);

final Provider<ArticlesDao> articlesDaoProvider = Provider<ArticlesDao>(
  (ref) => ArticlesDao(ref.watch(databaseProvider)),
);

final Provider<SocialDao> socialDaoProvider = Provider<SocialDao>(
  (ref) => SocialDao(ref.watch(databaseProvider)),
);

final Provider<InterestsDao> interestsDaoProvider = Provider<InterestsDao>(
  (ref) => InterestsDao(ref.watch(databaseProvider)),
);

final Provider<SourcesDao> sourcesDaoProvider = Provider<SourcesDao>(
  (ref) => SourcesDao(ref.watch(databaseProvider)),
);

final Provider<SearchDao> searchDaoProvider = Provider<SearchDao>(
  (ref) => SearchDao(ref.watch(databaseProvider)),
);

final Provider<NotificationsDao> notificationsDaoProvider =
    Provider<NotificationsDao>(
  (ref) => NotificationsDao(ref.watch(databaseProvider)),
);
