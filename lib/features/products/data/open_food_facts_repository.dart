import 'package:flutter/foundation.dart';

import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/network/json_client.dart';
import '../../../core/storage/json_cache.dart';
import '../../menu/domain/brand.dart';
import '../domain/product.dart';

/// Reads packaged coffees from Open Food Facts.
///
/// The service allows 10 searches a minute, so an answer is kept for a week,
/// and an older one is better than an error.
/// https://openfoodfacts.github.io/openfoodfacts-server/api/
class OpenFoodFactsRepository implements ProductsRepository {
  OpenFoodFactsRepository({required this._cache, JsonClient? client})
    : _client =
          client ??
          JsonClient(
            baseUrl: 'https://world.openfoodfacts.org',
            // The service asks apps to say who they are. Browsers do not let a
            // page change this header.
            headers: {if (!kIsWeb) 'User-Agent': _userAgent},
          );

  static const _userAgent = Env.supportEmail == ''
      ? 'CoffeeHouse/1.0'
      : 'CoffeeHouse/1.0 (${Env.supportEmail})';
  static const _maxAge = Duration(days: 7);

  final JsonCache _cache;
  final JsonClient _client;

  /// The brand names that Open Food Facts uses. A | means "or".
  static String? _tag(Brand brand) => switch (brand) {
    Brand.house => null,
    Brand.starbucks => 'starbucks',
    Brand.costa => 'costa|costa-coffee',
    Brand.nescafe => 'nescafe',
    Brand.peets => 'peet-s-coffee|peet-s',
    Brand.dunkin => 'dunkin|dunkin-donuts',
  };

  @override
  Future<List<Product>> byBrand(Brand brand) async {
    final tag = _tag(brand);
    if (tag == null) return const [];

    final key = 'products.${brand.name}';
    final cached = await _cache.read(key);
    if (cached != null && cached.isFresh(_maxAge)) return _parse(cached.data);
    try {
      final data = await _client.get(
        '/api/v2/search',
        query: {
          'categories_tags': 'en:coffees',
          'brands_tags': tag,
          'fields':
              'code,product_name,quantity,image_front_small_url,'
              'nutriscore_grade,ingredients_text',
          'sort_by': 'scans_n',
          'page_size': 24,
        },
      );
      final products = _parse(data);
      await _cache.write(key, data);
      return products;
    } on AppException {
      if (cached != null) return _parse(cached.data);
      rethrow;
    }
  }

  /// Volunteers fill in this database, so any field can be missing or empty.
  static List<Product> _parse(Json data) {
    final items = data['products'];
    if (items is! List) throw AppException.unknown;
    return [
      for (final item in items.whereType<Json>())
        if ((_text(item['code']), _text(item['product_name'])) case (
          final code?,
          final name?,
        ))
          Product(
            code: code,
            name: name,
            quantity: _text(item['quantity']),
            imageUrl: _text(item['image_front_small_url']),
            nutriScore: _grade(item['nutriscore_grade']),
            ingredients: _text(item['ingredients_text']),
          ),
    ];
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  /// The service also sends "unknown" and "not-applicable".
  static String? _grade(Object? value) =>
      value is String && RegExp(r'^[a-e]$').hasMatch(value)
      ? value.toUpperCase()
      : null;
}
