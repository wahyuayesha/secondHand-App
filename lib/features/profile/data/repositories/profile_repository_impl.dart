import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Either<Failure, String?>> getAvatar() => _guard(_remote.getAvatar);

  @override
  Future<Either<Failure, String>> uploadAvatar(String path) =>
      _guard(() => _remote.uploadAvatar(path));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      final response = e.response;
      if (response == null) return const Left(NetworkFailure());
      final data = response.data;
      final detail = data is Map ? data['detail'] : null;
      return Left(
        ServerFailure(detail is String ? detail : 'Gagal memproses foto'),
      );
    } catch (_) {
      return const Left(ServerFailure('Gagal memproses foto'));
    }
  }
}
