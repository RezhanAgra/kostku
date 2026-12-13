import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';
import 'actions.dart';

/// Kerangka semua form: validasi, tombol simpan dengan loading, dan hapus.
class FormPage extends ConsumerStatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    required this.onSubmit,
    this.submitLabel = 'Simpan',
    this.onDelete,
    this.deleteMessage = '',
  });

  final String title;
  final List<Widget> children;
  final Future<void> Function() onSubmit;
  final String submitLabel;
  final Future<void> Function()? onDelete;
  final String deleteMessage;

  @override
  ConsumerState<FormPage> createState() => _FormPageState();
}

class _FormPageState extends ConsumerState<FormPage> {
  final _key = GlobalKey<FormState>();

  Future<void> _run(Future<void> Function() action) async {
    try {
      final ok =
          await ref.read(formControllerProvider.notifier).submit(action);
      if (ok && mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(formControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.onDelete != null)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: busy
                  ? null
                  : () async {
                      final yes = await confirm(context,
                          title: 'Hapus?',
                          message: widget.deleteMessage,
                          yes: 'Hapus');
                      if (yes) await _run(widget.onDelete!);
                    },
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _key,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in widget.children) ...[
                  child,
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: busy
                      ? null
                      : () {
                          if (_key.currentState!.validate()) {
                            _run(widget.onSubmit);
                          }
                        },
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(widget.submitLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String? requiredText(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null;

/// Input angka rupiah tanpa desimal.
class MoneyField extends StatelessWidget {
  const MoneyField({super.key, required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        decoration: InputDecoration(labelText: label, prefixText: 'Rp '),
        validator: requiredText,
      );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) onChanged(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(
              labelText: label,
              suffixIcon: const Icon(Icons.calendar_today_outlined)),
          child: Text(Fmt.date(value)),
        ),
      );
}
