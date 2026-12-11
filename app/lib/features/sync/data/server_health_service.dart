/// فحص حقيقي لصحة الخادم: `meta.json` فقط، مع قياس زمن الاستجابة والتحقق
/// من HTTP وJSON و`schema_version` والحقول الأساسية.
library;

import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/features/sync/domain/server_health.dart';
import 'package:arabic_news/shared/models/feed_payloads.dart';
import 'package:arabic_news/shared/models/meta_info.dart';

class ServerHealthService {
  const ServerHealthService({required this.client, required this.endpoints});

  final HttpClientService client;
  final ApiEndpoints endpoints;

  Future<ServerHealthResult> check() async {
    final checkedAt = DateTime.now().toUtc();
    if (!endpoints.isConfigured) {
      return ServerHealthResult(
        status: ServerHealthStatus.notConfigured,
        checkedAt: checkedAt,
        messageAr: 'عنوان خادم البيانات غير مضبوط.',
      );
    }

    final stopwatch = Stopwatch()..start();
    try {
      final json = await client.getJson(endpoints.uri(RemoteEndpoint.meta));
      stopwatch.stop();
      final responseTimeMs = stopwatch.elapsedMilliseconds;

      final version = asInt(json['schema_version'], fallback: 0);
      if (version != kSupportedSchemaVersion) {
        final failure = SyncFailure.fromError(
          SchemaVersionException(received: version, endpoint: 'meta.json'),
          stage: DiagnosticStage.schemaValidation,
          endpoint: 'meta.json',
        );
        return ServerHealthResult(
          status: ServerHealthStatus.schemaMismatch,
          checkedAt: checkedAt,
          responseTimeMs: responseTimeMs,
          messageAr: 'إصدار بيانات الخادم غير مدعوم.',
          failure: failure,
        );
      }

      final lastUpdated = parseUtcDateTime(json['last_updated_utc']);
      final runStatusRaw = asStringOrNull(json['run_status']);
      final totalArticles = json['total_articles'];
      final missing = <String>[];
      if (lastUpdated == null) missing.add('last_updated_utc');
      if (runStatusRaw == null) missing.add('run_status');
      if (totalArticles is! num) missing.add('total_articles');
      if (missing.isNotEmpty) {
        return ServerHealthResult(
          status: ServerHealthStatus.missingFields,
          checkedAt: checkedAt,
          responseTimeMs: responseTimeMs,
          messageAr: 'بيانات الخادم ناقصة الحقول الأساسية.',
          failure: SyncFailure(
            category: DiagnosticCategory.jsonParsing,
            stage: DiagnosticStage.jsonDecode,
            userMessage: 'وصلت بيانات ناقصة من الخادم.',
            technicalMessage: 'missing fields: ${missing.join(', ')}',
            endpoint: 'meta.json',
          ),
        );
      }

      final meta = MetaInfo.fromJson(json);
      return ServerHealthResult(
        status: ServerHealthStatus.ok,
        checkedAt: checkedAt,
        responseTimeMs: responseTimeMs,
        lastUpdatedUtc: meta.lastUpdatedUtc,
        runStatus: meta.runStatus,
        totalArticles: meta.totalArticles,
        failedSources: meta.failedSources,
        messageAr: 'الخادم متاح وبياناته صالحة.',
      );
    } on ApiException catch (error, stackTrace) {
      stopwatch.stop();
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.serverCheck,
        endpoint: 'meta.json',
        stackTrace: stackTrace,
      );
      return ServerHealthResult(
        status: _statusForApi(error),
        checkedAt: checkedAt,
        httpStatus: error.statusCode,
        responseTimeMs: stopwatch.elapsedMilliseconds,
        messageAr: _messageForApi(error),
        failure: failure,
      );
    } catch (error, stackTrace) {
      stopwatch.stop();
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.serverCheck,
        endpoint: 'meta.json',
        stackTrace: stackTrace,
      );
      return ServerHealthResult(
        status: ServerHealthStatus.unexpected,
        checkedAt: checkedAt,
        responseTimeMs: stopwatch.elapsedMilliseconds,
        messageAr: 'خطأ غير متوقع أثناء فحص الخادم.',
        failure: failure,
      );
    }
  }

  static ServerHealthStatus _statusForApi(ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return ServerHealthStatus.offline;
      case ApiErrorKind.timeout:
        return ServerHealthStatus.timeout;
      case ApiErrorKind.httpStatus:
        return ServerHealthStatus.httpError;
      case ApiErrorKind.invalidJson:
      case ApiErrorKind.invalidPayload:
        return ServerHealthStatus.invalidJson;
      case ApiErrorKind.schemaMismatch:
        return ServerHealthStatus.schemaMismatch;
      case ApiErrorKind.unsupportedPlatform:
      case ApiErrorKind.unknown:
        return ServerHealthStatus.unexpected;
    }
  }

  static String _messageForApi(ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return 'لا يمكن الوصول إلى الخادم.';
      case ApiErrorKind.timeout:
        return 'انتهت مهلة الوصول إلى الخادم.';
      case ApiErrorKind.httpStatus:
        return 'الخادم ردّ بخطأ HTTP ${error.statusCode ?? ''}.'.trim();
      case ApiErrorKind.invalidJson:
      case ApiErrorKind.invalidPayload:
        return 'استجابة الخادم ليست JSON صالحاً.';
      case ApiErrorKind.schemaMismatch:
        return 'إصدار بيانات الخادم غير مدعوم.';
      case ApiErrorKind.unsupportedPlatform:
      case ApiErrorKind.unknown:
        return 'خطأ غير متوقع أثناء فحص الخادم.';
    }
  }
}
