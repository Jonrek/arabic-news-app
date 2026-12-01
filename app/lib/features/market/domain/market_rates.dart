import 'package:arabic_news/core/utils/json_utils.dart';

/// أسعار معروضة: دولار مقابل عملة المستخدم، وذهب عيار 21/24.
class MarketRates {
  const MarketRates({
    required this.currencyCode,
    required this.usdRate,
    required this.goldPerGram24,
    required this.updatedAt,
    this.officialUsdBuy,
    this.officialUsdSell,
    this.parallelUsdBuy,
    this.parallelUsdSell,
    this.sourceLabel,
  });

  final String currencyCode;
  final double usdRate; // legacy/fallback effective
  final double? officialUsdBuy;
  final double? officialUsdSell;
  final double? parallelUsdBuy;
  final double? parallelUsdSell;
  final String? sourceLabel;

  /// سعر غرام الذهب عيار 24 بالعملة المحلية.
  final double goldPerGram24;
  final DateTime updatedAt;

  double get goldPerGram21 => goldPerGram24 * 21 / 24;

  bool get isValid => usdRate > 0 && goldPerGram24 > 0;
  bool get hasOfficialUsd => (officialUsdBuy ?? 0) > 0 || (officialUsdSell ?? 0) > 0;
  bool get hasParallelUsd => (parallelUsdBuy ?? 0) > 0 || (parallelUsdSell ?? 0) > 0;

  /// البيانات تُعتبر قديمة بعد 6 ساعات.
  bool get isStale => DateTime.now().toUtc().difference(updatedAt.toUtc()) > const Duration(hours: 6);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'currency_code': currencyCode,
        'usd_rate': usdRate,
        'gold_per_gram_24': goldPerGram24,
        'updated_at': updatedAt.toUtc().toIso8601String(),
        'official_usd_buy': officialUsdBuy,
        'official_usd_sell': officialUsdSell,
        'parallel_usd_buy': parallelUsdBuy,
        'parallel_usd_sell': parallelUsdSell,
        'source_label': sourceLabel,
      };

  static MarketRates? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = asMap(raw);

    final code = (json['currency_code'] as String?)?.trim().toUpperCase();
    final rate = (json['usd_rate'] as num?)?.toDouble();
    final gold = (json['gold_per_gram_24'] as num?)?.toDouble();
    final updated = DateTime.tryParse((json['updated_at'] as String?) ?? '');

    if (code == null || code.isEmpty || rate == null || gold == null) {
      return null;
    }
    return MarketRates(
      currencyCode: code,
      usdRate: rate,
      goldPerGram24: gold,
      updatedAt: (updated ?? DateTime.now().toUtc()).toUtc(),
      officialUsdBuy: (json['official_usd_buy'] as num?)?.toDouble(),
      officialUsdSell: (json['official_usd_sell'] as num?)?.toDouble(),
      parallelUsdBuy: (json['parallel_usd_buy'] as num?)?.toDouble(),
      parallelUsdSell: (json['parallel_usd_sell'] as num?)?.toDouble(),
      sourceLabel: json['source_label'] as String?,
    );
  }
}

String currencyForCountry(String? countryCode) {
  final code = countryCode?.trim().toUpperCase() ?? '';
  return _countryCurrency[code] ?? 'USD';
}
String currencyForCountryCode(String? countryCode) => currencyForCountry(countryCode);

const Map<String, String> kCountryNames = <String, String>{
  'EG': '???',
  'SA': 'السعودية',
  'AE': 'الإمارات',
  'QA': '???',
  'KW': 'الكويت',
  'BH': 'البحرين',
  'OM': 'عُمان',
  'JO': 'الأردن',
  'LB': 'لبنان',
  'SY': 'سوريا',
  'IQ': 'العراق',
  'YE': 'اليمن',
  'PS': 'فلسطين',
  'MA': 'المغرب',
  'DZ': 'الجزائر',
  'TN': 'تونس',
  'LY': 'ليبيا',
  'SD': 'السودان',
  'TR': 'تركيا',
  'GB': 'المملكة المتحدة',
  'US': 'الولايات المتحدة',
  'DE': 'ألمانيا',
  'FR': 'فرنسا',
};

const Map<String, String> _countryCurrency = <String, String>{
  'EG': 'EGP', 'SA': 'SAR', 'AE': 'AED', 'QA': 'QAR', 'KW': 'KWD',
  'BH': 'BHD', 'OM': 'OMR', 'JO': 'JOD', 'LB': 'LBP', 'SY': 'SYP',
  'IQ': 'IQD', 'IR': 'IRR', 'TR': 'TRY', 'MA': 'MAD', 'DZ': 'DZD',
  'TN': 'TND', 'LY': 'LYD', 'SD': 'SDG', 'YE': 'YER', 'PS': 'ILS',
  'IL': 'ILS', 'FR': 'EUR', 'DE': 'EUR', 'IT': 'EUR', 'ES': 'EUR',
  'GB': 'GBP', 'US': 'USD', 'CA': 'CAD', 'RU': 'RUB', 'AR': 'ARS',
  'IN': 'INR', 'PK': 'PKR', 'ID': 'IDR', 'MY': 'MYR', 'SG': 'SGD',
  'JP': 'JPY', 'CN': 'CNY', 'KR': 'KRW', 'AU': 'AUD', 'ZA': 'ZAR',
  'NG': 'NGN', 'KE': 'KES',
};
