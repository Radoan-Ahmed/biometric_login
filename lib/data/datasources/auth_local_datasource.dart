import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/error/failures.dart';
import '../../core/utils/pin_hasher.dart';

abstract class AuthLocalDataSource {
  Future<bool> loginWithPin(String pin);
  Future<bool> loginWithBiometric();
  Future<void> setupPin(String pin);
  Future<bool> isPinSet();
  Future<bool> isBiometricAvailable();
  Future<bool> isBiometricEnabled();
  Future<void> enableBiometric(bool enable);
}

const String _kHashedPin = 'hashed_pin';
const String _kBiometricEnabled = 'biometric_enabled';

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  final LocalAuthentication localAuth;

  AuthLocalDataSourceImpl({
    required this.sharedPreferences,
    required this.localAuth,
  });

  @override
  Future<bool> loginWithPin(String pin) async {
    final hashedPin = sharedPreferences.getString(_kHashedPin);
    if (hashedPin == null) throw const PinFailure(message: 'PIN not set');
    return PinHasher.verify(pin, hashedPin);
  }

  @override
  Future<bool> loginWithBiometric() async {
    try {
      // Check if the device supports biometric at all
      final isSupported = await localAuth.isDeviceSupported();
      if (!isSupported) {
        throw const BiometricFailure(
          message: 'This device does not support biometric authentication.',
        );
      }

      // Check if any biometric is enrolled (fingerprint/face set up by user)
      final canCheck = await localAuth.canCheckBiometrics;
      if (!canCheck) {
        throw const BiometricFailure(
          message:
              'No fingerprint or face ID is enrolled on this device.\n'
              'Please go to Settings → Security → Fingerprint to set one up.',
        );
      }

      // List enrolled biometrics for a better UX (optional, but good to have)
      final availableBiometrics = await localAuth.getAvailableBiometrics();
      final hasFingerprint = availableBiometrics.contains(BiometricType.fingerprint) ||
          availableBiometrics.contains(BiometricType.strong) ||
          availableBiometrics.contains(BiometricType.weak);

      if (!hasFingerprint && availableBiometrics.isEmpty) {
        throw const BiometricFailure(
          message: 'No biometric methods are enrolled. Please set up your fingerprint in device Settings.',
        );
      }

      // Trigger the native biometric prompt (uses the phone's own fingerprint/face system)
      final authenticated = await localAuth.authenticate(
        localizedReason: 'Scan your fingerprint to sign in to bKash',
        options: const AuthenticationOptions(
          // biometricOnly: true  → only fingerprint/face, no device PIN fallback
          // Set to false if you want to allow device PIN as fallback too
          biometricOnly: true,
          stickyAuth: true,      // keeps prompt open if user leaves app briefly
          useErrorDialogs: true, // show system error dialogs automatically
        ),
      );

      return authenticated;
    } on PlatformException catch (e) {
      // Handle all known local_auth error codes clearly
      switch (e.code) {
        case auth_error.notAvailable:
          throw const BiometricFailure(
            message: 'Biometric authentication is not available on this device.',
          );
        case auth_error.notEnrolled:
          throw const BiometricFailure(
            message:
                'No fingerprint enrolled. Go to Settings → Security → Fingerprint to add one.',
          );
        case auth_error.lockedOut:
          throw const BiometricFailure(
            message: 'Too many failed attempts. Biometric is temporarily locked. Try again later.',
          );
        case auth_error.permanentlyLockedOut:
          throw const BiometricFailure(
            message: 'Biometric is permanently locked. Please unlock your phone with your PIN/password first.',
          );
        case 'no_fragment_activity':
          // This happens if MainActivity still extends FlutterActivity instead of FlutterFragmentActivity
          throw const BiometricFailure(
            message:
                'Biometric setup error: MainActivity must extend FlutterFragmentActivity. '
                'Check android/app/src/main/kotlin/.../MainActivity.kt',
          );
        default:
          throw BiometricFailure(
            message: 'Biometric error: ${e.message ?? e.code}',
          );
      }
    } on BiometricFailure {
      rethrow;
    } catch (e) {
      throw BiometricFailure(message: 'Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> setupPin(String pin) async {
    final hashed = PinHasher.hash(pin);
    await sharedPreferences.setString(_kHashedPin, hashed);
  }

  @override
  Future<bool> isPinSet() async {
    return sharedPreferences.containsKey(_kHashedPin);
  }

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      final canCheck = await localAuth.canCheckBiometrics;
      final isSupported = await localAuth.isDeviceSupported();
      return canCheck || isSupported;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return sharedPreferences.getBool(_kBiometricEnabled) ?? true; // default ON
  }

  @override
  Future<void> enableBiometric(bool enable) async {
    await sharedPreferences.setBool(_kBiometricEnabled, enable);
  }
}
