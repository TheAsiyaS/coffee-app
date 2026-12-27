/// Build-time settings, passed with `--dart-define-from-file=config/app.json`.
///
/// Everything here ends up inside the app, so it must never hold a secret. The
/// AI key lives in the backend.
abstract final class Env {
  /// The address of the backend in `backend/`, without a slash at the end.
  ///
  /// When empty, the coffee matcher uses its built-in rules instead of AI.
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Shown in the privacy policy, used for reports about AI answers, and sent
  /// to Open Food Facts, which asks apps for a contact address.
  static const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');
}
