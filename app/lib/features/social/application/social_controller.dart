import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SocialState {
  const SocialState({required this.posts, this.filter});

  final List<database.SocialPost> posts;
  final String? filter;

  List<database.SocialPost> get visible => filter == null || filter!.isEmpty
      ? posts
      : posts.where((post) => post.sourceType == filter).toList(growable: false);
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<SocialController, SocialState> socialProvider =
    AsyncNotifierProvider<SocialController, SocialState>(
  SocialController.new,
  retry: _noRetry,
);

/// المنشورات العامة للقراءة دون اتصال — بلا تصنيف ولا درجة أهمية.
class SocialController extends AsyncNotifier<SocialState> {
  @override
  Future<SocialState> build() async {
    final dao = ref.watch(socialDaoProvider);
    ref.watch(settingsProvider);
    final stream = dao.watchAll();
    final initial = await stream.first;
    final subscription = stream.listen((posts) {
      if (!ref.mounted) return;
      state = AsyncData(
        SocialState(posts: posts, filter: state.value?.filter),
      );
    });
    ref.onDispose(subscription.cancel);
    return SocialState(posts: initial);
  }

  void setFilter(String? filter) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(SocialState(posts: current.posts, filter: filter));
  }
}
