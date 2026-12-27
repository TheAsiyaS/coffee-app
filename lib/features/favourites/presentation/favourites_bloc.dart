import '../../../core/bloc/user_data_bloc.dart';
import '../domain/favourites_repository.dart';

final class FavouriteToggled extends UserDataEvent {
  const FavouriteToggled(this.coffeeId);

  final String coffeeId;
}

/// Keeps the ids of the coffees that the user likes.
class FavouritesBloc extends UserDataBloc<Set<String>> {
  FavouritesBloc(this._favourites) : super(const {});

  final FavouritesRepository _favourites;

  @override
  Future<Set<String>> load(String username) => _favourites.load(username);

  @override
  Future<void> apply(String username, UserDataEvent event) async {
    if (event is! FavouriteToggled) return;
    if (state.data.contains(event.coffeeId)) {
      await _favourites.remove(username, event.coffeeId);
    } else {
      await _favourites.add(username, event.coffeeId);
    }
  }
}
