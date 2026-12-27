import 'package:equatable/equatable.dart';

import 'brand.dart';
import 'drink.dart';

/// One item on the menu: a [drink] from a [brand], with a price.
class Coffee extends Equatable {
  const Coffee({
    required this.id,
    required this.brand,
    required this.drink,
    required this.price,
    required this.image,
  });

  final String id;
  final Brand brand;
  final Drink drink;

  /// In whole US dollars.
  final int price;
  final String image;

  String get name => drink.name;

  @override
  List<Object?> get props => [id];
}

String formatPrice(int dollars) => '\$$dollars';
