import 'package:arabic_news/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// رسالة حالة موجزة أعلى القائمة.
class StatusBanner extends StatefulWidget {
  const StatusBanner({
    super.key,
    required this.message,
    this.color,
    this.icon,
    this.onAction,
    this.actionLabel,
    this.autoHideAfter,
  });

  final String message;
  final Color? color;
  final IconData? icon;
  final VoidCallback? onAction;
  final String? actionLabel;
  final Duration? autoHideAfter;

  @override
  State<StatusBanner> createState() => _StatusBannerState();
}

class _StatusBannerState extends State<StatusBanner> {
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _scheduleAutoHide();
  }

  @override
  void didUpdateWidget(covariant StatusBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message || oldWidget.autoHideAfter != widget.autoHideAfter) {
      _visible = true;
      _scheduleAutoHide();
    }
  }

  void _scheduleAutoHide() {
    final d = widget.autoHideAfter;
    if (d == null) return;
    Future<void>.delayed(d, () {
      if (!mounted) return;
      setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible || widget.message.trim().isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final tint = widget.color ?? theme.colorScheme.outline;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: theme.brightness == Brightness.dark ? 0.18 : 0.09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            if (widget.icon != null) ...<Widget>[
              Icon(widget.icon, size: 18, color: tint),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(widget.message, style: theme.textTheme.bodySmall?.copyWith(color: tint))),
            if (widget.onAction != null && widget.actionLabel != null)
              TextButton(onPressed: widget.onAction, child: Text(widget.actionLabel!)),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.article_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 44, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null && actionLabel != null) ...<Widget>[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// مؤشر تحميل صغير داخل الشاشات.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message = 'جارٍ التحميل…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const CircularProgressIndicator(strokeWidth: 2),
                  const SizedBox(height: 14),
                  Text(message, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// شارة التصنيف بألوان ثابتة من نظام الألوان.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = AppColors.category(label, isDark: isDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected
            ? tint.withValues(alpha: 0.9)
            : AppColors.categoryTint(label, isDark: isDark),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: selected ? Colors.white : tint,
        ),
      ),
    );
  }
}

/// فاصل قسم صغير.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          if (action != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
