import 'package:arabic_news/core/utils/arabic_nlp_helper.dart';
import 'package:arabic_news/features/news_feed/domain/affinity_engine.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:arabic_news/shared/models/source_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = AffinityEngine(kArabicNlp);

  Article article({
    String title = 'ارتفاع أسعار النفط عالميا',
    String summary = 'سجلت أسعار النفط ارتفاعا',
    String sourceId = 'source-a',
    String category = 'اقتصاد',
  }) {
    return Article(
      id: 'id-1',
      title: title,
      content: '',
      url: 'https://example.com/1',
      imageUrl: null,
      sourceId: sourceId,
      sourceName: 'مصدر',
      sourceType: SourceType.directRss,
      publishedAt: DateTime.utc(2026, 1, 15),
      fetchedAt: DateTime.utc(2026, 1, 15),
      category: category,
      importanceScore: 5,
      summaryAr: summary,
      classificationProvider: 'gemini',
      classificationStatus: 'classified',
    );
  }

  group('الأوزان المعتمدة', () {
    test('قيم الأوزان مطابقة للعقد', () {
      expect(AffinityWeights.negativeBigram, -4.0);
      expect(AffinityWeights.negativeKeyword, -2.0);
      expect(AffinityWeights.negativeSource, -1.5);
      expect(AffinityWeights.negativeCategory, -1.0);
      expect(AffinityWeights.positiveBigram, 2.0);
      expect(AffinityWeights.positiveSource, 1.0);
    });
  });

  group('effectiveWeight (التلاشي)', () {
    test('لا تلاشٍ عند العمر صفر', () {
      final now = DateTime.utc(2026, 1, 15);
      expect(engine.effectiveWeight(4.0, now, now: now), closeTo(4.0, 1e-9));
    });

    test('نصف العمر 30 يوماً', () {
      final now = DateTime.utc(2026, 2, 14);
      final weight = engine.effectiveWeight(
        4.0,
        DateTime.utc(2026, 1, 15),
        now: now,
      );
      expect(weight, closeTo(2.0, 0.01));
    });

    test('التاريخ المستقبلي لا يزيد الوزن', () {
      final now = DateTime.utc(2026, 1, 15);
      final weight = engine.effectiveWeight(
        4.0,
        DateTime.utc(2026, 2, 15),
        now: now,
      );
      expect(weight, closeTo(4.0, 1e-9));
    });
  });

  group('finalScore', () {
    test('يجمع المكوّنات الثلاثة', () {
      expect(
        engine.finalScore(
          cloudImportance: 5,
          keywordBoost: 1.0,
          affinity: 2.0,
        ),
        8.0,
      );
    });

    test('يقيّد التعزيز والتقارب ويمنع القيم السالبة', () {
      final score = engine.finalScore(
        cloudImportance: 1,
        keywordBoost: -100,
        affinity: -100,
      );
      expect(score, 0.0);
      final high = engine.finalScore(
        cloudImportance: 10,
        keywordBoost: 100,
        affinity: 100,
      );
      expect(high, 20.0);
    });
  });

  group('shouldExclude', () {
    test('يستبعد ما دون الحد فقط عند تفعيل التخصيص', () {
      expect(
        engine.shouldExclude(1.5, 2.0),
        isTrue,
      );
      expect(
        engine.shouldExclude(3.0, 2.0),
        isFalse,
      );
      expect(
        engine.shouldExclude(1.5, 2.0, personalizationEnabled: false),
        isFalse,
      );
    });
  });

  group('affinityFor', () {
    test('يجمع أوزان Bigram والمصدر والتصنيف', () {
      final weights = <String, double>{
        engine.termKey('ارتفاع اسعار', 'bigram'): 2.0,
        engine.termKey('source-a', 'source'): 1.0,
        engine.termKey('اقتصاد', 'category'): -1.0,
      };
      final affinity = engine.affinityFor(article(), weights);
      expect(affinity, closeTo(2.0, 0.001));
    });

    test('يعيد قيمة 0 عند تعطيل التخصيص', () {
      final weights = <String, double>{
        engine.termKey('source-a', 'source'): 5.0,
      };
      expect(
        engine.affinityFor(
          article(),
          weights,
          personalizationEnabled: false,
        ),
        0.0,
      );
    });
  });

  group('keywordBoostFor', () {
    test('يعزّز عند وجود الكلمة في النص', () {
      final boost = engine.keywordBoostFor(
        article(),
        <String, double>{'نفط': 3.0},
      );
      expect(boost, 3.0);
    });

    test('لا تعزيز عند غياب الكلمة', () {
      final boost = engine.keywordBoostFor(
        article(),
        <String, double>{'رياضة': 3.0},
      );
      expect(boost, 0.0);
    });
  });
}
