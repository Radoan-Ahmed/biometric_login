import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/utils/secure_storage.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, String>> registerBiometric({
    required String phone,
    String? email,
    String? name,
  }) async {
    try {
      // Step 1: generate keypair in Secure Enclave (triggers fingerprint)
      final publicKey = await remoteDataSource.createBiometricKeys();

      // Step 2: send publicKey to backend → get userId
      final userId = await remoteDataSource.registerOnServer(
        publicKey: publicKey,
        phone: phone,
        email: email,
        name: name,
      );

      // Step 3: persist userId and registration flag locally
      await SecureStorage.saveUserId(userId);
      await SecureStorage.saveRegistrationStatus(true);
      await SecureStorage.saveUserInfo(phone: phone, email: email, name: name);

      return Right(userId);
    } on BiometricFailure catch (e) {
      return Left(e);
    } on NetworkFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> getChallenge(String userId) async {
    try {
      final nonce = await remoteDataSource.getChallenge(userId);
      return Right(nonce);
    } on NetworkFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(NetworkFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthTokenEntity>> verifyBiometric({
    required String userId,
    required String nonce,
  }) async {
    try {
      // Sign nonce with private key (triggers fingerprint prompt)
      final signature = await remoteDataSource.signChallenge(nonce);

      // Send signature to backend
      final data = await remoteDataSource.verifySignature(
        userId: userId,
        nonce: nonce,
        signature: signature,
      );

      final accessToken  = data['accessToken']  as String;
      final refreshToken = data['refreshToken'] as String;
      final expiresIn    = data['expiresIn']?.toString() ?? '15m';
      final userData     = data['user'] as Map<String, dynamic>;

      // Persist tokens securely
      await SecureStorage.saveAccessToken(accessToken);
      await SecureStorage.saveRefreshToken(refreshToken);

      final entity = AuthTokenEntity(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresIn: expiresIn,
        user: UserEntity(
          id: userData['id'] as String,
          phone: userData['phone'] as String?,
          email: userData['email'] as String?,
          name: userData['name'] as String?,
        ),
      );

      return Right(entity);
    } on BiometricFailure catch (e) {
      return Left(e);
    } on NetworkFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken(String refreshToken) async {
    try {
      final newToken = await remoteDataSource.refreshToken(refreshToken);
      await SecureStorage.saveAccessToken(newToken);
      return Right(newToken);
    } on NetworkFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(NetworkFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> logout(String refreshToken) async {
    try {
      await remoteDataSource.logout(refreshToken);
      await SecureStorage.clearAll();
      return const Right(true);
    } catch (e) {
      await SecureStorage.clearAll();
      return const Right(true); // always clear locally
    }
  }

  @override
  Future<bool> isRegistered() => SecureStorage.isRegistered();

  @override
  Future<String?> getSavedUserId() => SecureStorage.getUserId();
}
