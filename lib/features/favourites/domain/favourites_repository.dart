abstract interface class FavouritesRepository {
  /// The ids of the coffees that [username] likes.
  Future<Set<String>> load(String username);

  Future<void> add(String username, String coffeeId);

  Future<void> remove(String username, String coffeeId);
}
