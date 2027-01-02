import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../shared/services/token_storage.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put(
      const TokenStorage(FlutterSecureStorage()),
      permanent: true,
    );
    Get.put<Dio>(
      createDio(storage, () => Get.find<AuthController>().sessionExpired()),
      permanent: true,
    );
    AuthBinding().dependencies();
  }
}
