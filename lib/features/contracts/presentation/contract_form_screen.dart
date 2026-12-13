import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/form_page.dart';
import '../../rooms/data/room_repository.dart';
import '../../rooms/domain/room.dart';
import '../../tenants/data/tenant_repository.dart';
import '../data/contract_repository.dart';

class ContractFormScreen extends ConsumerStatefulWidget {
  const ContractFormScreen({super.key, this.roomId});

  /// Kamar yang sudah dipilih dari daftar kamar.
  final String? roomId;

  @override
  ConsumerState<ContractFormScreen> createState() => _State();
}

class _State extends ConsumerState<ContractFormScreen> {
  final _rent = TextEditingController();
  final _deposit = TextEditingController();
  late String? _roomId = widget.roomId;
  String? _tenantId;
  DateTime _start = DateUtils.dateOnly(DateTime.now());
  late DateTime _end = DateTime(_start.year + 1, _start.month, _start.day);
  bool _prefilled = false;

  @override
  void dispose() {
    _rent.dispose();
    _deposit.dispose();
    super.dispose();
  }

  void _fill(Room room) {
    _rent.text = room.priceMonthly.toStringAsFixed(0);
    _deposit.text = room.depositAmount.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(allRoomsProvider);
    final tenants = ref.watch(tenantsProvider);
    final free =
        (rooms.value ?? const []).where((r) => r.status == 'available').toList();
    final people = tenants.value ?? const [];

    // Tampilkan loading/error dulu sebelum form bisa diisi.
    if (!rooms.hasValue || !tenants.hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kontrak baru')),
        body: AsyncValueView(
          value: rooms.hasError ? rooms : tenants,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (!_prefilled) {
      _prefilled = true;
      final chosen = free.where((r) => r.id == _roomId).firstOrNull;
      chosen == null ? _roomId = null : _fill(chosen);
    }
    if (free.isEmpty || people.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kontrak baru')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              free.isEmpty
                  ? 'Tidak ada kamar kosong. Tambahkan kamar dulu.'
                  : 'Belum ada penyewa. Tambahkan lewat menu Penyewa.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return FormPage(
      title: 'Kontrak baru',
      onSubmit: () async {
        if (!_end.isAfter(_start)) {
          throw 'Tanggal selesai harus setelah tanggal mulai.';
        }
        await ref.read(contractRepositoryProvider).create({
          'room_id': _roomId,
          'tenant_id': _tenantId,
          'start_date': Fmt.sqlDate(_start),
          'end_date': Fmt.sqlDate(_end),
          'rent_price': num.parse(_rent.text),
          'deposit_amount': num.parse(_deposit.text),
        });
      },
      children: [
        DropdownButtonFormField<String>(
          initialValue: _roomId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Kamar'),
          items: [
            for (final r in free)
              DropdownMenuItem(
                  value: r.id,
                  child: Text('${r.propertyName} - ${r.name}',
                      overflow: TextOverflow.ellipsis)),
          ],
          validator: (v) => v == null ? 'Pilih kamar' : null,
          onChanged: (v) {
            _roomId = v;
            _fill(free.firstWhere((r) => r.id == v));
          },
        ),
        DropdownButtonFormField<String>(
          initialValue: _tenantId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Penyewa'),
          items: [
            for (final t in people)
              DropdownMenuItem(value: t.id, child: Text(t.fullName)),
          ],
          validator: (v) => v == null ? 'Pilih penyewa' : null,
          onChanged: (v) => _tenantId = v,
        ),
        DateField(
          label: 'Mulai',
          value: _start,
          onChanged: (v) => setState(() => _start = v),
        ),
        DateField(
          label: 'Selesai',
          value: _end,
          onChanged: (v) => setState(() => _end = v),
        ),
        MoneyField(controller: _rent, label: 'Sewa per bulan'),
        MoneyField(controller: _deposit, label: 'Deposit'),
      ],
    );
  }
}
