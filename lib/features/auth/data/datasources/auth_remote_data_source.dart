import 'package:dio/dio.dart';

import '../models/user_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<void> register(String email, String password, String name) =>
      _dio.post(
        '/auth/register',
        data: {'email': email, 'password': password, 'display_name': name},
      );

  /// Login memakai form (OAuth2): field "username" diisi email.
  Future<({String access, String refresh})> login(
    String email,
    String password,
  ) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': email, 'password': password},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return (
      access: res.data!['access_token'] as String,
      refresh: res.data!['refresh_token'] as String,
    );
  }

  Future<UserModel> me() async {
    final res = await _dio.get<Map<String, dynamic>>('/auth/me');
    return UserModel.fromJson(res.data!);
  }

  Future<UserModel> updateMe({String? displayName, String? email}) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/auth/me',
      data: {'display_name': ?displayName, 'email': ?email},
    );
    return UserModel.fromJson(res.data!);
  }

  Future<void> logout(String refreshToken) =>
      _dio.post('/auth/logout', data: {'refresh_token': refreshToken});
}
