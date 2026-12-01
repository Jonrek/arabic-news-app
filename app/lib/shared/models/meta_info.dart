import 'package:arabic_news/core/utils/json_utils.dart';

/// حالة تشغيل السحابة كما وردت في `meta.json`.
enum RunStatus {
  success('success'),
  partialSuccess('partial_success'),
  failed('failed'),
  unknown('unknown');

  const RunStatus(this.wireValue);

  final String wireValue;

  bool get isHealthy => this == RunStatus.success;

  static RunStatus tryParse(Object? value) {
    final raw = asStringOrNull(value);
    for (final status in RunStatus.values) {
      if (status.wireValue == raw) return status;
    }
    return RunStatus.unknown;
  }
}

/// إحصاءات آخر تشغيل في السحابة.
class MetaInfo {
  const MetaInfo({
    required this.schemaVersion,
    required this.lastUpdatedUtc,
    required this.runStatus,
    required this.totalArticles,
    required this.newArticles,
    required this.classifiedArticles,
    required this.fallbackArticles,
    required this.socialPosts,
    required this.successfulSources,
    required this.failedSources,
    required this.aiProviderUsage,
  });

  final int schemaVersion;
  final DateTime? lastUpdatedUtc;
  final RunStatus runStatus;
  final int totalArticles;
  final int newArticles;
  final int classifiedArticles;
  final int fallbackArticles;
  final int socialPosts;
  final int successfulSources;
  final int failedSources;

  /// مثال: `{'gemini': 200, 'groq': 0, 'openrouter': 0, 'local_fallback': 0}`.
  final Map<String, int> aiProviderUsage;

  bool get hasFailures => failedSources > 0;

  factory MetaInfo.fromJson(Map<String, dynamic> json) {
    final usage = <String, int>{};
    asMap(json['ai_provider_usage']).forEach((key, value) {
      usage[key] = asInt(value);
    });

    return MetaInfo(
      schemaVersion: asInt(json['schema_version'], fallback: 1),
      lastUpdatedUtc: parseUtcDateTime(json['last_updated_utc']),
      runStatus: RunStatus.tryParse(json['run_status']),
      totalArticles: asInt(json['total_articles']),
      newArticles: asInt(json['new_articles']),
      classifiedArticles: asInt(json['classified_articles']),
      fallbackArticles: asInt(json['fallback_articles']),
      socialPosts: asInt(json['social_posts']),
      successfulSources: asInt(json['successful_sources']),
      failedSources: asInt(json['failed_sources']),
      aiProviderUsage: Map<String, int>.unmodifiable(usage),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema_version': schemaVersion,
      'last_updated_utc': lastUpdatedUtc?.toUtc().toIso8601String(),
      'run_status': runStatus.wireValue,
      'total_articles': totalArticles,
      'new_articles': newArticles,
      'classified_articles': classifiedArticles,
      'fallback_articles': fallbackArticles,
      'social_posts': socialPosts,
      'successful_sources': successfulSources,
      'failed_sources': failedSources,
      'ai_provider_usage': aiProviderUsage,
    };
  }

  static const MetaInfo empty = MetaInfo(
    schemaVersion: 1,
    lastUpdatedUtc: null,
    runStatus: RunStatus.unknown,
    totalArticles: 0,
    newArticles: 0,
    classifiedArticles: 0,
    fallbackArticles: 0,
    socialPosts: 0,
    successfulSources: 0,
    failedSources: 0,
    aiProviderUsage: <String, int>{},
  );
}
