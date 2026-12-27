import 'diary.dart';

abstract interface class DiaryRepository {
  Future<Diary> load(String username);

  Future<void> add(
    String username, {
    required String name,
    required int caffeineMg,
  });

  Future<void> remove(String username, int entryId);
}
