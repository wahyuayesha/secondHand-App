import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

class UploadAvatar implements UseCase<String, String> {
  const UploadAvatar(this._repository);
  final ProfileRepository _repository;

  /// [path] adalah lokasi file foto di perangkat.
  @override
  Future<Either<Failure, String>> call(String path) =>
      _repository.uploadAvatar(path);
}
