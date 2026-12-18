import 'package:arabic_news/core/database/app_database.dart' as db;
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeHttp extends HttpClientService {
  _FakeHttp(this._responses);
  final Map<String, Object> _responses;
  final List<String> calls = <String>[];

  @override
  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    String? ifNoneMatch,
    void Function(String etag)? onEtag,
  }) async {
    calls.add('${uri.path}|${ifNoneMatch ?? ''}');
    final key = uri.pathSegments.last;
    final r = _responses[key];
    if (r is ApiException) throw r;
    if (r is Map<String, dynamic>) {
      onEtag?.call('etag-$key');
      return r;
    }
    throw const ApiException(ApiErrorKind.network, 'unexpected');
  }
}

class _FailingCountArticlesDao extends ArticlesDao {
  _FailingCountArticlesDao(super.db);

  @override
  Future<int> count() async {
    throw StateError('simulated sqlite read-back failure');
  }
}

Map<String, dynamic> _latest({int n = 1}) => {
  'schema_version': 1,
  'generated_at': '2026-11-29T10:00:00Z',
  'articles': List.generate(n, (i) => {
    'id': 'a$i',
    'title': 'خبر تجريبي $i',
    'summary_ar': 'ملخص تجريبي',
    'url': 'https://example.com/$i',
    'source_id': 's1',
    'source_name': 'مصدر تجريبي',
    'source_type': 'direct_rss',
    'category': 'سياسة',
    'importance_score': 5,
    'published_at': '2026-11-29T10:00:00Z',
    'fetched_at': '2026-11-29T10:00:00Z',
  }),
};

Map<String, dynamic> _social() => {'schema_version': 1, 'generated_at': '2026-11-29T10:00:00Z', 'social': <Object>[]};
Map<String, dynamic> _meta() => {'schema_version': 1, 'last_updated_utc': '2026-11-29T10:00:00Z', 'run_status': 'success', 'total_articles': 1, 'new_articles': 1, 'classified_articles': 1, 'fallback_articles': 0, 'social_posts': 0, 'successful_sources': 1, 'failed_sources': 0, 'ai_provider_usage': <String, int>{}};
Map<String, dynamic> _appConfig() => {'schema_version': 1, 'config_version': 1, 'updated_at': '2026-11-29T10:00:00Z', 'refresh_interval_minutes': 30, 'min_importance_score': 2, 'features': {'social_feed': true, 'bookmarks': true, 'personalization': true, 'priority_keywords': true}, 'categories': ['سياسة'], 'announcements': {'enabled': false, 'message_ar': ''}};
Map<String, dynamic> _ads() => {'schema_version': 1, 'enabled': false, 'provider': 'none', 'placements': {'home_feed': false, 'article_between_items': false, 'social_feed': false}, 'frequency': {'show_after_articles': 8}};
Map<String, dynamic> _sources() => {'schema_version': 1, 'sources': [ {'source_id': 's1', 'name': 'مصدر تجريبي', 'type': 'direct_rss', 'enabled': true, 'url': 'https://example.com/rss', 'region': 'QA', 'language': 'ar'} ]};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  test('304 with empty local DB forces full fetch and reports clear failure when still unavailable', () async {
    final prefs = AppPreferences.instance;
    await prefs.setEtag('latest.json', 'old');
    const notModified = ApiException(ApiErrorKind.invalidPayload, 'not modified', statusCode: 304);
    final fake = _FakeHttp({
      'latest.json': notModified,
      'social.json': notModified,
      'meta.json': _meta(),
      'app_config.json': _appConfig(),
      'ads_config.json': _ads(),
      'sources_public.json': notModified,
    });
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(fake),
      apiEndpointsProvider.overrideWithValue(ApiEndpoints.forTesting('http://localhost:8080')),
      preferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
    ]);
    addTearDown(() async { container.dispose(); await database.close(); });

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    final state = container.read(syncProvider).value!;
    expect(state.status, SyncStatus.failed);
    expect(state.message, contains('\u0644\u0627 \u062a\u0648\u062c\u062f \u0628\u064a\u0627\u0646\u0627\u062a \u0645\u062d\u0641\u0648\u0638\u0629'));
    expect(fake.calls.where((c) => c.startsWith('/latest.json')).length, 2);
    expect(fake.calls.where((c) => c.startsWith('/sources_public.json')).length, 2);
  });

  test('sync failure with existing local data reports cached copy message', () async {
    final prefs = AppPreferences.instance;
    final fake = _FakeHttp({
      'latest.json': _latest(),
      'social.json': _social(),
      'meta.json': _meta(),
      'app_config.json': _appConfig(),
      'ads_config.json': _ads(),
      'sources_public.json': _sources(),
    });
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(fake),
      apiEndpointsProvider.overrideWithValue(ApiEndpoints.forTesting('http://localhost:8080')),
      preferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
    ]);
    addTearDown(() async { container.dispose(); await database.close(); });

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    expect(container.read(syncProvider).value!.status, SyncStatus.success);

    final failing = _FakeHttp({
      for (final k in ['latest.json','social.json','meta.json','app_config.json','ads_config.json','sources_public.json'])
        k: const ApiException(ApiErrorKind.network, 'down'),
    });
    final container2 = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(failing),
      apiEndpointsProvider.overrideWithValue(ApiEndpoints.forTesting('http://localhost:8080')),
      preferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
    ]);
    addTearDown(container2.dispose);
    await container2.read(syncProvider.future);
    await container2.read(syncProvider.notifier).syncNow();
    final state = container2.read(syncProvider).value!;
    expect(state.status, SyncStatus.partial);
    expect(state.message, contains('\u0622\u062e\u0631 \u0646\u0633\u062e\u0629 \u0645\u062d\u0641\u0648\u0638\u0629'));
  });

  test('فشل المزامنة لا يحذف الأخبار المحفوظة القديمة', () async {
    final prefs = AppPreferences.instance;
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final articlesDao = ArticlesDao(database);
    final seed = Article.fromJson(
      (_latest()['articles'] as List<Object?>).first as Map<String, dynamic>,
    );
    await articlesDao.upsertCloudArticles(<Article>[seed]);
    expect(await articlesDao.count(), 1);

    final failing = _FakeHttp({
      for (final key in <String>[
        'latest.json',
        'social.json',
        'meta.json',
        'app_config.json',
        'ads_config.json',
        'sources_public.json',
      ])
        key: const ApiException(ApiErrorKind.network, 'down'),
    });
    final container = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(failing),
      apiEndpointsProvider.overrideWithValue(ApiEndpoints.forTesting('http://localhost:8080')),
      preferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
    ]);
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    expect(await articlesDao.count(), 1);
  });

  test('لا تعتبر المزامنة ناجحة إذا فشل حفظ/قراءة الأخبار المحلية', () async {
    final prefs = AppPreferences.instance;
    final fake = _FakeHttp({
      'latest.json': _latest(n: 3),
      'social.json': _social(),
      'meta.json': _meta(),
      'app_config.json': _appConfig(),
      'ads_config.json': _ads(),
      'sources_public.json': _sources(),
    });
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      httpClientProvider.overrideWithValue(fake),
      apiEndpointsProvider.overrideWithValue(ApiEndpoints.forTesting('http://localhost:8080')),
      preferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(database),
      articlesDaoProvider.overrideWithValue(_FailingCountArticlesDao(database)),
    ]);
    addTearDown(() async { container.dispose(); await database.close(); });

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    final state = container.read(syncProvider).value!;
    // يجب ألا تُبلغ المزامنة عن نجاح حفظ الأخبار عندما تفشل قراءة/حفظ DB.
    expect(state.status, isNot(SyncStatus.success));
    expect(state.articlesWritten, 0);
    expect(state.endpointErrors.keys, contains('latest.json'));
  });
}
