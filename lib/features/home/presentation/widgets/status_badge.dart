import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Label status pengecekan.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.successBackground
            : AppColors.warningBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isDone ? 'Selesai Cek' : 'Perlu Verifikasi',
        style: TextStyle(
          fontSize: 10,
          color: isDone ? AppColors.successText : AppColors.warningText,
        ),
      ),
    );
  }
}
