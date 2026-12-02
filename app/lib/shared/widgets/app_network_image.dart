import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// صورة من الشبكة مع سلوك متسق على كل المنصات.
///
/// على Web تعرض معظم مواقع الأخبار صورها دون رؤوس CORS، لذا نستخدم عنصر
/// HTML مباشرة بدل تنزيل الصورة عبر `fetch`. هذا يمنع أخطاء CORS في الـ Console
/// ويعرض الصورة فعلياً، مع بقاء التخزين المؤقت لطبقة المتصفح.
/// على باقي المنصات نستخدم `cached_network_image` كما هو معتمد.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.errorIcon,
  });

  final String url;
  final BoxFit fit;
  final int? cacheWidth;
  final IconData? errorIcon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: errorIcon == null ? null : Icon(errorIcon, size: 28),
    );

    if (kIsWeb) {
      return Image.network(
        url,
        fit: fit,
        // عنصر HTML لا يدعم إعادة التحجيم عبر cacheWidth.
        cacheWidth: null,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return placeholder;
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      memCacheWidth: cacheWidth,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => placeholder,
    );
  }
}
