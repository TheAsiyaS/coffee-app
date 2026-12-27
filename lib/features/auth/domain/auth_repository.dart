/// Accounts that live on this device only.
abstract interface class AuthRepository {
  /// The username that is still signed in from last time, if any.
  Future<String?> currentUser();

  Future<String> signUp({required String username, required String password});

  Future<String> signIn({required String username, required String password});

  Future<void> signOut();

  /// Removes the account and everything saved with it.
  Future<void> deleteAccount({
    required String username,
    required String password,
  });
}
