import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/database/daos/interests_dao.dart';
import 'package:arabic_news/core/providers/settings_providers.dart';
import 'package:arabic_news/core/utils/arabic_nlp_helper.dart';
import 'package:arabic_news/features/config/application/config_providers.dart';
import 'package:arabic_news/features/location/application/location_controller.dart';
import 'package:arabic_news/features/news_feed/domain/affinity_engine.dart';
import 'package:arabic_news/features/sources/application/sources_controller.dart';
import 'package:arabic_news/shared/mappers/article_mapper.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/remote_app_config.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// خبر مع درجته المحسوبة محلياً.
class ScoredArticle {
  const ScoredArticle({
    required this.article,
    required this.score,
    required this.isBookmarked,
    required this.isRead,
    this.reaction,
  });

  final Article article;
  final double score;
  final bool isBookmarked;
  final bool isRead;
  final String? reaction;
}

/// حالة الخلاصة: قسم «الأهم الآن» وقسم «الخط الزمني».
class FeedState {
  const FeedState({
    required this.top,
    required this.timeline,
    this.category,
    this.localRegion,
    this.visibleCount = 20,
  });

  final List<ScoredArticle> top;
  final List<ScoredArticle> timeline;
  final String? category;

  /// رمز دولة المستخدم لتفعيل تبويب «محليات» محلياً فقط.
  final String? localRegion;
  final int visibleCount;

  bool get hasLocalRegion => (localRegion ?? '').trim().isNotEmpty;

  List<ScoredArticle> get visibleTimeline =>
      timeline.take(visibleCount).toList(growable: false);

  bool get isEmpty => top.isEmpty && timeline.isEmpty;

  FeedState copyWith({
    List<ScoredArticle>? top,
    List<ScoredArticle>? timeline,
    String? category,
    bool clearCategory = false,
    String? localRegion,
    bool clearLocalRegion = false,
    int? visibleCount,
  }) {
    return FeedState(
      top: top ?? this.top,
      timeline: timeline ?? this.timeline,
      category: clearCategory ? null : (category ?? this.category),
      localRegion: clearLocalRegion ? null : (localRegion ?? this.localRegion),
      visibleCount: visibleCount ?? this.visibleCount,
    );
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

const String kLocalCategoryKey = '__local__';

final AsyncNotifierProvider<NewsFeedController, FeedState> newsFeedProvider =
    AsyncNotifierProvider<NewsFeedController, FeedState>(
  NewsFeedController.new,
  retry: _noRetry,
);

/// خريطة sourceId -> region من جدول المصادر العامة، للاستخدام المحلي فقط.
final Provider<Map<String, String>> sourceRegionsByIdProvider =
    Provider<Map<String, String>>((ref) {
  final state = ref.watch(sourcesProvider).value;
  final sources = state?.sources ?? const <database.Source>[];
  return <String, String>{
    for (final source in sources)
      if ((source.region ?? '').trim().isNotEmpty)
        source.sourceId: source.region!.trim().toUpperCase(),
  };
});

/// يقرأ تدفق Drift داخل الـ notifier، ويُلغي الاشتراك عند التخلص منه.
class NewsFeedController extends AsyncNotifier<FeedState> {
  List<database.Article> _rows = const <database.Article>[];

  @override
  Future<FeedState> build() async {
    final dao = ref.watch(articlesDaoProvider);
    ref.watch(interestsDaoProvider);
    ref.watch(sourcesDaoProvider);
    ref.watch(appConfigProvider);
    ref.watch(settingsProvider);
    ref.watch(locationProvider);

    // الأخبار المحفوظة قد تظهر بعد اكتمال الموقع/المصادر/الإعدادات، دون أي
    // تغيير في جدول articles؛ أعد الحساب عند وصول أي من هذه المدخلات.
    void recomputeOnDependencyChange(Object? previous, Object? next) =>
        _recompute();
    ref.listen(locationProvider, recomputeOnDependencyChange);
    ref.listen(appConfigProvider, recomputeOnDependencyChange);
    ref.listen(settingsProvider, recomputeOnDependencyChange);
    ref.listen(sourceRegionsByIdProvider, recomputeOnDependencyChange);

    final stream = dao.watchAll(limit: 300);
    final initial = await stream.first;
    final subscription = stream.listen((rows) {
      _rows = rows;
      _recompute();
    });
    ref.onDispose(subscription.cancel);

    _rows = initial;
    final scored = await _score(initial);
    return _split(scored);
  }

  Future<void> _recompute() async {
    try {
      final scored = await _score(_rows);
      if (!ref.mounted) return;
      state = AsyncData(_split(scored, keepView: state.value));
    } catch (error) {
      // بيانات محلية موجودة بالفعل: لا تُسقط القائمة بسبب إعادة حساب.
    }
  }

  Future<List<ScoredArticle>> _score(List<database.Article> rows) async {
    final config = await ref.read(appConfigProvider.future);
    final settings = await ref.read(settingsProvider.future);
    final interests = ref.read(interestsDaoProvider);
    final sources = ref.read(sourcesDaoProvider);
    final now = DateTime.now().toUtc();

    final rawWeights = await interests.allWeights();
    final weights = <String, double>{};
    for (final row in rawWeights) {
      weights[kAffinityEngine.termKey(row.term, row.termType)] =
          kAffinityEngine.effectiveWeight(
        row.weight,
        DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
        now: now,
      );
    }

    final keywordRows = await sources.watchKeywords().first;
    final boosts = <String, double>{
      for (final row in keywordRows) row.term: row.boostScore,
    };

    final hidden = await ref.read(articlesDaoProvider).hiddenIds();
    final personalization =
        settings.personalizationEnabled && config.features.personalization;

    final ids = rows.map((r) => r.id).toList(growable: false);
    final reactions = await interests.reactionsForArticleIds(ids);
    final result = <ScoredArticle>[];
    for (final row in rows) {
      if (hidden.contains(row.id)) continue;
      final article = articleFromRow(row);
      final score = kAffinityEngine.finalScore(
        cloudImportance: row.importanceScore,
        keywordBoost: kAffinityEngine.keywordBoostFor(
          article,
          boosts,
          personalizationEnabled: personalization,
        ),
        affinity: kAffinityEngine.affinityFor(
          article,
          weights,
          personalizationEnabled: personalization,
        ),
      );
      result.add(
        ScoredArticle(
          article: article,
          score: score,
          isBookmarked: row.isBookmarked,
          isRead: row.isRead,
          reaction: reactions[row.id],
        ),
      );
    }
    return result;
  }

  FeedState _split(
    List<ScoredArticle> scored, {
    FeedState? keepView,
  }) {
    final config = ref.read(appConfigProvider).value ??
        RemoteAppConfig.defaults;
    final settings = ref.read(settingsProvider).value;
    final location = ref.read(locationProvider).value;
    final localRegion = (location?.enabled ?? false)
        ? (location?.countryCode?.trim().toUpperCase() ?? '')
        : '';

    var items = scored;
    final category = keepView?.category;
    if (category != null && category.isNotEmpty) {
      if (category == kLocalCategoryKey && localRegion.isNotEmpty) {
        final regions = ref.read(sourceRegionsByIdProvider);
        items = items
            .where((item) =>
                (regions[item.article.sourceId] ?? '').toUpperCase() ==
                localRegion)
            .toList();
      } else if (category != kLocalCategoryKey) {
        items = items
            .where((item) => item.article.category == category)
            .toList();
      }
    }

    final personalization = settings?.personalizationEnabled ?? true;
    final top = <ScoredArticle>[];
    final timeline = <ScoredArticle>[];

    for (final item in items) {
      final excluded = personalization &&
          kAffinityEngine.shouldExclude(item.score, config.minImportanceScore);
      if (!excluded && item.score >= config.minImportanceScore) {
        top.add(item);
      }
      // الاستبعاد من «الأهم» لا يعني الحذف من الخط الزمني.
      timeline.add(item);
    }

    top.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.article.publishedAt.compareTo(a.article.publishedAt);
    });
    timeline.sort(
      (a, b) => b.article.publishedAt.compareTo(a.article.publishedAt),
    );

    final resolvedCategory =
        category == kLocalCategoryKey && localRegion.isEmpty ? null : category;

    return FeedState(
      top: List<ScoredArticle>.unmodifiable(top.take(12)),
      timeline: List<ScoredArticle>.unmodifiable(timeline),
      category: resolvedCategory,
      localRegion: localRegion.isEmpty ? null : localRegion,
      visibleCount: keepView?.visibleCount ?? 20,
    );
  }

  void setCategory(String? category) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        category: category,
        clearCategory: category == null,
        visibleCount: 20,
      ),
    );
    _recompute();
  }

  void loadMore() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(visibleCount: current.visibleCount + 20),
    );
  }

  Future<void> toggleBookmark(String articleId, bool current) async {
    await ref.read(articlesDaoProvider).setBookmarked(articleId, !current);
  }

  Future<void> markRead(String articleId) async {
    await ref.read(articlesDaoProvider).markRead(articleId);
  }

  /// إخفاء خبر بعينه بلا أي تعديل على الأوزان.
  Future<void> hideArticle(String articleId) async {
    await ref.read(articlesDaoProvider).hide(articleId);
  }

  Future<void> unhideArticle(String articleId) async {
    await ref.read(articlesDaoProvider).unhide(articleId);
  }

  /// «غير مهتم بالموضوع»: يخصم Bigram واحداً ويعيد مفتاح الحدث للتراجع.
  Future<String?> notInterested(Article article) async {
    final terms = kArabicNlp.extract(
      title: article.title,
      summary: article.summaryAr,
    );
    final term = terms.bigrams.isNotEmpty ? terms.bigrams.first : null;
    final type = term != null ? TermType.bigram : null;
    if (term == null) return null;

    final key = 'not_interested:${article.id}';
    final applied = await ref.read(interestsDaoProvider).applyEvent(
          eventKey: key,
          articleId: article.id,
          eventType: FeedbackEventType.negativeTopic,
          term: term,
          termType: type,
          weightDelta: AffinityWeights.negativeBigram,
        );
    return applied ? key : null;
  }

  /// فتح الخبر: حدث إيجابي واحد لكل خبر، بلا تضخم عند إعادة الفتح.
  Future<void> markOpened(Article article) async {
    await ref.read(articlesDaoProvider).markRead(article.id);
    final terms = kArabicNlp.extract(
      title: article.title,
      summary: article.summaryAr,
    );
    if (terms.bigrams.isEmpty) return;
    await ref.read(interestsDaoProvider).applyEvent(
          eventKey: 'opened:${article.id}',
          articleId: article.id,
          eventType: FeedbackEventType.opened,
          term: terms.bigrams.first,
          termType: TermType.bigram,
          weightDelta: AffinityWeights.positiveBigram,
        );
  }

  /// تعيين إعجاب/عدم إعجاب محلي. لا يُرسل أي بيانات خارجية دون موافقة صريحة.
  Future<void> setReaction(Article article, String? reaction) async {
    final interests = ref.read(interestsDaoProvider);
    final likeKey = 'reaction_like:${article.id}';
    final dislikeKey = 'reaction_dislike:${article.id}';
    final likeExists = await interests.eventExists(likeKey);
    final dislikeExists = await interests.eventExists(dislikeKey);

    if (reaction == null) {
      if (likeExists) await interests.undoEvent(likeKey);
      if (dislikeExists) await interests.undoEvent(dislikeKey);
      await interests.clearReactionSideEffects(article.id, 'like');
      await interests.clearReactionSideEffects(article.id, 'dislike');
      await interests.upsertReaction(articleId: article.id, reaction: null, category: article.category, sourceName: article.sourceName, keywords: const []);
      return;
    }

    final terms = kArabicNlp.extract(title: article.title, summary: article.summaryAr);
    final bigram = terms.bigrams.isNotEmpty ? terms.bigrams.first : null;
    final keyword = terms.unigrams.isNotEmpty ? terms.unigrams.first : null;
    final keywords = <String>[...terms.bigrams.take(2), ...terms.unigrams.take(3)];

    if (reaction == 'like') {
      if (dislikeExists) await interests.undoEvent(dislikeKey);
      await interests.clearReactionSideEffects(article.id, 'dislike');
      if (!likeExists) {
        if (bigram != null) {
          await interests.applyEvent(eventKey: likeKey, articleId: article.id, eventType: FeedbackEventType.like, term: bigram, termType: TermType.bigram, weightDelta: 1.2);
        }
        await interests.applyEvent(eventKey: '$likeKey:source', articleId: article.id, eventType: FeedbackEventType.like, term: article.sourceId, termType: TermType.source, weightDelta: 0.5);
        await interests.applyEvent(eventKey: '$likeKey:category', articleId: article.id, eventType: FeedbackEventType.like, term: article.category, termType: TermType.category, weightDelta: 0.35);
        if (keyword != null) {
          await interests.applyEvent(eventKey: '$likeKey:keyword', articleId: article.id, eventType: FeedbackEventType.like, term: keyword, termType: TermType.keyword, weightDelta: 0.4);
        }
      }
      await interests.upsertReaction(articleId: article.id, reaction: 'like', category: article.category, sourceName: article.sourceName, keywords: keywords);
      return;
    }

    if (reaction == 'dislike') {
      if (likeExists) await interests.undoEvent(likeKey);
      await interests.clearReactionSideEffects(article.id, 'like');
      if (!dislikeExists) {
        if (bigram != null) {
          await interests.applyEvent(eventKey: dislikeKey, articleId: article.id, eventType: FeedbackEventType.dislike, term: bigram, termType: TermType.bigram, weightDelta: -1.0);
        }
        await interests.applyEvent(eventKey: '$dislikeKey:source', articleId: article.id, eventType: FeedbackEventType.dislike, term: article.sourceId, termType: TermType.source, weightDelta: -0.35);
        await interests.applyEvent(eventKey: '$dislikeKey:category', articleId: article.id, eventType: FeedbackEventType.dislike, term: article.category, termType: TermType.category, weightDelta: -0.2);
        if (keyword != null) {
          await interests.applyEvent(eventKey: '$dislikeKey:keyword', articleId: article.id, eventType: FeedbackEventType.dislike, term: keyword, termType: TermType.keyword, weightDelta: -0.25);
        }
      }
      await interests.upsertReaction(articleId: article.id, reaction: 'dislike', category: article.category, sourceName: article.sourceName, keywords: keywords);
    }
    ref.invalidateSelf();
  }

  Future<String?> reactionFor(String articleId) async {
    final interests = ref.read(interestsDaoProvider);
    if (await interests.eventExists('reaction_like:$articleId')) return 'like';
    if (await interests.eventExists('reaction_dislike:$articleId')) return 'dislike';
    return null;
  }

  Future<bool> undo(String eventKey) =>
      ref.read(interestsDaoProvider).undoEvent(eventKey);
}
