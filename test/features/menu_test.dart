import 'dart:io';

import 'package:coffeeapp/features/menu/data/built_in_menu.dart';
import 'package:coffeeapp/features/menu/domain/brand.dart';
import 'package:coffeeapp/features/menu/domain/coffee.dart';
import 'package:coffeeapp/features/menu/presentation/menu_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const menu = BuiltInMenu();

  test('every coffee has a unique id, a photo and a recipe', () {
    final ids = {for (final coffee in menu.coffees) coffee.id};
    expect(ids, hasLength(menu.coffees.length));
    for (final coffee in menu.coffees) {
      expect(File(coffee.image).existsSync(), isTrue, reason: coffee.image);
      expect(coffee.drink.ingredients, isNotEmpty, reason: coffee.id);
      expect(coffee.drink.steps, isNotEmpty, reason: coffee.id);
      expect(coffee.drink.caffeineMg, inInclusiveRange(40, 200));
      expect(menu.find(coffee.id), coffee);
    }
  });

  test('a brand that cannot be ordered says why', () {
    for (final brand in Brand.values) {
      expect(brand.orderingNotice == null, brand.canOrder);
    }
  });

  Future<List<Coffee>> search(String query, [Brand? brand]) async {
    final bloc = MenuBloc(menu)..add(MenuSearched(query));
    addTearDown(bloc.close);
    return (await bloc.stream.first).from(brand);
  }

  test('search finds names, brands and traits, without accents', () async {
    expect(await search('nescafe'), hasLength(2));
    expect(
      (await search('PEETS latte')).map((coffee) => coffee.brand).toSet(),
      {Brand.peets},
    );
    expect(await search('cafe au lait'), hasLength(1));
    expect(await search('mocha', Brand.dunkin), hasLength(1));
    expect(await search('tea with lemon'), isEmpty);
  });
}
