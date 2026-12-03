import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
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
    );
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<SyncController, SyncState> syncProvider =
    AsyncNotifierProvider<SyncController, SyncState>(
      SyncController.new,
      retry: _noRetry,
    );

/// مزامنة الملفات الستة بشكل مستقل: فشل ملف لا يُسقط البقية.
class SyncController extends AsyncNotifier<SyncState> {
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
        initial.status == SyncStatus.running) {
      return;
    }

    state = AsyncData(initial.copyWith(status: SyncStatus.running));

    try {
      final endpoints = ref.read(apiEndpointsProvider);
      final client = ref.read(httpClientProvider);
      final prefs = ref.read(preferencesProvider);
      final hasLocalArticles = await ref.read(articlesDaoProvider).count() > 0;
      final hasLocalSocial =
          (await ref.read(socialDaoProvider).getAll()).isNotEmpty;
      final hasLocalSources =
          (await ref.read(sourcesDaoProvider).watchSources().first).isNotEmpty;

      final results = await Future.wait<_EndpointResult>([
        for (final endpoint in RemoteEndpoint.values)
          _fetch(
            endpoint,
            endpoints,
            client,
            prefs,
            forceFresh: _shouldForceFresh(
              endpoint,
              hasLocalArticles: hasLocalArticles,
              hasLocalSocial: hasLocalSocial,
              hasLocalSources: hasLocalSources,
            ),
          ),
      ]);

      final errors = <String, String>{};
      for (var i = 0; i < results.length; i++) {
        final failure = results[i].error;
        if (failure != null) {
          errors[RemoteEndpoint.values[i].fileName] = failure;
        }
      }

      var articlesWritten = 0;
      var postsWritten = 0;
      var sourcesWritten = 0;
      DateTime? generatedAt;

      // الأخبار / المنشورات / المصادر تُكتب بعد التحقق الناجح فقط.
      final latest = results[RemoteEndpoint.latest.index];
      if (latest.json != null) {
        try {
          final feed = LatestFeed.fromJson(latest.json!);
          await ref
              .read(articlesDaoProvider)
              .upsertCloudArticles(feed.articles);
          articlesWritten = feed.articles.length;
          generatedAt = feed.generatedAt;
        } catch (error) {
          errors['latest.json'] = _message(error);
        }
      }

      final social = results[RemoteEndpoint.social.index];
      if (social.json != null) {
        try {
          final feed = SocialFeed.fromJson(social.json!);
          await ref.read(socialDaoProvider).replaceAll(feed.posts);
          postsWritten = feed.posts.length;
        } catch (error) {
          errors['social.json'] = _message(error);
        }
      }

      final sources = results[RemoteEndpoint.sourcesPublic.index];
      if (sources.json != null) {
        try {
          final payload = SourcesPayload.fromJson(sources.json!);
          await ref
              .read(sourcesDaoProvider)
              .upsertPublicSources(payload.sources);
          sourcesWritten = payload.sources.length;
          await prefs
              .setCachedConfig(ConfigCacheKeys.sourcesPublic, <String, dynamic>{
                'schema_version': 1,
                'sources': payload.sources.map((s) => s.toJson()).toList(),
              });
        } catch (error) {
          errors['sources_public.json'] = _message(error);
        }
      }

      final appConfig = results[RemoteEndpoint.appConfig.index];
      if (appConfig.json != null) {
        try {
          await ref.read(appConfigProvider.notifier).apply(appConfig.json!);
        } catch (error) {
          errors['app_config.json'] = _message(error);
        }
      }

      final ads = results[RemoteEndpoint.adsConfig.index];
      if (ads.json != null) {
        try {
          await ref.read(adsConfigProvider.notifier).apply(ads.json!);
        } catch (error) {
          errors['ads_config.json'] = _message(error);
        }
      }

      final meta = results[RemoteEndpoint.meta.index];
      if (meta.json != null) {
        try {
          ref.read(metaInfoProvider.notifier).apply(meta.json!);
        } catch (error) {
          errors['meta.json'] = _message(error);
        }
      }

      await ref.read(articlesDaoProvider).cleanupOldArticles(days: 7);
      await ref.read(socialDaoProvider).cleanupOld(days: 30);

      final now = DateTime.now().toUtc();
      await prefs.setLastSync(now);
      if (generatedAt != null) await prefs.setLastGenerated(generatedAt);

      if (!ref.mounted) return;

      final hasLocalData = await _hasAnyLocalData();
      final hasNewData =
          articlesWritten > 0 || postsWritten > 0 || sourcesWritten > 0;
      final status = errors.isEmpty
          ? SyncStatus.success
          : (hasNewData || hasLocalData)
          ? SyncStatus.partial
          : SyncStatus.failed;

      final message = switch (status) {
        SyncStatus.success => hasNewData ? 'تم تحديث الأخبار' : '',
        SyncStatus.partial when hasLocalData =>
          'تعذر تحديث بعض المحتوى، وتُعرض آخر نسخة محفوظة.',
        SyncStatus.partial =>
          'تعذر تحديث بعض المحتوى حالياً، ولا توجد بيانات محفوظة.',
        SyncStatus.failed when hasLocalData =>
          'تعذر تحديث الأخبار، وتُعرض نسخة محفوظة.',
        SyncStatus.failed =>
          'تعذر تحديث الأخبار حالياً، ولا توجد بيانات محفوظة.',
        _ => '',
      };

      state = AsyncData(
        SyncState(
          status: status,
          isConfigured: true,
          lastSync: now,
          generatedAt: generatedAt ?? initial.generatedAt,
          articlesWritten: articlesWritten,
          postsWritten: postsWritten,
          sourcesWritten: sourcesWritten,
          message: message,
          endpointErrors: Map<String, String>.unmodifiable(errors),
        ),
      );
    } catch (error) {
      // ضمان ألا تبقى الحالة "running" إلى الأبد عند أي خطأ غير متوقع.
      if (!ref.mounted) return;
      state = AsyncData(
        initial.copyWith(
          status: SyncStatus.failed,
          message: initial.isConfigured
              ? 'تعذر تحديث الأخبار حالياً. تحقق من الاتصال وحاول مرة أخرى.'
              : initial.message,
        ),
      );
    }
  }

  Future<_EndpointResult> _fetch(
    RemoteEndpoint endpoint,
    ApiEndpoints endpoints,
    HttpClientService client,
    AppPreferences prefs, {
    bool forceFresh = false,
  }) async {
    final fileName = endpoint.fileName;
    try {
      final etag = forceFresh ? null : await prefs.getEtag(fileName);
      final json = await client.getJson(
        endpoints.uri(endpoint),
        ifNoneMatch: etag,
        onEtag: (value) => prefs.setEtag(fileName, value),
      );
      return _EndpointResult(json: json);
    } on ApiException catch (error) {
      if (error.statusCode == 304) {
        if (forceFresh) {
          // قاعدة محلية فارغة + 304: امسح ETag وأعد الجلب كاملاً مرة واحدة.
          await prefs.removeEtag(fileName);
          try {
            final json = await client.getJson(
              endpoints.uri(endpoint),
              onEtag: (value) => prefs.setEtag(fileName, value),
            );
            return _EndpointResult(json: json);
          } on ApiException catch (retryError) {
            if (retryError.statusCode == 304) {
              return const _EndpointResult(
                error:
                    'الخادم أبلغ بعدم وجود تغييرات، لكن لا توجد بيانات محلية محفوظة لهذا الملف.',
              );
            }
            return _EndpointResult(error: retryError.userMessage);
          }
        }
        return const _EndpointResult();
      }
      return _EndpointResult(error: error.userMessage);
    } catch (error) {
      return _EndpointResult(error: _message(error));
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

  static String _message(Object error) {
    if (error is ApiException) return error.userMessage;
    if (error is SchemaVersionException) return error.userMessage;
    return 'تعذّر معالجة هذا الملف.';
  }

  Future<bool> _hasAnyLocalData() async {
    final articles = await ref.read(articlesDaoProvider).count();
    if (articles > 0) return true;
    final social = await ref.read(socialDaoProvider).getAll();
    if (social.isNotEmpty) return true;
    final sources = await ref.read(sourcesDaoProvider).watchSources().first;
    return sources.isNotEmpty;
  }
}

class _EndpointResult {
  const _EndpointResult({this.json, this.error});

  final Map<String, dynamic>? json;
  final String? error;
}
