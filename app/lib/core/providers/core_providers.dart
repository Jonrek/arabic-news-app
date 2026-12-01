import 'package:arabic_news/core/network/api_endpoints.dart';
import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/core/preferences/app_preferences.dart';
import 'package:arabic_news/features/location/data/location_service.dart';
import 'package:arabic_news/features/market/data/market_rates_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// عنوان الـ API يأتي من `--dart-define` فقط.
final Provider<ApiEndpoints> apiEndpointsProvider = Provider<ApiEndpoints>(
  (ref) => ApiEndpoints.fromEnvironment(),
);

final Provider<HttpClientService> httpClientProvider =
    Provider<HttpClientService>((ref) {
  final client = HttpClientService();
  ref.onDispose(client.dispose);
  return client;
});

final Provider<AppPreferences> preferencesProvider = Provider<AppPreferences>(
  (ref) => AppPreferences.instance,
);

final Provider<MarketRatesService> marketRatesServiceProvider =
    Provider<MarketRatesService>((ref) {
  return MarketRatesService(ref.read(httpClientProvider));
});

final Provider<LocationService> locationServiceProvider =
    Provider<LocationService>((ref) => LocationService());
