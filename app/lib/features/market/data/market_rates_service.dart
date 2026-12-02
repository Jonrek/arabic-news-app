import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// يجلب أسعار العملات والذهب من مصادر عامة.
/// الدولار: يحاول LiraScope (رسمي/موازي) ثم fallback.
/// الذهب: يحاول LiraScope ثم gold-api كـ fallback.
///
/// على Web نتخطى LiraScope: خدمتها لا ترسل رؤوس CORS، فطلبها من المتصفح
/// يفشل دائماً ويضيف ضجيجاً بلا فائدة. النتيجة نفسها بلا طلب فاشل، وتبقى
/// الأسعار الرسمية/الموازية متاحة على Android/iOS حيث لا قيود CORS.
class MarketRatesService {
  MarketRatesService(this._client);

  final HttpClientService _client;

  static final Uri _fxEndpoint = Uri.parse('https://open.er-api.com/v6/latest/USD');
  static final Uri _goldEndpoint = Uri.parse('https://api.gold-api.com/price/XAU');
  static final Uri _liraRates = Uri.parse('https://lirascope.syria-cloud.sy/api/v1/rates/latest?currencies=USD&lang=ar');
  static final Uri _liraGold = Uri.parse('https://lirascope.syria-cloud.sy/api/v1/gold/latest?lang=ar');
  static const double _gramsPerTroyOunce = 31.1034768;

  Future<MarketRates> fetch(
    String currencyCode, {
    double fallbackUsdRate = 1,
  }) async {
    final outcomes = await Future.wait<Object?>(<Future<Object?>>[
      kIsWeb ? Future<Object?>.value() : _load(_liraRates),
      kIsWeb ? Future<Object?>.value() : _load(_liraGold),
      _load(_fxEndpoint),
      _load(_goldEndpoint),
    ]);
    final liraRates = outcomes[0];
    final liraGold = outcomes[1];
    final fx = outcomes[2];
    final gold = outcomes[3];

    double? officialBuy;
    double? officialSell;
    double? parallelBuy;
    double? parallelSell;
    DateTime? updatedAt;
    String sourceLabel = '';

    if (liraRates is Map<String, dynamic> && currencyCode == 'SYP') {
      sourceLabel = 'LiraScope';
      final cbs = (liraRates['cbsRates'] as List?) ?? const [];
      final mkt = (liraRates['marketRates'] as List?) ?? const [];
      for (final item in cbs.whereType<Map<dynamic, dynamic>>()) {
        if (item['currency'] == 'USD') {
          officialBuy = (item['buy'] as num?)?.toDouble();
          officialSell = (item['sell'] as num?)?.toDouble();
          updatedAt = DateTime.tryParse((item['timestampUtc'] as String?) ?? '')?.toUtc() ?? updatedAt;
        }
      }
      for (final item in mkt.whereType<Map<dynamic, dynamic>>()) {
        if (item['currency'] == 'USD') {
          parallelBuy = (item['buy'] as num?)?.toDouble();
          parallelSell = (item['sell'] as num?)?.toDouble();
          updatedAt = DateTime.tryParse((item['timestampUtc'] as String?) ?? '')?.toUtc() ?? updatedAt;
        }
      }
    }

    var usdRate = currencyCode == 'USD' ? 1.0 : 0.0;
    if (currencyCode == 'SYP') {
      usdRate = parallelSell ?? parallelBuy ?? officialSell ?? officialBuy ?? 0.0;
    }
    if (usdRate <= 0 && fx is Map<String, dynamic>) {
      final rates = fx['rates'];
      if (rates is Map) {
        final raw = rates[currencyCode];
        if (raw is num && raw > 0) usdRate = raw.toDouble();
      }
      if (sourceLabel.isEmpty) sourceLabel = 'open.er-api/gold-api';
    }
    if (usdRate <= 0) usdRate = fallbackUsdRate;
    if (usdRate <= 0) throw const FormatException('سعر العملة غير متاح');

    double? goldPerGram24;
    if (liraGold is Map<String, dynamic>) {
      final data = liraGold['data'];
      if (data is List) {
        for (final item in data.whereType<Map<dynamic, dynamic>>()) {
          if (item['type'] == '24K') {
            final usdGram = (item['priceUSD'] as num?)?.toDouble();
            if (usdGram != null && usdGram > 0) {
              goldPerGram24 = usdGram * (currencyCode == 'USD' ? 1.0 : usdRate);
              updatedAt = DateTime.tryParse((item['timestamp'] as String?) ?? '')?.toUtc() ?? updatedAt;
              sourceLabel = sourceLabel.isEmpty ? 'LiraScope' : sourceLabel;
            }
          }
        }
      }
    }
    if (goldPerGram24 == null || goldPerGram24 <= 0) {
      if (gold is! Map<String, dynamic>) throw const FormatException('سعر الذهب غير متاح');
      final ouncePrice = (gold['price'] as num?)?.toDouble() ?? 0;
      if (ouncePrice <= 0) throw const FormatException('قيمة سعر الذهب غير صالحة');
      goldPerGram24 = (ouncePrice / _gramsPerTroyOunce) * usdRate;
      updatedAt = DateTime.tryParse((gold['updatedAt'] as String?) ?? '')?.toUtc() ?? updatedAt ?? DateTime.now().toUtc();
      if (sourceLabel.isEmpty) sourceLabel = 'gold-api/open.er-api';
    }

    return MarketRates(
      currencyCode: currencyCode,
      usdRate: usdRate,
      goldPerGram24: goldPerGram24,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
      officialUsdBuy: officialBuy,
      officialUsdSell: officialSell,
      parallelUsdBuy: parallelBuy,
      parallelUsdSell: parallelSell,
      sourceLabel: sourceLabel.isEmpty ? null : sourceLabel,
    );
  }

  Future<Object?> _load(Uri uri) async {
    try {
      return await _client.getJson(uri);
    } catch (_) {
      return null;
    }
  }
}
