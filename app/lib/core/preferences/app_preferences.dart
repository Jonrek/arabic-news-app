import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// التفضيلات المحلية.
///
/// قاعدة واحدة: `SharedPreferencesAsync` فقط (لا واجهة `SharedPreferences` القديمة).
/// لا تُخزَّن هنا أي أسرار أو مفاتيح أو بيانات اهتمام (تلك في Drift).
class AppPreferences {
  AppPreferences(this._store);

  final SharedPreferencesAsync _store;

  static final AppPreferences instance = AppPreferences(SharedPreferencesAsync());

  static const String _themeMode = 'theme_mode';
  static const String _dataSaving = 'data_saving';
  static const String _socialEnabled = 'social_enabled';
  static const String _personalizationEnabled = 'personalization_enabled';
  static const String _lastSync = 'last_sync_utc';
  static const String _lastGenerated = 'last_generated_utc';
  static const String _lastServerCheck = 'last_server_check_utc';
  static const String _lastServerSuccess = 'last_server_success_utc';
  static const String _recentSearches = 'recent_searches';
  static const String _etagPrefix = 'etag_';
  static const String _locationEnabled = 'location_enabled';
  static const String _locationCountry = 'location_country';
  static const String _locationCity = 'location_city';
  static const String _locationFromDevice = 'location_from_device';
  static const String _notificationsEnabled = 'notifications_enabled';
  static const String _notificationPermissionExplained =
      'notification_permission_explained';
  static const String _notificationDisabledCategories =
      'notification_disabled_categories';

  Future<ThemeMode> getThemeMode() async {
    final raw = await _store.getInt(_themeMode);
    return switch (raw) {
      1 => ThemeMode.light,
      2 => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
      ThemeMode.system => 0,
    };
    return _store.setInt(_themeMode, value);
  }

  Future<bool> getDataSaving() async {
    return await _store.getBool(_dataSaving) ?? false;
  }

  Future<void> setDataSaving(bool value) => _store.setBool(_dataSaving, value);

  Future<bool> getSocialEnabled() async {
    return await _store.getBool(_socialEnabled) ?? true;
  }

  Future<void> setSocialEnabled(bool value) =>
      _store.setBool(_socialEnabled, value);

  Future<bool> getPersonalizationEnabled() async {
    return await _store.getBool(_personalizationEnabled) ?? true;
  }

  Future<void> setPersonalizationEnabled(bool value) =>
      _store.setBool(_personalizationEnabled, value);

  Future<DateTime?> getLastSync() async {
    final raw = await _store.getString(_lastSync);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> setLastSync(DateTime value) =>
      _store.setString(_lastSync, value.toUtc().toIso8601String());

  Future<DateTime?> getLastGenerated() async {
    final raw = await _store.getString(_lastGenerated);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> setLastGenerated(DateTime value) =>
      _store.setString(_lastGenerated, value.toUtc().toIso8601String());

  Future<DateTime?> getLastServerCheck() async {
    final raw = await _store.getString(_lastServerCheck);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> setLastServerCheck(DateTime value) =>
      _store.setString(_lastServerCheck, value.toUtc().toIso8601String());

  Future<DateTime?> getLastServerSuccess() async {
    final raw = await _store.getString(_lastServerSuccess);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> setLastServerSuccess(DateTime value) =>
      _store.setString(_lastServerSuccess, value.toUtc().toIso8601String());

  /// آخر نسخة صالحة من أحد ملفات الإعدادات الثلاثة.
  Future<Map<String, dynamic>?> getCachedConfig(String key) async {
    final raw = await _store.getString(key);
    if (raw == null) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // نسخة تالفة: تُعامَل كأنها غير موجودة.
    }
    return null;
  }

  Future<void> setCachedConfig(String key, Map<String, dynamic> value) =>
      _store.setString(key, json.encode(value));

  Future<String?> getEtag(String endpoint) =>
      _store.getString('$_etagPrefix$endpoint');

  Future<void> setEtag(String endpoint, String etag) =>
      _store.setString('$_etagPrefix$endpoint', etag);

  Future<void> removeEtag(String endpoint) =>
      _store.remove('$_etagPrefix$endpoint');

  Future<List<String>> getRecentSearches() async {
    final raw = await _store.getString(_recentSearches);
    if (raw == null) return const <String>[];
    try {
      final decoded = json.decode(raw);
      if (decoded is List) {
        return decoded
            .whereType<String>()
            .take(8)
            .toList(growable: false);
      }
    } catch (_) {
      // تجاهل القيمة التالفة.
    }
    return const <String>[];
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final current = await getRecentSearches();
    final updated = <String>{trimmed, ...current}.take(8).toList();
    await _store.setString(_recentSearches, json.encode(updated));
  }

  /// آخر أسعار صرف/ذهب معروفة، تُعرض قبل اكتمال تحديث الشبكة.
  Future<Map<String, dynamic>?> getMarketRates() =>
      getCachedConfig(ConfigCacheKeys.marketRates);

  Future<void> setMarketRates(Map<String, dynamic> value) =>
      setCachedConfig(ConfigCacheKeys.marketRates, value);

  /// الموقع يُخزَّن كدولة/مدينة فقط؛ لا تُخزَّن الإحداثيات أبداً.
  Future<bool> getLocationEnabled() async =>
      await _store.getBool(_locationEnabled) ?? true;

  Future<void> setLocationEnabled(bool value) =>
      _store.setBool(_locationEnabled, value);

  Future<String?> getLocationCountry() => _store.getString(_locationCountry);

  Future<void> setLocationCountry(String? value) => value == null
      ? _store.remove(_locationCountry)
      : _store.setString(_locationCountry, value);

  Future<String?> getLocationCity() => _store.getString(_locationCity);

  Future<void> setLocationCity(String? value) => value == null
      ? _store.remove(_locationCity)
      : _store.setString(_locationCity, value);

  Future<bool> getLocationFromDevice() async =>
      await _store.getBool(_locationFromDevice) ?? false;

  Future<void> setLocationFromDevice(bool value) =>
      _store.setBool(_locationFromDevice, value);

  /// الإشعارات معطّلة افتراضياً حتى يشرح التطبيق الفائدة ويطلب الموافقة.
  Future<bool> getNotificationsEnabled() async =>
      await _store.getBool(_notificationsEnabled) ?? false;

  Future<void> setNotificationsEnabled(bool value) =>
      _store.setBool(_notificationsEnabled, value);

  Future<bool> getNotificationPermissionExplained() async =>
      await _store.getBool(_notificationPermissionExplained) ?? false;

  Future<void> setNotificationPermissionExplained(bool value) =>
      _store.setBool(_notificationPermissionExplained, value);

  Future<Set<String>> getDisabledNotificationCategories() async {
    final raw = await _store.getStringList(_notificationDisabledCategories);
    return (raw ?? const <String>[]).toSet();
  }

  Future<void> setDisabledNotificationCategories(Set<String> values) =>
      _store.setStringList(
        _notificationDisabledCategories,
        values.toList(growable: false)..sort(),
      );

  Future<bool> isNotificationCategoryEnabled(String category) async {
    final disabled = await getDisabledNotificationCategories();
    return !disabled.contains(category);
  }

  Future<void> setNotificationCategoryEnabled(
    String category,
    bool enabled,
  ) async {
    final disabled = await getDisabledNotificationCategories();
    final updated = <String>{...disabled};
    if (enabled) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    await setDisabledNotificationCategories(updated);
  }

  /// مسح بيانات البحث المؤقتة فقط (لا تمس المحفوظات ولا الأوزان).
  Future<void> clearTransientSearchData() =>
      _store.remove(_recentSearches);

  /// استعادة التفضيلات العامة للقيم الافتراضية.
  Future<void> resetGeneralPreferences() async {
    await Future.wait(<Future<void>>[
      setThemeMode(ThemeMode.system),
      setDataSaving(false),
      setSocialEnabled(true),
      setPersonalizationEnabled(true),
      setLocationEnabled(true),
      setLocationCountry(null),
      setLocationCity(null),
      setLocationFromDevice(false),
      setNotificationsEnabled(false),
      setNotificationPermissionExplained(false),
      setDisabledNotificationCategories(<String>{}),
      clearTransientSearchData(),
    ]);
  }
}

/// مفاتيح الإعدادات الثلاثة للاستخدام داخل التطبيق فقط.
abstract final class ConfigCacheKeys {
  static const String appConfig = 'last_app_config';
  static const String adsConfig = 'last_ads_config';
  static const String sourcesPublic = 'last_sources_public';
  static const String marketRates = 'last_market_rates';
}
