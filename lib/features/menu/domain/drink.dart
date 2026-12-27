import 'package:equatable/equatable.dart';

/// A kind of coffee, such as a latte: what is in it and how to make it.
///
/// Several cafés sell the same drink, so many menu items share one [Drink].
class Drink extends Equatable {
  const Drink({
    required this.name,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.shots = 0,
    this.brewedOunces = 0,
    this.sweetness = 0,
    this.hasMilk = false,
    this.isCold = false,
  });

  /// Mayo Clinic: a 1 oz espresso has about 63 mg, and 8 oz of brewed coffee
  /// about 96 mg.
  /// https://www.mayoclinic.org/healthy-lifestyle/nutrition-and-healthy-eating/in-depth/caffeine/art-20049372
  static const caffeinePerShot = 63;
  static const caffeinePerBrewedOunce = 12;

  final String name;
  final String description;
  final List<String> ingredients;
  final List<String> steps;

  /// Espresso shots in the recipe.
  final int shots;

  /// Fluid ounces of brewed coffee in the recipe.
  final int brewedOunces;

  /// From 0 (no sugar) to 3 (a dessert).
  final int sweetness;
  final bool hasMilk;
  final bool isCold;

  /// An estimate for the recipe. Cafés use other sizes.
  int get caffeineMg =>
      shots * caffeinePerShot + brewedOunces * caffeinePerBrewedOunce;

  List<String> get traits => [
    isCold ? 'Cold' : 'Hot',
    if (hasMilk) 'With milk' else 'No milk',
    switch (sweetness) {
      0 => 'Not sweet',
      1 => 'A little sweet',
      _ => 'Sweet',
    },
  ];

  @override
  List<Object?> get props => [name];
}
