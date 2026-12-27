import 'cart.dart';

abstract interface class CartRepository {
  Future<CartData> load(String username);

  /// A [quantity] of 0 takes the coffee out of the cart.
  Future<void> setQuantity(String username, String coffeeId, int quantity);

  /// Saves [items] as an order. With [emptyCart], the cart is cleared too.
  Future<void> placeOrder(
    String username,
    List<CartItem> items, {
    required bool emptyCart,
  });

  Future<void> removeOrder(String username, int orderId);
}
