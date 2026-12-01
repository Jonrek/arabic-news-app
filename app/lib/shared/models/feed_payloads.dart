import 'package:arabic_news/core/network/api_exceptions.dart';
import 'package:arabic_news/core/utils/json_utils.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/public_source.dart';
import 'package:arabic_news/shared/models/social_post.dart';

/// إصدار المخطط المدعوم الوحيد.
const int kSupportedSchemaVersion = 1;

/// نتيجة تحليل حِزمة أخبار.
class LatestFeed {
  const LatestFeed({
    required this.generatedAt,
    required this.articles,
    required this.skippedArticles,
  });

  final DateTime? generatedAt;
  final List<Article> articles;

  /// عدد العناصر التي استُبعدت لأنها غير صالحة (لا تُسقط الملف).
  final int skippedArticles;

  factory LatestFeed.fromJson(
    Map<String, dynamic> json, {
    String endpoint = 'latest.json',
  }) {
    final version = asInt(json['schema_version'], fallback: 0);
    if (version != kSupportedSchemaVersion) {
      throw SchemaVersionException(received: version, endpoint: endpoint);
    }

    final raw = asList(json['articles']);
    final articles = <Article>[];
    var skipped = 0;
    for (final item in raw) {
      final article = Article.tryFromJson(item);
      if (article == null) {
        skipped++;
        continue;
      }
      articles.add(article);
    }

    // السحابة ترسل مرتباً، لكن نضمن الترتيب محلياً دفاعياً.
    articles.sort((a, b) {
      final byDate = b.publishedAt.compareTo(a.publishedAt);
      if (byDate != 0) return byDate;
      return b.fetchedAt.compareTo(a.fetchedAt);
    });

    return LatestFeed(
      generatedAt: parseUtcDateTime(json['generated_at']),
      articles: List<Article>.unmodifiable(articles),
      skippedArticles: skipped,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema_version': kSupportedSchemaVersion,
      'generated_at': generatedAt?.toUtc().toIso8601String(),
      'articles': articles.map((article) => article.toJson()).toList(),
    };
  }
}

/// نتيجة تحليل حِزمة منشورات اجتماعية.
class SocialFeed {
  const SocialFeed({
    required this.generatedAt,
    required this.posts,
    required this.skippedPosts,
  });

  final DateTime? generatedAt;
  final List<SocialPost> posts;
  final int skippedPosts;

  factory SocialFeed.fromJson(
    Map<String, dynamic> json, {
    String endpoint = 'social.json',
  }) {
    final version = asInt(json['schema_version'], fallback: 0);
    if (version != kSupportedSchemaVersion) {
      throw SchemaVersionException(received: version, endpoint: endpoint);
    }

    final raw = asList(json['social']);
    final posts = <SocialPost>[];
    var skipped = 0;
    for (final item in raw) {
      final post = SocialPost.tryFromJson(item);
      if (post == null) {
        skipped++;
        continue;
      }
      posts.add(post);
    }

    posts.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return SocialFeed(
      generatedAt: parseUtcDateTime(json['generated_at']),
      posts: List<SocialPost>.unmodifiable(posts),
      skippedPosts: skipped,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema_version': kSupportedSchemaVersion,
      'generated_at': generatedAt?.toUtc().toIso8601String(),
      'social': posts.map((post) => post.toJson()).toList(),
    };
  }
}

/// نتيجة تحليل قائمة المصادر العامة.
class SourcesPayload {
  const SourcesPayload({required this.sources, required this.skippedSources});

  final List<PublicSource> sources;
  final int skippedSources;

  factory SourcesPayload.fromJson(
    Map<String, dynamic> json, {
    String endpoint = 'sources_public.json',
  }) {
    final version = asInt(json['schema_version'], fallback: 0);
    if (version != kSupportedSchemaVersion) {
      throw SchemaVersionException(received: version, endpoint: endpoint);
    }

    final raw = asList(json['sources']);
    final sources = <PublicSource>[];
    var skipped = 0;
    final seen = <String>{};
    for (final item in raw) {
      final source = PublicSource.tryFromJson(item);
      if (source == null || !seen.add(source.sourceId)) {
        skipped++;
        continue;
      }
      sources.add(source);
    }

    return SourcesPayload(
      sources: List<PublicSource>.unmodifiable(sources),
      skippedSources: skipped,
    );
  }
}
