import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/form_page.dart';
import '../data/room_repository.dart';
import '../domain/room.dart';

class RoomFormScreen extends ConsumerStatefulWidget {
  const RoomFormScreen({super.key, required this.propertyId, this.room});
  final String propertyId;
  final Room? room;

  @override
  ConsumerState<RoomFormScreen> createState() => _State();
}

class _State extends ConsumerState<RoomFormScreen> {
  late final _name = TextEditingController(text: widget.room?.name);
  late final _floor =
      TextEditingController(text: widget.room?.floor?.toString());
  late final _price = TextEditingController(
      text: widget.room?.priceMonthly.toStringAsFixed(0));
  late final _deposit = TextEditingController(
      text: widget.room?.depositAmount.toStringAsFixed(0) ?? '0');
  late String _status = widget.room?.status ?? 'available';

  @override
  void dispose() {
    for (final c in [_name, _floor, _price, _deposit]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(roomRepositoryProvider);
    final id = widget.room?.id;
    return FormPage(
      title: id == null ? 'Tambah kamar' : 'Ubah kamar',
      onSubmit: () => repo.save({
        'property_id': widget.propertyId,
        'name': _name.text.trim(),
        'floor': int.tryParse(_floor.text),
        'price_monthly': num.parse(_price.text),
        'deposit_amount': num.parse(_deposit.text),
        // Status "terisi" diatur oleh kontrak, bukan diisi manual.
        if (_status != 'occupied') 'status': _status,
      }, id: id),
      onDelete: id == null ? null : () => repo.delete(id),
      deleteMessage: 'Kamar yang sudah punya kontrak tidak bisa dihapus.',
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Nama/nomor kamar'),
          validator: requiredText,
        ),
        TextFormField(
          controller: _floor,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          decoration: const InputDecoration(labelText: 'Lantai (opsional)'),
        ),
        MoneyField(controller: _price, label: 'Harga per bulan'),
        MoneyField(controller: _deposit, label: 'Deposit'),
        if (_status != 'occupied')
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'available', child: Text('Tersedia')),
              DropdownMenuItem(value: 'maintenance', child: Text('Perbaikan')),
            ],
            onChanged: (v) => _status = v!,
          ),
      ],
    );
  }
}
