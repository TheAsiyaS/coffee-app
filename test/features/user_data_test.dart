import 'package:coffeeapp/core/bloc/data_state.dart';
import 'package:coffeeapp/core/bloc/user_data_bloc.dart';
import 'package:coffeeapp/features/cart/data/local_cart_repository.dart';
import 'package:coffeeapp/features/cart/presentation/cart_bloc.dart';
import 'package:coffeeapp/features/diary/data/local_diary_repository.dart';
import 'package:coffeeapp/features/diary/presentation/diary_bloc.dart';
import 'package:coffeeapp/features/favourites/data/local_favourites_repository.dart';
import 'package:coffeeapp/features/favourites/presentation/favourites_bloc.dart';
import 'package:coffeeapp/features/menu/data/built_in_menu.dart';
import 'package:coffeeapp/features/ratings/data/local_ratings_repository.dart';
import 'package:coffeeapp/features/ratings/presentation/ratings_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/test_app.dart';

/// These run the blocs with their real repositories and a real database.
void main() {
  const menu = BuiltInMenu();
  final latte = menu.find('house_1')!;
  final americano = menu.find('house_4')!;
  late Database db;

  setUp(() async {
    db = await openTestDatabase();
    for (final name in ['sam', 'ana']) {
      await db.insert('users', {
        'username': name,
        'password_hash': '',
        'salt': '',
        'iterations': 1,
      });
    }
  });

  /// Sends [events] and returns the state after the last one.
  Future<UserDataState<T>> run<T>(
    UserDataBloc<T> bloc,
    List<UserDataEvent> events,
  ) async {
    events.forEach(bloc.add);
    // Closing waits for the events that are still running.
    await bloc.close();
    return bloc.state;
  }

  FavouritesBloc favourites() => FavouritesBloc(LocalFavouritesRepository(db));
  CartBloc cart() => CartBloc(LocalCartRepository(db, menu));

  test('two taps on the heart leave no favourite', () async {
    final state = await run(favourites(), const [
      UserChanged('sam'),
      FavouriteToggled('house_1'),
      FavouriteToggled('house_1'),
      FavouriteToggled('house_2'),
    ]);
    expect(state.data, {'house_2'});
  });

  test('users do not see each other\'s favourites', () async {
    await run(favourites(), const [
      UserChanged('sam'),
      FavouriteToggled('house_1'),
    ]);
    expect((await run(favourites(), const [UserChanged('ana')])).data, isEmpty);
    expect((await run(favourites(), const [UserChanged('sam')])).data, {
      'house_1',
    });
    expect(
      (await run(favourites(), const [
        UserChanged('sam'),
        UserChanged(null),
      ])).data,
      isEmpty,
    );
  });

  test('a failed change keeps the data and reports an error', () async {
    // The database refuses a user that does not exist.
    final state = await run(favourites(), const [
      UserChanged('ghost'),
      FavouriteToggled('house_1'),
    ]);
    expect(state.status, LoadStatus.success);
    expect(state.data, isEmpty);
    expect(state.actionErrorCount, 1);
    expect(state.actionError, isNotEmpty);
  });

  test('a rating can be changed', () async {
    final state = await run(RatingsBloc(LocalRatingsRepository(db)), const [
      UserChanged('sam'),
      CoffeeRated('house_1', 2),
      CoffeeRated('house_1', 5),
    ]);
    expect(state.data, {'house_1': 5});
  });

  test('the cart counts, saves and removes', () async {
    var state = await run(cart(), [
      const UserChanged('sam'),
      CartItemAdded(americano),
      CartItemAdded(americano),
      CartItemAdded(latte),
      CartQuantityChanged(latte, -1),
    ]);
    expect(state.data.count, 2);
    expect(state.data.total, 2 * americano.price);

    state = await run(cart(), [
      const UserChanged('sam'),
      CartQuantityChanged(americano, 100),
    ]);
    expect(state.data.count, CartBloc.maxQuantity);
  });

  test('ordering moves the cart into an order', () async {
    final state = await run(cart(), [
      const UserChanged('sam'),
      const CartOrdered(),
      CartItemAdded(americano),
      CartItemAdded(latte),
      const CartOrdered(),
    ]);
    expect(state.data.items, isEmpty);
    // The empty cart did not make an order.
    final order = state.data.orders.single;
    expect(order.lines, hasLength(2));
    expect(order.total, americano.price + latte.price);
  });

  test('buy now leaves the cart alone, and an order can be removed', () async {
    final bought = await run(cart(), [
      const UserChanged('sam'),
      CartItemAdded(latte),
      CoffeeBought(americano),
    ]);
    expect(bought.data.count, 1);
    expect(bought.data.orders.single.total, americano.price);

    final removed = await run(cart(), [
      const UserChanged('sam'),
      OrderRemoved(bought.data.orders.single),
    ]);
    expect(removed.data.orders, isEmpty);
  });

  test('a brand without ordering cannot be ordered', () async {
    final state = await run(cart(), [
      const UserChanged('sam'),
      CartItemAdded(menu.find('costa_1')!),
      CoffeeBought(menu.find('starbucks_1')!),
    ]);
    expect(state.data.items, isEmpty);
    expect(state.data.orders, isEmpty);
    expect(state.actionErrorCount, 2);
  });

  test('the diary adds up each day and keeps a week', () async {
    var now = DateTime(2026, 12, 20, 9);
    DiaryBloc diary() => DiaryBloc(LocalDiaryRepository(db, clock: () => now));

    await run(diary(), [const UserChanged('sam'), DrinkLogged(latte.drink)]);
    now = DateTime(2026, 12, 26, 23, 59);
    var state = await run(diary(), [
      const UserChanged('sam'),
      DrinkLogged(americano.drink),
      DrinkLogged(latte.drink),
    ]);
    expect(state.data.entries, hasLength(3));
    expect(state.data.caffeineOn(now), 126 + 63);
    expect(state.data.caffeineOn(DateTime(2026, 12, 20)), 63);

    now = DateTime(2026, 12, 27);
    state = await run(diary(), [
      const UserChanged('sam'),
      DiaryEntryRemoved(state.data.entries.first),
    ]);
    expect(state.data.entries, hasLength(1));
    expect(state.data.caffeineOn(now), 0);
  });
}
