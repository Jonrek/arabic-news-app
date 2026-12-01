/// منطقة الجهاز كما تُستنتج من خدمة الموقع.
///
/// تُحفظ الدولة/المدينة فقط محلياً؛ لا تُحفظ الإحداثيات ولا تُرسل للسحابة.
class DeviceRegion {
  const DeviceRegion({
    required this.countryCode,
    this.city,
  });

  final String countryCode;
  final String? city;

  bool get isValid => countryCode.trim().length == 2;
}
