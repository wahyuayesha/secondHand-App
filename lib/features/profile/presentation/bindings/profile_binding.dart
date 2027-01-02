import 'package:get/get.dart';

import '../../data/datasources/profile_remote_data_source.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/usecases/get_avatar.dart';
import '../../domain/usecases/upload_avatar.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    final repository = ProfileRepositoryImpl(
      ProfileRemoteDataSource(Get.find()),
    );
    // Tidak permanent: dibuang saat keluar, jadi foto akun lain tidak terbawa
    Get.put(ProfileController(GetAvatar(repository), UploadAvatar(repository)));
  }
}
