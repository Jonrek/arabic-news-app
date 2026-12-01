import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.results = const <database.Article>[],
    this.recent = const <String>[],
    this.searched = false,
    this.reactions = const <String, String>{},
  });

  final String query;
  final List<database.Article> results;
  final List<String> recent;
  final bool searched;
  final Map<String, String> reactions;
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<SearchController, SearchState> searchProvider =
    AsyncNotifierProvider<SearchController, SearchState>(
  SearchController.new,
  retry: _noRetry,
);

/// بحث محلي بالكامل عبر FTS5، مع LIKE كبديل للكلمات القصيرة.
class SearchController extends AsyncNotifier<SearchState> {
  @override
  Future<SearchState> build() async {
    ref.watch(searchDaoProvider);
    final recent = await ref.read(preferencesProvider).getRecentSearches();
    return SearchState(recent: recent);
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = const AsyncData(SearchState());
      return;
    }

    final current = state.value ?? const SearchState();
    state = AsyncData(current.copyWithQuery(trimmed));

    final results = await ref.read(searchDaoProvider).search(trimmed);
    if (!ref.mounted) return;

    await ref.read(preferencesProvider).addRecentSearch(trimmed);
    if (!ref.mounted) return;
    final recent = await ref.read(preferencesProvider).getRecentSearches();
    if (!ref.mounted) return;

    state = AsyncData(
      SearchState(
        query: trimmed,
        results: results,
        recent: recent,
        searched: true,
      ),
    );
  }

  Future<void> clearRecent() async {
    await ref.read(preferencesProvider).clearTransientSearchData();
    if (!ref.mounted) return;
    state = AsyncData(
      (state.value ?? const SearchState()).copyWith(clearRecent: true),
    );
  }
}

extension _SearchStateCopy on SearchState {
  SearchState copyWithQuery(String query) => SearchState(
        query: query,
        results: results,
        recent: recent,
        searched: searched,
      );

  SearchState copyWith({bool clearRecent = false}) => SearchState(
        query: query,
        results: results,
        recent: clearRecent ? const <String>[] : recent,
        searched: searched,
      );
}
