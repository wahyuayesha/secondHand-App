import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../../../shared/services/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._storage);
  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;

  @override
  Future<Either<Failure, User>> register(
    String email,
    String password,
    String displayName,
  ) => _guard(() async {
    await _remote.register(email, password, displayName);
    return _signIn(email, password);
  });

  @override
  Future<Either<Failure, User>> login(String email, String password) =>
      _guard(() => _signIn(email, password));

  @override
  Future<Either<Failure, User?>> getSession() => _guard<User?>(() async {
    if (await _storage.refreshToken == null) return null;
    return _remote.me();
  });

  @override
  Future<Either<Failure, Unit>> logout() => _guard(() async {
    final refresh = await _storage.refreshToken;
    // Token di HP selalu dihapus, walaupun server tidak terjangkau
    await _storage.clear();
    if (refresh != null) await _remote.logout(refresh);
    return unit;
  });

  @override
  Future<Either<Failure, User>> updateProfile({
    String? displayName,
    String? email,
  }) => _guard(() => _remote.updateMe(displayName: displayName, email: email));

  Future<User> _signIn(String email, String password) async {
    final tokens = await _remote.login(email, password);
    await _storage.save(tokens.access, tokens.refresh);
    return _remote.me();
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      final response = e.response;
      if (response == null) return const Left(NetworkFailure());
      final data = response.data;
      final detail = data is Map ? data['detail'] : null;
      // detail berupa List pada error validasi (422)
      final message = detail is String ? detail : 'Data tidak valid';
      return Left(
        response.statusCode == 401
            ? UnauthorizedFailure(message)
            : ServerFailure(message),
      );
    } catch (_) {
      return const Left(ServerFailure('Terjadi kesalahan'));
    }
  }
}
