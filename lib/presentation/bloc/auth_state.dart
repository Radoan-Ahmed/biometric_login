part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial        extends AuthState { const AuthInitial(); }
class AuthLoading        extends AuthState { const AuthLoading(); }
class AuthCheckingStatus extends AuthState { const AuthCheckingStatus(); }

/// User has never registered — show registration screen
class AuthNeedsRegistration extends AuthState { const AuthNeedsRegistration(); }

/// User is registered but not logged in — show login/fingerprint screen
class AuthNeedsLogin extends AuthState {
  final String userId;
  final String? displayName;
  const AuthNeedsLogin({required this.userId, this.displayName});
  @override List<Object?> get props => [userId, displayName];
}

/// Registration step 1 done — fingerprint enrolled, waiting for server
class AuthRegistering extends AuthState { const AuthRegistering(); }

/// Registration complete — show login
class AuthRegistered extends AuthState {
  final String userId;
  const AuthRegistered({required this.userId});
  @override List<Object?> get props => [userId];
}

/// Login in progress — challenge fetched, signing nonce now
class AuthVerifying extends AuthState { const AuthVerifying(); }

/// Fully authenticated — JWT in storage
class AuthAuthenticated extends AuthState {
  final String accessToken;
  final String displayName;
  const AuthAuthenticated({required this.accessToken, required this.displayName});
  @override List<Object?> get props => [accessToken, displayName];
}

class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
  @override List<Object?> get props => [message];
}
