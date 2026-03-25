part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthCheckingSetup extends AuthState {
  const AuthCheckingSetup();
}

/// User needs to set a PIN first
class AuthNeedsPinSetup extends AuthState {
  const AuthNeedsPinSetup();
}

/// Ready to login: PIN is set, biometric availability loaded
class AuthReady extends AuthState {
  final bool biometricAvailable;
  final bool biometricEnabled;

  const AuthReady({
    required this.biometricAvailable,
    required this.biometricEnabled,
  });

  @override
  List<Object?> get props => [biometricAvailable, biometricEnabled];
}

class AuthSuccess extends AuthState {
  final String method; // 'pin' or 'biometric'

  const AuthSuccess({required this.method});

  @override
  List<Object?> get props => [method];
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PinSetupSuccess extends AuthState {
  const PinSetupSuccess();
}

class BiometricPromptState extends AuthState {
  const BiometricPromptState();
}
