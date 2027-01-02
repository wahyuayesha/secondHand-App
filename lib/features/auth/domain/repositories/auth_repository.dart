import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> register(
    String email,
    String password,
    String displayName,
  );
  Future<Either<Failure, User>> login(String email, String password);
  Future<Either<Failure, User?>> getSession();
  Future<Either<Failure, Unit>> logout();
  Future<Either<Failure, User>> updateProfile({
    String? displayName,
    String? email,
  });
}
