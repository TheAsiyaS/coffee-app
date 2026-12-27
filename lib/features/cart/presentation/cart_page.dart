import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/user_data_view.dart';
import '../../menu/domain/coffee.dart';
import '../../menu/presentation/coffee_page.dart';
import '../domain/cart.dart';
import 'cart_bloc.dart';

/// The cart and the earlier orders.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(text: 'Cart'),
              Tab(text: 'Orders'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            UserDataView<CartBloc, CartData>(
              isEmpty: (data) => data.items.isEmpty,
              emptyIcon: Icons.shopping_cart_outlined,
              emptyMessage: 'Your cart is empty. Add a coffee from the menu.',
              builder: (_, data) => _CartView(data),
            ),
            UserDataView<CartBloc, CartData>(
              isEmpty: (data) => data.orders.isEmpty,
              emptyIcon: Icons.receipt_long_outlined,
              emptyMessage: 'Your orders appear here.',
              builder: (_, data) => _OrdersView(data.orders),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartView extends StatelessWidget {
  const _CartView(this.cart);

  final CartData cart;

  void _order(BuildContext context) {
    context.read<CartBloc>().add(const CartOrdered());
    DefaultTabController.of(context).animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ContentWidth(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              separatorBuilder: (_, _) => const Divider(height: 24),
              itemBuilder: (_, index) => _CartTile(cart.items[index]),
            ),
          ),
        ),
        ColoredBox(
          color: AppColors.surface,
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total ${formatPrice(cart.total)}',
                        style: AppText.title,
                      ),
                      const Text(
                        'Demo order. No payment.',
                        style: AppText.muted,
                      ),
                    ],
                  ),
                  FilledButton(
                    onPressed: () => _order(context),
                    child: const Text('Place order'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile(this.item);

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final coffee = item.coffee;
    final bloc = context.read<CartBloc>();
    return Row(
      children: [
        GestureDetector(
          onTap: () => CoffeePage.open(context, coffee),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              coffee.image,
              width: 84,
              height: 96,
              cacheHeight: 300,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(coffee.name, style: AppText.title),
              Text(
                '${coffee.brand.label} · ${formatPrice(item.total)}',
                style: AppText.muted,
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'One less',
                    onPressed: () => bloc.add(CartQuantityChanged(coffee, -1)),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${item.quantity}', style: AppText.button),
                  IconButton(
                    tooltip: 'One more',
                    onPressed: item.quantity >= CartBloc.maxQuantity
                        ? null
                        : () => bloc.add(CartQuantityChanged(coffee, 1)),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Remove ${coffee.name}',
          onPressed: () => bloc.add(CartItemRemoved(coffee)),
          icon: const Icon(Icons.close, color: AppColors.gold),
        ),
      ],
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView(this.orders);

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              title: Text(
                [
                  for (final line in order.lines)
                    '${line.quantity} × ${line.name}',
                ].join(', '),
              ),
              subtitle: Text(
                '${formatDay(order.placedAt)}, ${formatTime(order.placedAt)}'
                ' · ${formatPrice(order.total)} · Demo order',
              ),
              trailing: IconButton(
                tooltip: 'Remove order',
                onPressed: () =>
                    context.read<CartBloc>().add(OrderRemoved(order)),
                icon: const Icon(Icons.close, color: AppColors.gold),
              ),
            ),
          );
        },
      ),
    );
  }
}
