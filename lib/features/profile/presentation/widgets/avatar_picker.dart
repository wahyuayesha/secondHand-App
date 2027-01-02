import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../core/constants/app_colors.dart';
import '../controllers/profile_controller.dart';

/// Foto profil yang bisa diganti dari kamera atau galeri.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({super.key});

  ProfileController get _controller => Get.find<ProfileController>();

  Future<void> _pick(BuildContext context) async {
    if (_controller.isUploading.value) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      // Diperkecil dulu supaya upload cepat dan hemat kuota
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image == null) return;
      final error = await _controller.changeAvatar(image.path);
      if (error != null) Get.snackbar('Foto profil', error);
    } catch (_) {
      Get.snackbar('Foto profil', 'Tidak bisa membuka kamera atau galeri');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Stack(
        children: [
          Obx(() {
            final url = _controller.avatarUrl.value;
            final uploading = _controller.isUploading.value;
            return CircleAvatar(
              radius: 56,
              backgroundColor: AppColors.tile,
              foregroundImage: url == null ? null : NetworkImage(url),
              child: uploading
                  ? null
                  : const Icon(Icons.person, size: 56, color: AppColors.hint),
            );
          }),
          // Lapisan loading di atas foto
          Positioned.fill(
            child: Obx(
              () => _controller.isUploading.value
                  ? DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.overlay,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: LoadingAnimationWidget.threeArchedCircle(
                          color: AppColors.white,
                          size: 32,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const Positioned(
            right: 4,
            bottom: 4,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.black,
              child: Icon(Icons.edit, size: 15, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}
