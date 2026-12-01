import 'package:arabic_news/core/utils/json_utils.dart';

/// مواضع الإعلانات المعروفة. أي مفتاح آخر في الملف البعيد يُتجاهل.
enum AdPlacement {
  homeFeed('home_feed'),
  articleBetweenItems('article_between_items'),
  socialFeed('social_feed');

  const AdPlacement(this.wireValue);

  final String wireValue;
}

/// `ads_config.json`.
///
/// النظام تحضيري فقط: لا AdMob، لا شبكة إعلانات، ولا بيانات مستخدم.
/// عندما `enabled == false` لا تُعرض أي مساحة إعلانية على الإطلاق.
class AdsConfig {
  const AdsConfig({
    required this.schemaVersion,
    required this.enabled,
    required this.provider,
    required this.placements,
    required this.showAfterArticles,
  });

  final int schemaVersion;
  final bool enabled;
  final String provider;
  final Map<AdPlacement, bool> placements;
  final int showAfterArticles;

  /// `true` فقط إذا كان النظام مفعّلاً من السحابة **و** كان الموضع مفعّلاً.
  bool isPlacementEnabled(AdPlacement placement) {
    if (!enabled) return false;
    return placements[placement] ?? false;
  }

  factory AdsConfig.fromJson(Map<String, dynamic> json) {
    final rawPlacements = asMap(json['placements']);
    final placements = <AdPlacement, bool>{};
    for (final placement in AdPlacement.values) {
      placements[placement] = asBool(rawPlacements[placement.wireValue]);
    }

    final frequency = asMap(json['frequency']);
    final showAfter = asInt(frequency['show_after_articles'], fallback: 8, min: 1);

    return AdsConfig(
      schemaVersion: asInt(json['schema_version'], fallback: 1),
      enabled: asBool(json['enabled']),
      provider: asString(json['provider'], fallback: 'none'),
      placements: Map<AdPlacement, bool>.unmodifiable(placements),
      showAfterArticles: showAfter,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema_version': schemaVersion,
      'enabled': enabled,
      'provider': provider,
      'placements': <String, bool>{
        for (final entry in placements.entries) entry.key.wireValue: entry.value,
      },
      'frequency': <String, int>{'show_after_articles': showAfterArticles},
    };
  }

  static const AdsConfig disabled = AdsConfig(
    schemaVersion: 1,
    enabled: false,
    provider: 'none',
    placements: <AdPlacement, bool>{
      AdPlacement.homeFeed: false,
      AdPlacement.articleBetweenItems: false,
      AdPlacement.socialFeed: false,
    },
    showAfterArticles: 8,
  );
}
