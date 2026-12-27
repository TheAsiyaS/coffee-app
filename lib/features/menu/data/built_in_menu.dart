import '../domain/brand.dart';
import '../domain/coffee.dart';
import '../domain/drink.dart';
import '../domain/menu_repository.dart';
import 'drinks.dart';

/// The menu that comes with the app, so it always opens without internet.
class BuiltInMenu implements MenuRepository {
  const BuiltInMenu();

  @override
  List<Coffee> get coffees => _coffees;

  @override
  Coffee? find(String id) => _byId[id];

  static final _byId = {for (final coffee in _coffees) coffee.id: coffee};

  /// Each drink with its number, which is also its price and its picture.
  static final List<Coffee> _coffees = [
    ..._items(Brand.house, const {
      1: Drinks.latte,
      2: Drinks.latteMacchiato,
      3: Drinks.spicedCoffee,
      4: Drinks.americano,
      5: Drinks.cortado,
      6: Drinks.ristretto,
    }),
    ..._items(Brand.starbucks, const {
      1: Drinks.latteMacchiato,
      2: Drinks.frappuccino,
      3: Drinks.icedMocha,
      4: Drinks.icedCaramelMacchiato,
      5: Drinks.espresso,
      6: Drinks.nitroColdBrew,
      7: Drinks.icedEspresso,
      8: Drinks.peppermintMocha,
    }),
    ..._items(Brand.costa, const {
      1: Drinks.cappuccino,
      2: Drinks.latte,
      3: Drinks.flatWhite,
      4: Drinks.affogato,
      5: Drinks.americano,
      6: Drinks.chocolateCoffee,
      7: Drinks.espresso,
      8: Drinks.mocha,
    }),
    ..._items(Brand.nescafe, const {1: Drinks.latte, 2: Drinks.cappuccino}),
    ..._items(Brand.peets, const {
      1: Drinks.cafeAuLait,
      2: Drinks.flatWhite,
      3: Drinks.americano,
      4: Drinks.latte,
      5: Drinks.ristretto,
      6: Drinks.icedCoffee,
      8: Drinks.latteMacchiato,
    }),
    ..._items(Brand.dunkin, const {
      1: Drinks.americano,
      2: Drinks.latte,
      3: Drinks.flatWhite,
      4: Drinks.macchiato,
      5: Drinks.icedCoffee,
      7: Drinks.icedAmericano,
      8: Drinks.affogato,
      9: Drinks.icedMocha,
    }),
  ];

  static Iterable<Coffee> _items(Brand brand, Map<int, Drink> drinks) =>
      drinks.entries.map(
        (entry) => Coffee(
          id: '${brand.name}_${entry.key}',
          brand: brand,
          drink: entry.value,
          price: entry.key,
          image: 'assets/images/${brand.name}/${brand.name}_${entry.key}.jpg',
        ),
      );
}
