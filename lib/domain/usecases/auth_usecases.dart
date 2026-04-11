import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/auth_entity.dart';
import '../repositories/auth_repository.dart';

// ── Register biometric (first time) ──────────────────
class RegisterBiometric implements UseCase<String, RegisterParams> {
  final AuthRepository repo;
  RegisterBiometric(this.repo);

  @override
  Future<Either<Failure, String>> call(RegisterParams p) =>
      repo.registerBiometric(phone: p.phone, email: p.email, name: p.name);
}

class RegisterParams {
  final String phone;
  final String? email;
  final String? name;
  RegisterParams({required this.phone, this.email, this.name});
}

// ── Get challenge nonce from server ──────────────────
class GetChallenge implements UseCase<String, String> {
  final AuthRepository repo;
  GetChallenge(this.repo);

  @override
  Future<Either<Failure, String>> call(String userId) =>
      repo.getChallenge(userId);
}

// ── Verify biometric signature → JWT ─────────────────
class VerifyBiometric implements UseCase<AuthTokenEntity, VerifyParams> {
  final AuthRepository repo;
  VerifyBiometric(this.repo);

  @override
  Future<Either<Failure, AuthTokenEntity>> call(VerifyParams p) =>
      repo.verifyBiometric(userId: p.userId, nonce: p.nonce);
}

class VerifyParams {
  final String userId;
  final String nonce;
  VerifyParams({required this.userId, required this.nonce});
}

// ── Check registration status ─────────────────────────
class CheckRegistration {
  final AuthRepository repo;
  CheckRegistration(this.repo);
  Future<bool> call() => repo.isRegistered();
}

// ── Get saved user ID ────────────────────────────────
class GetSavedUserId {
  final AuthRepository repo;
  GetSavedUserId(this.repo);
  Future<String?> call() => repo.getSavedUserId();
}

// ── Logout ────────────────────────────────────────────
class LogoutUseCase implements UseCase<bool, String> {
  final AuthRepository repo;
  LogoutUseCase(this.repo);

  @override
  Future<Either<Failure, bool>> call(String refreshToken) =>
      repo.logout(refreshToken);
}
