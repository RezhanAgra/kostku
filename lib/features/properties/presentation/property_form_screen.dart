import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/form_page.dart';
import '../data/property_repository.dart';
import '../domain/property.dart';

class PropertyFormScreen extends ConsumerStatefulWidget {
  const PropertyFormScreen({super.key, this.property});
  final Property? property;

  @override
  ConsumerState<PropertyFormScreen> createState() => _State();
}

class _State extends ConsumerState<PropertyFormScreen> {
  late final _name = TextEditingController(text: widget.property?.name);
  late final _address = TextEditingController(text: widget.property?.address);
  late String _type = widget.property?.type ?? 'kost';
  late int _dueDay = widget.property?.dueDay ?? 1;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(propertyRepositoryProvider);
    final id = widget.property?.id;
    return FormPage(
      title: id == null ? 'Tambah properti' : 'Ubah properti',
      onSubmit: () => repo.save({
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'type': _type,
        'due_day': _dueDay,
      }, id: id),
      onDelete: id == null ? null : () => repo.delete(id),
      deleteMessage: 'Properti beserta semua kamarnya akan dihapus.',
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama properti'),
          validator: requiredText,
        ),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Jenis'),
          items: const [
            DropdownMenuItem(value: 'kost', child: Text('Kost')),
            DropdownMenuItem(value: 'kontrakan', child: Text('Kontrakan')),
          ],
          onChanged: (v) => _type = v!,
        ),
        TextFormField(
          controller: _address,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Alamat'),
          validator: requiredText,
        ),
        DropdownButtonFormField<int>(
          initialValue: _dueDay,
          decoration:
              const InputDecoration(labelText: 'Tanggal jatuh tempo tagihan'),
          items: [
            for (var d = 1; d <= 28; d++)
              DropdownMenuItem(value: d, child: Text('Tanggal $d')),
          ],
          onChanged: (v) => _dueDay = v!,
        ),
      ],
    );
  }
}
