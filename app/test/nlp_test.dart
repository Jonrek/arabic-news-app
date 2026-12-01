import 'package:arabic_news/core/utils/arabic_nlp_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const nlp = ArabicNlpHelper();

  group('ArabicNlpHelper.normalize', () {
    test('يوحّد صور الألف والتاء المربوطة والألف المقصورة', () {
      expect(nlp.normalize('أإآٱ'), 'اااا');
      expect(nlp.normalize('وزارة'), 'وزاره');
      expect(nlp.normalize('مستشفى'), 'مستشفي');
    });

    test('يزيل التشكيل والرموز غير المرئية', () {
      expect(nlp.normalize('الْخَبَرُ'), 'الخبر');
      expect(nlp.normalize('اختبار\u200Bكلمة'), 'اختبار كلمه');
    });

    test('يزيل علامات الترقيم ويوحّد المسافات', () {
      expect(nlp.normalize('  خبر،   عن   الاقتصاد!  '), 'خبر عن الاقتصاد');
    });
  });

  group('normalizeForSearch', () {
    test('يُبقي التاء المربوطة والألف المقصورة', () {
      expect(nlp.normalizeForSearch('وزارة'), 'وزارة');
      expect(nlp.normalizeForSearch('مستشفى'), 'مستشفى');
      expect(nlp.normalizeForSearch('الْخَبَرُ'), 'الخبر');
    });
  });

  group('unigrams', () {
    test('يستبعد كلمات التوقف والكلمات القصيرة', () {
      final words = nlp.unigrams('في هذا الخبر عن الاقتصاد');
      expect(words, isNot(contains('في')));
      expect(words, isNot(contains('هذا')));
      expect(words, contains('الخبر'));
      expect(words, contains('الاقتصاد'));
    });

    test('لا تكرار في الناتج', () {
      final words = nlp.unigrams('اقتصاد اقتصاد سياسة');
      expect(words.where((w) => w == 'اقتصاد').length, 1);
    });
  });

  group('bigrams', () {
    test('يستخرج تركيبات الكلمات المتجاورة الصالحة', () {
      final phrases = nlp.bigrams('ارتفاع أسعار النفط');
      expect(phrases, contains('ارتفاع اسعار'));
      expect(phrases, contains('اسعار النفط'));
    });
  });

  group('extract', () {
    test('يستخرج من العنوان والملخص ويحدّ العدد', () {
      final terms = nlp.extract(
        title: 'ارتفاع أسعار النفط في الأسواق',
        summary: 'سجلت أسعار النفط ارتفاعا جديدا',
      );
      expect(terms.bigrams, isNotEmpty);
      expect(terms.unigrams, isNotEmpty);
      expect(terms.bigrams.length, lessThanOrEqualTo(nlp.maxBigrams));
      expect(terms.unigrams.length, lessThanOrEqualTo(nlp.maxUnigrams));
      expect(terms.all, contains(terms.bigrams.first));
    });
  });

  group('containsArabic', () {
    test('يميّز العربي من غيره', () {
      expect(nlp.containsArabic('خبر عربي'), isTrue);
      expect(nlp.containsArabic('English only'), isFalse);
    });
  });
}
