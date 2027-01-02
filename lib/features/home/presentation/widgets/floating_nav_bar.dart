import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Navbar mengambang dengan tombol kamera menonjol di tengah.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    this.index = 0,
    this.onHomeTap,
    this.onProfileTap,
    this.onCollectionTap,
  });

  final int index; // 0 = Beranda, 1 = Profil, 2 = Koleksi
  final VoidCallback? onHomeTap;
  final VoidCallback? onCollectionTap;

  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 60,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.tile),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, blurRadius: 16),
                ],
              ),
              child: Row(
                children: [
                  _item(
                    Icons.home_outlined,
                    'Beranda',
                    active: index == 0,
                    onTap: onHomeTap,
                  ),
                  _item(Icons.chat_bubble_outline, 'Obrolan AI'),
                  const SizedBox(width: 68),
                  _item(
                    Icons.folder_outlined,
                    'Koleksi',
                    active: index == 2,
                    onTap: onCollectionTap,
                  ),
                  _item(
                    Icons.person_outline,
                    'Profil',
                    active: index == 1,
                    onTap: onProfileTap,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.button,
            ),
            child: const Icon(
              Icons.camera_alt_outlined,
              color: AppColors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    IconData icon,
    String label, {
    bool active = false,
    VoidCallback? onTap,
  }) {
    final color = active ? AppColors.buttonEnd : AppColors.textPrimary;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(fontSize: 10, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
