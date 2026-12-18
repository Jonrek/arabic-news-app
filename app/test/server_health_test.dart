import 'package:arabic_news/core/database/app_database.dart' as db;
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/sync/application/connection_status_controller.dart';
import 'package:arabic_news/features/sync/data/server_health_service.dart';
import 'package:arabic_news/features/sync/domain/connection_state.dart'
    as domain;
import 'package:arabic_news/features/sync/domain/server_health.dart'
    show ServerHealthResult, ServerHealthStatus;
import 'package:arabic_news/shared/models/meta_info.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _FakeClient extends HttpClientService {
  _FakeClient(this.response);

  final Object response;

  @override
  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    String? ifNoneMatch,
    void Function(String etag)? onEtag,
  }) async {
    if (response is ApiException) throw response as ApiException;
    return response as Map<String, dynamic>;
  }
}

class _FakeHealthService extends ServerHealthService {
  _FakeHealthService(this.result)
    : super(
        client: HttpClientService(),
        endpoints: ApiEndpoints.forTesting('http://localhost:8080'),
      );

  final ServerHealthResult result;

  @override
  Future<ServerHealthResult> check() async => result;
}

Map<String, dynamic> _meta({
  int schema = 1,
  String runStatus = 'success',
  int failedSources = 0,
}) {
  return <String, dynamic>{
    'schema_version': schema,
    'last_updated_utc': '2026-12-11T10:00:00Z',
    'run_status': runStatus,
    'total_articles': 200,
    'new_articles': 5,
    'classified_articles': 200,
    'fallback_articles': 0,
    'social_posts': 3,
    'successful_sources': 10,
    'failed_sources': failedSources,
    'ai_provider_usage': <String, int>{'gemini': 5},
  };
}

void main() {
  group('ServerHealthService', () {
    test('reports a healthy server with response time and stats', () async {
      final service = ServerHealthService(
        client: _FakeClient(_meta()),
        endpoints: ApiEndpoints.forTesting('http://localhost:8080'),
      );
      final result = await service.check();

      expect(result.status, ServerHealthStatus.ok);
      expect(result.isReachable, isTrue);
      expect(result.isValid, isTrue);
      expect(result.totalArticles, 200);
      expect(result.failedSources, 0);
      expect(result.runStatus, RunStatus.success);
      expect(result.lastUpdatedUtc!.isUtc, isTrue);
      expect(result.responseTimeMs, isNotNull);
    });

    test('flags unsupported schema version as a data problem', () async {
      final service = ServerHealthService(
        client: _FakeClient(_meta(schema: 2)),
        endpoints: ApiEndpoints.forTesting('http://localhost:8080'),
      );
      final result = await service.check();

      expect(result.status, ServerHealthStatus.schemaMismatch);
      expect(result.isReachable, isTrue);
      expect(result.isValid, isFalse);
      expect(result.failure?.category.name, 'schemaVersion');
    });

    test('flags missing mandatory fields', () async {
      final service = ServerHealthService(
        client: _FakeClient(<String, dynamic>{
          'schema_version': 1,
          'run_status': 'success',
        }),
        endpoints: ApiEndpoints.forTesting('http://localhost:8080'),
      );
      final result = await service.check();

      expect(result.status, ServerHealthStatus.missingFields);
      expect(result.failure?.technicalMessage, contains('last_updated_utc'));
      expect(result.failure?.technicalMessage, contains('total_articles'));
    });

    test('separates offline, timeout, HTTP and invalid JSON', () async {
      Future<ServerHealthResult> check(Object response) {
        return ServerHealthService(
          client: _FakeClient(response),
          endpoints: ApiEndpoints.forTesting('http://localhost:8080'),
        ).check();
      }

      final offline = await check(
        const ApiException(
          ApiErrorKind.network,
          'down',
          cause: 'Failed host lookup',
        ),
      );
      final timeout = await check(
        const ApiException(ApiErrorKind.timeout, 'slow'),
      );
      final http = await check(
        const ApiException(
          ApiErrorKind.httpStatus,
          'HTTP 503',
          statusCode: 503,
        ),
      );
      final json = await check(
        const ApiException(ApiErrorKind.invalidJson, 'bad json'),
      );

      expect(offline.status, ServerHealthStatus.offline);
      expect(offline.failure?.category.name, 'dns');
      expect(timeout.status, ServerHealthStatus.timeout);
      expect(http.status, ServerHealthStatus.httpError);
      expect(http.httpStatus, 503);
      expect(json.status, ServerHealthStatus.invalidJson);
    });

    test('reports unconfigured endpoint without any network call', () async {
      final service = ServerHealthService(
        client: _FakeClient(_meta()),
        endpoints: ApiEndpoints.forTesting(''),
      );
      final result = await service.check();
      expect(result.status, ServerHealthStatus.notConfigured);
      expect(result.isReachable, isFalse);
    });
  });

  group('ConnectionStatusController', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    ProviderContainer containerFor({
      required ServerHealthService service,
      db.AppDatabase? database,
    }) {
      final resolved =
          database ?? db.AppDatabase.forTesting(NativeDatabase.memory());
      return ProviderContainer(
        overrides: [
          serverHealthServiceProvider.overrideWithValue(service),
          apiEndpointsProvider.overrideWithValue(
            ApiEndpoints.forTesting('http://localhost:8080'),
          ),
          preferencesProvider.overrideWithValue(AppPreferences.instance),
          databaseProvider.overrideWithValue(resolved),
        ],
      );
    }

    test('maps a healthy server to online', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final container = containerFor(
        service: _FakeHealthService(
          ServerHealthResult(
            status: ServerHealthStatus.ok,
            checkedAt: DateTime.now().toUtc(),
            messageAr: 'ok',
            responseTimeMs: 30,
            lastUpdatedUtc: DateTime.utc(2026, 12, 11, 10),
            runStatus: RunStatus.success,
            totalArticles: 200,
            failedSources: 0,
          ),
        ),
        database: database,
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(connectionStatusProvider.future);
      await container.read(connectionStatusProvider.notifier).checkNow();

      final state = container.read(connectionStatusProvider).value!;
      expect(state.status, domain.ConnectionStatus.online);
      expect(state.lastSuccess, isNotNull);
      expect(state.responseTimeMs, 30);
    });

    test('maps partial server runs to partial, not online', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final container = containerFor(
        service: _FakeHealthService(
          ServerHealthResult(
            status: ServerHealthStatus.ok,
            checkedAt: DateTime.now().toUtc(),
            messageAr: 'ok',
            runStatus: RunStatus.failed,
            failedSources: 2,
          ),
        ),
        database: database,
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(connectionStatusProvider.future);
      await container.read(connectionStatusProvider.notifier).checkNow();
      final state = container.read(connectionStatusProvider).value!;
      expect(state.status, domain.ConnectionStatus.partial);
      expect(state.failedSources, 2);
    });

    test('maps schema problems to a data error', () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final container = containerFor(
        service: _FakeHealthService(
          ServerHealthResult(
            status: ServerHealthStatus.schemaMismatch,
            checkedAt: DateTime.now().toUtc(),
            messageAr: 'bad schema',
          ),
        ),
        database: database,
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container.read(connectionStatusProvider.future);
      await container.read(connectionStatusProvider.notifier).checkNow();
      final state = container.read(connectionStatusProvider).value!;
      expect(state.status, domain.ConnectionStatus.dataError);
    });

    test(
      'full check reports a local storage error when DB is unavailable',
      () async {
        final database = db.AppDatabase.forTesting(NativeDatabase.memory());
        // افتح القاعدة فعلياً ثم أغلقها حتى يصبح الوصول إليها فاشلاً.
        await database.customSelect('SELECT 1').get();
        await database.close();
        final container = containerFor(
          service: _FakeHealthService(
            ServerHealthResult(
              status: ServerHealthStatus.ok,
              checkedAt: DateTime.now().toUtc(),
              messageAr: 'ok',
              runStatus: RunStatus.success,
            ),
          ),
          database: database,
        );
        addTearDown(container.dispose);

        await container.read(connectionStatusProvider.future);
        await container
            .read(connectionStatusProvider.notifier)
            .checkNow(fullCheck: true);
        final state = container.read(connectionStatusProvider).value!;
        expect(state.status, domain.ConnectionStatus.storageError);
      },
    );
  });
}
