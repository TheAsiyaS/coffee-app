import 'package:equatable/equatable.dart';

import '../../menu/domain/brand.dart';

/// A packaged coffee that shops sell, from Open Food Facts.
class Product extends Equatable {
  const Product({
    required this.code,
    required this.name,
    this.quantity,
    this.imageUrl,
    this.nutriScore,
    this.ingredients,
  });

  /// The barcode.
  final String code;
  final String name;
  final String? quantity;
  final String? imageUrl;

  /// A to E. Null when it is not known.
  final String? nutriScore;
  final String? ingredients;

  String get sourceUrl => 'https://world.openfoodfacts.org/product/$code';

  @override
  List<Object?> get props => [
    code,
    name,
    quantity,
    imageUrl,
    nutriScore,
    ingredients,
  ];
}

abstract interface class ProductsRepository {
  Future<List<Product>> byBrand(Brand brand);
}
