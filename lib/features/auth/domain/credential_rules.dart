/// Checks for the sign-up form. Each returns a message, or null when valid.
abstract final class CredentialRules {
  static const minPasswordLength = 8;

  static String? username(String? value) {
    final name = (value ?? '').trim();
    if (name.length < 3) return 'Use at least 3 characters.';
    if (name.length > 30) return 'Use at most 30 characters.';
    if (!RegExp(r'^[\w.-]+$').hasMatch(name)) {
      return 'Use only letters, numbers, dots, dashes and underscores.';
    }
    return null;
  }

  static String? password(String? value) =>
      (value ?? '').length < minPasswordLength
      ? 'Use at least $minPasswordLength characters.'
      : null;

  static String? required(String? value) =>
      (value ?? '').trim().isEmpty ? 'This is required.' : null;
}
