import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class UpdateProfile implements UseCase<User, UpdateProfileParams> {
  const UpdateProfile(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(UpdateProfileParams params) => _repository
      .updateProfile(displayName: params.displayName, email: params.email);
}

class UpdateProfileParams {
  const UpdateProfileParams({this.displayName, this.email});
  final String? displayName;
  final String? email;
}
