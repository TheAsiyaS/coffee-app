import 'package:equatable/equatable.dart';

import '../../menu/domain/coffee.dart';

class CartItem extends Equatable {
  const CartItem(this.coffee, this.quantity);

  final Coffee coffee;
  final int quantity;

  int get total => coffee.price * quantity;

  @override
  List<Object?> get props => [coffee, quantity];
}

class OrderLine extends Equatable {
  const OrderLine({
    required this.coffeeId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  final String coffeeId;
  final String name;
  final int unitPrice;
  final int quantity;

  @override
  List<Object?> get props => [coffeeId, name, unitPrice, quantity];
}

class Order extends Equatable {
  const Order({required this.id, required this.placedAt, required this.lines});

  final int id;
  final DateTime placedAt;
  final List<OrderLine> lines;

  int get total =>
      lines.fold(0, (sum, line) => sum + line.unitPrice * line.quantity);

  @override
  List<Object?> get props => [id, placedAt, lines];
}

/// What is in the cart now, and what was ordered before.
class CartData extends Equatable {
  const CartData({this.items = const [], this.orders = const []});

  final List<CartItem> items;

  /// Newest first.
  final List<Order> orders;

  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  int get total => items.fold(0, (sum, item) => sum + item.total);

  @override
  List<Object?> get props => [items, orders];
}
