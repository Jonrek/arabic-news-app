/// مساعد NLP عربي خفيف، يعمل محلياً بالكامل.
///
/// السياسة موثّقة ومقصودة:
/// - التطبيع يُستخدم **لتعدين مصطلحات الاهتمام فقط**، ولا يُعدّل النص المعروض.
/// - توحيد الألف: أ، إ، آ، ٱ ← ا.
/// - الألف المقصورة ى ← ي (لا نفرّق بينها وبين الياء في المطابقة).
/// - التاء المربوطة ة ← ه (لتطابق «وزارة» مع «وزاره» في المصطلح).
/// - لا Stemming عدواني: لا نحذف سوابق أو لواحق، ولا ندمج كلمات متشابهة نصياً.
/// - المصطلح يُستخرج من العنوان والملخص فقط، لا من نص المقال الطويل.
library;

/// كلمات التوقف العربية. موسّعة وقابلة للاختبار.
const Set<String> kArabicStopWords = <String>{
  // حروف جر وظروف
  'في', 'من', 'على', 'إلى', 'الي', 'عن', 'مع', 'ب', 'ك', 'ل', 'و', 'ف',
  'أو', 'إلا', 'أن', 'إن', 'كان', 'كانت', 'كانوا', 'يكون', 'تكون',
  'قد', 'هل', 'لا', 'لم', 'لن', 'ما', 'ماذا', 'متى', 'كيف', 'لماذا',
  'كل', 'بعض', 'غير', 'مثل', 'هذا', 'هذه', 'ذلك', 'تلك', 'هؤلاء', 'أولئك',
  'التي', 'الذي', 'الذين', 'اللواتي', 'ثم', 'أي', 'اي', 'نحو', 'حوالي',
  // ضمائر
  'هو', 'هي', 'هم', 'هن', 'أنت', 'انا', 'أنا', 'نحن', 'له', 'لها',
  'لهم', 'لهن', 'به', 'بها', 'كما', 'ي', 'ت', 'ن', 'ا',
  // أفعال شائعة غير حاملة للمعنى
  'قال', 'قالت', 'قالوا', 'يقول', 'تقول', 'ذكر', 'ذكرت', 'أضاف', 'اضاف',
  'أوضح', 'اوضح', 'أعلن', 'اعلن', 'أعلنت', 'اعلنت', 'تبين', 'صرح', 'صرحت',
  'وصل', 'جاء', 'جاءت', 'أتى', 'اتى', 'وجد', 'وجدت', 'صار', 'أصبح', 'اصبح',
  // ظروف زمنية ومكانية عامة
  'اليوم', 'أمس', 'امس', 'غدا', 'الآن', 'الان', 'قبل', 'بعد', 'خلال',
  'عند', 'هنا', 'هناك', 'حيث', 'أمام', 'امام', 'خلف', 'بين', 'داخل', 'خارج',
  // كلمات صحفية عامة
  'خبر', 'أخبار', 'اخبار', 'تقرير', 'بيان', 'مؤتمر', 'اجتماع', 'لقاء',
  'حسب', 'طبقا', 'وفقا', 'بحسب', 'نقلا', 'المصادر', 'مصدر', 'sources',
};

/// نتيجة استخراج المصطلحات من خبر واحد.
class ExtractedTerms {
  const ExtractedTerms({
    required this.unigrams,
    required this.bigrams,
    required this.all,
  });

  final List<String> unigrams;
  final List<String> bigrams;

  /// كل المصطلحات بلا تكرار، بترتيب الظهور.
  final List<String> all;
}

/// تطبيق سياسة التطبيع الموثّقة أعلاه.
class ArabicNlpHelper {
  const ArabicNlpHelper({this.maxUnigrams = 14, this.maxBigrams = 10});

  final int maxUnigrams;
  final int maxBigrams;

  /// regex التشكيل العربي + التطويل.
  static final RegExp _diacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );

  /// أحرف غير مرئية تظهر في النصوص المنسوخة.
  static final RegExp _zeroWidth = RegExp(r'[\u200B-\u200F\u202A-\u202E\uFEFF]');

  /// كل ما ليس حرفاً أو رقماً أو مسافة (يُستبدل بمسافة).
  static final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}\s]+', unicode: true);

  /// المسافات المتكررة.
  static final RegExp _spaces = RegExp(r'\s+');

  /// كل صور الألف.
  static final RegExp _alefVariants = RegExp('[أإآٱ]');

  /// يطبّق التطبيع الكامل لتعدين المصطلحات.
  String normalize(String text) {
    var result = text.toLowerCase();
    result = result.replaceAll(_zeroWidth, ' ');
    result = result.replaceAll(_diacritics, '');
    result = result.replaceAll(_alefVariants, 'ا');
    result = result.replaceAll('ى', 'ي');
    result = result.replaceAll('ة', 'ه');
    result = result.replaceAll('ؤ', 'و');
    result = result.replaceAll('ئ', 'ي');
    result = result.replaceAll(_nonWord, ' ');
    return result.replaceAll(_spaces, ' ').trim();
  }

  /// نسخة أخف للبحث: توحيد الألف والتشكيل فقط، مع الإبقاء على ة وى.
  String normalizeForSearch(String text) {
    var result = text.toLowerCase();
    result = result.replaceAll(_zeroWidth, ' ');
    result = result.replaceAll(_diacritics, '');
    result = result.replaceAll(_alefVariants, 'ا');
    result = result.replaceAll(_nonWord, ' ');
    return result.replaceAll(_spaces, ' ').trim();
  }

  /// كلمات مفردة صالحة (بلا كلمات توقف، وبطول لا يقل عن [minLength]).
  List<String> unigrams(String text, {int minLength = 3}) {
    final seen = <String>{};
    final result = <String>[];
    for (final token in normalize(text).split(' ')) {
      if (token.length < minLength) continue;
      if (kArabicStopWords.contains(token)) continue;
      if (seen.add(token)) result.add(token);
    }
    return result;
  }

  /// Bigram من الكلمات المتجاورة الصالحة.
  List<String> bigrams(String text) {
    final tokens = normalize(text)
        .split(' ')
        .where((token) => token.length >= 2 && !kArabicStopWords.contains(token))
        .toList(growable: false);

    final seen = <String>{};
    final result = <String>[];
    for (var i = 0; i < tokens.length - 1; i++) {
      final phrase = '${tokens[i]} ${tokens[i + 1]}';
      if (seen.add(phrase)) result.add(phrase);
    }
    return result;
  }

  /// يستخرج المصطلحات من العنوان والملخص، ويمنع التكرار داخل الخبر.
  ExtractedTerms extract({required String title, required String summary}) {
    final source = '$title $summary';

    final allUnigrams = <String>[];
    final seenUnigrams = <String>{};
    for (final token in unigrams(source)) {
      if (seenUnigrams.add(token)) allUnigrams.add(token);
    }

    final allBigrams = <String>[];
    final seenBigrams = <String>{};
    for (final phrase in bigrams(source)) {
      if (seenBigrams.add(phrase)) allBigrams.add(phrase);
    }

    final cappedUnigrams = allUnigrams.take(maxUnigrams).toList(growable: false);
    final cappedBigrams = allBigrams.take(maxBigrams).toList(growable: false);

    final all = <String>[];
    final seenAll = <String>{};
    for (final term in [...cappedBigrams, ...cappedUnigrams]) {
      if (seenAll.add(term)) all.add(term);
    }

    return ExtractedTerms(
      unigrams: cappedUnigrams,
      bigrams: cappedBigrams,
      all: List<String>.unmodifiable(all),
    );
  }

  /// هل النص يحتوي حرفاً عربياً؟
  bool containsArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }
}

/// نسخة مشتركة افتراضية.
const ArabicNlpHelper kArabicNlp = ArabicNlpHelper();
