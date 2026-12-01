import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/shared/models/ads_config.dart';
import 'package:arabic_news/shared/models/meta_info.dart';
import 'package:arabic_news/shared/models/remote_app_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// الإعدادات البعيدة مع نسخة محلية صالحة كبديل عند انقطاع الشبكة.
final AsyncNotifierProvider<AppConfigController, RemoteAppConfig>
    appConfigProvider =
    AsyncNotifierProvider<AppConfigController, RemoteAppConfig>(
  AppConfigController.new,
  retry: _noRetry,
);

class AppConfigController extends AsyncNotifier<RemoteAppConfig> {
  @override
  Future<RemoteAppConfig> build() async {
    final cached = await ref.read(preferencesProvider).getCachedConfig(
          ConfigCacheKeys.appConfig,
        );
    if (cached == null) return RemoteAppConfig.defaults;
    try {
      return RemoteAppConfig.fromJson(cached);
    } catch (_) {
      return RemoteAppConfig.defaults;
    }
  }

  Future<void> apply(Map<String, dynamic> json) async {
    final parsed = RemoteAppConfig.fromJson(json);
    state = AsyncData(parsed);
    await ref.read(preferencesProvider).setCachedConfig(
          ConfigCacheKeys.appConfig,
          parsed.toJson(),
        );
  }
}

/// إعدادات الإعلانات — معطّلة افتراضياً، ولا مساحات فارغة عند التعطيل.
final AsyncNotifierProvider<AdsConfigController, AdsConfig> adsConfigProvider =
    AsyncNotifierProvider<AdsConfigController, AdsConfig>(
  AdsConfigController.new,
  retry: _noRetry,
);

class AdsConfigController extends AsyncNotifier<AdsConfig> {
  @override
  Future<AdsConfig> build() async {
    final cached = await ref.read(preferencesProvider).getCachedConfig(
          ConfigCacheKeys.adsConfig,
        );
    if (cached == null) return AdsConfig.disabled;
    try {
      return AdsConfig.fromJson(cached);
    } catch (_) {
      return AdsConfig.disabled;
    }
  }

  Future<void> apply(Map<String, dynamic> json) async {
    final parsed = AdsConfig.fromJson(json);
    state = AsyncData(parsed);
    await ref.read(preferencesProvider).setCachedConfig(
          ConfigCacheKeys.adsConfig,
          parsed.toJson(),
        );
  }
}

/// حالة آخر تشغيل سحابي (للعرض في التشخيص فقط).
final AsyncNotifierProvider<MetaInfoController, MetaInfo> metaInfoProvider =
    AsyncNotifierProvider<MetaInfoController, MetaInfo>(
  MetaInfoController.new,
  retry: _noRetry,
);

class MetaInfoController extends AsyncNotifier<MetaInfo> {
  @override
  Future<MetaInfo> build() async => MetaInfo.empty;

  void apply(Map<String, dynamic> json) {
    if (!ref.mounted) return;
    state = AsyncData(MetaInfo.fromJson(json));
  }
}
