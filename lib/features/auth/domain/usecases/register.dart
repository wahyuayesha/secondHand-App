import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class Register implements UseCase<User, RegisterParams> {
  const Register(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(RegisterParams params) =>
      _repository.register(
          params.email, params.password, params.displayName);
}

class RegisterParams {
  const RegisterParams(this.email, this.password, this.displayName);
  final String email;
  final String password;
  final String displayName;
}
