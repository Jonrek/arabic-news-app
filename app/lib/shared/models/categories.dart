/// التصنيفات السبعة الثابتة.
///
/// المصدر الرسمي للقائمة هو `app_config.json`، وهذه هي القيمة الاحتياطية
/// المضمّنة عند فشل تحميل الإعدادات أو غياب الملف.
library;

const List<String> kDefaultCategories = <String>[
  'سياسة',
  'اقتصاد',
  'تقنية',
  'محليات',
  'رياضة',
  'صحة',
  'منوعات',
];

/// تصنيف احتياطي لأي قيمة غير معروفة قادمة من السحابة.
const String kFallbackCategory = 'منوعات';

/// يعيد التصنيف كما هو إن كان معروفاً، وإلا التصنيف الاحتياطي.
String normalizeCategory(Object? value) {
  if (value is String) {
    final trimmed = value.trim();
    if (kDefaultCategories.contains(trimmed)) return trimmed;
  }
  return kFallbackCategory;
}

/// تصنيف مقبول من ملف الإعدادات (يُتحقق قبل الاستخدام).
bool isValidCategory(Object? value) {
  return value is String && kDefaultCategories.contains(value.trim());
}
