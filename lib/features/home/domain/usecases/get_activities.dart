import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/activity.dart';
import '../entities/activity_query.dart';
import '../repositories/activity_repository.dart';

class GetActivities implements UseCase<List<Activity>, ActivityQuery> {
  const GetActivities(this._repository);
  final ActivityRepository _repository;

  @override
  Future<Either<Failure, List<Activity>>> call(ActivityQuery params) =>
      _repository.getActivities(params);
}
