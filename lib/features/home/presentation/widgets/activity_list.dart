import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/activity.dart';
import '../controllers/home_controller.dart';
import 'status_badge.dart';

/// Daftar kartu aktivitas yang bisa digeser, sesuai mode.
class ActivityList extends StatelessWidget {
  const ActivityList({super.key, required this.isSeller});

  final bool isSeller;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Obx(() {
      final items = controller.activities
          .where((a) => a.isSeller == isSeller)
          .take(10)
          .toList();
      final error = controller.errorMessage.value;

      if (controller.isLoading.value && items.isEmpty) {
        return _box(
          LoadingAnimationWidget.staggeredDotsWave(
            color: AppColors.primary,
            size: 32,
          ),
        );
      }
      if (error != null && items.isEmpty) {
        return _box(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error),
              TextButton(
                onPressed: controller.load,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      }
      if (items.isEmpty) return _box(const Text('Belum ada aktivitas'));

      return SingleChildScrollView(
        // key per mode: posisi geser kembali ke awal saat ganti mode
        key: ValueKey(isSeller),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 12, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final item in items) _card(item)],
        ),
      );
    });
  }

  Widget _box(Widget child) =>
      SizedBox(height: 160, child: Center(child: child));

  Widget _image(String? url) {
    const placeholder = ColoredBox(
      color: AppColors.tile,
      child: Center(child: Icon(Icons.image_outlined, color: AppColors.hint)),
    );
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  Widget _card(Activity item) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: AppColors.shadowSoft, blurRadius: 12),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 92,
              width: double.infinity,
              child: _image(item.imageUrl),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppColors.hint),
          ),
          const SizedBox(height: 10),
          StatusBadge(isDone: item.isDone),
        ],
      ),
    );
  }
}
