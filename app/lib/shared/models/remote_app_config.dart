import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/shared/models/categories.dart';

/// المفاتيح المعروفة فقط في `features`.
///
/// أي مفتاح غير معروف في الملف البعيد يُتجاهل ولا يؤثر على التطبيق.
class RemoteFeatureFlags {
  const RemoteFeatureFlags({
    required this.socialFeed,
    required this.bookmarks,
    required this.personalization,
    required this.priorityKeywords,
  });

  final bool socialFeed;
  final bool bookmarks;
  final bool personalization;
  final bool priorityKeywords;

  factory RemoteFeatureFlags.fromJson(Map<String, dynamic> json) {
    return RemoteFeatureFlags(
      socialFeed: asBool(json['social_feed'], fallback: true),
      bookmarks: asBool(json['bookmarks'], fallback: true),
      personalization: asBool(json['personalization'], fallback: true),
      priorityKeywords: asBool(json['priority_keywords'], fallback: true),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'social_feed': socialFeed,
      'bookmarks': bookmarks,
      'personalization': personalization,
      'priority_keywords': priorityKeywords,
    };
  }

  static const RemoteFeatureFlags defaults = RemoteFeatureFlags(
    socialFeed: true,
    bookmarks: true,
    personalization: true,
    priorityKeywords: true,
  );
}

/// إعلان اختياري يظهر أعلى الرئيسية.
class Announcement {
  const Announcement({required this.enabled, required this.messageAr});

  final bool enabled;
  final String messageAr;

  bool get isVisible => enabled && messageAr.trim().isNotEmpty;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      enabled: asBool(json['enabled']),
      messageAr: asString(json['message_ar']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'enabled': enabled, 'message_ar': messageAr};
  }

  static const Announcement none = Announcement(
    enabled: false,
    messageAr: '',
  );
}

/// `app_config.json` بعد التحقق.
class RemoteAppConfig {
  const RemoteAppConfig({
    required this.schemaVersion,
    required this.configVersion,
    required this.updatedAt,
    required this.refreshIntervalMinutes,
    required this.minImportanceScore,
    required this.features,
    required this.categories,
    required this.announcement,
  });

  final int schemaVersion;
  final int configVersion;
  final DateTime? updatedAt;
  final int refreshIntervalMinutes;

  /// حد استبعاد تبويب «الأهم الآن».
  final double minImportanceScore;

  final RemoteFeatureFlags features;
  final List<String> categories;
  final Announcement announcement;

  factory RemoteAppConfig.fromJson(Map<String, dynamic> json) {
    final rawCategories = asStringList(json['categories']);
    final categories = rawCategories
        .where(isValidCategory)
        .toSet()
        .toList(growable: false);

    final minScore = asDouble(json['min_importance_score'], fallback: 2);
    final interval = asInt(json['refresh_interval_minutes'], fallback: 30);

    return RemoteAppConfig(
      schemaVersion: asInt(json['schema_version'], fallback: 1),
      configVersion: asInt(json['config_version'], fallback: 1, min: 1),
      updatedAt: parseUtcDateTime(json['updated_at']),
      refreshIntervalMinutes: interval < 5 ? 30 : (interval > 1440 ? 1440 : interval),
      minImportanceScore: minScore.clamp(1.0, 10.0).toDouble(),
      features: RemoteFeatureFlags.fromJson(asMap(json['features'])),
      categories: categories.isEmpty
          ? List<String>.unmodifiable(kDefaultCategories)
          : List<String>.unmodifiable(categories),
      announcement: Announcement.fromJson(asMap(json['announcements'])),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema_version': schemaVersion,
      'config_version': configVersion,
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'refresh_interval_minutes': refreshIntervalMinutes,
      'min_importance_score': minImportanceScore,
      'features': features.toJson(),
      'categories': categories,
      'announcements': announcement.toJson(),
    };
  }

  /// القيم المضمّنة عند غياب أي نسخة سليمة محلياً أو بعيداً.
  static final RemoteAppConfig defaults = RemoteAppConfig(
    schemaVersion: 1,
    configVersion: 1,
    updatedAt: null,
    refreshIntervalMinutes: 30,
    minImportanceScore: 2,
    features: RemoteFeatureFlags.defaults,
    categories: List<String>.unmodifiable(kDefaultCategories),
    announcement: Announcement.none,
  );
}
