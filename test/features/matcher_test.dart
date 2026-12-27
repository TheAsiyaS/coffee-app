import 'package:coffeeapp/features/matcher/data/ai_matcher.dart';
import 'package:coffeeapp/features/matcher/data/rule_matcher.dart';
import 'package:coffeeapp/features/matcher/domain/coffee_matcher.dart';
import 'package:coffeeapp/features/menu/data/built_in_menu.dart';
import 'package:coffeeapp/features/menu/domain/drink.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_http.dart';

void main() {
  const menu = BuiltInMenu();
  const rules = RuleMatcher(menu);

  MatchRequest wish(String text, {int hour = 9}) =>
      MatchRequest(wish: text, caffeineTodayMg: 0, hour: hour);

  Future<List<Drink>> drinksFor(String text, {int hour = 9}) async {
    final result = await rules.match(wish(text, hour: hour));
    expect(result.usedAi, isFalse);
    expect(result.picks.every((pick) => pick.coffee.brand.canOrder), isTrue);
    final drinks = [for (final pick in result.picks) pick.coffee.drink];
    expect(drinks.toSet(), hasLength(CoffeeMatcher.pickCount));
    return drinks;
  }

  group('rules', () {
    test('sweet and cold', () async {
      final best = (await drinksFor('Something sweet and cold')).first;
      expect(best.sweetness, greaterThanOrEqualTo(2));
      expect(best.isCold, isTrue);
    });

    test('strong, without milk', () async {
      for (final drink in await drinksFor('Strong, no milk')) {
        expect(drink.hasMilk, isFalse);
        expect(drink.caffeineMg, greaterThan(70));
      }
    });

    test('a "not" turns the wish around', () async {
      for (final drink in await drinksFor('creamy but not sweet')) {
        expect(drink.hasMilk, isTrue);
        expect(drink.sweetness, lessThan(2));
      }
      for (final drink in await drinksFor('not too strong')) {
        expect(drink.caffeineMg, lessThanOrEqualTo(70));
      }
    });

    test(
      'the evening means less caffeine, unless the user disagrees',
      () async {
        for (final drink in await drinksFor('a coffee', hour: 21)) {
          expect(drink.caffeineMg, lessThanOrEqualTo(70));
        }
        for (final drink in await drinksFor('a strong coffee', hour: 21)) {
          expect(drink.caffeineMg, greaterThan(70));
        }
      },
    );

    test('a named drink comes first, and any text gives an answer', () async {
      expect((await drinksFor('an affogato please')).first.name, 'Affogato');
      await drinksFor('🙂 (((');
    });
  });

  group('AI', () {
    late FakeHttp http;
    AiMatcher matcher() => AiMatcher(
      api: http.client('https://api.example'),
      menu: menu,
      fallback: rules,
    );

    test('uses the picks and sends only coffees that can be ordered', () async {
      http = FakeHttp(
        (_) => (
          200,
          {
            'picks': [
              {'id': 'dunkin_9', 'reason': 'Chocolate.'},
              {'id': 'made_up', 'reason': 'No.'},
              {'id': 'costa_1', 'reason': 'Cannot be ordered.'},
              {'id': 'dunkin_9', 'reason': 'Again.'},
              {'id': 'house_1'},
            ],
          },
        ),
      );
      final result = await matcher().match(wish('sweet'));
      expect(result.usedAi, isTrue);
      expect(result.picks.single.coffee.id, 'dunkin_9');
      expect(result.picks.single.reason, 'Chocolate.');

      final body = http.requests.single.data as Map<String, dynamic>;
      expect(body['wish'], 'sweet');
      final ids = [
        for (final item in body['menu'] as List<Map<String, dynamic>>)
          item['id'],
      ];
      expect(ids, contains('peets_1'));
      expect(ids, isNot(contains('costa_1')));
    });

    test('falls back to the rules when it fails', () async {
      final answers = [
        FakeHttp.offline(),
        FakeHttp((_) => (429, {})),
        FakeHttp((_) => (422, {})),
        FakeHttp((_) => (200, {'picks': <Object>[]})),
        FakeHttp((_) => (200, {'picks': 'none'})),
      ];
      for (final answer in answers) {
        http = answer;
        final result = await matcher().match(wish('sweet'));
        expect(result.usedAi, isFalse);
        expect(result.picks, hasLength(CoffeeMatcher.pickCount));
      }
    });
  });
}
