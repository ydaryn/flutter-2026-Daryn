sealed class ApiException implements Exception {
  const ApiException();
}

// No response at all: SocketException or a timeout.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

// The server returned a 5xx status.
class ServerException extends ApiException {
  const ServerException(this.status);

  final int status;
}

// The requested resource does not exist.
class NotFoundException extends ApiException {
  const NotFoundException();
}

// The request is not authorized.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

// The response body could not be decoded or mapped to a model.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);

  final String? detail;
}
