import 'package:sqflite/sqflite.dart';

import '../domain/ratings_repository.dart';

class LocalRatingsRepository implements RatingsRepository {
  const LocalRatingsRepository(this._db);

  final Database _db;

  @override
  Future<Map<String, int>> load(String username) async {
    final rows = await _db.query(
      'ratings',
      where: 'username = ?',
      whereArgs: [username],
    );
    return {
      for (final row in rows) row['coffee_id']! as String: row['stars']! as int,
    };
  }

  @override
  Future<void> rate(String username, String coffeeId, int stars) => _db.insert(
    'ratings',
    {'username': username, 'coffee_id': coffeeId, 'stars': stars},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}
