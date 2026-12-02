import 'dart:async';
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/features/search/application/search_controller.dart';
import 'package:arabic_news/shared/mappers/article_mapper.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/article_card.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(searchProvider.notifier).search(value);
    });
  }

  Future<void> _submit() async {
    await ref.read(searchProvider.notifier).search(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final value = state.value;
    final dataSaving = ref.watch(settingsProvider).value?.dataSaving ?? false;
    final results = value?.results;

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'بحث محلي',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'يبحث في الأخبار المخزّنة على جهازك فقط.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onChanged: _onChanged,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'اكتب كلمة أو عبارة…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'بحث',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _submit,
                    ),
                  ),
                ),
                if (value != null && value.recent.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'عمليات بحث سابقة',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(searchProvider.notifier).clearRecent(),
                        child: const Text('مسح'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final term in value.recent)
                        ActionChip(
                          label: Text(term),
                          onPressed: () {
                            _controller.text = term;
                            _submit();
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.isLoading)
          const SliverFillRemaining(child: LoadingState())
        else if (value?.searched == false)
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'اكتب كلمة للبحث في العناوين والملخصات والنصوص.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else if (results == null || results.isEmpty)
          const SliverFillRemaining(
            child: EmptyState(
              title: 'لا نتائج',
              message: 'جرّب كلمة أقصر أو تصفّح الأخبار من الرئيسية.',
              icon: Icons.search_off_outlined,
            ),
          )
        else ...<Widget>[
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: SectionTitle(title: '${results.length} نتيجة'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridColumns(context),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: (Responsive.gridColumns(context) == 1
                        ? 300.0
                        : 280.0) *
                    MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final article = articleFromRow(results[index]);
                  final reaction = value?.reactions[article.id];
                  return ArticleCard(
                    article: article,
                    density: CardDensity.compact,
                    dataSaving: dataSaving,
                    reaction: reaction,
                    onTap: () async {
                      await ref.read(newsFeedProvider.notifier).markOpened(article);
                      if (!context.mounted) return;
                      await context.push('/article/${article.id}');
                    },
                    onReaction: (r) async {
                      await ref.read(newsFeedProvider.notifier).setReaction(article, r);
                      await ref.read(searchProvider.notifier).search(_controller.text);
                    },
                  );
                },
                childCount: results.length,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
