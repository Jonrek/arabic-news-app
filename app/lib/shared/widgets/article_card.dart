import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:arabic_news/core/theme/app_typography.dart';
import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

enum CardDensity { featured, standard, compact }

/// \u0628\u0637\u0627\u0642\u0629 \u062e\u0628\u0631 \u0648\u0627\u062d\u062f\u0629. \u0644\u0627 \u0623\u0644\u0648\u0627\u0646 \u0645\u0636\u0645\u0651\u0646\u0629 \u0648\u0644\u0627 \u0623\u0646\u0645\u0627\u0637 \u0646\u0635 \u0645\u0636\u0645\u0651\u0646\u0629.
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.density,
    required this.onTap,
    this.score,
    this.isBookmarked = false,
    this.isRead = false,
    this.dataSaving = false,
    this.reaction,
    this.onBookmark,
    this.onMore,
    this.onReaction,
  });

  final Article article;
  final CardDensity density;
  final VoidCallback onTap;
  final double? score;
  final bool isBookmarked;
  final bool isRead;
  final bool dataSaving;
  final String? reaction;
  final VoidCallback? onBookmark;
  final VoidCallback? onMore;
  final void Function(String? reaction)? onReaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final showImage = !dataSaving &&
        density != CardDensity.compact &&
        article.hasImage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showImage) ...<Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    height: density == CardDensity.featured ? 172 : 108,
                    child: AppNetworkImage(
                      url: article.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: dataSaving ? 320 : 960,
                      errorIcon: Icons.image_not_supported_outlined,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: <Widget>[
                  Flexible(
                    child: CategoryChipLite(
                      label: article.category,
                      color: AppColors.category(article.category, isDark: isDark),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (article.hasEditorialDifference)
                    Tooltip(
                      message: 'نص تحريري معاد صياغته',
                      child: Icon(
                        Icons.auto_awesome,
                        size: 15,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  if (score != null && score! >= 8)
                    Icon(
                      Icons.local_fire_department_outlined,
                      size: 16,
                      color: AppColors.importance(article.importanceScore),
                    ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      formatRelativeArabic(article.publishedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                article.title,
                style: AppTypography.cardTitle(
                  color: theme.colorScheme.onSurface.withValues(
                    alpha: isRead ? 0.62 : 1,
                  ),
                  featured: density == CardDensity.featured,
                ),
                maxLines: density == CardDensity.featured ? 3 : 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (density != CardDensity.compact &&
                  article.summaryAr.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  article.summaryAr,
                  style: AppTypography.summary(
                    theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    featured: density == CardDensity.featured,
                  ),
                  maxLines: density == CardDensity.featured ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      article.sourceName,
                      style: theme.textTheme.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onReaction != null) ...<Widget>[
                    _ReactionButton(
                      icon: reaction == 'like' ? Icons.thumb_up : Icons.thumb_up_outlined,
                      tooltip: '\u0623\u0639\u062c\u0628\u0646\u064a',
                      selected: reaction == 'like',
                      onPressed: () => onReaction!(reaction == 'like' ? null : 'like'),
                    ),
                    _ReactionButton(
                      icon: reaction == 'dislike' ? Icons.thumb_down : Icons.thumb_down_outlined,
                      tooltip: '\u0644\u0645 \u064a\u0639\u062c\u0628\u0646\u064a',
                      selected: reaction == 'dislike',
                      onPressed: () => onReaction!(reaction == 'dislike' ? null : 'dislike'),
                    ),
                  ],
                  if (onBookmark != null)
                    IconButton(
                      tooltip: isBookmarked ? '\u0625\u0632\u0627\u0644\u0629 \u0645\u0646 \u0627\u0644\u0645\u062d\u0641\u0648\u0638\u0627\u062a' : '\u062d\u0641\u0638',
                      icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border, size: 20),
                      onPressed: onBookmark,
                      visualDensity: VisualDensity.compact,
                    ),
                  if (onMore != null)
                    IconButton(
                      tooltip: '\u062e\u064a\u0627\u0631\u0627\u062a',
                      icon: const Icon(Icons.more_vert, size: 20),
                      onPressed: onMore,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// \u0634\u0627\u0631\u0629 \u062a\u0635\u0646\u064a\u0641 \u062e\u0641\u064a\u0641\u0629 \u0644\u0627 \u062a\u0639\u062a\u0645\u062f \u0639\u0644\u0649 \u062d\u0627\u0644\u0629 \u0627\u0644\u0627\u062e\u062a\u064a\u0627\u0631.
class CategoryChipLite extends StatelessWidget {
  const CategoryChipLite({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 20, color: color),
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
    );
  }
}
