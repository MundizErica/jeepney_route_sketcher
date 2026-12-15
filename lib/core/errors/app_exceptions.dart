/// Thrown when the user's input is not valid (shown as a friendly message).
class RouteValidationException implements Exception {
  const RouteValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thrown by a repository when saving or loading fails (no internet,
/// no permission, record not found, and so on). The message is safe to show.
class RouteRepositoryException implements Exception {
  const RouteRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thrown when sign up, log in or password reset fails.
/// The message is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
