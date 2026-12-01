import 'package:arabic_news/shared/models/ads_config.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/feed_payloads.dart';
import 'package:arabic_news/shared/models/meta_info.dart';
import 'package:arabic_news/shared/models/public_source.dart';
import 'package:arabic_news/shared/models/remote_app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Article (fromJson متسامح)', () {
    Map<String, dynamic> validArticle({
      String id = 'abc123',
      String title = 'عنوان الخبر',
      String url = 'https://example.com/news/1',
    }) {
      return <String, dynamic>{
        'id': id,
        'title': title,
        'content': '',
        'url': url,
        'image_url': null,
        'source_id': 'source-1',
        'source_name': 'مصدر',
        'source_type': 'direct_rss',
        'published_at': '2026-01-15T10:00:00Z',
        'fetched_at': '2026-01-15T10:05:00Z',
        'category': 'تقنية',
        'importance_score': 6,
        'summary_ar': 'ملخص الخبر',
        'classification_provider': 'gemini',
        'classification_status': 'classified',
      };
    }

    test('يقرأ خبراً كاملاً ويحافظ على القيم', () {
      final article = Article.fromJson(validArticle());
      expect(article.id, 'abc123');
      expect(article.title, 'عنوان الخبر');
      expect(article.imageUrl, isNull);
      expect(article.hasImage, isFalse);
      expect(article.importanceScore, 6);
      expect(article.publishedAt.isUtc, isTrue);
      expect(article.category, 'تقنية');
      expect(article.isLocalFallback, isFalse);
    });

    test('الحقول الناقصة لا تُسقط الخبر', () {
      final json = validArticle();
      json.remove('content');
      json.remove('image_url');
      json.remove('importance_score');
      final article = Article.fromJson(json);
      expect(article.content, '');
      expect(article.imageUrl, isNull);
      expect(article.importanceScore, 5); // fallback موثّق
    });

    test('رابط الصورة غير الصالح يصبح null', () {
      final json = validArticle();
      json['image_url'] = 'javascript:alert(1)';
      expect(Article.fromJson(json).imageUrl, isNull);
    });

    test('الخبر بلا معرّف أو رابط صالح يُستبعد', () {
      expect(Article.tryFromJson(<String, dynamic>{
        'id': '',
        'title': 'خبر',
        'url': 'https://example.com',
        'source_id': 's',
        'source_name': 'مصدر',
        'published_at': '2026-01-01T00:00:00Z',
      }), isNull);
      final badUrl = validArticle();
      badUrl['url'] = 'ftp://bad';
      expect(Article.tryFromJson(badUrl), isNull);
    });

    test('toJson ثم fromJson يدوران دون فقدان', () {
      final original = Article.fromJson(validArticle());
      final round = Article.fromJson(original.toJson());
      expect(round.id, original.id);
      expect(round.title, original.title);
      expect(round.publishedAt, original.publishedAt);
      expect(round.sourceType.wireValue, original.sourceType.wireValue);
    });
  });

  group('LatestFeed', () {
    test('يستبعد العناصر الفاسدة ويحتسبها', () {
      final feed = LatestFeed.fromJson(<String, dynamic>{
        'schema_version': 1,
        'generated_at': '2026-01-15T10:00:00Z',
        'articles': <Object?>[
          <String, dynamic>{
            'id': 'a1',
            'title': 'خبر صالح',
            'url': 'https://example.com/1',
            'source_id': 's',
            'source_name': 'مصدر',
            'source_type': 'direct_rss',
            'published_at': '2026-01-15T09:00:00Z',
          },
          <String, dynamic>{'id': 'bad'},
        ],
      });
      expect(feed.articles.length, 1);
      expect(feed.skippedArticles, 1);
      expect(feed.generatedAt, isNotNull);
    });

    test('إصدار مخطط غير مدعوم ي.rmي استثناء', () {
      expect(
        () => LatestFeed.fromJson(<String, dynamic>{'schema_version': 99}),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('SocialFeed', () {
    test('يقرأ المنشورات بلا حقول تصنيف', () {
      final feed = SocialFeed.fromJson(<String, dynamic>{
        'schema_version': 1,
        'social': <Object?>[
          <String, dynamic>{
            'id': 'p1',
            'title': 'منشور',
            'content': 'نص المنشور',
            'url': 'https://example.com/p1',
            'source_id': 'source-1',
            'source_name': 'مصدر',
            'source_type': 'telegram_public',
            'published_at': '2026-01-15T08:00:00Z',
          },
        ],
      });
      expect(feed.posts.length, 1);
      expect(feed.posts.first.sourceType.wireValue, 'telegram_public');
    });
  });

  group('RemoteAppConfig', () {
    test('القيم الافتراضية آمنة عند غياب الملف', () {
      final config = RemoteAppConfig.defaults;
      expect(config.minImportanceScore, 2.0);
      expect(config.features.personalization, isTrue);
      expect(config.categories, isNotEmpty);
    });

    test('يقرأ حد الأهمية ويقيّد القيم الخارجة', () {
      final config = RemoteAppConfig.fromJson(<String, dynamic>{
        'schema_version': 1,
        'min_importance_score': 4.5,
        'refresh_interval_minutes': 1,
        'categories': <Object?>['تقنية', 'رياضة'],
        'features': <String, dynamic>{'personalization': false},
      });
      expect(config.minImportanceScore, 4.5);
      expect(config.refreshIntervalMinutes, 30); // الحد الأدنى
      expect(config.features.personalization, isFalse);
      expect(config.categories, <String>['تقنية', 'رياضة']);
    });
  });

  group('AdsConfig', () {
    test('معطّل افتراضياً بلا مساحات', () {
      expect(AdsConfig.disabled.enabled, isFalse);
    });
  });

  group('MetaInfo', () {
    test('فارغ افتراضياً', () {
      expect(MetaInfo.empty, isNotNull);
    });
  });

  group('PublicSource', () {
    test('يقرأ المصدر ويحفظ تفعيل السحابة', () {
      final source = PublicSource.tryFromJson(<String, dynamic>{
        'source_id': 's1',
        'name': 'مصدر',
        'type': 'direct_rss',
        'url': 'https://example.com/feed',
        'enabled': false,
      });
      expect(source, isNotNull);
      expect(source!.enabled, isFalse);
    });
  });
}
