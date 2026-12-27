import 'package:equatable/equatable.dart';

import '../../menu/domain/coffee.dart';

class MatchRequest extends Equatable {
  const MatchRequest({
    required this.wish,
    required this.caffeineTodayMg,
    required this.hour,
  });

  static const maxWishLength = 200;

  /// What the user feels like, in their own words.
  final String wish;
  final int caffeineTodayMg;

  /// The hour of the day, from 0 to 23.
  final int hour;

  @override
  List<Object?> get props => [wish, caffeineTodayMg, hour];
}

class CoffeePick extends Equatable {
  const CoffeePick(this.coffee, this.reason);

  final Coffee coffee;
  final String reason;

  @override
  List<Object?> get props => [coffee, reason];
}

class MatchResult extends Equatable {
  const MatchResult(this.picks, {required this.usedAi});

  final List<CoffeePick> picks;

  /// False when the built-in rules made the choice.
  final bool usedAi;

  @override
  List<Object?> get props => [picks, usedAi];
}

/// Picks coffees from the menu that fit a wish.
abstract interface class CoffeeMatcher {
  static const pickCount = 3;

  Future<MatchResult> match(MatchRequest request);
}
