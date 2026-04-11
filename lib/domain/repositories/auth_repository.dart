import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/auth_entity.dart';

abstract class AuthRepository {
  /// First-time setup: generate RSA keypair in Secure Enclave/TEE,
  /// send public key to backend, store userId locally.
  Future<Either<Failure, String>> registerBiometric({
    required String phone,
    String? email,
    String? name,
  });

  /// Step 1 of login: request a nonce from server.
  Future<Either<Failure, String>> getChallenge(String userId);

  /// Step 2 of login: sign nonce with private key (triggers fingerprint prompt),
  /// send signature to server, receive JWT tokens.
  Future<Either<Failure, AuthTokenEntity>> verifyBiometric({
    required String userId,
    required String nonce,
  });

  /// Refresh access token using stored refresh token.
  Future<Either<Failure, String>> refreshToken(String refreshToken);

  /// Revoke refresh token on logout.
  Future<Either<Failure, bool>> logout(String refreshToken);

  /// Whether the user has completed first-time biometric registration.
  Future<bool> isRegistered();

  /// Stored userId from previous registration.
  Future<String?> getSavedUserId();
}
