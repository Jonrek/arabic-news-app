import 'dart:convert';
import 'dart:io';

import 'package:arabic_news/core/database/app_database.dart';
import 'package:arabic_news/core/database/daos/articles_dao.dart';
import 'package:arabic_news/shared/models/article.dart' as model;
import 'package:arabic_news/shared/models/feed_payloads.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// لقطة حقيقية (3 مقالات) من `latest.json` المنشور على Worker، مأخوذة في
/// 2026-12-10. تثبّت عقد التحليل بين الخادم والتطبيق وتكشف أي تغيير كاسر.
void main() {
  final fixture = File('test/fixtures/latest_production_sample.json');
  Map<String, dynamic> loadPayload() =>
      jsonDecode(fixture.readAsStringSync()) as Map<String, dynamic>;

  test('parses a real production latest.json payload', () {
    final feed = LatestFeed.fromJson(loadPayload());

    expect(feed.skippedArticles, 0);
    expect(feed.articles, hasLength(3));
    expect(feed.generatedAt, isNotNull);
    expect(feed.generatedAt!.isUtc, isTrue);

    for (final article in feed.articles) {
      expect(article.id.trim(), isNotEmpty);
      expect(article.title.trim(), isNotEmpty);
      expect(article.summaryAr.trim(), isNotEmpty);
      expect(article.sourceName.trim(), isNotEmpty);
      expect(article.url, startsWith('https://'));
      expect(article.publishedAt.isUtc, isTrue);
      expect(article.publishedAt.isAfter(DateTime.utc(2020)), isTrue);
      expect(article.importanceScore, inInclusiveRange(1, 10));
    }

    // الأحدث أولاً بعد التحليل.
    for (var i = 1; i < feed.articles.length; i++) {
      expect(
        feed.articles[i - 1].publishedAt.isBefore(feed.articles[i].publishedAt),
        isFalse,
      );
    }
  });

  test('production payload survives a Drift round-trip', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = ArticlesDao(db);
    final feed = LatestFeed.fromJson(loadPayload());

    await dao.upsertCloudArticles(feed.articles);
    expect(await dao.count(), 3);

    final first = feed.articles.first;
    final stored = await dao.findById(first.id);
    expect(stored, isNotNull);
    expect(stored!.title, first.title);
    expect(stored.summary, first.summaryAr);
    expect(stored.url, first.url);
    expect(stored.publishedAt, first.publishedAt.millisecondsSinceEpoch);

    // حالة المستخدم (حفظ/قراءة) تبقى بعد مزامنة لاحقة.
    await dao.setBookmarked(first.id, true);
    await dao.markRead(first.id);
    await dao.upsertCloudArticles(<model.Article>[
      first.copyWith(title: 'عنوان محدث من السحابة'),
    ]);

    final after = await dao.findById(first.id);
    expect(after!.title, 'عنوان محدث من السحابة');
    expect(after.isBookmarked, isTrue);
    expect(after.isRead, isTrue);
  });
}
