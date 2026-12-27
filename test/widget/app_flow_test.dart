import 'package:coffeeapp/app/app.dart';
import 'package:coffeeapp/app/app_dependencies.dart';
import 'package:coffeeapp/core/error/app_exception.dart';
import 'package:coffeeapp/features/products/domain/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_http.dart';
import '../helpers/test_app.dart';

void main() {
  setUp(useMemoryPreferences);

  /// The database and the password hash need real time to finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // In the middle, because the pinned bar on the home page covers the top.
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  /// Opens the app. With [signedIn], as the new user "sam".
  Future<AppDependencies> openApp(
    WidgetTester tester, {
    Size size = const Size(400, 800),
    bool signedIn = true,
    bool online = true,
    double textScale = 1,
    ProductsRepository? products,
    FakeHttp? api,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final dependencies = (await tester.runAsync(() async {
      final dependencies = await testDependencies(
        online: online,
        products: products,
        api: api?.client('https://api.example'),
      );
      if (signedIn) {
        await dependencies.auth.signUp(username: 'sam', password: 'espresso1');
      }
      return dependencies;
    }))!;
    await tester.pumpWidget(CoffeeApp(dependencies: dependencies));
    await settle(tester);
    return dependencies;
  }

  testWidgets('sign-up checks the form, then opens the menu', (tester) async {
    await openApp(tester, signedIn: false);
    await tap(tester, find.text('Sign Up'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sam');
    await tester.enterText(fields.at(1), 'espresso1');
    await tester.enterText(fields.at(2), 'different');
    await tap(tester, find.text('Create account'));
    expect(find.text('The passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(2), 'espresso1');
    await tap(tester, find.text('Create account'));
    expect(find.text('Find my coffee'), findsOneWidget);
  });

  testWidgets('a wrong password shows an error', (tester) async {
    final app = await openApp(tester);
    await tester.runAsync(app.auth.signOut);
    await tap(tester, find.text('Account'));
    await tap(tester, find.text('Sign out'));
    await tester.enterText(find.byType(TextFormField).at(0), 'sam');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tap(tester, find.text('Sign in'));
    expect(
      find.text('The username or password is not correct.'),
      findsOneWidget,
    );
  });

  testWidgets('search, then add to the cart, order and log', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField), 'cortado');
    await settle(tester);
    await tap(tester, find.text('Cortado'));

    await tap(tester, find.byTooltip('Rate 4 stars'));
    expect(find.text('Your rating: 4 of 5'), findsOneWidget);
    await tap(tester, find.byTooltip('Add to favourites'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.text('I drank this'));
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.text('Cart').last);
    await tap(tester, find.byTooltip('One more'));
    expect(find.text(r'Total $10'), findsOneWidget);
    await tap(tester, find.text('Place order'));
    expect(find.text('2 × Cortado'), findsOneWidget);

    await tap(tester, find.text('Favourites'));
    expect(find.text('Cortado'), findsOneWidget);
    await tap(tester, find.text('Diary'));
    expect(find.text('126 mg'), findsOneWidget);
    expect(
      find.text('274 mg left of the 400 mg daily guideline.'),
      findsOneWidget,
    );
  });

  testWidgets('a search without a match says so', (tester) async {
    await openApp(tester);
    await tester.enterText(find.byType(TextField), 'lemon tea');
    await settle(tester);
    expect(find.text('No coffee matches "lemon tea".'), findsOneWidget);
  });

  testWidgets('a brand without ordering explains it', (tester) async {
    await openApp(tester);
    await tap(tester, find.text('Costa').first);
    expect(find.textContaining('ordering is currently'), findsOneWidget);
    await tap(tester, find.text('Cappuccino'));
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add to cart'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the matcher says when AI was used', (tester) async {
    final api = FakeHttp(
      (_) => (
        200,
        {
          'picks': [
            {'id': 'dunkin_9', 'reason': 'Rich chocolate.'},
          ],
        },
      ),
    );
    await openApp(tester, api: api);
    await tap(tester, find.text('Find my coffee'));
    await tap(tester, find.text('Something sweet and cold'));
    expect(find.text('Rich chocolate.'), findsOneWidget);
    expect(find.textContaining('AI chose these'), findsOneWidget);

    api.goOffline();
    await tap(tester, find.text('Strong, no milk'));
    expect(find.textContaining('without AI'), findsOneWidget);
  });

  testWidgets('packaged coffees show an error, a retry and an empty list', (
    tester,
  ) async {
    final products = FakeProducts((_) async => throw AppException.network);
    await openApp(tester, products: products);
    await tap(tester, find.byTooltip('Coffee in shops'));
    expect(find.text(AppException.network.message), findsOneWidget);

    products.answer = (_) async => const [
      Product(code: '1', name: 'House blend', quantity: '340 g'),
    ];
    await tap(tester, find.text('Try again'));
    expect(find.text('House blend'), findsOneWidget);

    products.answer = null;
    await tap(tester, find.text('Costa'));
    expect(find.text('No packaged coffee found for Costa.'), findsOneWidget);
  });

  testWidgets('deleting the account needs the password', (tester) async {
    await openApp(tester);
    await tap(tester, find.text('Account'));
    await tap(tester, find.text('Delete account'));
    final password = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(password, 'wrong');
    await tap(tester, find.text('Delete'));
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(password, 'espresso1');
    await tap(tester, find.text('Delete'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('offline shows a banner, and the menu still works', (
    tester,
  ) async {
    await openApp(tester, online: false);
    expect(find.textContaining('You are offline'), findsOneWidget);
    expect(find.text('Latte'), findsWidgets);
  });

  // An overflow fails a test, so this checks every main page.
  for (final (name, size, textScale) in [
    ('a small phone', const Size(320, 568), 1.0),
    ('a small phone with large text', const Size(320, 568), 2.0),
    ('a phone on its side', const Size(640, 340), 1.0),
    ('a tablet', const Size(820, 1180), 1.0),
    ('a desktop browser', const Size(1440, 900), 1.0),
  ]) {
    testWidgets('all pages fit on $name', (tester) async {
      await openApp(tester, size: size, textScale: textScale);
      final latte = find.text('Latte').hitTestable();
      for (var i = 0; i < 20 && latte.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(NestedScrollView), const Offset(0, -50));
        await tester.pump();
      }
      await tester.tap(latte.first);
      await settle(tester);
      await tap(tester, find.text('Add to cart'));
      await tap(tester, find.text('Buy now'));
      await tap(tester, find.text('I drank this'));
      await tap(tester, find.byTooltip('Add to favourites').last);
      await tap(tester, find.byType(BackButton));
      for (final icon in [
        Icons.shopping_cart,
        Icons.favorite,
        Icons.coffee,
        Icons.person,
        Icons.home,
      ]) {
        await tap(tester, find.byIcon(icon).last);
      }
      await tap(tester, find.byIcon(Icons.auto_awesome));
      await tap(tester, find.text('Something sweet and cold'));
      expect(find.textContaining('without AI'), findsOneWidget);
    });
    testWidgets('sign-up fits on $name', (tester) async {
      await openApp(tester, size: size, textScale: textScale, signedIn: false);
      await tap(tester, find.text('Sign Up'));
      expect(find.text('Confirm password'), findsOneWidget);
    });
  }
}
