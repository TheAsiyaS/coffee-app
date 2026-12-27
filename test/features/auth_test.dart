import 'package:bloc_test/bloc_test.dart';
import 'package:coffeeapp/core/error/app_exception.dart';
import 'package:coffeeapp/features/auth/data/local_auth_repository.dart';
import 'package:coffeeapp/features/auth/data/password_hasher.dart';
import 'package:coffeeapp/features/auth/domain/auth_repository.dart';
import 'package:coffeeapp/features/auth/domain/credential_rules.dart';
import 'package:coffeeapp/features/auth/presentation/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/test_app.dart';

class _MockAuth extends Mock implements AuthRepository {}

void main() {
  group('accounts', () {
    late Database db;
    late LocalAuthRepository auth;

    setUp(() async {
      useMemoryPreferences();
      db = await openTestDatabase();
      auth = LocalAuthRepository(db, hasher: fastHasher);
    });

    Matcher failsWith(String text) => throwsA(
      isA<AppException>().having((e) => e.message, 'message', contains(text)),
    );

    test('sign in needs the right password', () async {
      await auth.signUp(username: 'Sam', password: 'espresso1');
      expect(
        auth.signIn(username: 'Sam', password: 'wrong'),
        failsWith('not correct'),
      );
      expect(
        auth.signIn(username: 'nobody', password: 'espresso1'),
        failsWith('not correct'),
      );
      expect(await auth.signIn(username: 'sam ', password: 'espresso1'), 'Sam');
    });

    test('a username can be used once, in any case', () async {
      await auth.signUp(username: 'Sam', password: 'espresso1');
      expect(
        auth.signUp(username: 'SAM', password: 'another11'),
        failsWith('taken'),
      );
    });

    test('the database never holds the password', () async {
      await auth.signUp(username: 'Sam', password: 'espresso1');
      final row = (await db.query('users')).single;
      expect(row.values.join(' '), isNot(contains('espresso1')));
    });

    test('the session survives a restart and ends with sign-out', () async {
      await auth.signUp(username: 'Sam', password: 'espresso1');
      final afterRestart = LocalAuthRepository(db, hasher: fastHasher);
      expect(await afterRestart.currentUser(), 'Sam');
      await afterRestart.signOut();
      expect(await afterRestart.currentUser(), isNull);
    });

    test(
      'deleting an account needs the password and removes its data',
      () async {
        await auth.signUp(username: 'Sam', password: 'espresso1');
        await db.insert('favourites', {'username': 'Sam', 'coffee_id': 'a'});
        final order = await db.insert('orders', {
          'username': 'Sam',
          'placed_at': 1,
        });
        await db.insert('order_lines', {
          'order_id': order,
          'coffee_id': 'a',
          'name': 'Latte',
          'unit_price': 1,
          'quantity': 1,
        });

        await expectLater(
          auth.deleteAccount(username: 'Sam', password: 'wrong'),
          failsWith('not correct'),
        );
        expect(await db.query('users'), hasLength(1));

        await auth.deleteAccount(username: 'Sam', password: 'espresso1');
        for (final table in ['users', 'favourites', 'orders', 'order_lines']) {
          expect(await db.query(table), isEmpty, reason: table);
        }
        expect(await auth.currentUser(), isNull);
      },
    );
  });

  test('equal passwords get different hashes', () async {
    final a = await fastHasher.hash('espresso1');
    final b = await fastHasher.hash('espresso1');
    expect(a.hash, isNot(b.hash));
    // The number of rounds is saved, so it can be raised later.
    expect(await const PasswordHasher().matches('espresso1', a), isTrue);
    expect(await fastHasher.matches('espresso2', a), isFalse);
  });

  test('sign-up rules', () {
    expect(CredentialRules.username('ab'), isNotNull);
    expect(CredentialRules.username('has space'), isNotNull);
    expect(CredentialRules.username(' sam_1 '), isNull);
    expect(CredentialRules.password('1234567'), isNotNull);
    expect(CredentialRules.password('12345678'), isNull);
  });

  group('AuthBloc', () {
    late _MockAuth auth;
    setUp(() => auth = _MockAuth());

    blocTest<AuthBloc, AuthState>(
      'opens signed out when the session cannot be read',
      setUp: () => when(auth.currentUser).thenThrow(StateError('broken')),
      build: () => AuthBloc(auth),
      act: (bloc) => bloc.add(const AuthStarted()),
      skip: 1,
      expect: () => [const AuthState.signedOut()],
      errors: () => [isA<StateError>()],
    );

    blocTest<AuthBloc, AuthState>(
      'stays signed out and says why when sign-in fails',
      setUp: () =>
          when(() => auth.signIn(username: 'Sam', password: 'x'))
              .thenThrow(const AppException('No.')),
      build: () => AuthBloc(auth),
      seed: () => const AuthState.signedOut(),
      act: (bloc) => bloc.add(const SignInSubmitted('Sam', 'x')),
      expect: () => [
        const AuthState.signedOut().busy(),
        const AuthState.signedOut().failed('No.'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'keeps the user when deleting the account fails',
      setUp: () =>
          when(() => auth.deleteAccount(username: 'Sam', password: 'x'))
              .thenThrow(const AppException('No.')),
      build: () => AuthBloc(auth),
      seed: () => const AuthState.signedIn('Sam'),
      act: (bloc) => bloc.add(const AccountDeletionSubmitted('x')),
      skip: 1,
      expect: () => [const AuthState.signedIn('Sam').failed('No.')],
    );
  });
}
