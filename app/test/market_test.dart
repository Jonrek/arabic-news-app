import 'dart:convert';

import 'package:arabic_news/core/network/http_client.dart';
import 'package:arabic_news/features/market/data/market_rates_service.dart';
import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Client _mockClient(
  Map<String, Object?>? Function(Uri uri) responder,
) {
  return MockClient((request) async {
    final body = responder(request.url);
    if (body == null) {
      return http.Response('not found', 404);
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: <String, String>{'content-type': 'application/json'},
    );
  });
}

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

    test('isStale يتحقق من عمر البيانات', () {
      final fresh = MarketRates(
        currencyCode: 'SYP',
        usdRate: 160,
        goldPerGram24: 100,
        updatedAt: DateTime.now().toUtc(),
      );
      final stale = MarketRates(
        currencyCode: 'SYP',
        usdRate: 160,
        goldPerGram24: 100,
        updatedAt: DateTime.now().toUtc().subtract(const Duration(hours: 7)),
      );
      expect(fresh.isStale, isFalse);
      expect(stale.isStale, isTrue);
    });
  });

  group('MarketRatesService', () {
    test('SYP يعرض الرسمي والموازي منفصلين مع مصدرهما', () async {
      final client = _mockClient((uri) {
        if (uri.host == 'lirascope.syria-cloud.sy') {
          if (uri.path.contains('gold')) {
            return <String, Object?>{
              'data': <Object?>[
                <String, Object?>{
                  'type': '24K',
                  'priceUSD': 50.0,
                  'timestamp': '2026-12-01T10:00:00Z',
                },
              ],
            };
          }
          return <String, Object?>{
            'cbsRates': <Object?>[
              <String, Object?>{
                'currency': 'USD',
                'buy': 134.0,
                'sell': 135.0,
                'timestampUtc': '2026-12-01T09:00:00Z',
              },
            ],
            'marketRates': <Object?>[
              <String, Object?>{
                'currency': 'USD',
                'buy': 159.0,
                'sell': 159.75,
                'timestampUtc': '2026-12-01T09:30:00Z',
              },
            ],
          };
        }
        return null;
      });
      final service = MarketRatesService(HttpClientService(client: client));
      final rates = await service.fetch('SYP');

      expect(rates.officialUsdBuy, 134);
      expect(rates.officialUsdSell, 135);
      expect(rates.parallelUsdBuy, 159);
      expect(rates.parallelUsdSell, 159.75);
      expect(rates.usdRate, 159.75);
      expect(rates.goldPerGram24, closeTo(50 * 159.75, 0.001));
      expect(rates.goldPerGram21, closeTo(50 * 159.75 * 21 / 24, 0.001));
      expect(rates.sourceLabel, 'LiraScope');
    });

    test('عملة غير سورية لا تعرض أسعار LiraScope كأنها محلية', () async {
      final client = _mockClient((uri) {
        if (uri.host == 'lirascope.syria-cloud.sy') {
          // أسعار سورية لا يجوز أن تظهر تحت الجنيه المصري.
          return <String, Object?>{
            'cbsRates': <Object?>[
              <String, Object?>{'currency': 'USD', 'buy': 134.0, 'sell': 135.0},
            ],
            'marketRates': <Object?>[
              <String, Object?>{'currency': 'USD', 'buy': 159.0, 'sell': 159.75},
            ],
          };
        }
        if (uri.host == 'open.er-api.com') {
          return <String, Object?>{
            'rates': <String, Object?>{'EGP': 48.5},
          };
        }
        if (uri.host == 'api.gold-api.com') {
          return <String, Object?>{'price': 2000.0};
        }
        return null;
      });
      final service = MarketRatesService(HttpClientService(client: client));
      final rates = await service.fetch('EGP');

      expect(rates.currencyCode, 'EGP');
      expect(rates.officialUsdBuy, isNull);
      expect(rates.parallelUsdSell, isNull);
      expect(rates.hasOfficialUsd, isFalse);
      expect(rates.hasParallelUsd, isFalse);
      expect(rates.usdRate, 48.5);
      expect(rates.goldPerGram24, closeTo(2000 / 31.1034768 * 48.5, 0.01));
    });

    test('فشل جميع المصادر يرمي استثناءً واضحاً بدل عرض قيمة وهمية', () async {
      final client = _mockClient((_) => null);
      final service = MarketRatesService(HttpClientService(client: client));
      expect(
        () => service.fetch('SYP'),
        throwsA(isA<FormatException>()),
      );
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
