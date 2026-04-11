import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});
  @override
  List<Object> get props => [message];
}

class BiometricFailure extends Failure {
  const BiometricFailure({required super.message});
}

class NetworkFailure extends Failure {
  final int? statusCode;
  const NetworkFailure({required super.message, this.statusCode});
  @override
  List<Object> get props => [message, statusCode ?? 0];
}

class StorageFailure extends Failure {
  const StorageFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}
