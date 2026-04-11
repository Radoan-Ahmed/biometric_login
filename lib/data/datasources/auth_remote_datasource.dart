import 'package:biometric_signature/android_config.dart';
import 'package:biometric_signature/biometric_signature.dart';
import 'package:biometric_signature/ios_config.dart';
import 'package:dio/dio.dart';
import '../../core/error/failures.dart';

abstract class AuthRemoteDataSource {
  /// Generates RSA keypair in device TEE, returns publicKey.
  Future<String> createBiometricKeys();

  /// Sends publicKey to backend. Returns userId.
  Future<String> registerOnServer({
    required String publicKey,
    required String phone,
    String? email,
    String? name,
  });

  /// Gets a one-time nonce from server.
  Future<String> getChallenge(String userId);

  /// Signs the nonce with device private key (triggers fingerprint prompt).
  /// Returns base64 signature.
  Future<String> signChallenge(String nonce);

  /// Sends signature to backend, returns {accessToken, refreshToken, user}.
  Future<Map<String, dynamic>> verifySignature({
    required String userId,
    required String nonce,
    required String signature,
  });

  Future<String> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;
  final BiometricSignature _biometric;

  AuthRemoteDataSourceImpl({required this.dio})
    : _biometric = BiometricSignature();

  // ── biometric_signature: Create RSA keypair ──────────────────────────────
  @override
  Future<String> createBiometricKeys() async {
    try {
      // createKeys() triggers fingerprint prompt to protect the private key.
      // Returns the public key in PEM or base64 format.
      final publicKey = await _biometric.createKeys(
        androidConfig: AndroidConfig(useDeviceCredentials: false),
        iosConfig: IosConfig(useDeviceCredentials: false),
      );

      if (publicKey == null || publicKey.isEmpty) {
        throw const BiometricFailure(
          message: 'Failed to generate biometric keys',
        );
      }
      return publicKey;
    } on BiometricFailure {
      rethrow;
    } catch (e) {
      throw BiometricFailure(message: 'Key creation failed: $e');
    }
  }

  // ── biometric_signature: Sign a payload ─────────────────────────────────
  @override
  Future<String> signChallenge(String nonce) async {
    try {
      final signature = await _biometric.createSignature();

      if (signature == null || signature.isEmpty) {
        throw const BiometricFailure(
          message: 'Fingerprint authentication cancelled or failed',
        );
      }
      return signature;
    } on BiometricFailure {
      rethrow;
    } catch (e) {
      throw BiometricFailure(message: 'Signature failed: $e');
    }
  }

  // ── API: POST /auth/register ─────────────────────────────────────────────
  @override
  Future<String> registerOnServer({
    required String publicKey,
    required String phone,
    String? email,
    String? name,
  }) async {
    try {
      final response = await dio.post(
        '/auth/register',
        data: {
          'phone': phone,
          if (email != null) 'email': email,
          if (name != null) 'name': name,
          'publicKey': publicKey,
          'keyAlgorithm': 'RSA',
        },
      );
      return response.data['userId'] as String;
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Registration failed';
      throw NetworkFailure(message: msg, statusCode: e.response?.statusCode);
    }
  }

  // ── API: GET /auth/challenge ──────────────────────────────────────────────
  @override
  Future<String> getChallenge(String userId) async {
    try {
      final response = await dio.get(
        '/auth/challenge',
        queryParameters: {'userId': userId},
      );
      return response.data['nonce'] as String;
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Challenge request failed';
      throw NetworkFailure(message: msg, statusCode: e.response?.statusCode);
    }
  }

  // ── API: POST /auth/verify ───────────────────────────────────────────────
  @override
  Future<Map<String, dynamic>> verifySignature({
    required String userId,
    required String nonce,
    required String signature,
  }) async {
    try {
      final response = await dio.post(
        '/auth/verify',
        data: {'userId': userId, 'nonce': nonce, 'signature': signature},
      );
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Authentication failed';
      throw NetworkFailure(message: msg, statusCode: e.response?.statusCode);
    }
  }

  // ── API: POST /auth/refresh ──────────────────────────────────────────────
  @override
  Future<String> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      return response.data['accessToken'] as String;
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Token refresh failed';
      throw NetworkFailure(message: msg, statusCode: e.response?.statusCode);
    }
  }

  // ── API: POST /auth/logout ───────────────────────────────────────────────
  @override
  Future<void> logout(String refreshToken) async {
    try {
      await dio.post('/auth/logout', data: {'refreshToken': refreshToken});
    } catch (_) {
      // Best effort — clear local tokens regardless
    }
  }
}
