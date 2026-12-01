import 'dart:async';

import 'package:arabic_news/features/location/domain/device_region.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// يستخدم خدمة الموقع المدمجة في الجهاز لتحديد الدولة والمدينة.
///
/// لا يوجد أي اتصال بخادم خارجي: التحويل العكسي يتم booting عبر API النظام،
/// والنتيجة تُختزل إلى رمز دولة/اسم مدينة قبل الحفظ.
class LocationService {
  LocationService({GeolocatorPlatform? geolocator, Geocoding? geocoding})
      : _geolocator = geolocator ?? GeolocatorPlatform.instance,
        _geocoding = geocoding ?? Geocoding();

  final GeolocatorPlatform _geolocator;
  final Geocoding _geocoding;

  static const Duration _positionTimeout = Duration(seconds: 10);

  Future<DeviceRegion?> detect() async {
    final enabled = await _geolocator.isLocationServiceEnabled();
    if (!enabled) return null;

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await _geolocator
        .getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: _positionTimeout,
          ),
        )
        .timeout(_positionTimeout);

    final places = await _geocoding
        .placemarkFromCoordinates(position.latitude, position.longitude)
        .timeout(_positionTimeout);
    final place = places.isEmpty ? null : places.first;
    final country = place?.isoCountryCode?.trim().toUpperCase();
    if (country == null || country.isEmpty) return null;

    final city = asCity(place?.locality, place?.subAdministrativeArea);
    return DeviceRegion(countryCode: country, city: city);
  }

  String? asCity(String? locality, String? subAdministrativeArea) {
    final primary = locality?.trim();
    if (primary != null && primary.isNotEmpty) return primary;
    final secondary = subAdministrativeArea?.trim();
    if (secondary != null && secondary.isNotEmpty) return secondary;
    return null;
  }
}
