import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/usecases/usecase.dart';
import '../../domain/usecases/biometric_usecases.dart';
import '../../domain/usecases/login_with_biometric.dart';
import '../../domain/usecases/login_with_pin.dart';
import '../../domain/usecases/setup_pin.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginWithPin loginWithPin;
  final LoginWithBiometric loginWithBiometric;
  final SetupPin setupPin;
  final CheckPinSet checkPinSet;
  final CheckBiometricAvailability checkBiometricAvailability;
  final CheckBiometricEnabled checkBiometricEnabled;
  final EnableBiometric enableBiometric;

  AuthCubit({
    required this.loginWithPin,
    required this.loginWithBiometric,
    required this.setupPin,
    required this.checkPinSet,
    required this.checkBiometricAvailability,
    required this.checkBiometricEnabled,
    required this.enableBiometric,
  }) : super(const AuthInitial());

  /// Called on app start — checks if PIN is set and loads biometric status
  Future<void> initialize() async {
    emit(const AuthCheckingSetup());

    final pinSetResult = await checkPinSet(NoParams());
    final isPinSet = pinSetResult.fold((_) => false, (v) => v);

    if (!isPinSet) {
      emit(const AuthNeedsPinSetup());
      return;
    }

    final biometricAvailableResult = await checkBiometricAvailability(NoParams());
    final isBiometricAvailable = biometricAvailableResult.fold((_) => false, (v) => v);

    // Always show biometric button — let the system dialog handle unavailability gracefully
    emit(AuthReady(
      biometricAvailable: isBiometricAvailable,
      biometricEnabled: true,
    ));
  }

  /// Setup a new PIN
  Future<void> setupNewPin(String pin) async {
    emit(const AuthLoading());
    final result = await setupPin(SetupPinParams(pin: pin));
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const PinSetupSuccess()),
    );
  }

  /// Login with PIN
  Future<void> authenticateWithPin(String pin) async {
    emit(const AuthLoading());
    final result = await loginWithPin(LoginWithPinParams(pin: pin));
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (entity) => emit(const AuthSuccess(method: 'pin')),
    );
  }

  /// Login with biometric (fingerprint)
  Future<void> authenticateWithBiometric() async {
    emit(const AuthLoading());
    final result = await loginWithBiometric(NoParams());
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (entity) => emit(const AuthSuccess(method: 'biometric')),
    );
  }

  /// Toggle biometric preference
  Future<void> toggleBiometric(bool enable) async {
    final result = await enableBiometric(enable);
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) async {
        final current = state;
        if (current is AuthReady) {
          emit(AuthReady(
            biometricAvailable: current.biometricAvailable,
            biometricEnabled: enable,
          ));
        }
      },
    );
  }

  /// Go back to ready state (after error)
  Future<void> resetToReady() async {
    final biometricAvailableResult = await checkBiometricAvailability(NoParams());
    final isBiometricAvailable = biometricAvailableResult.fold((_) => false, (v) => v);
    final biometricEnabledResult = await checkBiometricEnabled(NoParams());
    final isBiometricEnabled = biometricEnabledResult.fold((_) => false, (v) => v);

    emit(AuthReady(
      biometricAvailable: isBiometricAvailable,
      biometricEnabled: isBiometricEnabled,
    ));
  }
}
