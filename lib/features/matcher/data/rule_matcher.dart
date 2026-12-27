import '../../menu/domain/coffee.dart';
import '../../menu/domain/drink.dart';
import '../../menu/domain/menu_repository.dart';
import '../domain/coffee_matcher.dart';

/// Picks coffees by looking for known words. It needs no internet, and the app
/// falls back to it when the AI cannot be reached.
class RuleMatcher implements CoffeeMatcher {
  const RuleMatcher(this._menu);

  static const _eveningHour = 17;
  static const _littleCaffeineMg = 70;

  final MenuRepository _menu;

  @override
  Future<MatchResult> match(MatchRequest request) async {
    final wants = _Wants.from(request);
    // One item per drink, so the picks are not three lattes.
    final byDrink = <Drink, Coffee>{};
    for (final coffee in _menu.coffees) {
      if (coffee.brand.canOrder) {
        byDrink.putIfAbsent(coffee.drink, () => coffee);
      }
    }
    final ranked = byDrink.values.toList();
    final order = {for (final (i, coffee) in ranked.indexed) coffee: i};
    ranked.sort((a, b) {
      final byScore = wants.score(b.drink).compareTo(wants.score(a.drink));
      return byScore != 0 ? byScore : order[a]!.compareTo(order[b]!);
    });
    return MatchResult([
      for (final coffee in ranked.take(CoffeeMatcher.pickCount))
        CoffeePick(coffee, _reason(coffee.drink)),
    ], usedAi: false);
  }

  /// For example "Cold, with milk, sweet. About 63 mg of caffeine."
  static String _reason(Drink drink) {
    final [first, ...others] = drink.traits;
    final traits = [
      first,
      for (final trait in others) trait.toLowerCase(),
    ].join(', ');
    return '$traits. About ${drink.caffeineMg} mg of caffeine.';
  }
}

/// What the words in a wish say about sweetness, milk, temperature and
/// strength. Null means that the user did not say.
class _Wants {
  const _Wants({this.sweet, this.milk, this.cold, this.strong, this.name = ''});

  factory _Wants.from(MatchRequest request) {
    final text = request.wish.toLowerCase();
    final strong =
        _find(text, 'strong|kick|energy|tired|awake|wake|sleepy|focus') ??
        _find(text, 'mild|weak|light|gentle|decaf|low caffeine', yes: false);
    return _Wants(
      name: text,
      sweet:
          _find(text, 'sweet|dessert|chocolate|sugar|caramel|treat') ??
          _find(text, 'bitter', yes: false),
      milk:
          _find(text, 'milk|milky|creamy|foam|frothy') ??
          _find(text, 'black', yes: false),
      cold:
          _find(text, 'cold|iced|ice|cool|summer|refreshing') ??
          _find(text, 'hot|warm|winter', yes: false),
      strong:
          strong ??
          (request.hour >= RuleMatcher._eveningHour ||
                  _find(text, 'evening|night|bed|bedtime|late') == true
              ? false
              : null),
    );
  }

  final bool? sweet;
  final bool? milk;
  final bool? cold;
  final bool? strong;
  final String name;

  /// Returns [yes] when one of [words] is in the text, the opposite when a
  /// "not" or "no" stands before it, and null when none is there.
  static bool? _find(String text, String words, {bool yes = true}) {
    final match = RegExp(
      '\\b(?:(not|no|without|less|nothing)\\s+(?:too\\s+|very\\s+|so\\s+)?)?'
      '(?:$words)\\b',
    ).firstMatch(text);
    if (match == null) return null;
    return match.group(1) == null ? yes : !yes;
  }

  int score(Drink drink) {
    var score = 0;
    if (sweet != null) score += sweet == (drink.sweetness >= 2) ? 2 : -2;
    if (milk != null) score += milk == drink.hasMilk ? 2 : -2;
    if (cold != null) score += cold == drink.isCold ? 2 : -2;
    if (strong != null) {
      final isLight = drink.caffeineMg <= RuleMatcher._littleCaffeineMg;
      score += strong == !isLight ? 2 : -2;
    }
    if (name.contains(drink.name.toLowerCase())) score += 5;
    return score;
  }
}
