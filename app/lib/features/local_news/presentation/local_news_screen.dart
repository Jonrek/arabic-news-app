import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/features/location/application/location_controller.dart';
import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/features/sources/application/sources_controller.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/article_actions.dart';
import 'package:arabic_news/shared/widgets/article_card.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// أخبار محلية حسب دولة الجهاز. التصفية محلية بالكامل عبر region في جدول المصادر.
class LocalNewsScreen extends ConsumerWidget {
  const LocalNewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationProvider).value;
    final feed = ref.watch(newsFeedProvider);
    final sourcesState = ref.watch(sourcesProvider).value;

    final country = (location?.countryCode ?? '').trim().toUpperCase();
    final city = (location?.city ?? '').trim();
    final hasRegion = (location?.enabled ?? false) && country.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider.notifier).syncNow(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: ResponsiveContent(
              padding: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'محليات',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasRegion
                        ? 'أخبار من مصادر مرتبطة بـ $country${city.isNotEmpty ? ' — $city' : ''}'
                        : 'فعّل تحديد الموقع لعرض أخبار منطقتك.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          if (!hasRegion)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _LocationPrompt(
                enabled: location?.enabled ?? true,
                updating: location?.updating ?? false,
                onDetect: () =>
                    ref.read(locationProvider.notifier).detectFromDevice(),
                onEnable: () =>
                    ref.read(locationProvider.notifier).setEnabled(true),
              ),
            )
          else
            ..._buildContent(context, ref, feed, sourcesState, country),
        ],
      ),
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<FeedState> feed,
    SourcesState? sourcesState,
    String country,
  ) {
    return feed.when(
      loading: () => const <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingState(message: 'جارٍ تحميل المحليات…'),
        ),
      ],
      error: (error, _) => <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            title: 'تعذّر تحميل الأخبار المحلية',
            message: 'تحقق من الاتصال ثم أعد المحاولة.',
            icon: Icons.cloud_off_outlined,
            actionLabel: 'إعادة المحاولة',
            onAction: () => ref.read(syncProvider.notifier).syncNow(),
          ),
        ),
      ],
      data: (state) {
        final List<database.Source> sources =
            sourcesState?.sources ?? const <database.Source>[];
        final regionBySource = <String, String>{
          for (final source in sources)
            if ((source.region ?? '').trim().isNotEmpty)
              source.sourceId: source.region!.trim().toUpperCase(),
        };
        final items = _filterLocal(state, regionBySource, country);
        if (items.isEmpty) {
          return <Widget>[
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.location_city_outlined,
                title: 'لا توجد أخبار محلية حالياً',
                message:
                    'لم نجد أخباراً من مصادر دولة $country في الخلاصة الحالية. جرّب المزامنة أو غيّر الموقع.',
              ),
            ),
          ];
        }
        return _articleSlivers(context, ref, items);
      },
    );
  }

  List<ScoredArticle> _filterLocal(
    FeedState state,
    Map<String, String> regionBySource,
    String country,
  ) {
    final all = <String, ScoredArticle>{
      for (final item in state.top) item.article.id: item,
      for (final item in state.timeline) item.article.id: item,
    };
    final filtered = all.values
        .where(
          (item) => (regionBySource[item.article.sourceId] ?? '') == country,
        )
        .toList()
      ..sort((a, b) => b.article.publishedAt.compareTo(a.article.publishedAt));
    return filtered;
  }

  List<Widget> _articleSlivers(
    BuildContext context,
    WidgetRef ref,
    List<ScoredArticle> items,
  ) {
    void open(Article article) {
      ref.read(newsFeedProvider.notifier).markRead(article.id);
      context.push('/article/${article.id}');
    }

    final width = MediaQuery.sizeOf(context).width;
    final compact = width >= 768;
    if (compact) {
      final extent = width >= 1200 ? 350.0 : 320.0;
      return <Widget>[
        SliverToBoxAdapter(
          child: ResponsiveContent(
            padding: 16,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 460,
                mainAxisExtent: extent,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ArticleCard(
                  article: item.article,
                  density: CardDensity.standard,
                  onTap: () => open(item.article),
                  isBookmarked: item.isBookmarked,
                  onBookmark: () => ref
                      .read(newsFeedProvider.notifier)
                      .toggleBookmark(item.article.id, item.isBookmarked),
                  onMore: () => ArticleActions.show(
                    context,
                    ref,
                    item.article,
                    isBookmarked: item.isBookmarked,
                  ),
                );
              },
            ),
          ),
        ),
      ];
    }

    return <Widget>[
      SliverToBoxAdapter(
        child: ResponsiveContent(
          padding: 16,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < items.length; i++) ...<Widget>[
                ArticleCard(
                  article: items[i].article,
                  density: CardDensity.compact,
                  onTap: () => open(items[i].article),
                  isBookmarked: items[i].isBookmarked,
                  onBookmark: () => ref
                      .read(newsFeedProvider.notifier)
                      .toggleBookmark(
                        items[i].article.id,
                        items[i].isBookmarked,
                      ),
                  onMore: () => ArticleActions.show(
                    context,
                    ref,
                    items[i].article,
                    isBookmarked: items[i].isBookmarked,
                  ),
                ),
                if (i != items.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    ];
  }
}

class _LocationPrompt extends StatelessWidget {
  const _LocationPrompt({
    required this.enabled,
    required this.updating,
    required this.onDetect,
    required this.onEnable,
  });

  final bool enabled;
  final bool updating;
  final VoidCallback onDetect;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.location_on_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'أخبار بلدك ومحيطك',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'نستخدم خدمة الموقع في جهازك لتحديد الدولة والمدينة فقط. '
              'لا تُرسل الإحداثيات إلى أي خادم.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (!enabled)
              FilledButton.icon(
                onPressed: onEnable,
                icon: const Icon(Icons.location_searching),
                label: const Text('تفعيل المحليات'),
              )
            else
              FilledButton.icon(
                onPressed: updating ? null : onDetect,
                icon: updating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(updating ? 'جارٍ التحديد…' : 'تحديد الموقع'),
              ),
          ],
        ),
      ),
    );
  }
}
