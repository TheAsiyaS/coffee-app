import '../../../core/bloc/user_data_bloc.dart';
import '../../../core/error/app_exception.dart';
import '../../menu/domain/coffee.dart';
import '../domain/cart.dart';
import '../domain/cart_repository.dart';

final class CartItemAdded extends UserDataEvent {
  const CartItemAdded(this.coffee);

  final Coffee coffee;
}

/// Adds [change] to the quantity. At 0, the coffee leaves the cart.
final class CartQuantityChanged extends UserDataEvent {
  const CartQuantityChanged(this.coffee, this.change);

  final Coffee coffee;
  final int change;
}

final class CartItemRemoved extends UserDataEvent {
  const CartItemRemoved(this.coffee);

  final Coffee coffee;
}

/// Orders everything in the cart.
final class CartOrdered extends UserDataEvent {
  const CartOrdered();
}

/// "Buy now": orders one coffee and leaves the cart as it is.
final class CoffeeBought extends UserDataEvent {
  const CoffeeBought(this.coffee);

  final Coffee coffee;
}

final class OrderRemoved extends UserDataEvent {
  const OrderRemoved(this.order);

  final Order order;
}

class CartBloc extends UserDataBloc<CartData> {
  CartBloc(this._cart) : super(const CartData());

  static const maxQuantity = 20;

  final CartRepository _cart;

  @override
  Future<CartData> load(String username) => _cart.load(username);

  @override
  Future<void> apply(String username, UserDataEvent event) async {
    switch (event) {
      case CartItemAdded(:final coffee):
        _checkCanOrder(coffee);
        await _setQuantity(username, coffee, _quantityOf(coffee) + 1);
      case CartQuantityChanged(:final coffee, :final change):
        await _setQuantity(username, coffee, _quantityOf(coffee) + change);
      case CartItemRemoved(:final coffee):
        await _setQuantity(username, coffee, 0);
      case CartOrdered():
        final items = state.data.items;
        if (items.isEmpty) return;
        await _cart.placeOrder(username, items, emptyCart: true);
      case CoffeeBought(:final coffee):
        _checkCanOrder(coffee);
        await _cart.placeOrder(username, [
          CartItem(coffee, 1),
        ], emptyCart: false);
      case OrderRemoved(:final order):
        await _cart.removeOrder(username, order.id);
    }
  }

  int _quantityOf(Coffee coffee) =>
      state.data.items
          .where((item) => item.coffee == coffee)
          .firstOrNull
          ?.quantity ??
      0;

  Future<void> _setQuantity(String username, Coffee coffee, int quantity) =>
      _cart.setQuantity(username, coffee.id, quantity.clamp(0, maxQuantity));

  static void _checkCanOrder(Coffee coffee) {
    if (!coffee.brand.canOrder) {
      throw AppException('${coffee.brand.label} cannot be ordered here.');
    }
  }
}
