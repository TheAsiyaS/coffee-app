abstract interface class RatingsRepository {
  /// The stars that [username] gave, by coffee id.
  Future<Map<String, int>> load(String username);

  Future<void> rate(String username, String coffeeId, int stars);
}
