import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Badge status seragam untuk kamar, tagihan, dan keluhan.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  factory StatusBadge.room(String status) {
    switch (status) {
      case 'available':
        return const StatusBadge(label: 'Tersedia', color: AppColors.success);
      case 'occupied':
        return const StatusBadge(label: 'Terisi', color: AppColors.info);
      default:
        return const StatusBadge(label: 'Perbaikan', color: AppColors.neutral);
    }
  }

  factory StatusBadge.invoice(String status) {
    switch (status) {
      case 'paid':
        return const StatusBadge(label: 'Lunas', color: AppColors.success);
      case 'partial':
        return const StatusBadge(label: 'Sebagian', color: AppColors.warning);
      case 'overdue':
        return const StatusBadge(label: 'Telat', color: AppColors.danger);
      case 'void':
        return const StatusBadge(label: 'Batal', color: AppColors.neutral);
      default:
        return const StatusBadge(
            label: 'Belum bayar', color: AppColors.warning);
    }
  }

  factory StatusBadge.contract(String status) => status == 'active'
      ? const StatusBadge(label: 'Aktif', color: AppColors.success)
      : const StatusBadge(label: 'Selesai', color: AppColors.neutral);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
