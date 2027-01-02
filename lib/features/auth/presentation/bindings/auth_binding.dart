import 'package:get/get.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_session.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/update_profile.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    final AuthRepository repository = AuthRepositoryImpl(
      AuthRemoteDataSource(Get.find()),
      Get.find(),
    );
    // permanent: sesi login dipakai di seluruh aplikasi
    Get.put(
      AuthController(
        Login(repository),
        Register(repository),
        GetSession(repository),
        Logout(repository),
        UpdateProfile(repository),
      ),
      permanent: true,
    );
  }
}
