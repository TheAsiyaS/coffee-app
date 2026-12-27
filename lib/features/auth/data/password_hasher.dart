import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

typedef PasswordHash = ({String hash, String salt, int iterations});

/// Turns a password into a hash that cannot be turned back.
///
/// PBKDF2 is slow on purpose: someone who copies the database can only try a
/// few guesses per second. The salt makes equal passwords look different.
class PasswordHasher {
  const PasswordHasher({this.iterations = 600000});

  /// 600,000 rounds of SHA-256 is what OWASP recommends for PBKDF2.
  final int iterations;

  Future<PasswordHash> hash(String password) async {
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    return (
      hash: await _derive(password, salt, iterations),
      salt: base64Encode(salt),
      iterations: iterations,
    );
  }

  Future<bool> matches(String password, PasswordHash saved) async {
    final hash = await _derive(
      password,
      base64Decode(saved.salt),
      saved.iterations,
    );
    return hash == saved.hash;
  }

  /// Runs on another isolate, so the screen does not freeze.
  static Future<String> _derive(String password, List<int> salt, int rounds) =>
      compute(_pbkdf2, (password, salt, rounds));
}

Future<String> _pbkdf2((String, List<int>, int) input) async {
  final (password, salt, rounds) = input;
  final key = await Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: rounds,
    bits: 256,
  ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
  return base64Encode(await key.extractBytes());
}
