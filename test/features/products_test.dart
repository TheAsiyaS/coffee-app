import 'package:coffeeapp/core/error/app_exception.dart';
import 'package:coffeeapp/core/storage/json_cache.dart';
import 'package:coffeeapp/features/menu/domain/brand.dart';
import 'package:coffeeapp/features/products/data/open_food_facts_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_http.dart';

void main() {
  const answer = {
    'count': 4,
    'products': [
      {
        'code': '111',
        'product_name': ' House blend ',
        'quantity': '340 g',
        'nutriscore_grade': 'b',
        'ingredients_text': 'Coffee',
        'image_front_small_url': 'https://images.example/1.jpg',
      },
      {'code': '222', 'product_name': 'Pods', 'nutriscore_grade': 'unknown'},
      {'code': '333', 'product_name': ''},
      'not a product',
    ],
  };

  late FakeHttp http;
  late MemoryJsonCache cache;

  OpenFoodFactsRepository repository() => OpenFoodFactsRepository(
    cache: cache,
    client: http.client('https://off.example'),
  );

  setUp(() {
    http = FakeHttp((_) => (200, answer));
    cache = MemoryJsonCache();
  });

  test('reads products and leaves out broken ones', () async {
    final products = await repository().byBrand(Brand.peets);
    expect(products.map((product) => product.name), ['House blend', 'Pods']);
    expect(products.first.nutriScore, 'B');
    expect(products.last.nutriScore, isNull);
    expect(products.last.quantity, isNull);

    final query = http.requests.single.queryParameters;
    expect(query['categories_tags'], 'en:coffees');
    expect(query['brands_tags'], contains('peet-s-coffee'));
  });

  test('asks once and then uses the saved answer', () async {
    await repository().byBrand(Brand.peets);
    http.goOffline();
    expect(await repository().byBrand(Brand.peets), hasLength(2));
    expect(http.requests, hasLength(1));
  });

  test('shows an old answer when offline, or an error without one', () async {
    cache.entries['products.costa'] = CachedJson(answer, DateTime(2020));
    http.goOffline();
    expect(await repository().byBrand(Brand.costa), hasLength(2));
    await expectLater(
      repository().byBrand(Brand.dunkin),
      throwsA(AppException.network),
    );
  });

  test('an answer in another shape is an error and is not saved', () async {
    http = FakeHttp((_) => (200, {'error': 'changed'}));
    await expectLater(
      repository().byBrand(Brand.peets),
      throwsA(isA<AppException>()),
    );
    expect(cache.entries, isEmpty);
  });

  test('the house brand has no packaged coffee', () async {
    expect(await repository().byBrand(Brand.house), isEmpty);
    expect(http.requests, isEmpty);
  });
}
