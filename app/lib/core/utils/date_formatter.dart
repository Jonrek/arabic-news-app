/// تنسيق التواريخ بالعربية دون الاعتماد على تحميل بيانات لغوية وقت التشغيل.
library;

const List<String> _arMonths = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// «قبل 5 دقائق» / «قبل ساعتين» / «قبل 3 أيام» / تاريخ كامل.
String formatRelativeArabic(DateTime value, {DateTime? now}) {
  final reference = (now ?? DateTime.now()).toUtc();
  final difference = reference.difference(value.toUtc());
  final seconds = difference.inSeconds;

  if (seconds < 0) return 'الآن';
  if (seconds < 60) return 'الآن';

  final minutes = difference.inMinutes;
  if (minutes < 60) {
    return 'قبل $minutes ${_plural(minutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  }

  final hours = difference.inHours;
  if (hours < 24) {
    return 'قبل $hours ${_plural(hours, 'ساعة', 'ساعتين', 'ساعات')}';
  }

  final days = difference.inDays;
  if (days < 7) {
    return 'قبل $days ${_plural(days, 'يوم', 'يومين', 'أيام')}';
  }

  return formatFullArabic(value);
}

/// «29 نوفمبر 2026».
String formatFullArabic(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_arMonths[local.month - 1]} ${local.year}';
}

/// «29 نوفمبر 2026، 11:23».
String formatDateTimeArabic(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${formatFullArabic(value)}، $hour:$minute';
}

/// ISO UTC كما وردت من السحابة (للعرض في شاشة التشخيص).
String formatUtcIso(DateTime value) {
  return value.toUtc().toIso8601String().replaceFirst(RegExp(r'\.\d+Z$'), 'Z');
}

/// «2026/12/11 14:05» بالتوقيت المحلي (لحالة المزامنة والتشخيص).
String formatSyncTime(DateTime value) {
  final local = value.toLocal();
  return '${local.year}/${local.month.toString().padLeft(2, '0')}/'
      '${local.day.toString().padLeft(2, '0')} '
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

String _plural(int count, String singular, String dual, String plural) {
  if (count == 1) return singular;
  if (count == 2) return dual;
  if (count >= 3 && count <= 10) return plural;
  return singular;
}
