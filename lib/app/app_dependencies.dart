import 'package:sqflite/sqflite.dart';

import '../core/config/env.dart';
import '../core/connectivity/connectivity_bloc.dart';
import '../core/network/json_client.dart';
import '../core/storage/app_database.dart';
import '../core/storage/json_cache.dart';
import '../features/auth/data/local_auth_repository.dart';
import '../features/auth/data/password_hasher.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/cart/data/local_cart_repository.dart';
import '../features/cart/domain/cart_repository.dart';
import '../features/diary/data/local_diary_repository.dart';
import '../features/diary/domain/diary_repository.dart';
import '../features/favourites/data/local_favourites_repository.dart';
import '../features/favourites/domain/favourites_repository.dart';
import '../features/matcher/data/ai_matcher.dart';
import '../features/matcher/data/rule_matcher.dart';
import '../features/matcher/domain/coffee_matcher.dart';
import '../features/menu/data/built_in_menu.dart';
import '../features/menu/domain/menu_repository.dart';
import '../features/products/data/open_food_facts_repository.dart';
import '../features/products/domain/product.dart';
import '../features/ratings/data/local_ratings_repository.dart';
import '../features/ratings/domain/ratings_repository.dart';

/// Every repository the app needs, created in one place.
///
/// Tests replace the parts that need a network or a device.
class AppDependencies {
  AppDependencies({
    required Database database,
    required this.products,
    required this.connection,
    PasswordHasher hasher = const PasswordHasher(),
    JsonClient? api,
  }) : auth = LocalAuthRepository(database, hasher: hasher),
       favourites = LocalFavouritesRepository(database),
       ratings = LocalRatingsRepository(database),
       cart = LocalCartRepository(database, _menu),
       diary = LocalDiaryRepository(database),
       matcher = api == null
           ? const RuleMatcher(_menu)
           : AiMatcher(
               api: api,
               menu: _menu,
               fallback: const RuleMatcher(_menu),
             );

  static Future<AppDependencies> create() async => AppDependencies(
    database: await AppDatabase.open(),
    products: OpenFoodFactsRepository(cache: PreferencesJsonCache()),
    connection: DeviceConnectionMonitor(),
    api: Env.apiBaseUrl.isEmpty ? null : JsonClient(baseUrl: Env.apiBaseUrl),
  );

  static const _menu = BuiltInMenu();

  final MenuRepository menu = _menu;
  final AuthRepository auth;
  final FavouritesRepository favourites;
  final RatingsRepository ratings;
  final CartRepository cart;
  final DiaryRepository diary;
  final ProductsRepository products;
  final CoffeeMatcher matcher;
  final ConnectionMonitor connection;
}
