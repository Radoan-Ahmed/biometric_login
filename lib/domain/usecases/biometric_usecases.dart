import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class CheckBiometricAvailability implements UseCase<bool, NoParams> {
  final AuthRepository repository;
  CheckBiometricAvailability(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return await repository.isBiometricAvailable();
  }
}

class CheckBiometricEnabled implements UseCase<bool, NoParams> {
  final AuthRepository repository;
  CheckBiometricEnabled(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return await repository.isBiometricEnabled();
  }
}

class EnableBiometric implements UseCase<bool, bool> {
  final AuthRepository repository;
  EnableBiometric(this.repository);

  @override
  Future<Either<Failure, bool>> call(bool enable) async {
    return await repository.enableBiometric(enable);
  }
}
