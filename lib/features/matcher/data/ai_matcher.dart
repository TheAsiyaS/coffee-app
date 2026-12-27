import '../../../core/error/app_exception.dart';
import '../../../core/network/json_client.dart';
import '../../menu/domain/coffee.dart';
import '../../menu/domain/menu_repository.dart';
import '../domain/coffee_matcher.dart';

/// Asks the backend, which asks Gemini, to choose from the menu.
///
/// The menu is sent along, so the AI only knows coffees that exist. Ids are
/// checked again here, because an AI can still make one up.
class AiMatcher implements CoffeeMatcher {
  const AiMatcher({
    required this._api,
    required this._menu,
    required this._fallback,
  });

  final JsonClient _api;
  final MenuRepository _menu;
  final CoffeeMatcher _fallback;

  @override
  Future<MatchResult> match(MatchRequest request) async {
    try {
      final data = await _api.post(
        '/v1/match',
        body: {
          'wish': request.wish,
          'hour': request.hour,
          'caffeineTodayMg': request.caffeineTodayMg,
          'menu': [
            for (final coffee in _menu.coffees)
              if (coffee.brand.canOrder) _describe(coffee),
          ],
        },
      );
      final picks = _parse(data['picks']);
      if (picks.isNotEmpty) return MatchResult(picks, usedAi: true);
    } on AppException {
      // The rules below still give the user an answer.
    }
    return _fallback.match(request);
  }

  static Json _describe(Coffee coffee) => {
    'id': coffee.id,
    'name': coffee.name,
    'about': [
      coffee.drink.description,
      ...coffee.drink.traits,
      '${coffee.drink.caffeineMg} mg caffeine',
    ].join(' '),
  };

  List<CoffeePick> _parse(Object? picks) {
    if (picks is! List) return const [];
    final found = <Coffee, String>{};
    for (final pick in picks.whereType<Json>()) {
      final (id, reason) = (pick['id'], pick['reason']);
      if (id is! String || reason is! String) continue;
      final coffee = _menu.find(id);
      if (coffee != null && coffee.brand.canOrder) {
        found.putIfAbsent(coffee, () => reason);
      }
    }
    return [
      for (final MapEntry(:key, :value) in found.entries.take(
        CoffeeMatcher.pickCount,
      ))
        CoffeePick(key, value),
    ];
  }
}
