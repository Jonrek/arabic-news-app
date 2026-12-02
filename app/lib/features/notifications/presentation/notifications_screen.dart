import 'package:arabic_news/core/utils/date_formatter.dart';
import 'package:arabic_news/features/notifications/application/notifications_controller.dart';
import 'package:arabic_news/shared/models/app_notification.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// مركز الإشعارات: كل ما وصل التطبيق، مقروء/غير مقروء، محفوظ محلياً.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final items = state.value ?? const <AppNotification>[];
    final unread = items.where((item) => !item.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(unread > 0 ? 'الإشعارات ($unread)' : 'الإشعارات'),
        actions: <Widget>[
          if (unread > 0)
            IconButton(
              tooltip: 'تعليم الكل كمقروء',
              icon: const Icon(Icons.done_all),
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
            ),
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'مسح كل الإشعارات',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmClear(context, ref),
            ),
        ],
      ),
      body: state.isLoading && items.isEmpty
          ? const LoadingState()
          : items.isEmpty
              ? const EmptyState(
                  title: 'لا توجد إشعارات',
                  message:
                      'ستظهر هنا إشعارات الأخبار العاجلة والتحديثات المهمة.',
                  icon: Icons.notifications_none,
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _NotificationTile(
                      item: item,
                      onTap: () => _open(context, ref, item),
                    );
                  },
                ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification item,
  ) async {
    if (!item.isRead) {
      await ref.read(notificationsProvider.notifier).markRead(item.id);
    }
    if (!context.mounted) return;
    final articleId = item.articleId;
    if (articleId != null && articleId.isNotEmpty) {
      await context.push('/article/$articleId');
      return;
    }
    final link = item.link;
    if (link != null && link.isNotEmpty) {
      final uri = Uri.tryParse(link);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح كل الإشعارات'),
        content: const Text(
          'سيُحذف سجل الإشعارات المحلي فقط، ولن تتأثر المحفوظات ولا الاهتمامات.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notificationsProvider.notifier).clearAll();
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBreaking = item.kind == 'breaking';
    return ListTile(
      onTap: onTap,
      tileColor: item.isRead
          ? null
          : theme.colorScheme.primary.withValues(alpha: 0.06),
      leading: CircleAvatar(
        backgroundColor: isBreaking
            ? theme.colorScheme.errorContainer
            : theme.colorScheme.secondaryContainer,
        child: Icon(
          isBreaking ? Icons.bolt : Icons.notifications_outlined,
          size: 20,
          color: isBreaking
              ? theme.colorScheme.onErrorContainer
              : theme.colorScheme.onSecondaryContainer,
        ),
      ),
      title: Text(
        item.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: item.isRead ? FontWeight.w400 : FontWeight.w700,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (item.body.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              item.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              if (item.category != null) ...<Widget>[
                Text(
                  item.category!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                formatRelativeArabic(item.createdAt),
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
      isThreeLine: item.body.isNotEmpty,
      trailing: item.isRead
          ? null
          : Icon(Icons.circle, size: 10, color: theme.colorScheme.primary),
    );
  }
}
