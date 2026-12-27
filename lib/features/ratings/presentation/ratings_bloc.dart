import '../../../core/bloc/user_data_bloc.dart';
import '../domain/ratings_repository.dart';

final class CoffeeRated extends UserDataEvent {
  const CoffeeRated(this.coffeeId, this.stars);

  final String coffeeId;
  final int stars;
}

/// Keeps the user's own ratings, by coffee id.
class RatingsBloc extends UserDataBloc<Map<String, int>> {
  RatingsBloc(this._ratings) : super(const {});

  final RatingsRepository _ratings;

  @override
  Future<Map<String, int>> load(String username) => _ratings.load(username);

  @override
  Future<void> apply(String username, UserDataEvent event) async {
    if (event is CoffeeRated) {
      await _ratings.rate(username, event.coffeeId, event.stars);
    }
  }
}
