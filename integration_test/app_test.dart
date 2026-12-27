import 'package:coffeeapp/app/app.dart';
import 'package:coffeeapp/app/app_dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs the whole app on a device or in a browser, with its real database and
/// password hashing. It needs no internet.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Let the page transition end.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(finder, findsWidgets);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('a new user orders, logs a coffee and comes back', (
    tester,
  ) async {
    final username = 'test${DateTime.now().millisecondsSinceEpoch}';
    final dependencies = await AppDependencies.create();
    // A run that stopped halfway can leave a user signed in.
    await dependencies.auth.signOut();
    await tester.pumpWidget(CoffeeApp(dependencies: dependencies));

    await tap(tester, find.text('Sign Up'));
    await waitFor(tester, find.text('Confirm password'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), username);
    await tester.enterText(fields.at(1), 'espresso1');
    await tester.enterText(fields.at(2), 'espresso1');
    await tap(tester, find.text('Create account'));

    await waitFor(tester, find.text('Find my coffee'));
    await tester.enterText(find.byType(TextField), 'cortado');
    await tap(tester, find.text('Cortado'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.text('I drank this'));
    await tap(tester, find.byType(BackButton));

    // Opening the app again shows the saved cart and the same user.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(CoffeeApp(dependencies: dependencies));
    await tap(tester, find.byIcon(Icons.shopping_cart));
    await tap(tester, find.text('Place order'));
    await waitFor(tester, find.text('1 × Cortado'));
    await tap(tester, find.byIcon(Icons.coffee));
    await waitFor(tester, find.text('126 mg'));

    await tap(tester, find.byIcon(Icons.person));
    await tap(tester, find.text('Delete account'));
    await waitFor(tester, find.byType(AlertDialog));
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'espresso1',
    );
    await tap(tester, find.text('Delete'));
    await waitFor(tester, find.text('Sign In'));
  });
}
