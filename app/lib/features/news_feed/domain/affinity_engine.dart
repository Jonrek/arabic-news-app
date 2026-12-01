import 'dart:math' as math;

import 'package:arabic_news/core/utils/arabic_nlp_helper.dart';
import 'package:arabic_news/shared/models/article.dart' as model;

/// قيم الأوزان المعتمدة (مذكورة في AGENTS.md وقابلة للاختبار).
abstract final class AffinityWeights {
  static const double negativeBigram = -4.0;
  static const double negativeKeyword = -2.0;
  static const double negativeSource = -1.5;
  static const double negativeCategory = -1.0;

  static const double positiveBigram = 2.0;
  static const double positiveSource = 1.0;
}

/// أقصى تأثير مسموح للتخصيص على الدرجة النهائية.
const double kMaxAffinityImpact = 6.0;

/// أقصى تعزيز للكلمات المفتاحية محلياً (يمنع سيطرة كلمة واحدة).
const double kMaxKeywordBoost = 4.0;

/// نصف العمر الافتراضي للأوزان بالأيام.
const double kHalfLifeDays = 30.0;

/// خدمة حساب الأولوية — دوال نقية بالكامل، بلا اتصال بالشبكة ولا Drift،
/// وسهلة الاختبار.
class AffinityEngine {
  const AffinityEngine(this._nlp);

  final ArabicNlpHelper _nlp;

  /// الوزن الفعّال بعد التلاشي الأسّي (نصف العمر 30 يوماً).
  double effectiveWeight(
    double storedWeight,
    DateTime updatedAt, {
    DateTime? now,
  }) {
    final ageDays = (now ?? DateTime.now())
        .toUtc()
        .difference(updatedAt.toUtc())
        .inMinutes /
        (24 * 60);
    final safeAge = ageDays < 0 ? 0.0 : ageDays;
    return storedWeight * math.pow(0.5, safeAge / kHalfLifeDays).toDouble();
  }

  /// الدرجة النهائية = أهمية السحابة + تعزيز الكلمات + التقارب المحلي.
  double finalScore({
    required int cloudImportance,
    required double keywordBoost,
    required double affinity,
  }) {
    final safeBoost = keywordBoost.clamp(-kMaxKeywordBoost, kMaxKeywordBoost);
    final safeAffinity = affinity.clamp(-kMaxAffinityImpact, kMaxAffinityImpact);
    return (cloudImportance + safeBoost + safeAffinity).clamp(0.0, 20.0);
  }

  bool shouldExclude(
    double finalScore,
    double minimumScore, {
    bool personalizationEnabled = true,
  }) {
    if (!personalizationEnabled) return false;
    return finalScore < minimumScore;
  }

  /// تقارب الخبر من أوزان المستخدم.
  ///
  /// [weights] مفاتيحها `'term\u0000termType'`، وقيمها الأوزان **الفعلية**
  /// بعد التلاشي (يحسبها المتحكم قبل الاستدعاء).
  double affinityFor(
    model.Article article,
    Map<String, double> weights, {
    bool personalizationEnabled = true,
  }) {
    if (!personalizationEnabled) return 0;

    final terms = _nlp.extract(
      title: article.title,
      summary: article.summaryAr,
    );

    var total = 0.0;
    for (final term in terms.bigrams) {
      total += weights[_key(term, 'bigram')] ?? 0;
    }
    for (final term in terms.unigrams) {
      total += weights[_key(term, 'keyword')] ?? 0;
    }
    total += weights[_key(article.sourceId, 'source')] ?? 0;
    total += weights[_key(article.category, 'category')] ?? 0;

    // لا يسمح لوزن سلبي واحد بمحو كل الأخبار في التصنيف.
    return total.clamp(-kMaxAffinityImpact, kMaxAffinityImpact);
  }

  /// تعزيز الكلمات المفتاحية التي يضيفها المستخدم.
  ///
  /// [boosts] مفاتيحها المصطلح المطبّع، وقيمها `boost_score`.
  double keywordBoostFor(
    model.Article article,
    Map<String, double> boosts, {
    bool personalizationEnabled = true,
  }) {
    if (!personalizationEnabled || boosts.isEmpty) return 0;

    final normalized = _nlp.normalize('${article.title} ${article.summaryAr}');
    var total = 0.0;
    for (final entry in boosts.entries) {
      final term = _nlp.normalize(entry.key);
      if (term.isEmpty) continue;
      if (normalized.contains(term)) total += entry.value;
    }
    return total.clamp(-kMaxKeywordBoost, kMaxKeywordBoost);
  }

  /// مفتاح موحّد للتخزين في الخريطة.
  String termKey(String term, String termType) => _key(term, termType);

  String _key(String term, String termType) => '$term\u0000$termType';
}

/// نسخة مشتركة.
const AffinityEngine kAffinityEngine = AffinityEngine(kArabicNlp);
