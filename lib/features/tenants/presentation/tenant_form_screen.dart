import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/form_page.dart';
import '../data/tenant_repository.dart';
import '../domain/tenant.dart';

class TenantFormScreen extends ConsumerStatefulWidget {
  const TenantFormScreen({super.key, this.tenant});
  final Tenant? tenant;

  @override
  ConsumerState<TenantFormScreen> createState() => _State();
}

class _State extends ConsumerState<TenantFormScreen> {
  late final _name = TextEditingController(text: widget.tenant?.fullName);
  late final _phone = TextEditingController(text: widget.tenant?.phone);
  late final _notes = TextEditingController(text: widget.tenant?.notes);

  @override
  void dispose() {
    for (final c in [_name, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(tenantRepositoryProvider);
    final id = widget.tenant?.id;
    return FormPage(
      title: id == null ? 'Tambah penyewa' : 'Ubah penyewa',
      onSubmit: () => repo.save({
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'notes': _notes.text.trim(),
      }, id: id),
      onDelete: id == null ? null : () => repo.delete(id),
      deleteMessage: 'Penyewa yang sudah punya kontrak tidak bisa dihapus.',
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama lengkap'),
          validator: requiredText,
        ),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          maxLength: 20,
          decoration: const InputDecoration(labelText: 'Nomor HP'),
          validator: (v) =>
              (v ?? '').trim().length < 5 ? 'Nomor HP tidak valid' : null,
        ),
        TextFormField(
          controller: _notes,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
        ),
      ],
    );
  }
}
