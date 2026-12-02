import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/theme/app_typography.dart';
import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/shared/mappers/article_mapper.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:arabic_news/shared/widgets/app_network_image.dart';
import 'package:arabic_news/shared/widgets/article_actions.dart';
import 'package:arabic_news/shared/widgets/article_card.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final articleReactionProvider = FutureProvider.family<String?, String>((ref, id) async {
  return ref.watch(interestsDaoProvider).reactionFor(id);
});

class ArticleDetailScreen extends ConsumerStatefulWidget {
  const ArticleDetailScreen({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late final Future<Article?> _articleFuture;

  @override
  void initState() {
    super.initState();
    _articleFuture = ref
        .read(articlesDaoProvider)
        .findById(widget.articleId)
        .then((row) => row == null ? null : articleFromRow(row));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Article?>(
        future: _articleFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingState();
          final article = snapshot.data;
          if (article == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('الخبر')),
              body: const EmptyState(
                title: 'الخبر غير موجود',
                message: 'ربما حُذف من قاعدة البيانات المحلية.',
                icon: Icons.search_off_outlined,
              ),
            );
          }
          return _DetailView(article: article);
        },
      ),
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dataSaving = ref.watch(settingsProvider).value?.dataSaving ?? false;
    final scored = ref.watch(newsFeedProvider).value?.timeline
        .where((item) => item.article.id == article.id)
        .firstOrNull;
    final isBookmarked = scored?.isBookmarked ?? false;
    final reaction = ref.watch(articleReactionProvider(article.id)).value ?? scored?.reaction;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          pinned: true,
          expandedHeight: dataSaving || !article.hasImage ? 0 : 260,
          flexibleSpace: dataSaving || !article.hasImage
              ? null
              : FlexibleSpaceBar(
                  background: AppNetworkImage(
                    url: article.imageUrl!,
                    fit: BoxFit.cover,
                    cacheWidth: 1200,
                  ),
                ),
          actions: <Widget>[
            IconButton(
              tooltip: isBookmarked ? 'إزالة من المحفوظات' : 'حفظ',
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              ),
              onPressed: () => ref
                  .read(newsFeedProvider.notifier)
                  .toggleBookmark(article.id, isBookmarked),
            ),
            IconButton(
              tooltip: 'خيارات',
              icon: const Icon(Icons.more_vert),
              onPressed: () => ArticleActions.show(
                context,
                ref,
                article,
                isBookmarked: isBookmarked,
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CategoryChipLite(
                  label: article.category,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  article.title,
                  style: AppTypography.cardTitle(
                    color: theme.colorScheme.onSurface,
                    featured: true,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${article.sourceName} · ${formatDateTimeArabic(article.publishedAt)}',
                  style: theme.textTheme.labelSmall,
                ),
                if (article.hasEditorialDifference ||
                    article.editorialStyle == 'professional_arabic') ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'نص تحريري عربي معاد صياغته مع الحفاظ على المعنى',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (article.summaryAr.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 18),
                  Text(
                    article.summaryAr,
                    style: AppTypography.summary(
                      theme.colorScheme.onSurface,
                      featured: true,
                    ),
                  ),
                ],
                if (article.hasEditorialDifference) ...<Widget>[
                  const SizedBox(height: 6),
                  _OriginalTextPanel(article: article),
                ],
                const Divider(height: 32),
                if (article.content.trim().isEmpty)
                  Text(
                    'لا يتوفّر نص الخبر من المصدر. يمكنك فتح الرابط الأصلي.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  )
                else
                  SelectableText(
                    article.content,
                    style: theme.textTheme.bodyLarge,
                  ),
                if (article.hasLimitedContent &&
                    article.content.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Text(
                    'النص المتاح من المصدر مختصر.',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
                const SizedBox(height: 28),
                                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () => ArticleActions.openExternal(article),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('فتح المصدر'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => ArticleActions.share(article),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('مشاركة'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async { await ref.read(newsFeedProvider.notifier).setReaction(article, reaction == 'like' ? null : 'like'); ref.invalidate(articleReactionProvider(article.id)); },
                      icon: Icon(reaction == 'like' ? Icons.thumb_up : Icons.thumb_up_outlined),
                      label: const Text('أعجبني'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async { await ref.read(newsFeedProvider.notifier).setReaction(article, reaction == 'dislike' ? null : 'dislike'); ref.invalidate(articleReactionProvider(article.id)); },
                      icon: Icon(reaction == 'dislike' ? Icons.thumb_down : Icons.thumb_down_outlined),
                      label: const Text('لم يعجبني'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// لوحة شفافية تعرض نص المصدر الأصلي مقابل النص التحريري.
class _OriginalTextPanel extends StatelessWidget {
  const _OriginalTextPanel({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final originalTitle = article.titleOriginal?.trim() ?? '';
    final originalSummary = article.summaryOriginal?.trim() ?? '';
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          'عرض نص المصدر الأصلي',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        children: <Widget>[
          if (originalTitle.isNotEmpty)
            SelectableText(
              originalTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          if (originalSummary.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            SelectableText(
              originalSummary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
