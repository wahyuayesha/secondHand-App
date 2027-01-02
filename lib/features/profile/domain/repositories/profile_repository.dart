import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

abstract class ProfileRepository {
  Future<Either<Failure, String?>> getAvatar();
  Future<Either<Failure, String>> uploadAvatar(String path);
}
