import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/auth_entity.dart';
import '../repositories/auth_repository.dart';

class LoginWithPin implements UseCase<AuthEntity, LoginWithPinParams> {
  final AuthRepository repository;
  LoginWithPin(this.repository);

  @override
  Future<Either<Failure, AuthEntity>> call(LoginWithPinParams params) async {
    return await repository.loginWithPin(params.pin);
  }
}

class LoginWithPinParams {
  final String pin;
  LoginWithPinParams({required this.pin});
}
