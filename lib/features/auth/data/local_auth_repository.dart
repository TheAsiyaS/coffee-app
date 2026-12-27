import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/error/app_exception.dart';
import '../domain/auth_repository.dart';
import 'password_hasher.dart';

/// Keeps accounts in the local database. Only the username of the signed-in
/// user is kept outside it, never a password.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(
    this._db, {
    this._hasher = const PasswordHasher(),
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _sessionKey = 'session.username';

  /// Says the same for an unknown name and a wrong password, so that nobody
  /// can find out which names exist.
  static const _wrongCredentials = AppException(
    'The username or password is not correct.',
  );

  final Database _db;
  final PasswordHasher _hasher;
  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> currentUser() async {
    final username = await _preferences.getString(_sessionKey);
    if (username == null) return null;
    return (await _find(username))?['username'] as String?;
  }

  @override
  Future<String> signUp({
    required String username,
    required String password,
  }) async {
    final name = username.trim();
    if (await _find(name) != null) {
      throw const AppException('This username is already taken.');
    }
    final hashed = await _hasher.hash(password);
    await _db.insert('users', {
      'username': name,
      'password_hash': hashed.hash,
      'salt': hashed.salt,
      'iterations': hashed.iterations,
    });
    await _preferences.setString(_sessionKey, name);
    return name;
  }

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    final name = await _verify(username, password);
    await _preferences.setString(_sessionKey, name);
    return name;
  }

  @override
  Future<void> signOut() => _preferences.remove(_sessionKey);

  @override
  Future<void> deleteAccount({
    required String username,
    required String password,
  }) async {
    final name = await _verify(username, password);
    // The other tables follow, because their rows point at this one.
    await _db.delete('users', where: 'username = ?', whereArgs: [name]);
    await signOut();
  }

  /// Returns the username as it was written at sign-up.
  Future<String> _verify(String username, String password) async {
    final user = await _find(username.trim());
    if (user == null) throw _wrongCredentials;
    final isCorrect = await _hasher.matches(password, (
      hash: user['password_hash']! as String,
      salt: user['salt']! as String,
      iterations: user['iterations']! as int,
    ));
    if (!isCorrect) throw _wrongCredentials;
    return user['username']! as String;
  }

  Future<Map<String, Object?>?> _find(String username) async {
    final rows = await _db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return rows.firstOrNull;
  }
}
