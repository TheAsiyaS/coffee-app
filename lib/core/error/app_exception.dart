/// An error with a message that is safe to show to the user.
///
/// Repositories translate database and network errors into this type, so BLoCs
/// and widgets never depend on a specific source of data.
class AppException implements Exception {
  const AppException(this.message);

  static const network = AppException(
    'We could not connect. Check your internet and try again.',
  );
  static const unknown = AppException(
    'Something went wrong. Please try again.',
  );

  final String message;

  /// The user-facing message for any caught [error].
  static String messageFor(Object error) =>
      error is AppException ? error.message : unknown.message;

  @override
  String toString() => 'AppException: $message';
}
