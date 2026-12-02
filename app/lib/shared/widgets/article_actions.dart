import 'package:arabic_news/features/news_feed/application/news_feed_controller.dart';
import 'package:arabic_news/shared/models/article.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// قائمة الإجراءات المشتركة بين البطاقة وصفحة التفاصيل والمحفوظات.
abstract final class ArticleActions {
  static Future<void> openExternal(Article article) async {
    final uri = Uri.tryParse(article.url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> share(Article article) {
    return Share.share('${article.title}\n${article.url}',
        subject: article.sourceName);
  }

  static void show(
    BuildContext context,
    WidgetRef ref,
    Article article, {
    bool isBookmarked = false,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: const Text('فتح في المتصفح'),
              onTap: () {
                Navigator.pop(sheetContext);
                openExternal(article);
              },
            ),
            ListTile(
              leading: Icon(
                isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
              ),
              title: Text(isBookmarked ? 'إزالة من المحفوظات' : 'حفظ الخبر'),
              onTap: () {
                Navigator.pop(sheetContext);
                ref
                    .read(newsFeedProvider.notifier)
                    .toggleBookmark(article.id, isBookmarked);
              },
            ),
                        ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('\u0645\u0634\u0627\u0631\u0643\u0629'),
              onTap: () {
                Navigator.pop(sheetContext);
                share(article);
              },
            ),
            ListTile(
              leading: const Icon(Icons.thumb_up_outlined),
              title: const Text('\u0623\u0639\u062c\u0628\u0646\u064a'),
              onTap: () async {
                Navigator.pop(sheetContext);
                await ref.read(newsFeedProvider.notifier).setReaction(article, 'like');
              },
            ),
            ListTile(
              leading: const Icon(Icons.thumb_down_outlined),
              title: const Text('\u0644\u0645 \u064a\u0639\u062c\u0628\u0646\u064a'),
              subtitle: const Text('\u064a\u0642\u0644\u0651\u0644 \u0645\u0648\u0627\u0636\u064a\u0639 \u0645\u0634\u0627\u0628\u0647\u0629 \u0628\u062f\u0648\u0646 \u0625\u062e\u0641\u0627\u0621 \u0627\u0644\u062e\u0628\u0631'),
              onTap: () async {
                Navigator.pop(sheetContext);
                await ref.read(newsFeedProvider.notifier).setReaction(article, 'dislike');
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: const Text('إخفاء هذا الخبر'),
              subtitle: const Text('لا يغيّر اهتماماتك'),
              onTap: () {
                Navigator.pop(sheetContext);
                ref.read(newsFeedProvider.notifier).hideArticle(article.id);
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: const Text('أُخفي الخبر.'),
                    action: SnackBarAction(
                      label: 'تراجع',
                      onPressed: () => ref
                          .read(newsFeedProvider.notifier)
                          .unhideArticle(article.id),
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: const Text('غير مهتم بالموضوع'),
              subtitle: const Text('يقلّل ظهور مواضيع مشابهة'),
              onTap: () async {
                Navigator.pop(sheetContext);
                final key = await ref
                    .read(newsFeedProvider.notifier)
                    .notInterested(article);
                if (!context.mounted || key == null) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('سيظهر خبر أقل من هذا الموضوع.'),
                    action: SnackBarAction(
                      label: 'تراجع',
                      onPressed: () =>
                          ref.read(newsFeedProvider.notifier).undo(key),
                    ),
                  ),
                );
              },
            ),
          ],
            ),
          ),
        ),
      );
  }
}
