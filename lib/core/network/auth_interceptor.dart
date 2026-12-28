import 'package:dio/dio.dart';

import '../../shared/services/token_storage.dart';

/// Menempelkan token, dan memperbarui token saat 401.
/// Queued: refresh tidak pernah berjalan dua kali bersamaan.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._storage, this._plainDio, this._onSessionExpired);

  final TokenStorage _storage;
  final Dio _plainDio; // tanpa interceptor, untuk refresh dan mengulang request
  final void Function() _onSessionExpired;

  static const _public = [
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
    '/auth/logout',
  ];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.accessToken;
    if (token != null && !_public.contains(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || _public.contains(request.path)) {
      return handler.next(err);
    }

    try {
      var access = await _storage.accessToken;
      // Kalau token sudah diganti request lain, langsung ulangi saja
      if (access == null ||
          request.headers['Authorization'] == 'Bearer $access') {
        access = await _refresh();
      }
      if (access == null) {
        await _expire();
        return handler.next(err);
      }
      request.headers['Authorization'] = 'Bearer $access';
      final data = request.data;
      if (data is FormData) request.data = data.clone();
      handler.resolve(await _plainDio.fetch(request));
    } on DioException catch (e) {
      // Hanya 401 yang berarti sesi habis; gangguan jaringan tidak logout
      if (e.response?.statusCode == 401) await _expire();
      handler.next(e);
    }
  }

  Future<String?> _refresh() async {
    final refresh = await _storage.refreshToken;
    if (refresh == null) return null;
    final res = await _plainDio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refresh_token': refresh},
    );
    final access = res.data!['access_token'] as String;
    await _storage.save(access, res.data!['refresh_token'] as String);
    return access;
  }

  Future<void> _expire() async {
    await _storage.clear();
    _onSessionExpired();
  }
}
