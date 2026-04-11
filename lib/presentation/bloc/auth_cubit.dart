import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/secure_storage.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final RegisterBiometric   registerBiometric;
  final GetChallenge        getChallenge;
  final VerifyBiometric     verifyBiometric;
  final CheckRegistration   checkRegistration;
  final GetSavedUserId      getSavedUserId;
  final LogoutUseCase       logoutUseCase;

  AuthCubit({
    required this.registerBiometric,
    required this.getChallenge,
    required this.verifyBiometric,
    required this.checkRegistration,
    required this.getSavedUserId,
    required this.logoutUseCase,
  }) : super(const AuthInitial());

  // ── App startup: decide which screen to show ──────────────────────────────
  Future<void> initialize() async {
    emit(const AuthCheckingStatus());

    final isReg   = await checkRegistration.call();
    final userId  = await getSavedUserId.call();

    if (!isReg || userId == null) {
      emit(const AuthNeedsRegistration());
      return;
    }

    final name = await SecureStorage.getUserName();
    final phone = await SecureStorage.getUserPhone();
    emit(AuthNeedsLogin(
      userId: userId,
      displayName: name ?? phone,
    ));
  }

  // ── Step 1 of first-time setup ────────────────────────────────────────────
  // User enters phone, taps "Register fingerprint"
  Future<void> startRegistration({
    required String phone,
    String? email,
    String? name,
  }) async {
    emit(const AuthRegistering());

    final result = await registerBiometric(
      RegisterParams(phone: phone, email: email, name: name),
    );

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (userId) {
        emit(AuthRegistered(userId: userId));
        // Auto-trigger login after registration
        Future.delayed(const Duration(milliseconds: 600), () {
          loginWithBiometric(userId);
        });
      },
    );
  }

  // ── Login: fetch challenge → sign → verify ────────────────────────────────
  Future<void> loginWithBiometric(String userId) async {
    emit(const AuthLoading());

    // Step 1: Get nonce from server
    final challengeResult = await getChallenge(userId);
    final nonce = challengeResult.fold(
      (f) { emit(AuthError(message: f.message)); return null; },
      (n) => n,
    );
    if (nonce == null) return;

    // Step 2: Sign nonce with fingerprint + verify on server
    emit(const AuthVerifying());
    final verifyResult = await verifyBiometric(
      VerifyParams(userId: userId, nonce: nonce),
    );

    verifyResult.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (tokenEntity) => emit(AuthAuthenticated(
        accessToken: tokenEntity.accessToken,
        displayName: tokenEntity.user.displayName,
      )),
    );
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final refreshToken = await SecureStorage.getRefreshToken();
    if (refreshToken != null) {
      await logoutUseCase(refreshToken);
    } else {
      await SecureStorage.clearAll();
    }
    emit(const AuthNeedsRegistration());
  }

  // ── Reset error back to login state ───────────────────────────────────────
  Future<void> resetError() async {
    final userId = await getSavedUserId.call();
    if (userId != null) {
      final name = await SecureStorage.getUserName();
      emit(AuthNeedsLogin(userId: userId, displayName: name));
    } else {
      emit(const AuthNeedsRegistration());
    }
  }
}
