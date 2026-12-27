import 'package:sqflite/sqflite.dart';

import '../../menu/domain/menu_repository.dart';
import '../domain/cart.dart';
import '../domain/cart_repository.dart';

class LocalCartRepository implements CartRepository {
  const LocalCartRepository(this._db, this._menu);

  final Database _db;
  final MenuRepository _menu;

  @override
  Future<CartData> load(String username) async {
    final cartRows = await _db.query(
      'cart_items',
      where: 'username = ?',
      whereArgs: [username],
      orderBy: 'rowid',
    );
    final orderRows = await _db.rawQuery(
      '''
      SELECT orders.id, placed_at, coffee_id, name, unit_price, quantity
      FROM orders JOIN order_lines ON order_id = orders.id
      WHERE username = ?
      ORDER BY placed_at DESC, orders.id DESC, order_lines.rowid
      ''',
      [username],
    );

    final orders = <int, Order>{};
    for (final row in orderRows) {
      final id = row['id']! as int;
      final order = orders.putIfAbsent(
        id,
        () => Order(
          id: id,
          placedAt: DateTime.fromMillisecondsSinceEpoch(
            row['placed_at']! as int,
          ),
          lines: [],
        ),
      );
      order.lines.add(
        OrderLine(
          coffeeId: row['coffee_id']! as String,
          name: row['name']! as String,
          unitPrice: row['unit_price']! as int,
          quantity: row['quantity']! as int,
        ),
      );
    }

    return CartData(
      items: [
        for (final row in cartRows)
          if (_menu.find(row['coffee_id']! as String) case final coffee?)
            CartItem(coffee, row['quantity']! as int),
      ],
      orders: orders.values.toList(),
    );
  }

  @override
  Future<void> setQuantity(String username, String coffeeId, int quantity) {
    if (quantity <= 0) {
      return _db.delete(
        'cart_items',
        where: 'username = ? AND coffee_id = ?',
        whereArgs: [username, coffeeId],
      );
    }
    return _db.rawInsert(
      '''
      INSERT INTO cart_items (username, coffee_id, quantity) VALUES (?, ?, ?)
      ON CONFLICT (username, coffee_id) DO UPDATE SET quantity = excluded.quantity
      ''',
      [username, coffeeId, quantity],
    );
  }

  @override
  Future<void> placeOrder(
    String username,
    List<CartItem> items, {
    required bool emptyCart,
  }) {
    // All or nothing: the cart is only emptied when the order is saved.
    return _db.transaction((txn) async {
      final orderId = await txn.insert('orders', {
        'username': username,
        'placed_at': DateTime.now().millisecondsSinceEpoch,
      });
      for (final item in items) {
        await txn.insert('order_lines', {
          'order_id': orderId,
          'coffee_id': item.coffee.id,
          'name': item.coffee.name,
          'unit_price': item.coffee.price,
          'quantity': item.quantity,
        });
      }
      if (emptyCart) {
        await txn.delete(
          'cart_items',
          where: 'username = ?',
          whereArgs: [username],
        );
      }
    });
  }

  @override
  Future<void> removeOrder(String username, int orderId) => _db.delete(
    'orders',
    where: 'username = ? AND id = ?',
    whereArgs: [username, orderId],
  );
}
