import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Membungkus AsyncValue dengan state loading, error (+ coba lagi), dan kosong.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.isEmpty,
    this.emptyMessage = 'Belum ada data',
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (onRetry != null)
                OutlinedButton(
                    onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ),
        ),
      ),
      data: (data) {
        if (isEmpty != null && isEmpty!(data)) {
          return Center(child: Text(emptyMessage));
        }
        return builder(data);
      },
    );
  }
}
