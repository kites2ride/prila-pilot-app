sealed class AppFailure {
  const AppFailure(this.message, {this.code, this.statusCode});
  final String message;
  final String? code;

  /// HTTP status when the failure came from a server reply (null for offline / local errors).
  final int? statusCode;
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([super.message = 'Network error', String? code]) : super(code: code);
}

class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([super.message = 'Please sign in again']) : super(code: 'UNAUTHORIZED');
}

class ServerFailure extends AppFailure {
  const ServerFailure(super.message, {super.code, super.statusCode, this.retryAfter});

  /// The server's `Retry-After` (HTTP 429), when it sent a usable one.
  final Duration? retryAfter;
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'Something went wrong']);
}
