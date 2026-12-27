import '../../../core/bloc/user_data_bloc.dart';
import '../../menu/domain/drink.dart';
import '../domain/diary.dart';
import '../domain/diary_repository.dart';

final class DrinkLogged extends UserDataEvent {
  const DrinkLogged(this.drink);

  final Drink drink;
}

final class DiaryEntryRemoved extends UserDataEvent {
  const DiaryEntryRemoved(this.entry);

  final DiaryEntry entry;
}

class DiaryBloc extends UserDataBloc<Diary> {
  DiaryBloc(this._diary) : super(const Diary());

  final DiaryRepository _diary;

  @override
  Future<Diary> load(String username) => _diary.load(username);

  @override
  Future<void> apply(String username, UserDataEvent event) async {
    switch (event) {
      case DrinkLogged(:final drink):
        await _diary.add(
          username,
          name: drink.name,
          caffeineMg: drink.caffeineMg,
        );
      case DiaryEntryRemoved(:final entry):
        await _diary.remove(username, entry.id);
    }
  }
}
