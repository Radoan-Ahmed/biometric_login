import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/auth_entity.dart';
import '../repositories/auth_repository.dart';

class LoginWithBiometric implements UseCase<AuthEntity, NoParams> {
  final AuthRepository repository;
  LoginWithBiometric(this.repository);

  @override
  Future<Either<Failure, AuthEntity>> call(NoParams params) async {
    return await repository.loginWithBiometric();
  }
}
