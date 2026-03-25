import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class SetupPin implements UseCase<bool, SetupPinParams> {
  final AuthRepository repository;
  SetupPin(this.repository);

  @override
  Future<Either<Failure, bool>> call(SetupPinParams params) async {
    return await repository.setupPin(params.pin);
  }
}

class SetupPinParams {
  final String pin;
  SetupPinParams({required this.pin});
}

class CheckPinSet implements UseCase<bool, NoParams> {
  final AuthRepository repository;
  CheckPinSet(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return await repository.isPinSet();
  }
}
