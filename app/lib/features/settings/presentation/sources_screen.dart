import 'package:arabic_news/core/database/app_database.dart' as database;
import 'package:arabic_news/features/sources/application/sources_controller.dart';
import 'package:arabic_news/shared/presentation/responsive.dart';
import 'package:arabic_news/shared/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// إدارة المصادر المحلية، كلمات الأولوية، والمواضيع المستبعدة.
class SourcesScreen extends ConsumerStatefulWidget {
  const SourcesScreen({super.key});

  @override
  ConsumerState<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends ConsumerState<SourcesScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _keywordController = TextEditingController();
  final TextEditingController _boostController = TextEditingController(
    text: '1.0',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _keywordController.dispose();
    _boostController.dispose();
    super.dispose();
  }

  Future<void> _addSource() async {
    final error = await ref.read(sourcesProvider.notifier).addCustomSource(
          name: _nameController.text,
          url: _urlController.text,
        );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    _nameController.clear();
    _urlController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('أُضيف المصدر بنجاح.')),
    );
  }

  Future<void> _addKeyword() async {
    final term = _keywordController.text.trim();
    if (term.isEmpty) return;
    final boost = double.tryParse(_boostController.text) ?? 1.0;
    await ref.read(sourcesProvider.notifier).addKeyword(term, boost);
    if (!mounted) return;
    _keywordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sourcesProvider);
    final value = state.value;

    return Scaffold(
      appBar: AppBar(title: const Text('المصادر والاهتمامات')),
      body: state.isLoading && value == null
          ? const LoadingState()
          : CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: ResponsiveContent(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SizedBox(height: 8),
                        _SectionCard(
                          title: 'المصادر العامة',
                          icon: Icons.rss_feed_outlined,
                          children: [
                            for (final source
                                in value?.sources ?? const <database.Source>[])
                              SwitchListTile(
                                title: Text(source.name),
                                subtitle: Text(source.type),
                                value: source.localEnabled,
                                onChanged: (enabled) => ref
                                    .read(sourcesProvider.notifier)
                                    .setSourceEnabled(source.sourceId, enabled),
                              ),
                            if ((value?.sources ?? const <database.Source>[])
                                .isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('لا توجد مصادر عامة محمّلة بعد.'),
                              ),
                          ],
                        ),
                        _SectionCard(
                          title: 'مصادر مخصّصة',
                          icon: Icons.add_link_outlined,
                          children: [
                            for (final source in value?.customSources ??
                                const <database.CustomSource>[])
                              ListTile(
                                title: Text(source.name),
                                subtitle: Text(
                                  source.url,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  tooltip: 'إزالة',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => ref
                                      .read(sourcesProvider.notifier)
                                      .removeCustomSource(source.sourceId),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Column(
                                children: <Widget>[
                                  TextField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'اسم المصدر',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _urlController,
                                    decoration: const InputDecoration(
                                      labelText: 'رابط خلاصة RSS',
                                      hintText: 'https://example.com/feed.xml',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FilledButton.icon(
                                      onPressed: _addSource,
                                      icon: const Icon(Icons.add),
                                      label: const Text('إضافة مصدر'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _SectionCard(
                          title: 'كلمات الأولوية',
                          icon: Icons.star_outline,
                          children: [
                            for (final keyword in value?.keywords ??
                                const <database.PriorityKeyword>[])
                              ListTile(
                                title: Text(keyword.term),
                                subtitle: Text('وزن: ${keyword.boostScore}'),
                                trailing: IconButton(
                                  tooltip: 'إزالة',
                                  icon: const Icon(Icons.close),
                                  onPressed: () => ref
                                      .read(sourcesProvider.notifier)
                                      .removeKeyword(keyword.id),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextField(
                                      controller: _keywordController,
                                      decoration: const InputDecoration(
                                        labelText: 'كلمة',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    width: 80,
                                    child: TextField(
                                      controller: _boostController,
                                      keyboardType: const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        labelText: 'الوزن',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'إضافة',
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: _addKeyword,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _SectionCard(
                          title: 'المواضيع المستبعدة',
                          icon: Icons.block_outlined,
                          children: [
                            for (final weight in value?.negativeTopics ??
                                const <database.UserInterestWeight>[])
                              ListTile(
                                title: Text(weight.term),
                                subtitle: Text(
                                  'الوزن الحالي: ${weight.weight.toStringAsFixed(1)}',
                                ),
                                trailing: TextButton(
                                  onPressed: () => ref
                                      .read(sourcesProvider.notifier)
                                      .resetTopic(weight.term, weight.termType),
                                  child: const Text('إعادة'),
                                ),
                              ),
                            if ((value?.negativeTopics ??
                                    const <database.UserInterestWeight>[])
                                .isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('لا توجد مواضيع مستبعدة.'),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: OutlinedButton.icon(
                                  onPressed: () => ref
                                      .read(sourcesProvider.notifier)
                                      .resetAllInterests(),
                                  icon: const Icon(Icons.restore_outlined),
                                  label: const Text('إعادة كل الأوزان'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Text(title, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
