import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// مزوّد الأسعار: يعرض آخر قيمة محفوظة فوراً، ثم يحدّثها عند الطلب.
final AsyncNotifierProvider<MarketRatesController, MarketRates?>
    marketRatesProvider = AsyncNotifierProvider<MarketRatesController, MarketRates?>(
  MarketRatesController.new,
  retry: _noRetry,
);

class MarketRatesController extends AsyncNotifier<MarketRates?> {
  static const Duration _maxAge = Duration(minutes: 15);

  @override
  Future<MarketRates?> build() async {
    final cached = await ref.read(preferencesProvider).getMarketRates();
    return MarketRates.tryFromJson(cached);
  }

  /// آخر سعر صرف معروف لنفس العملة، أو 0 إن لم يوجد.
  double _fallbackRate(MarketRates? current, String currency) {
    if (current != null && current.currencyCode == currency) {
      return current.usdRate;
    }
    return currency == 'USD' ? 1 : 0;
  }

  Future<void> refresh({bool force = false, String? currencyCode}) async {
    final cached = state.value;
    final prefs = ref.read(preferencesProvider);
    final country = await prefs.getLocationCountry();
    final currency = currencyCode ?? currencyForCountry(country);
    if (!force &&
        cached != null &&
        cached.currencyCode == currency &&
        DateTime.now().toUtc().difference(cached.updatedAt) < _maxAge) {
      return;
    }

    try {
      final fresh = await ref.read(marketRatesServiceProvider).fetch(
            currency,
            fallbackUsdRate: _fallbackRate(cached, currency),
          );
      await prefs.setMarketRates(fresh.toJson());
      if (ref.mounted) state = AsyncData(fresh);
    } catch (_) {
      if (ref.mounted) state = AsyncData(cached);
    }
  }
}
