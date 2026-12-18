import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/features/config/application/config_providers.dart';
import 'package:arabic_news/features/market/presentation/market_strip.dart';
import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/article_actions.dart';
import 'package:arabic_news/shared/widgets/article_card.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NewsFeedScreen extends ConsumerWidget {
  const NewsFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(newsFeedProvider);
    final settings = ref.watch(settingsProvider).value;
    final config = ref.watch(appConfigProvider).value;
    final sync = ref.watch(syncProvider).value;
    final dataSaving = settings?.dataSaving ?? false;

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider.notifier).syncNow(),
      child: CustomScrollView(
        key: const PageStorageKey<String>('news-feed'),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (config?.announcement.isVisible ?? false)
                    StatusBanner(
                      message: config!.announcement.messageAr,
                      icon: Icons.campaign_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  if (sync != null &&
                      !sync.isConfigured &&
                      sync.status != SyncStatus.running)
                    StatusBanner(
                      message: 'لم يتم ضبط عنوان خادم البيانات بعد. تحقق من إعدادات الاتصال.',
                      icon: Icons.info_outline,
                      color: Theme.of(context).colorScheme.outline,
                    )
                  else if (sync != null &&
                      sync.hasErrors &&
                      sync.status != SyncStatus.running &&
                      sync.message.isNotEmpty)
                    StatusBanner(
                      message: sync.message,
                      icon: Icons.cloud_off_outlined,
                      color: Theme.of(context).colorScheme.outline,
                      actionLabel: sync.isConfigured ? 'إعادة المحاولة' : null,
                      onAction: sync.isConfigured
                          ? () => ref.read(syncProvider.notifier).syncNow()
                          : null,
                    ),
                  Text(
                    'كل الأخبار',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'مرتبة حسب الأهمية بالنسبة لك، مع خط زمني كامل.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  const MarketStrip(),
                  const SizedBox(height: 12),
                  _CategoryStrip(
                    categories: config?.categories ?? const <String>[],
                    localRegion: feed.value?.localRegion,
                    selected: feed.value?.category,
                    onSelect: (value) =>
                        ref.read(newsFeedProvider.notifier).setCategory(value),
                  ),
                ],
              ),
            ),
          ),
          if (feed.isLoading && feed.value == null)
            const SliverFillRemaining(child: LoadingState())
          else if (feed.value == null)
            SliverFillRemaining(
              child: EmptyState(
                title: 'تعذّر تحميل الأخبار',
                message: 'ستبقى أي بيانات محلية محفوظة متاحة.',
                icon: Icons.cloud_off_outlined,
                actionLabel: 'إعادة المحاولة',
                onAction: () => ref.invalidate(newsFeedProvider),
              ),
            )
          else ...[
            if (feed.hasError)
              SliverToBoxAdapter(
                child: ResponsiveContent(
                  child: StatusBanner(
                    message: 'تعذّر تحديث القائمة، وتُعرض النسخة المحفوظة.',
                    icon: Icons.cloud_off_outlined,
                    color: Theme.of(context).colorScheme.outline,
                    actionLabel: 'مزامنة الآن',
                    onAction: () =>
                        ref.read(syncProvider.notifier).syncNow(),
                  ),
                ),
              ),
            ..._feedSlivers(context, ref, feed.value!, dataSaving),
          ],
        ],
      ),
    );
  }

  List<Widget> _feedSlivers(
    BuildContext context,
    WidgetRef ref,
    FeedState state,
    bool dataSaving,
  ) {
    if (state.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          child: EmptyState(
            title: 'لا توجد أخبار بعد',
            message: 'اضغط زر المزامنة لجلب أحدث البيانات، أو غيّر التصنيف.',
            icon: Icons.newspaper_outlined,
            actionLabel: 'إظهار الكل',
            onAction: () =>
                ref.read(newsFeedProvider.notifier).setCategory(null),
          ),
        ),
      ];
    }

    final columns = Responsive.gridColumns(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final topExtent = (columns > 1 ? 470.0 : 340.0) * textScale;
    final timelineExtent = (columns == 1 ? 350.0 : 300.0) * textScale;
    final widgets = <Widget>[];

    if (state.top.isNotEmpty) {
      widgets.add(
        const SliverToBoxAdapter(
          child: ResponsiveContent(
            child: SectionTitle(title: 'الأهم الآن'),
          ),
        ),
      );
      widgets.add(
        SliverPadding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 4,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns > 1 ? 2 : 1,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: topExtent,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = state.top[index];
                return ArticleCard(
                  article: item.article,
                  density: CardDensity.featured,
                  score: item.score,
                  isBookmarked: item.isBookmarked,
                  isRead: item.isRead,
                  reaction: item.reaction,
                  dataSaving: dataSaving,
                  onTap: () => _open(context, ref, item.article),
                  onBookmark: () => ref.read(newsFeedProvider.notifier).toggleBookmark(item.article.id, item.isBookmarked),
                  onReaction: (r) => ref.read(newsFeedProvider.notifier).setReaction(item.article, r),
                  onMore: () => ArticleActions.show(context, ref, item.article, isBookmarked: item.isBookmarked),
                );
              },
              childCount: state.top.length,
            ),
          ),
        ),
      );
    }

    widgets.add(
      SliverToBoxAdapter(
        child: ResponsiveContent(
          child: SectionTitle(
            title: 'الخط الزمني',
            action: state.category == null ? null : 'إظهار الكل',
            onAction: state.category == null
                ? null
                : () => ref.read(newsFeedProvider.notifier).setCategory(null),
          ),
        ),
      ),
    );

    widgets.add(
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: timelineExtent,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = state.visibleTimeline[index];
              return ArticleCard(
                article: item.article,
                density: columns == 1 ? CardDensity.standard : CardDensity.compact,
                score: item.score,
                isBookmarked: item.isBookmarked,
                isRead: item.isRead,
                reaction: item.reaction,
                dataSaving: dataSaving,
                onTap: () => _open(context, ref, item.article),
                onBookmark: () => ref.read(newsFeedProvider.notifier).toggleBookmark(item.article.id, item.isBookmarked),
                onReaction: (r) => ref.read(newsFeedProvider.notifier).setReaction(item.article, r),
                onMore: () => ArticleActions.show(context, ref, item.article, isBookmarked: item.isBookmarked),
              );
            },
            childCount: state.visibleTimeline.length,
          ),
        ),
      ),
    );

    if (state.visibleCount < state.timeline.length) {
      widgets.add(
        SliverToBoxAdapter(
          child: ResponsiveContent(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: OutlinedButton(
                onPressed: () => ref.read(newsFeedProvider.notifier).loadMore(),
                child: const Text('عرض المزيد'),
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Article article,
  ) async {
    await ref.read(newsFeedProvider.notifier).markOpened(article);
    if (!context.mounted) return;
    await context.push('/article/${article.id}');
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.categories,
    required this.selected,
    required this.localRegion,
    required this.onSelect,
  });

  final List<String> categories;
  final String? selected;
  final String? localRegion;
  final void Function(String?) onSelect;

  @override
  Widget build(BuildContext context) {
    final chipHeight = (44 * MediaQuery.textScalerOf(context).scale(1))
        .clamp(44.0, 64.0);
    return SizedBox(
      height: chipHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(end: 4),
        children: <Widget>[
          ChoiceChip(
            label: const Text('الكل'),
            selected: selected == null,
            onSelected: (_) => onSelect(null),
            showCheckmark: false,
          ),
          if ((localRegion ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ChoiceChip(
                label: Text('محليات ${localRegion!}'),
                selected: selected == kLocalCategoryKey,
                onSelected: (_) => onSelect(kLocalCategoryKey),
                showCheckmark: false,
              ),
            ),
          for (final category in categories)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ChoiceChip(
                label: Text(category),
                selected: selected == category,
                onSelected: (_) => onSelect(category),
                showCheckmark: false,
              ),
            ),
        ],
      ),
    );
  }
}
