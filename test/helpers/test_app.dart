import 'package:coffeeapp/app/app_dependencies.dart';
import 'package:coffeeapp/core/connectivity/connectivity_bloc.dart';
import 'package:coffeeapp/core/network/json_client.dart';
import 'package:coffeeapp/core/storage/app_database.dart';
import 'package:coffeeapp/features/auth/data/password_hasher.dart';
import 'package:coffeeapp/features/menu/domain/brand.dart';
import 'package:coffeeapp/features/products/domain/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Few rounds, so tests do not wait for the real, slow hash.
const fastHasher = PasswordHasher(iterations: 2);

/// A real SQLite database in memory, with the app's own tables.
Future<Database> openTestDatabase() async {
  sqfliteFfiInit();
  final database = await AppDatabase.open(
    factory: databaseFactoryFfiNoIsolate,
    path: inMemoryDatabasePath,
  );
  // Otherwise the next test gets this same database.
  addTearDown(database.close);
  return database;
}

void useMemoryPreferences() => SharedPreferencesAsyncPlatform.instance =
    InMemorySharedPreferencesAsync.empty();

class FakeConnection implements ConnectionMonitor {
  const FakeConnection({this.online = true});

  final bool online;

  @override
  Stream<bool> get isOnline => Stream.value(online);
}

class FakeProducts implements ProductsRepository {
  FakeProducts([this.answer]);

  Future<List<Product>> Function(Brand brand)? answer;

  @override
  Future<List<Product>> byBrand(Brand brand) async =>
      await answer?.call(brand) ?? const [];
}

Future<AppDependencies> testDependencies({
  Database? database,
  ProductsRepository? products,
  bool online = true,
  JsonClient? api,
}) async => AppDependencies(
  database: database ?? await openTestDatabase(),
  products: products ?? FakeProducts(),
  connection: FakeConnection(online: online),
  hasher: fastHasher,
  api: api,
);
