import 'package:dio/dio.dart';

import '../../shared/services/token_storage.dart';
import '../constants/api_constants.dart';
import 'auth_interceptor.dart';

Dio createDio(TokenStorage storage, void Function() onSessionExpired) {
  final options = BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  );
  return Dio(
    options,
  )..interceptors.add(AuthInterceptor(storage, Dio(options), onSessionExpired));
}
