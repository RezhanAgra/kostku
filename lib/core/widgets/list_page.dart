import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import 'async_value_view.dart';

/// Halaman daftar standar: judul, tarik untuk refresh, dan tombol tambah.
class ListPage<T> extends ConsumerWidget {
  const ListPage({
    super.key,
    required this.title,
    required this.value,
    required this.itemBuilder,
    required this.emptyMessage,
    required this.emptyIcon,
    this.actionLabel,
    this.onAction,
    this.actions,
  });

  final String title;
  final AsyncValue<List<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final IconData emptyIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void reload() => ref.read(dataVersionProvider.notifier).bump();

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: onAction == null
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: Text(actionLabel ?? 'Tambah'),
            ),
      body: RefreshIndicator(
        onRefresh: () async => reload(),
        child: AsyncValueView<List<T>>(
          value: value,
          onRetry: reload,
          isEmpty: (d) => d.isEmpty,
          emptyMessage: emptyMessage,
          emptyIcon: emptyIcon,
          builder: (data) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => itemBuilder(context, data[i]),
          ),
        ),
      ),
    );
  }
}
