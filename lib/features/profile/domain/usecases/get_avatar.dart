import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

class GetAvatar implements UseCase<String?, NoParams> {
  const GetAvatar(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Either<Failure, String?>> call(NoParams params) =>
      _repository.getAvatar();
}
