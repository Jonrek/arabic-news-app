import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/features/bookmarks/application/bookmarks_controller.dart';
import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/shared/mappers/article_mapper.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/article_card.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  final TextEditingController _controller = TextEditingController();
  List<database.Article>? _searchResults;
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() {
        _searchResults = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final results = await ref
        .read(bookmarksProvider.notifier)
        .find(query);
    if (!mounted) return;
    setState(() {
      _searchResults = results;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(bookmarksProvider);
    final dataSaving = ref.watch(settingsProvider).value?.dataSaving ?? false;
    final all = bookmarks.value?.items;
    final rows = _searchResults ?? all;
    final reactions = bookmarks.value?.reactions ?? const <String,String>{};
    final List<Article> items = rows == null
        ? const <Article>[]
        : rows.map(articleFromRow).toList(growable: false);

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'المحفوظات',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'محفوظة على جهازك، ومعفوظة من التنظيف التلقائي.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: 'بحث داخل المحفوظات…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'بحث',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _search,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (_searching || bookmarks.isLoading)
          const SliverFillRemaining(child: LoadingState())
        else if (items.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              title: _searchResults == null ? 'لا توجد محفوظات' : 'لا نتائج',
              message: _searchResults == null
                  ? 'احفظ الأخبار من القائمة أو من صفحة الخبر.'
                  : 'جرّب كلمة أخرى.',
              icon: Icons.bookmark_border_outlined,
            ),
          )
        else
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
                  final article = items[index];
                  return ArticleCard(
                    article: article,
                    density: CardDensity.compact,
                    isBookmarked: true,
                    dataSaving: dataSaving,
                    reaction: reactions[article.id],
                    onTap: () => context.push('/article/${article.id}'),
                    onBookmark: () => ref.read(bookmarksProvider.notifier).remove(article.id),
                    onReaction: (r) async {
                      await ref.read(newsFeedProvider.notifier).setReaction(article, r);
                      await ref.read(bookmarksProvider.notifier).refreshReactions();
                    },
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }
}
