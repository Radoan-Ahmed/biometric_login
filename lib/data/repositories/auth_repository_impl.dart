import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, AuthEntity>> loginWithPin(String pin) async {
    try {
      final success = await localDataSource.loginWithPin(pin);
      if (success) {
        return Right(const AuthEntity(
          isAuthenticated: true,
          userId: 'user_01',
          method: AuthMethod.pin,
        ));
      } else {
        return const Left(PinFailure(message: 'Incorrect PIN. Please try again.'));
      }
    } on PinFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> loginWithBiometric() async {
    try {
      final success = await localDataSource.loginWithBiometric();
      if (success) {
        return Right(const AuthEntity(
          isAuthenticated: true,
          userId: 'user_01',
          method: AuthMethod.biometric,
        ));
      } else {
        return const Left(BiometricFailure(message: 'Biometric authentication failed.'));
      }
    } on BiometricFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> setupPin(String pin) async {
    try {
      await localDataSource.setupPin(pin);
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isPinSet() async {
    try {
      final result = await localDataSource.isPinSet();
      return Right(result);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBiometricAvailable() async {
    try {
      final result = await localDataSource.isBiometricAvailable();
      return Right(result);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBiometricEnabled() async {
    try {
      final result = await localDataSource.isBiometricEnabled();
      return Right(result);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> enableBiometric(bool enable) async {
    try {
      await localDataSource.enableBiometric(enable);
      return Right(enable);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }
}
