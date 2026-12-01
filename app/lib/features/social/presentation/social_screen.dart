import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/features/social/application/social_controller.dart';
import 'package:arabic_news/features/sync/application/sync_controller.dart';
import 'package:arabic_news/shared/models/source_type.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/app_network_image.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialScreen extends ConsumerWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final social = ref.watch(socialProvider);
    final settings = ref.watch(settingsProvider).value;
    final enabled = settings?.socialEnabled ?? true;
    final dataSaving = settings?.dataSaving ?? false;

    if (!enabled) {
      return const ResponsiveContent(
        child: EmptyState(
          title: 'القسم الاجتماعي متوقف',
          message: 'يمكن تفعيله من الإعدادات.',
          icon: Icons.forum_outlined,
        ),
      );
    }

    final posts = social.value?.visible;

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider.notifier).syncNow(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'من المنصات العامة',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'منشورات عامة للاطلاع عليها دون اتصال — ليست أخباراً مصنّفة.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  _TypeStrip(
                    selected: social.value?.filter,
                    onSelect: (value) =>
                        ref.read(socialProvider.notifier).setFilter(value),
                  ),
                ],
              ),
            ),
          ),
          if (social.isLoading)
            const SliverFillRemaining(child: LoadingState())
          else if (posts == null || posts.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'لا توجد منشورات',
                message: 'ستظهر المنشورات بعد أول مزامنة ناجحة.',
                icon: Icons.forum_outlined,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: posts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return Card(
                    child: InkWell(
                      onTap: () {
                        final uri = Uri.tryParse(post.url);
                        if (uri != null) {
                          launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  post.sourceType == SourceType.telegramPublic.wireValue
                                      ? Icons.send_outlined
                                      : Icons.facebook_outlined,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    post.sourceName,
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                                ),
                                Text(
                                  formatRelativeArabic(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      post.publishedAt,
                                      isUtc: true,
                                    ),
                                  ),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              post.title,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              post.content,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (!dataSaving && post.imageUrl != null) ...<Widget>[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  height: 150,
                                  width: double.infinity,
                                  child: AppNetworkImage(
                                    url: post.imageUrl!,
                                    fit: BoxFit.cover,
                                    cacheWidth: 640,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeStrip extends StatelessWidget {
  const _TypeStrip({required this.selected, required this.onSelect});

  final String? selected;
  final void Function(String?) onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        children: <Widget>[
          ChoiceChip(
            label: const Text('الكل'),
            selected: selected == null,
            onSelected: (_) => onSelect(null),
          ),
          for (final type in SourceType.values.where((t) => t.isSocial))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: ChoiceChip(
                label: Text(type.labelAr),
                selected: selected == type.wireValue,
                onSelected: (_) => onSelect(type.wireValue),
              ),
            ),
        ],
      ),
    );
  }
}
