import 'dart:async';

import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/core/providers/core_providers.dart';
import 'package:arabic_news/core/utils/url_validator.dart';
import 'package:arabic_news/shared/providers/database_providers.dart';
import 'package:dart_rss/dart_rss.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SourcesState {
  const SourcesState({
    required this.sources,
    required this.customSources,
    required this.keywords,
    required this.negativeTopics,
  });

  final List<database.Source> sources;
  final List<database.CustomSource> customSources;
  final List<database.PriorityKeyword> keywords;
  final List<database.UserInterestWeight> negativeTopics;
}

Duration? _noRetry(int retryCount, Object error) => null;

final AsyncNotifierProvider<SourcesController, SourcesState> sourcesProvider =
    AsyncNotifierProvider<SourcesController, SourcesState>(
  SourcesController.new,
  retry: _noRetry,
);

/// التحكم بالمصادر والكلمات والأوزان — كله محلي.
class SourcesController extends AsyncNotifier<SourcesState> {
  Future<SourcesState> _readAll() async {
    final sources = ref.read(sourcesDaoProvider);
    final interests = ref.read(interestsDaoProvider);
    final values = await Future.wait([
      sources.watchSources().first,
      sources.watchCustomSources().first,
      sources.watchKeywords().first,
      interests.watchNegativeWeights().first,
    ]);
    return SourcesState(
      sources: values[0] as List<database.Source>,
      customSources: values[1] as List<database.CustomSource>,
      keywords: values[2] as List<database.PriorityKeyword>,
      negativeTopics: values[3] as List<database.UserInterestWeight>,
    );
  }

  @override
  Future<SourcesState> build() async {
    final sources = ref.watch(sourcesDaoProvider);
    final interests = ref.watch(interestsDaoProvider);

    final subscriptions = <StreamSubscription<dynamic>>[
      sources.watchSources().listen((_) => _refresh()),
      sources.watchCustomSources().listen((_) => _refresh()),
      sources.watchKeywords().listen((_) => _refresh()),
      interests.watchNegativeWeights().listen((_) => _refresh()),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });

    return _readAll();
  }

  Future<void> _refresh() async {
    final next = await _readAll();
    if (ref.mounted) state = AsyncData(next);
  }

  Future<void> setSourceEnabled(String sourceId, bool enabled) =>
      ref.read(sourcesDaoProvider).setLocalEnabled(sourceId, enabled);

  /// يتحقق من الرابط ثم من إمكانية قراءة الخلاصة فعلياً قبل الحفظ.
  /// يعيد رسالة خطأ عربية أو `null` عند النجاح.
  Future<String?> addCustomSource({
    required String name,
    required String url,
  }) async {
    final trimmedName = name.trim();
    final trimmedUrl = url.trim();
    if (trimmedName.isEmpty) return 'اكتب اسماً للمصدر.';
    if (!isSafeHttpUrl(trimmedUrl)) return 'الرابط يجب أن يبدأ بـ http أو https.';

    try {
      final xml = await ref.read(httpClientProvider).getText(
            Uri.parse(trimmedUrl),
          );
      final feed = WebFeed.fromXmlString(xml);
      if (feed.items.isEmpty) return 'الخلاصة لا تحتوي عناصر.';
    } catch (_) {
      return 'تعذّر قراءة الخلاصة؛ تحقق من الرابط أو من إعدادات CORS.';
    }

    final id = 'custom_${sanitizeSourceId(trimmedName)}_'
        '${DateTime.now().toUtc().microsecondsSinceEpoch}';
    await ref.read(sourcesDaoProvider).addCustomSource(
          sourceId: id,
          name: trimmedName,
          url: trimmedUrl,
        );
    return null;
  }

  Future<void> removeCustomSource(String sourceId) =>
      ref.read(sourcesDaoProvider).removeCustomSource(sourceId);

  Future<void> addKeyword(String term, double boost) =>
      ref.read(sourcesDaoProvider).addKeyword(term, boost);

  Future<void> removeKeyword(int id) =>
      ref.read(sourcesDaoProvider).removeKeyword(id);

  Future<void> resetTopic(String term, String termType) =>
      ref.read(interestsDaoProvider).resetTerm(term, termType);

  Future<bool> undoEvent(String eventKey) =>
      ref.read(interestsDaoProvider).undoEvent(eventKey);

  Future<void> resetAllInterests() =>
      ref.read(interestsDaoProvider).clearWeights();
}
