import 'package:dio/dio.dart';

class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._dio);
  final Dio _dio;

  Future<String?> getAvatar() async {
    final res = await _dio.get<Map<String, dynamic>>('/files/avatar');
    return res.data!['url'] as String?;
  }

  Future<String> uploadAvatar(String path) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(path)});
    final res = await _dio.post<Map<String, dynamic>>(
      '/files/avatar',
      data: form,
      options: Options(sendTimeout: const Duration(seconds: 60)),
    );
    return res.data!['url'] as String;
  }
}
