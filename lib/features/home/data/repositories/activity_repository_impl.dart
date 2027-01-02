import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_query.dart';
import '../../domain/repositories/activity_repository.dart';
import '../datasources/activity_remote_data_source.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  const ActivityRepositoryImpl(this._remote);
  final ActivityRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Activity>>> getActivities(
    ActivityQuery query,
  ) async {
    try {
      return Right(await _remote.getActivities(query));
    } on DioException catch (e) {
      return Left(
        e.response == null
            ? const NetworkFailure()
            : const ServerFailure('Gagal memuat aktivitas'),
      );
    } catch (_) {
      return const Left(ServerFailure('Gagal memuat aktivitas'));
    }
  }
}
