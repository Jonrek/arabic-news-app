import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/location/domain/device_region.dart';
import 'package:arabic_news/features/market/application/market_rates_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationState {
  const LocationState({
    required this.enabled,
    required this.fromDevice,
    this.countryCode,
    this.city,
    this.updating = false,
  });

  final bool enabled;
  final bool fromDevice;
  final String? countryCode;
  final String? city;
  final bool updating;

  bool get hasRegion => (countryCode ?? '').trim().length == 2;

  LocationState copyWith({
    bool? enabled,
    bool? fromDevice,
    String? countryCode,
    bool clearCountry = false,
    String? city,
    bool clearCity = false,
    bool? updating,
  }) {
    return LocationState(
      enabled: enabled ?? this.enabled,
      fromDevice: fromDevice ?? this.fromDevice,
      countryCode: clearCountry ? null : (countryCode ?? this.countryCode),
      city: clearCity ? null : (city ?? this.city),
      updating: updating ?? this.updating,
    );
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<LocationController, LocationState>
    locationProvider =
    AsyncNotifierProvider<LocationController, LocationState>(
  LocationController.new,
  retry: _noRetry,
);

class LocationController extends AsyncNotifier<LocationState> {
  @override
  Future<LocationState> build() async {
    final prefs = ref.read(preferencesProvider);
    return LocationState(
      enabled: await prefs.getLocationEnabled(),
      fromDevice: await prefs.getLocationFromDevice(),
      countryCode: await prefs.getLocationCountry(),
      city: await prefs.getLocationCity(),
    );
  }

  Future<void> setEnabled(bool enabled) async {
    final current = state.value ?? await future;
    await ref.read(preferencesProvider).setLocationEnabled(enabled);
    state = AsyncData(current.copyWith(enabled: enabled));
  }

  Future<void> detectFromDevice() async {
    final current = state.value ?? await future;
    state = AsyncData(current.copyWith(updating: true));

    try {
      final detected = await ref.read(locationServiceProvider).detect();
      if (!ref.mounted) return;

      if (detected != null && detected.isValid) {
        await _persist(detected, fromDevice: true);
        state = AsyncData(
          LocationState(
            enabled: true,
            fromDevice: true,
            countryCode: detected.countryCode,
            city: detected.city,
          ),
        );
        // تغير الدولة يعني تغير العملة المعروضة.
        await ref.read(marketRatesProvider.notifier).refresh(force: true);
        return;
      }

      state = AsyncData(current.copyWith(updating: false));
    } catch (_) {
      if (ref.mounted) state = AsyncData(current.copyWith(updating: false));
    }
  }

  Future<void> setRegion(String countryCode, {String? city}) async {
    await _persist(
      DeviceRegion(countryCode: countryCode, city: city),
      fromDevice: false,
    );
    if (!ref.mounted) return;
    final current = state.value ?? await future;
    state = AsyncData(
      current.copyWith(
        enabled: true,
        fromDevice: false,
        countryCode: countryCode,
        city: city,
        clearCity: city == null || city.trim().isEmpty,
        updating: false,
      ),
    );
    await ref.read(marketRatesProvider.notifier).refresh(force: true);
  }

  Future<void> clearDeviceRegion() async {
    final prefs = ref.read(preferencesProvider);
    await prefs.setLocationCountry(null);
    await prefs.setLocationCity(null);
    await prefs.setLocationFromDevice(false);
    if (!ref.mounted) return;
    final current = state.value ?? await future;
    state = AsyncData(
      current.copyWith(
        fromDevice: false,
        clearCountry: true,
        clearCity: true,
        updating: false,
      ),
    );
    await ref.read(marketRatesProvider.notifier).refresh(force: true);
  }

  Future<void> _persist(DeviceRegion region, {required bool fromDevice}) async {
    final prefs = ref.read(preferencesProvider);
    await prefs.setLocationEnabled(true);
    await prefs.setLocationFromDevice(fromDevice);
    await prefs.setLocationCountry(region.countryCode.toUpperCase());
    final city = region.city?.trim();
    if (city == null || city.isEmpty) {
      await prefs.setLocationCity(null);
    } else {
      await prefs.setLocationCity(city);
    }
  }
}
