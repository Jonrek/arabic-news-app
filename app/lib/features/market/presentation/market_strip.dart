import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:arabic_news/features/location/application/location_controller.dart';
import 'package:arabic_news/features/market/application/market_rates_controller.dart';
import 'package:arabic_news/features/market/domain/market_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class MarketStrip extends ConsumerStatefulWidget {
  const MarketStrip({super.key});

  @override
  ConsumerState<MarketStrip> createState() => _MarketStripState();
}

class _MarketStripState extends ConsumerState<MarketStrip> {
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    Future<void>.microtask(() async {
      final isTest = WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding');
      if (isTest) return;
      final location = await ref.read(locationProvider.future);
      final currency = currencyForCountryCode(location.countryCode);
      await ref.read(marketRatesProvider.notifier).refresh(currencyCode: currency);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(marketRatesProvider);
    final rates = state.value;
    final location = ref.watch(locationProvider).value;
    final currency = rates?.currencyCode ?? currencyForCountryCode(location?.countryCode);
    final stale = rates?.isStale ?? false;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.show_chart, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text('أسعار العملة والذهب', style: Theme.of(context).textTheme.titleSmall)),
                if (stale)
                  Text('قديمة', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.stale)),
              ],
            ),
            const SizedBox(height: 10),
            if (rates == null && state.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
              )
            else if (rates == null)
              Text(
                'تعذر تحميل الأسعار حالياً. سيُعرض آخر سعر محفوظ عند توفره.',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else ...<Widget>[
              if (currency == 'SYP') ...<Widget>[
                _RateGroup(
                  title: 'الدولار الرسمي (USD/$currency)',
                  available: rates.hasOfficialUsd,
                  buy: rates.officialUsdBuy,
                  sell: rates.officialUsdSell,
                  currency: currency,
                  unavailableText: 'غير متاح حالياً',
                ),
                const SizedBox(height: 8),
                _RateGroup(
                  title: 'دولار السوق الموازي (USD/$currency)',
                  available: rates.hasParallelUsd,
                  buy: rates.parallelUsdBuy,
                  sell: rates.parallelUsdSell,
                  currency: currency,
                  unavailableText: 'غير متاح حالياً',
                ),
              ] else if (currency != 'USD')
                _RateGroup(
                  title: 'سعر صرف الدولار (USD/$currency)',
                  available: rates.usdRate > 0,
                  buy: null,
                  sell: rates.usdRate,
                  currency: currency,
                  unavailableText: 'غير متاح حالياً',
                  sellOnlyLabel: 'السعر',
                ),
              const Divider(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  _GoldTile(label: 'ذهب عيار 21 (غرام)', value: rates.goldPerGram21, currency: currency),
                  _GoldTile(label: 'ذهب عيار 24 (غرام)', value: rates.goldPerGram24, currency: currency),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'المصدر: ${rates.sourceLabel ?? "غير محدد"} • آخر تحديث: ${DateFormat("yyyy/MM/dd HH:mm", "en").format(rates.updatedAt.toLocal())}${stale ? " • البيانات قديمة" : ""}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RateGroup extends StatelessWidget {
  const _RateGroup({
    required this.title,
    required this.available,
    required this.buy,
    required this.sell,
    required this.currency,
    required this.unavailableText,
    this.sellOnlyLabel,
  });
  final String title;
  final bool available;
  final double? buy;
  final double? sell;
  final String currency;
  final String unavailableText;
  final String? sellOnlyLabel;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en');
    final parts = <String>[
      if (buy != null) 'شراء: ${fmt.format(buy)} $currency',
      if (sell != null)
        sellOnlyLabel != null
            ? '${sellOnlyLabel!}: ${fmt.format(sell)} $currency'
            : 'مبيع: ${fmt.format(sell)} $currency',
    ];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        if (!available)
          Text(unavailableText, style: Theme.of(context).textTheme.bodySmall)
        else
          Text(
            parts.isEmpty ? unavailableText : parts.join('  •  '),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
      ]),
    );
  }
}

class _GoldTile extends StatelessWidget {
  const _GoldTile({required this.label, required this.value, required this.currency});
  final String label;
  final double value;
  final String currency;
  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern('en');
    return SizedBox(
      width: 220,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 2),
        Text('${fmt.format(value.round())} $currency', style: Theme.of(context).textTheme.titleMedium),
      ]),
    );
  }
}
