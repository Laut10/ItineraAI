class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([String message = 'Session expired. Please log in again.'])
      : super(message, statusCode: 401);
}

class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found.'])
      : super(message, statusCode: 404);
}

class ServerException extends AppException {
  const ServerException([String message = 'A server error occurred. Please try again.'])
      : super(message, statusCode: 500);
}

class NetworkException extends AppException {
  const NetworkException([String message = 'No internet connection. Check your network.'])
      : super(message);
}
