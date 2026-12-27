import 'package:sqflite/sqflite.dart';

import '../domain/favourites_repository.dart';

class LocalFavouritesRepository implements FavouritesRepository {
  const LocalFavouritesRepository(this._db);

  final Database _db;

  @override
  Future<Set<String>> load(String username) async {
    final rows = await _db.query(
      'favourites',
      columns: ['coffee_id'],
      where: 'username = ?',
      whereArgs: [username],
      orderBy: 'rowid',
    );
    return {for (final row in rows) row['coffee_id']! as String};
  }

  @override
  Future<void> add(String username, String coffeeId) => _db.insert(
    'favourites',
    {'username': username, 'coffee_id': coffeeId},
    conflictAlgorithm: ConflictAlgorithm.ignore,
  );

  @override
  Future<void> remove(String username, String coffeeId) => _db.delete(
    'favourites',
    where: 'username = ? AND coffee_id = ?',
    whereArgs: [username, coffeeId],
  );
}
