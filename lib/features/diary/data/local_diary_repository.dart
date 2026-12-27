import 'package:sqflite/sqflite.dart';

import '../domain/diary.dart';
import '../domain/diary_repository.dart';

class LocalDiaryRepository implements DiaryRepository {
  LocalDiaryRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  @override
  Future<Diary> load(String username) async {
    final now = _clock();
    // Counting in calendar days, because a day with a clock change does not
    // have 24 hours.
    final firstDay = DateTime(
      now.year,
      now.month,
      now.day - (Diary.daysKept - 1),
    );
    final rows = await _db.query(
      'diary_entries',
      where: 'username = ? AND drunk_at >= ?',
      whereArgs: [username, firstDay.millisecondsSinceEpoch],
      orderBy: 'drunk_at DESC, id DESC',
    );
    return Diary([
      for (final row in rows)
        DiaryEntry(
          id: row['id']! as int,
          name: row['name']! as String,
          caffeineMg: row['caffeine_mg']! as int,
          drunkAt: DateTime.fromMillisecondsSinceEpoch(row['drunk_at']! as int),
        ),
    ]);
  }

  @override
  Future<void> add(
    String username, {
    required String name,
    required int caffeineMg,
  }) => _db.insert('diary_entries', {
    'username': username,
    'name': name,
    'caffeine_mg': caffeineMg,
    'drunk_at': _clock().millisecondsSinceEpoch,
  });

  @override
  Future<void> remove(String username, int entryId) => _db.delete(
    'diary_entries',
    where: 'username = ? AND id = ?',
    whereArgs: [username, entryId],
  );
}
