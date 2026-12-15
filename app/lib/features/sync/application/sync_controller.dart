import 'package:arabic_news/core/diagnostics/diagnostic_event.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_logger.dart';
import 'package:arabic_news/core/diagnostics/diagnostics_providers.dart';
import 'package:arabic_news/core/diagnostics/sync_failure.dart';
import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/features/config/application/config_providers.dart';
import 'package:arabic_news/shared/models/feed_payloads.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncStatus { idle, running, success, partial, failed }

/// حالة المزامنة المعروضة في الواجهة.
class SyncState {
  const SyncState({
    required this.status,
    required this.isConfigured,
    this.lastSync,
    this.generatedAt,
    this.articlesWritten = 0,
    this.postsWritten = 0,
    this.sourcesWritten = 0,
    this.message = '',
    this.endpointErrors = const <String, String>{},
    this.lastFailure,
  });

  final SyncStatus status;
  final bool isConfigured;
  final DateTime? lastSync;
  final DateTime? generatedAt;
  final int articlesWritten;
  final int postsWritten;
  final int sourcesWritten;
  final String message;
  final Map<String, String> endpointErrors;
  final SyncFailure? lastFailure;

  bool get hasErrors => endpointErrors.isNotEmpty;

  SyncState copyWith({
    SyncStatus? status,
    bool? isConfigured,
    DateTime? lastSync,
    DateTime? generatedAt,
    int? articlesWritten,
    int? postsWritten,
    int? sourcesWritten,
    String? message,
    Map<String, String>? endpointErrors,
    SyncFailure? lastFailure,
  }) {
    return SyncState(
      status: status ?? this.status,
      isConfigured: isConfigured ?? this.isConfigured,
      lastSync: lastSync ?? this.lastSync,
      generatedAt: generatedAt ?? this.generatedAt,
      articlesWritten: articlesWritten ?? this.articlesWritten,
      postsWritten: postsWritten ?? this.postsWritten,
      sourcesWritten: sourcesWritten ?? this.sourcesWritten,
      message: message ?? this.message,
      endpointErrors: endpointErrors ?? this.endpointErrors,
      lastFailure: lastFailure ?? this.lastFailure,
    );
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<SyncController, SyncState> syncProvider =
    AsyncNotifierProvider<SyncController, SyncState>(
      SyncController.new,
      retry: _noRetry,
    );

/// مزامنة الملفات الستة بمراحل مستقلة: فشل ملف أو مرحلة لا يُسقط البقية.
///
/// الترتيب: جلب → HTTP → JSON → schema_version → Models → استبعاد غير صالح →
/// Drift → إعادة قراءة DB → تنظيف → حفظ وقت آخر نجاح.
class SyncController extends AsyncNotifier<SyncState> {
  bool _running = false;

  @override
  Future<SyncState> build() async {
    final endpoints = ref.read(apiEndpointsProvider);
    final lastSync = await ref.read(preferencesProvider).getLastSync();
    final generated = await ref.read(preferencesProvider).getLastGenerated();
    return SyncState(
      status: endpoints.isConfigured ? SyncStatus.idle : SyncStatus.failed,
      isConfigured: endpoints.isConfigured,
      lastSync: lastSync,
      generatedAt: generated,
      message: endpoints.isConfigured
          ? 'جاهز للمزامنة'
          : 'عنوان خادم البيانات غير مضبوط. تحقق من إعدادات الاتصال.',
    );
  }

  Future<void> syncNow() async {
    final initial = state.value;
    if (initial == null ||
        !initial.isConfigured ||
        initial.status == SyncStatus.running ||
        _running) {
      return;
    }

    _running = true;
    final logger = ref.read(diagnosticsLoggerProvider);
    final syncStopwatch = Stopwatch()..start();
    final startedAt = DateTime.now().toUtc();

    state = AsyncData(
      initial.copyWith(
        status: SyncStatus.running,
        message: 'جارٍ تحديث الأخبار…',
      ),
    );
    logger.info(
      category: DiagnosticCategory.lifecycle,
      stage: DiagnosticStage.startup,
      message: 'بدء دورة مزامنة',
    );

    try {
      final endpoints = ref.read(apiEndpointsProvider);
      final client = ref.read(httpClientProvider);
      final prefs = ref.read(preferencesProvider);

      final articlesDao = ref.read(articlesDaoProvider);
      final socialDao = ref.read(socialDaoProvider);
      final sourcesDao = ref.read(sourcesDaoProvider);

      final local = await _localPresence(logger);
      final results = await Future.wait<_EndpointResult>([
        for (final endpoint in RemoteEndpoint.values)
          _fetch(
            endpoint,
            endpoints,
            client,
            prefs,
            logger,
            forceFresh: _shouldForceFresh(
              endpoint,
              hasLocalArticles: local.articles,
              hasLocalSocial: local.social,
              hasLocalSources: local.sources,
            ),
          ),
      ]);

      _logAggregateFetch(results, logger);

      final errors = <String, String>{};
      final categories = <DiagnosticCategory>{};
      SyncFailure? lastFailure;

      void record(String file, SyncFailure failure) {
        errors[file] = failure.userMessage;
        categories.add(failure.category);
        lastFailure = failure;
      }

      // فشل الجلب (شبكة/HTTP/JSON) يُسجَّل لكل ملف على حدة، لا يُبتلع.
      for (var index = 0; index < results.length; index++) {
        final failure = results[index].failure;
        if (failure != null) {
          record(RemoteEndpoint.values[index].fileName, failure);
        }
      }

      var articlesWritten = 0;
      var postsWritten = 0;
      var sourcesWritten = 0;
      DateTime? generatedAt;

      final latest = results[RemoteEndpoint.latest.index];
      if (latest.notModified) {
        logger.info(
          category: DiagnosticCategory.lifecycle,
          stage: DiagnosticStage.saveArticles,
          message: 'latest.json بلا تغييرات (304)',
          endpoint: 'latest.json',
        );
      } else if (latest.json != null) {
        final fileWatch = Stopwatch()..start();
        try {
          final feed = LatestFeed.fromJson(latest.json!);
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.modelParsing,
            endpoint: 'latest.json',
            message: 'تحليل حِزمة الأخبار',
            receivedCount: asList(latest.json!['articles']).length,
            parsedCount: feed.articles.length,
            skippedCount: feed.skippedArticles,
            schemaVersion: kSupportedSchemaVersion,
            durationMs: fileWatch.elapsedMilliseconds,
          );

          await articlesDao.upsertCloudArticles(feed.articles);
          final readBack = await articlesDao.count();
          if (feed.articles.isNotEmpty) {
            final probe = await articlesDao.findById(feed.articles.first.id);
            if (probe == null) {
              throw StateError('read-back missing saved article');
            }
          }
          articlesWritten = feed.articles.length;
          generatedAt = feed.generatedAt;
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveArticles,
            endpoint: 'latest.json',
            message: 'حُفظت الأخبار وأُعيدت قراءتها من Drift',
            receivedCount: asList(latest.json!['articles']).length,
            parsedCount: feed.articles.length,
            savedCount: readBack,
            skippedCount: feed.skippedArticles,
            durationMs: fileWatch.elapsedMilliseconds,
          );
        } on SchemaVersionException catch (error, stackTrace) {
          record(
            'latest.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.schemaValidation,
              endpoint: 'latest.json',
              stackTrace: stackTrace,
            ),
          );
        } catch (error, stackTrace) {
          record(
            'latest.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveArticles,
              endpoint: 'latest.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      final social = results[RemoteEndpoint.social.index];
      if (social.notModified) {
        logger.info(
          category: DiagnosticCategory.lifecycle,
          stage: DiagnosticStage.saveSocial,
          message: 'social.json بلا تغييرات (304)',
          endpoint: 'social.json',
        );
      } else if (social.json != null) {
        final fileWatch = Stopwatch()..start();
        try {
          final feed = SocialFeed.fromJson(social.json!);
          await socialDao.replaceAll(feed.posts);
          final readBack = await socialDao.getAll();
          if (feed.posts.isNotEmpty && readBack.isEmpty) {
            throw StateError('read-back missing saved social posts');
          }
          postsWritten = feed.posts.length;
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveSocial,
            endpoint: 'social.json',
            message: 'حُفظت المنشورات وأُعيدت قراءتها من Drift',
            parsedCount: feed.posts.length,
            savedCount: readBack.length,
            skippedCount: feed.skippedPosts,
            durationMs: fileWatch.elapsedMilliseconds,
          );
        } catch (error, stackTrace) {
          record(
            'social.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveSocial,
              endpoint: 'social.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      final sources = results[RemoteEndpoint.sourcesPublic.index];
      if (sources.notModified) {
        logger.info(
          category: DiagnosticCategory.lifecycle,
          stage: DiagnosticStage.saveSources,
          message: 'sources_public.json بلا تغييرات (304)',
          endpoint: 'sources_public.json',
        );
      } else if (sources.json != null) {
        final fileWatch = Stopwatch()..start();
        try {
          final payload = SourcesPayload.fromJson(sources.json!);
          await sourcesDao.upsertPublicSources(payload.sources);
          final readBack = await sourcesDao.watchSources().first;
          if (payload.sources.isNotEmpty && readBack.isEmpty) {
            throw StateError('read-back missing saved sources');
          }
          sourcesWritten = payload.sources.length;
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveSources,
            endpoint: 'sources_public.json',
            message: 'حُفظت المصادر وأُعيدت قراءتها من Drift',
            parsedCount: payload.sources.length,
            savedCount: readBack.length,
            skippedCount: payload.skippedSources,
            durationMs: fileWatch.elapsedMilliseconds,
          );
          try {
            await prefs.setCachedConfig(
              ConfigCacheKeys.sourcesPublic,
              <String, dynamic>{
                'schema_version': 1,
                'sources': payload.sources.map((s) => s.toJson()).toList(),
              },
            );
          } catch (error, stackTrace) {
            logger.error(
              category: DiagnosticCategory.storage,
              stage: DiagnosticStage.saveSources,
              message: 'تعذّر تحديث النسخة المخبأة من المصادر',
              exception: error,
              stackTrace: stackTrace,
              endpoint: 'sources_public.json',
            );
          }
        } catch (error, stackTrace) {
          record(
            'sources_public.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveSources,
              endpoint: 'sources_public.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      final appConfig = results[RemoteEndpoint.appConfig.index];
      if (appConfig.json != null) {
        try {
          await ref.read(appConfigProvider.notifier).apply(appConfig.json!);
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveConfig,
            endpoint: 'app_config.json',
            message: 'طُبّق إعداد التطبيق',
          );
        } catch (error, stackTrace) {
          record(
            'app_config.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveConfig,
              endpoint: 'app_config.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      final ads = results[RemoteEndpoint.adsConfig.index];
      if (ads.json != null) {
        try {
          await ref.read(adsConfigProvider.notifier).apply(ads.json!);
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveConfig,
            endpoint: 'ads_config.json',
            message: 'طُبّق إعداد الإعلانات',
          );
        } catch (error, stackTrace) {
          record(
            'ads_config.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveConfig,
              endpoint: 'ads_config.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      final meta = results[RemoteEndpoint.meta.index];
      if (meta.json != null) {
        try {
          ref.read(metaInfoProvider.notifier).apply(meta.json!);
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.saveConfig,
            endpoint: 'meta.json',
            message: 'حُدّثت معلومات آخر تشغيل',
          );
        } catch (error, stackTrace) {
          record(
            'meta.json',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.saveConfig,
              endpoint: 'meta.json',
              stackTrace: stackTrace,
            ),
          );
        }
      }

      // لا نُنظّف إلا بعد حفظ بيانات جديدة فعلاً؛ فشل مؤقت أو 304 لا يجب أن
      // يحذف النسخة المحفوظة التي يعتمد عليها العرض عند انقطاع الشبكة.
      final hasFreshData =
          articlesWritten > 0 || postsWritten > 0 || sourcesWritten > 0;
      if (hasFreshData) {
        final cleanupWatch = Stopwatch()..start();
        try {
          await articlesDao.cleanupOldArticles(days: 7);
          await socialDao.cleanupOld(days: 30);
          logger.info(
            category: DiagnosticCategory.lifecycle,
            stage: DiagnosticStage.cleanup,
            message: 'اكتمل تنظيف العناصر القديمة',
            durationMs: cleanupWatch.elapsedMilliseconds,
          );
        } catch (error, stackTrace) {
          record(
            'cleanup',
            SyncFailure.fromError(
              error,
              stage: DiagnosticStage.cleanup,
              stackTrace: stackTrace,
            ),
          );
        }
      } else {
        logger.info(
          category: DiagnosticCategory.lifecycle,
          stage: DiagnosticStage.cleanup,
          message: 'تُخطّى التنظيف: لا توجد بيانات جديدة محفوظة في هذه الدورة',
        );
      }

      final readBackWatch = Stopwatch()..start();
      final counts = await _readBackCounts(logger, readBackWatch);

      final now = DateTime.now().toUtc();
      final hasNewData = hasFreshData;
      final hasLocalData = counts != null && counts.hasAny;
      final status = errors.isEmpty
          ? SyncStatus.success
          : (hasNewData || hasLocalData)
          ? SyncStatus.partial
          : SyncStatus.failed;
      final dominant = _dominantCategory(categories);

      if (status != SyncStatus.failed) {
        await prefs.setLastSync(now);
        if (generatedAt != null) {
          await prefs.setLastGenerated(generatedAt);
        }
      }

      final message = _messageFor(
        status,
        hasNewData: hasNewData,
        hasLocalData: hasLocalData,
        dominant: dominant,
      );

      logger.info(
        category: DiagnosticCategory.lifecycle,
        stage: DiagnosticStage.readBack,
        message: 'انتهت دورة المزامنة: ${status.name}',
        durationMs: syncStopwatch.elapsedMilliseconds,
        receivedCount: results.where((r) => r.json != null).length,
        savedCount: articlesWritten + postsWritten + sourcesWritten,
        skippedCount: errors.length,
        extra: <String, Object?>{
          'status': status.name,
          'errors': errors.keys.toList(growable: false),
          'local_articles': counts?.articles,
          'local_posts': counts?.posts,
          'local_sources': counts?.sources,
          'started_at': startedAt.toIso8601String(),
        },
      );

      if (!ref.mounted) return;
      state = AsyncData(
        SyncState(
          status: status,
          isConfigured: true,
          lastSync: status == SyncStatus.failed ? initial.lastSync : now,
          generatedAt: generatedAt ?? initial.generatedAt,
          articlesWritten: articlesWritten,
          postsWritten: postsWritten,
          sourcesWritten: sourcesWritten,
          message: message,
          endpointErrors: Map<String, String>.unmodifiable(errors),
          lastFailure: lastFailure,
        ),
      );
    } catch (error, stackTrace) {
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.unknown,
        stackTrace: stackTrace,
      );
      logger.error(
        category: failure.category,
        stage: failure.stage,
        message: failure.technicalMessage,
        exception: error,
        stackTrace: stackTrace,
      );
      if (!ref.mounted) return;
      state = AsyncData(
        initial.copyWith(
          status: SyncStatus.failed,
          message: initial.isConfigured
              ? _unexpectedMessage(failure)
              : initial.message,
          lastFailure: failure,
        ),
      );
    } finally {
      syncStopwatch.stop();
      _running = false;
    }
  }

  Future<_EndpointResult> _fetch(
    RemoteEndpoint endpoint,
    ApiEndpoints endpoints,
    HttpClientService client,
    AppPreferences prefs,
    DiagnosticsLogger logger, {
    bool forceFresh = false,
  }) async {
    final fileName = endpoint.fileName;
    final stopwatch = Stopwatch()..start();
    try {
      final etag = forceFresh ? null : await prefs.getEtag(fileName);
      final json = await client.getJson(
        endpoints.uri(endpoint),
        ifNoneMatch: etag,
        onEtag: (value) => prefs.setEtag(fileName, value),
      );
      stopwatch.stop();
      return _EndpointResult(
        json: json,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } on ApiException catch (error, stackTrace) {
      if (error.statusCode == 304) {
        if (!forceFresh) {
          stopwatch.stop();
          return _EndpointResult(
            notModified: true,
            durationMs: stopwatch.elapsedMilliseconds,
          );
        }
        // قاعدة محلية فارغة + 304: امسح ETag وأعد الجلب كاملاً مرة واحدة.
        await prefs.removeEtag(fileName);
        try {
          final json = await client.getJson(
            endpoints.uri(endpoint),
            onEtag: (value) => prefs.setEtag(fileName, value),
          );
          stopwatch.stop();
          return _EndpointResult(
            json: json,
            durationMs: stopwatch.elapsedMilliseconds,
          );
        } on ApiException catch (retryError, retryStack) {
          stopwatch.stop();
          if (retryError.statusCode == 304) {
            final failure = SyncFailure(
              category: DiagnosticCategory.unexpected,
              stage: DiagnosticStage.fetch,
              userMessage:
                  'الخادم أبلغ بعدم وجود تغييرات، لكن لا توجد بيانات محلية محفوظة لهذا الملف.',
              technicalMessage: 'force-fresh retry still returned 304',
              exceptionType: retryError.runtimeType.toString(),
              stackTrace: retryStack.toString(),
              endpoint: fileName,
              httpStatus: 304,
            );
            _logFailure(
              logger,
              failure,
              durationMs: stopwatch.elapsedMilliseconds,
            );
            return _EndpointResult(
              failure: failure,
              durationMs: stopwatch.elapsedMilliseconds,
            );
          }
          final failure = SyncFailure.fromError(
            retryError,
            stage: DiagnosticStage.fetch,
            endpoint: fileName,
            stackTrace: retryStack,
          );
          _logFailure(
            logger,
            failure,
            durationMs: stopwatch.elapsedMilliseconds,
          );
          return _EndpointResult(
            failure: failure,
            durationMs: stopwatch.elapsedMilliseconds,
          );
        } catch (retryError, retryStack) {
          stopwatch.stop();
          final failure = SyncFailure.fromError(
            retryError,
            stage: DiagnosticStage.fetch,
            endpoint: fileName,
            stackTrace: retryStack,
          );
          _logFailure(
            logger,
            failure,
            durationMs: stopwatch.elapsedMilliseconds,
          );
          return _EndpointResult(
            failure: failure,
            durationMs: stopwatch.elapsedMilliseconds,
          );
        }
      }

      stopwatch.stop();
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.fetch,
        endpoint: fileName,
        stackTrace: stackTrace,
      );
      _logFailure(logger, failure, durationMs: stopwatch.elapsedMilliseconds);
      return _EndpointResult(
        failure: failure,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    } catch (error, stackTrace) {
      stopwatch.stop();
      final failure = SyncFailure.fromError(
        error,
        stage: DiagnosticStage.fetch,
        endpoint: fileName,
        stackTrace: stackTrace,
      );
      _logFailure(logger, failure, durationMs: stopwatch.elapsedMilliseconds);
      return _EndpointResult(
        failure: failure,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }
  }

  void _logFailure(
    DiagnosticsLogger logger,
    SyncFailure failure, {
    int? durationMs,
  }) {
    logger.log(
      level: DiagnosticLevel.error,
      category: failure.category,
      stage: failure.stage,
      message: failure.technicalMessage,
      endpoint: failure.endpoint,
      httpStatus: failure.httpStatus,
      durationMs: durationMs,
      exceptionType: failure.exceptionType,
      stackTrace: failure.stackTrace,
    );
  }

  void _logAggregateFetch(
    List<_EndpointResult> results,
    DiagnosticsLogger logger,
  ) {
    final failures = results.where((r) => r.failure != null).toList();
    if (failures.isEmpty) return;
    final categories = failures.map((r) => r.failure!.category).toSet();
    final allConnectivity = categories.every((c) => c.isConnectivity);
    final allServer = categories.every((c) => c.isServer);
    final stage = allConnectivity
        ? DiagnosticStage.networkCheck
        : allServer
        ? DiagnosticStage.serverCheck
        : DiagnosticStage.fetch;
    final dominant =
        _dominantCategory(categories) ?? DiagnosticCategory.unexpected;
    logger.error(
      category: dominant,
      stage: stage,
      message:
          'فشل ${failures.length} من ${results.length} ملفات في مرحلة الجلب',
      extra: <String, Object?>{
        'failed': failures
            .map((r) => r.failure!.endpoint ?? '')
            .toList(growable: false),
        'categories': categories
            .map((c) => c.wireValue)
            .toList(growable: false),
      },
    );
  }

  Future<_LocalPresence> _localPresence(DiagnosticsLogger logger) async {
    var articles = false;
    var social = false;
    var sources = false;
    try {
      articles = await ref.read(articlesDaoProvider).count() > 0;
    } catch (error, stackTrace) {
      logger.error(
        category: DiagnosticCategory.database,
        stage: DiagnosticStage.startup,
        message: 'تعذّرت قراءة عدد الأخبار المحلية',
        exception: error,
        stackTrace: stackTrace,
      );
    }
    try {
      social = (await ref.read(socialDaoProvider).getAll()).isNotEmpty;
    } catch (error, stackTrace) {
      logger.error(
        category: DiagnosticCategory.database,
        stage: DiagnosticStage.startup,
        message: 'تعذّرت قراءة المنشورات المحلية',
        exception: error,
        stackTrace: stackTrace,
      );
    }
    try {
      sources =
          (await ref.read(sourcesDaoProvider).watchSources().first).isNotEmpty;
    } catch (error, stackTrace) {
      logger.error(
        category: DiagnosticCategory.database,
        stage: DiagnosticStage.startup,
        message: 'تعذّرت قراءة المصادر المحلية',
        exception: error,
        stackTrace: stackTrace,
      );
    }
    return _LocalPresence(articles: articles, social: social, sources: sources);
  }

  Future<_ReadBackCounts?> _readBackCounts(
    DiagnosticsLogger logger,
    Stopwatch watch,
  ) async {
    try {
      final articles = await ref.read(articlesDaoProvider).count();
      final posts = (await ref.read(socialDaoProvider).getAll()).length;
      final sources =
          (await ref.read(sourcesDaoProvider).watchSources().first).length;
      watch.stop();
      logger.info(
        category: DiagnosticCategory.lifecycle,
        stage: DiagnosticStage.readBack,
        message: 'أُعيدت قراءة البيانات المحلية بعد الحفظ',
        durationMs: watch.elapsedMilliseconds,
        extra: <String, Object?>{
          'articles': articles,
          'posts': posts,
          'sources': sources,
        },
      );
      return _ReadBackCounts(
        articles: articles,
        posts: posts,
        sources: sources,
      );
    } catch (error, stackTrace) {
      watch.stop();
      logger.error(
        category: DiagnosticCategory.database,
        stage: DiagnosticStage.readBack,
        message: 'تعذّرت إعادة قراءة البيانات المحلية بعد الحفظ',
        exception: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  static bool _shouldForceFresh(
    RemoteEndpoint endpoint, {
    required bool hasLocalArticles,
    required bool hasLocalSocial,
    required bool hasLocalSources,
  }) {
    return switch (endpoint) {
      RemoteEndpoint.latest => !hasLocalArticles,
      RemoteEndpoint.social => !hasLocalSocial,
      RemoteEndpoint.sourcesPublic => !hasLocalSources,
      _ => false,
    };
  }

  static DiagnosticCategory? _dominantCategory(
    Set<DiagnosticCategory> categories,
  ) {
    if (categories.isEmpty) return null;
    const priority = <DiagnosticCategory>[
      DiagnosticCategory.storage,
      DiagnosticCategory.transaction,
      DiagnosticCategory.database,
      DiagnosticCategory.schemaVersion,
      DiagnosticCategory.jsonParsing,
      DiagnosticCategory.modelParsing,
      DiagnosticCategory.http,
      DiagnosticCategory.dns,
      DiagnosticCategory.timeout,
      DiagnosticCategory.network,
      DiagnosticCategory.unexpected,
    ];
    for (final category in priority) {
      if (categories.contains(category)) return category;
    }
    return categories.first;
  }

  static String _messageFor(
    SyncStatus status, {
    required bool hasNewData,
    required bool hasLocalData,
    required DiagnosticCategory? dominant,
  }) {
    if (status == SyncStatus.success) {
      return hasNewData ? 'تم تحديث الأخبار' : '';
    }
    final dataError = dominant?.isData ?? false;
    final storageError = dominant?.isStorage ?? false;

    if (status == SyncStatus.partial) {
      if (dataError) {
        return hasLocalData
            ? 'تعذّر تحديث بعض المحتوى لخطأ في بيانات الخادم، وتُعرض آخر نسخة محفوظة.'
            : 'وصلت بيانات غير صالحة من الخادم، ولا توجد بيانات محفوظة.';
      }
      if (storageError) {
        return hasLocalData
            ? 'تعذّر حفظ بعض التحديثات محلياً، وتُعرض آخر نسخة محفوظة.'
            : 'تعذّر حفظ البيانات محلياً، ولا توجد بيانات محفوظة.';
      }
      return hasLocalData
          ? 'تعذر تحديث بعض المحتوى، وتُعرض آخر نسخة محفوظة.'
          : 'تعذر تحديث بعض المحتوى حالياً، ولا توجد بيانات محفوظة.';
    }

    if (dataError) {
      return hasLocalData
          ? 'تعذّر تحديث الأخبار لخطأ في بيانات الخادم، وتُعرض نسخة محفوظة.'
          : 'وصلت بيانات غير صالحة من الخادم، ولا توجد بيانات محفوظة.';
    }
    if (storageError) {
      return hasLocalData
          ? 'تعذّر حفظ التحديثات محلياً، وتُعرض نسخة محفوظة.'
          : 'تعذّر حفظ البيانات محلياً، ولا توجد بيانات محفوظة.';
    }
    return hasLocalData
        ? 'تعذر تحديث الأخبار، وتُعرض نسخة محفوظة.'
        : 'تعذر تحديث الأخبار حالياً، ولا توجد بيانات محفوظة.';
  }

  static String _unexpectedMessage(SyncFailure failure) {
    if (failure.isData) {
      return 'وصلت بيانات غير صالحة من الخادم. سنبقى على آخر نسخة محفوظة.';
    }
    if (failure.isStorage) {
      return 'تعذّر حفظ البيانات محلياً. سنبقى على آخر نسخة محفوظة.';
    }
    return 'تعذر تحديث الأخبار حالياً. حاول مرة أخرى.';
  }
}

class _EndpointResult {
  const _EndpointResult({
    this.json,
    this.failure,
    this.notModified = false,
    this.durationMs = 0,
  });

  final Map<String, dynamic>? json;
  final SyncFailure? failure;
  final bool notModified;
  final int durationMs;
}

class _LocalPresence {
  const _LocalPresence({
    required this.articles,
    required this.social,
    required this.sources,
  });

  final bool articles;
  final bool social;
  final bool sources;
}

class _ReadBackCounts {
  const _ReadBackCounts({
    required this.articles,
    required this.posts,
    required this.sources,
  });

  final int articles;
  final int posts;
  final int sources;

  bool get hasAny => articles > 0 || posts > 0 || sources > 0;
}
