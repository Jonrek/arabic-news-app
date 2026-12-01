import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<BookmarksController, BookmarksState>
    bookmarksProvider = AsyncNotifierProvider<BookmarksController, BookmarksState>(
  BookmarksController.new,
  retry: _noRetry,
);

class BookmarksState {
  const BookmarksState({this.items = const <database.Article>[], this.reactions = const <String, String>{}});
  final List<database.Article> items;
  final Map<String, String> reactions;
}

class BookmarksController extends AsyncNotifier<BookmarksState> {
  @override
  Future<BookmarksState> build() async {
    final stream = ref.watch(articlesDaoProvider).watchBookmarks();
    final initial = await stream.first;
    final reactions = await ref.read(interestsDaoProvider).reactionsForArticleIds(initial.map((e) => e.id).toList());
    final subscription = stream.listen((rows) async {
      final r = await ref.read(interestsDaoProvider).reactionsForArticleIds(rows.map((e) => e.id).toList());
      if (ref.mounted) state = AsyncData(BookmarksState(items: rows, reactions: r));
    });
    ref.onDispose(subscription.cancel);
    return BookmarksState(items: initial, reactions: reactions);
  }

  Future<void> remove(String id) => ref.read(articlesDaoProvider).setBookmarked(id, false);

  Future<void> refreshReactions() async {
    final current = state.value;
    if (current == null) return;
    final r = await ref.read(interestsDaoProvider).reactionsForArticleIds(current.items.map((e) => e.id).toList());
    if (ref.mounted) state = AsyncData(BookmarksState(items: current.items, reactions: r));
  }

  Future<List<database.Article>> find(String query) =>
      ref.read(searchDaoProvider).searchBookmarks(query);
}
