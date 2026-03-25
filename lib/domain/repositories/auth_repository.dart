import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/auth_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthEntity>> loginWithPin(String pin);
  Future<Either<Failure, AuthEntity>> loginWithBiometric();
  Future<Either<Failure, bool>> setupPin(String pin);
  Future<Either<Failure, bool>> isPinSet();
  Future<Either<Failure, bool>> isBiometricAvailable();
  Future<Either<Failure, bool>> isBiometricEnabled();
  Future<Either<Failure, bool>> enableBiometric(bool enable);
}
