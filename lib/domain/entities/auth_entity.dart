import 'package:equatable/equatable.dart';

class AuthTokenEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String expiresIn;
  final UserEntity user;

  const AuthTokenEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, user];
}

class UserEntity extends Equatable {
  final String id;
  final String? phone;
  final String? email;
  final String? name;

  const UserEntity({
    required this.id,
    this.phone,
    this.email,
    this.name,
  });

  String get displayName => name ?? phone ?? email ?? 'User';

  @override
  List<Object?> get props => [id, phone, email, name];
}
