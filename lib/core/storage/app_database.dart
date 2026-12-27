import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Opens the one database of the app: SQLite on phones, and SQLite compiled to
/// WebAssembly in browsers.
///
/// Every table that belongs to a user points at `users`, so deleting an account
/// removes all of its rows.
abstract final class AppDatabase {
  static Future<Database> open({DatabaseFactory? factory, String? path}) {
    final databases =
        factory ?? (kIsWeb ? databaseFactoryFfiWeb : databaseFactory);
    return databases.openDatabase(
      path ?? 'coffee_house.db',
      options: OpenDatabaseOptions(
        version: 1,
        // SQLite ignores foreign keys unless each connection turns them on.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          for (final table in _tables) {
            await db.execute(table);
          }
        },
      ),
    );
  }

  static const _owner =
      'username TEXT NOT NULL COLLATE NOCASE '
      'REFERENCES users(username) ON DELETE CASCADE';

  static const _tables = [
    '''
    CREATE TABLE users (
      username TEXT PRIMARY KEY COLLATE NOCASE,
      password_hash TEXT NOT NULL,
      salt TEXT NOT NULL,
      iterations INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE favourites (
      $_owner,
      coffee_id TEXT NOT NULL,
      PRIMARY KEY (username, coffee_id)
    )''',
    '''
    CREATE TABLE ratings (
      $_owner,
      coffee_id TEXT NOT NULL,
      stars INTEGER NOT NULL CHECK (stars BETWEEN 1 AND 5),
      PRIMARY KEY (username, coffee_id)
    )''',
    '''
    CREATE TABLE cart_items (
      $_owner,
      coffee_id TEXT NOT NULL,
      quantity INTEGER NOT NULL CHECK (quantity > 0),
      PRIMARY KEY (username, coffee_id)
    )''',
    '''
    CREATE TABLE orders (
      id INTEGER PRIMARY KEY,
      $_owner,
      placed_at INTEGER NOT NULL
    )''',
    // An order keeps its own names and prices, so a later change of the menu
    // does not rewrite the past.
    '''
    CREATE TABLE order_lines (
      order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
      coffee_id TEXT NOT NULL,
      name TEXT NOT NULL,
      unit_price INTEGER NOT NULL,
      quantity INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE diary_entries (
      id INTEGER PRIMARY KEY,
      $_owner,
      name TEXT NOT NULL,
      caffeine_mg INTEGER NOT NULL,
      drunk_at INTEGER NOT NULL
    )''',
  ];
}
