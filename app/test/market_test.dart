import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarketRates', () {
    test('tryFromJson يعيد null للبيانات الناقصة', () {
      expect(MarketRates.tryFromJson(null), isNull);
      expect(MarketRates.tryFromJson(<String, dynamic>{'currency_code': 'EGP'}), isNull);
    });

    test('fromJson/toJson round-trip عبر tryFromJson', () {
      final original = MarketRates(
        currencyCode: 'SAR',
        usdRate: 3.75,
        goldPerGram24: 300.5,
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final map = original.toJson();
      final decoded = MarketRates.tryFromJson(map);
      expect(decoded, isNotNull);
      expect(decoded!.currencyCode, 'SAR');
      expect(decoded.usdRate, 3.75);
      expect(decoded.goldPerGram24, 300.5);
      expect(decoded.goldPerGram21, closeTo(300.5 * 21 / 24, 0.001));
    });
  });

  group('currencyForCountry', () {
    test('يعيد عملة معروفة ويستخدم USD كافتراضي', () {
      expect(currencyForCountry('EG'), 'EGP');
      expect(currencyForCountry('sa'), 'SAR');
      expect(currencyForCountry('XX'), 'USD');
      expect(currencyForCountry(null), 'USD');
    });
  });
}
