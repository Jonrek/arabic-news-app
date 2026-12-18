import 'dart:convert';
import 'dart:io';

import 'package:arabic_news/core/database/app_database.dart' as db;
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_log_sink.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_logger.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_providers.dart';
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _MapHttp extends HttpClientService {
  _MapHttp(this.responses);

  final Map<String, Object> responses;
  final List<String> calls = <String>[];

  @override
  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    String? ifNoneMatch,
    void Function(String etag)? onEtag,
  }) async {
    final key = uri.pathSegments.last;
    calls.add(key);
    final response = responses[key];
    if (response is ApiException) throw response;
    if (response is Map<String, dynamic>) {
      onEtag?.call('etag-$key');
      return response;
    }
    throw const ApiException(ApiErrorKind.network, 'unexpected');
  }
}

Map<String, dynamic> _latest({
  int count = 1,
  DateTime? timestamp,
  int schema = 1,
}) {
  final at = (timestamp ?? DateTime.now().toUtc()).toUtc();
  final iso = at.toIso8601String();
  return <String, dynamic>{
    'schema_version': schema,
    'generated_at': iso,
    'articles': List<Map<String, dynamic>>.generate(
      count,
      (index) => <String, dynamic>{
        'id': 'article-$index',
        'title': 'خبر تجريبي $index',
        'summary_ar': 'ملخص تجريبي $index',
        'url': 'https://example.com/$index',
        'source_id': 'source-1',
        'source_name': 'مصدر تجريبي',
        'source_type': 'direct_rss',
        'category': 'سياسة',
        'importance_score': 5,
        'published_at': iso,
        'fetched_at': iso,
      },
    ),
  };
}

Map<String, dynamic> _social() => <String, dynamic>{
  'schema_version': 1,
  'generated_at': DateTime.now().toUtc().toIso8601String(),
  'social': <Object>[],
};

Map<String, dynamic> _meta({String runStatus = 'success'}) => <String, dynamic>{
  'schema_version': 1,
  'last_updated_utc': DateTime.now().toUtc().toIso8601String(),
  'run_status': runStatus,
  'total_articles': 1,
  'new_articles': 1,
  'classified_articles': 1,
  'fallback_articles': 0,
  'social_posts': 0,
  'successful_sources': 1,
  'failed_sources': 0,
  'ai_provider_usage': <String, int>{},
};

Map<String, dynamic> _appConfig() => <String, dynamic>{
  'schema_version': 1,
  'config_version': 1,
  'updated_at': DateTime.now().toUtc().toIso8601String(),
  'refresh_interval_minutes': 30,
  'min_importance_score': 2,
  'features': <String, bool>{
    'social_feed': true,
    'bookmarks': true,
    'personalization': true,
    'priority_keywords': true,
  },
  'categories': <String>['سياسة'],
  'announcements': <String, Object?>{'enabled': false, 'message_ar': ''},
};

Map<String, dynamic> _ads() => <String, dynamic>{
  'schema_version': 1,
  'enabled': false,
  'provider': 'none',
  'placements': <String, bool>{
    'home_feed': false,
    'article_between_items': false,
    'social_feed': false,
  },
  'frequency': <String, int>{'show_after_articles': 8},
};

Map<String, dynamic> _sources({bool empty = false}) => <String, dynamic>{
  'schema_version': 1,
  'sources': empty
      ? <Object>[]
      : <Map<String, dynamic>>[
          <String, dynamic>{
            'source_id': 'source-1',
            'name': 'مصدر تجريبي',
            'type': 'direct_rss',
            'enabled': true,
            'url': 'https://example.com/rss',
            'region': 'QA',
            'language': 'ar',
          },
        ],
};

Map<String, Object> _all({
  Map<String, dynamic>? latest,
  Map<String, dynamic>? social,
  Map<String, dynamic>? sources,
}) {
  return <String, Object>{
    'latest.json': latest ?? _latest(),
    'social.json': social ?? _social(),
    'meta.json': _meta(),
    'app_config.json': _appConfig(),
    'ads_config.json': _ads(),
    'sources_public.json': sources ?? _sources(),
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  ProviderContainer containerFor({
    required _MapHttp http,
    required db.AppDatabase database,
    required DiagnosticsLogger logger,
  }) {
    return ProviderContainer(
      overrides: [
        httpClientProvider.overrideWithValue(http),
        apiEndpointsProvider.overrideWithValue(
          ApiEndpoints.forTesting('http://localhost:8080'),
        ),
        preferencesProvider.overrideWithValue(AppPreferences.instance),
        databaseProvider.overrideWithValue(database),
        diagnosticsLoggerProvider.overrideWithValue(logger),
      ],
    );
  }

  test(
    'a single failed file is reported without blocking the other five',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
      final prefs = AppPreferences.instance;
      final healthy = _MapHttp(_all());
      final first = containerFor(
        http: healthy,
        database: database,
        logger: logger,
      );
      addTearDown(() async {
        first.dispose();
        await database.close();
      });

      await first.read(syncProvider.future);
      await first.read(syncProvider.notifier).syncNow();
      expect(first.read(syncProvider).value!.status, SyncStatus.success);

      final failing = _MapHttp(<String, Object>{
        ..._all(),
        'social.json': const ApiException(ApiErrorKind.network, 'down'),
      });
      final second = containerFor(
        http: failing,
        database: database,
        logger: logger,
      );
      addTearDown(second.dispose);

      await second.read(syncProvider.future);
      await second.read(syncProvider.notifier).syncNow();
      final state = second.read(syncProvider).value!;

      expect(state.status, SyncStatus.partial);
      expect(state.endpointErrors.keys, contains('social.json'));
      expect(state.endpointErrors['social.json'], contains('تعذّر الاتصال'));
      expect(
        state.endpointErrors.keys,
        isNot(contains('latest.json')),
        reason: 'failure of one file must not mark the rest as failed',
      );
      expect(state.articlesWritten, 1);
      expect(await prefs.getLastSync(), isNotNull);
    },
  );

  test(
    'invalid JSON in latest.json surfaces a data error, not a network one',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
      final healthy = _MapHttp(_all());
      final first = containerFor(
        http: healthy,
        database: database,
        logger: logger,
      );
      addTearDown(() async {
        first.dispose();
        await database.close();
      });

      await first.read(syncProvider.future);
      await first.read(syncProvider.notifier).syncNow();
      expect(await ArticlesDao(database).count(), 1);

      final broken = _MapHttp(<String, Object>{
        ..._all(),
        'latest.json': const ApiException(
          ApiErrorKind.invalidJson,
          'bad json',
          endpoint: 'latest.json',
        ),
      });
      final second = containerFor(
        http: broken,
        database: database,
        logger: logger,
      );
      addTearDown(second.dispose);

      await second.read(syncProvider.future);
      await second.read(syncProvider.notifier).syncNow();
      final state = second.read(syncProvider).value!;

      expect(state.status, SyncStatus.partial);
      expect(state.message, contains('بيانات'));
      expect(state.message, isNot(contains('الشبكة')));
      expect(state.endpointErrors['latest.json'], contains('بيانات غير صالحة'));

      // البيانات المحلية السابقة لم تُمسح.
      expect(await ArticlesDao(database).count(), 1);
    },
  );

  test(
    'unsupported schema version is a data failure, never shown as offline',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
      final http = _MapHttp(
        _all(latest: _latest(schema: 2), sources: _sources(empty: true)),
      );
      final container = containerFor(
        http: http,
        database: database,
        logger: logger,
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(syncProvider.future);
      await container.read(syncProvider.notifier).syncNow();
      final state = container.read(syncProvider).value!;

      expect(state.status, SyncStatus.failed);
      expect(state.message, contains('بيانات غير صالحة'));
      expect(state.message, isNot(contains('اتصال')));
      expect(state.endpointErrors['latest.json'], contains('إصدار البيانات'));
    },
  );

  test('empty or partially invalid latest.json does not throw', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
    final http = _MapHttp(<String, Object>{
      ..._all(),
      'latest.json': <String, dynamic>{
        'schema_version': 1,
        'generated_at': DateTime.now().toUtc().toIso8601String(),
        'articles': <Object>[
          <String, dynamic>{'id': 'missing-fields'},
        ],
      },
    });
    final container = containerFor(
      http: http,
      database: database,
      logger: logger,
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    final state = container.read(syncProvider).value!;

    expect(state.status, SyncStatus.success);
    expect(state.articlesWritten, 0);
    expect(await ArticlesDao(database).count(), 0);
  });

  test(
    'full cycle with the real production payload saves and reads back',
    () async {
      final fixture = File('test/fixtures/latest_production_sample.json');
      final production =
          jsonDecode(fixture.readAsStringSync()) as Map<String, dynamic>;
      // Keep fixture shape realistic but not date-fragile: cleanup removes
      // articles older than 7 days, so normalize timestamps to "now".
      final nowIso = DateTime.now().toUtc().toIso8601String();
      production['generated_at'] = nowIso;
      final arts = (production['articles'] as List).cast<Map<String, dynamic>>();
      for (final a in arts) {
        a['published_at'] = nowIso;
        a['fetched_at'] = nowIso;
      }
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
      final http = _MapHttp(_all(latest: production));
      final container = containerFor(
        http: http,
        database: database,
        logger: logger,
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(syncProvider.future);
      await container.read(syncProvider.notifier).syncNow();
      final state = container.read(syncProvider).value!;

      expect(state.status, SyncStatus.success);
      expect(state.articlesWritten, 3);
      expect(state.lastSync, isNotNull);
      expect(state.generatedAt!.isUtc, isTrue);
      expect(await ArticlesDao(database).count(), 3);
      expect(state.endpointErrors, isEmpty);

      await logger.flush();
      final sink = logger.sink as InMemoryDiagnosticsLogSink;
      final events = sink.lines
          .map((line) => jsonDecode(line) as Map<String, dynamic>)
          .toList(growable: false);
      expect(
        events.any(
          (event) =>
              event['stage'] == 'save_articles' && event['saved_count'] == 3,
        ),
        isTrue,
        reason: 'save stage must be logged with a read-back count',
      );
      expect(events.any((event) => event['stage'] == 'read_back'), isTrue);
      expect(
        events.any((event) => event['stage'] == 'fetch_files'),
        isFalse,
        reason: 'successful fetches need no error events',
      );
    },
  );

  test('200 articles persist across a database reopen', () async {
    final directory = Directory.systemTemp.createTempSync('arabic_news_db_');
    addTearDown(() {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });
    final file = File('${directory.path}${Platform.pathSeparator}news.sqlite');
    final timestamp = DateTime.now().toUtc();
    final logger = DiagnosticsLogger(sink: InMemoryDiagnosticsLogSink());
    final http = _MapHttp(
      _all(latest: _latest(count: 200, timestamp: timestamp)),
    );

    final database = db.AppDatabase.forTesting(NativeDatabase(file));
    final container = containerFor(
      http: http,
      database: database,
      logger: logger,
    );

    await container.read(syncProvider.future);
    await container.read(syncProvider.notifier).syncNow();
    expect(container.read(syncProvider).value!.articlesWritten, 200);
    expect(await ArticlesDao(database).count(), 200);

    container.dispose();
    await database.close();

    final reopened = db.AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);
    final dao = ArticlesDao(reopened);
    expect(await dao.count(), 200);
    final first = await dao.findById('article-0');
    expect(first, isNotNull);
    expect(first!.title, 'خبر تجريبي 0');
  });
}
