import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/activity.dart';
import '../entities/activity_query.dart';

abstract class ActivityRepository {
  Future<Either<Failure, List<Activity>>> getActivities(ActivityQuery query);
}
