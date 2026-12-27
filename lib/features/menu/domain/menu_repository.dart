import 'coffee.dart';

abstract interface class MenuRepository {
  List<Coffee> get coffees;

  /// Null when a saved coffee is no longer on the menu.
  Coffee? find(String id);
}
