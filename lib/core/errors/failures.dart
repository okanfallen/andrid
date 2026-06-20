import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final StackTrace? stackTrace;

  const Failure({required this.message, this.stackTrace});

  @override
  List<Object?> get props => [message, stackTrace];
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.stackTrace});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.stackTrace});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.stackTrace});
}
