import 'package:flutter/material.dart';

/// ثلاث كثافات فقط، مشتقة من عرض النافذة لا من نوع الجهاز.
enum ScreenSize { compact, medium, expanded }

class Responsive {
  const Responsive._();

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return ScreenSize.compact;
    if (width < 1100) return ScreenSize.medium;
    return ScreenSize.expanded;
  }

  static int gridColumns(BuildContext context) {
    return switch (of(context)) {
      ScreenSize.compact => 1,
      ScreenSize.medium => 2,
      ScreenSize.expanded => 3,
    };
  }

  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return switch (of(context)) {
      ScreenSize.compact => width,
      ScreenSize.medium => width - 64,
      ScreenSize.expanded => 1180,
    };
  }
}

/// يوفّر أفقياً في الشاشات العريضة ويترك الهوامش مناسبة.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({super.key, required this.child, this.padding = 16});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final width = Responsive.contentWidth(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: padding,
            end: padding,
            top: padding,
            bottom: padding + 24,
          ),
          child: child,
        ),
      ),
    );
  }
}
