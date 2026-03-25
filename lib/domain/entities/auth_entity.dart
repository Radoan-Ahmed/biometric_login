import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final bool isAuthenticated;
  final String? userId;
  final AuthMethod method;

  const AuthEntity({
    required this.isAuthenticated,
    this.userId,
    required this.method,
  });

  @override
  List<Object?> get props => [isAuthenticated, userId, method];
}

enum AuthMethod { pin, biometric, none }
