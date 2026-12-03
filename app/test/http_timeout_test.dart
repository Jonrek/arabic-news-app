import 'dart:async';

import 'package:arabic_news/core/database/app_database.dart' as db;
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// عميل لا يستجيب أبداً: يحاكي شبكة معلّقة لاختبار عدم بقاء المزامنة عالقة.
class _NeverRespondingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return Completer<http.StreamedResponse>().future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('syncNow leaves running state and fails within the timeout', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        httpClientProvider.overrideWithValue(
          HttpClientService(
            client: _NeverRespondingClient(),
            timeout: const Duration(milliseconds: 80),
          ),
        ),
        apiEndpointsProvider.overrideWithValue(
          ApiEndpoints.forTesting('https://example.invalid'),
        ),
        preferencesProvider.overrideWithValue(AppPreferences.instance),
        databaseProvider.overrideWithValue(database),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await container.read(syncProvider.future);
    final stopwatch = Stopwatch()..start();
    await container
        .read(syncProvider.notifier)
        .syncNow()
        .timeout(const Duration(seconds: 10));
    stopwatch.stop();

    final state = container.read(syncProvider).value!;
    expect(state.status, isNot(SyncStatus.running));
    expect(state.status, SyncStatus.failed);
    expect(state.endpointErrors, hasLength(6));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
