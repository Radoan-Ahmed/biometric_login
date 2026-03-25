import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

class PinFailure extends Failure {
  const PinFailure({required super.message});
}

class BiometricFailure extends Failure {
  const BiometricFailure({required super.message});
}

class StorageFailure extends Failure {
  const StorageFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}
