import 'package:get/get.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_avatar.dart';
import '../../domain/usecases/upload_avatar.dart';

class ProfileController extends GetxController {
  ProfileController(this._getAvatar, this._uploadAvatar);

  final GetAvatar _getAvatar;
  final UploadAvatar _uploadAvatar;

  final avatarUrl = RxnString();
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAvatar();
  }

  Future<void> loadAvatar() async {
    final result = await _getAvatar(const NoParams());
    result.fold((_) {}, (url) => avatarUrl.value = url);
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> changeAvatar(String path) async {
    if (isUploading.value) return null;
    isUploading.value = true;
    final result = await _uploadAvatar(path);
    isUploading.value = false;
    return result.fold((failure) => failure.message, (url) {
      avatarUrl.value = url;
      return null;
    });
  }
}
