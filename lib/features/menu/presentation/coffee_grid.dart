import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../favourites/presentation/favourite_button.dart';
import '../domain/coffee.dart';
import 'coffee_page.dart';

/// A sliver with coffee cards. Wider screens get more columns.
class CoffeeGrid extends StatelessWidget {
  const CoffeeGrid({required this.coffees, super.key});

  static const _maxWidth = 1100.0;

  final List<Coffee> coffees;

  @override
  Widget build(BuildContext context) {
    // Larger text needs taller cards.
    final textHeight = MediaQuery.textScalerOf(context).scale(88);
    return SliverLayoutBuilder(
      builder: (_, constraints) {
        final side = (constraints.crossAxisExtent - _maxWidth) / 2;
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(
            side < 12 ? 12 : side,
            16,
            side < 12 ? 12 : side,
            96,
          ),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 230,
              mainAxisExtent: 160 + textHeight,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
            ),
            itemCount: coffees.length,
            itemBuilder: (_, index) => _CoffeeCard(coffees[index]),
          ),
        );
      },
    );
  }
}

/// A round photo that sticks out above a card.
class _CoffeeCard extends StatelessWidget {
  const _CoffeeCard(this.coffee);

  static const _photoSize = 104.0;

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Positioned.fill(
          top: _photoSize / 2,
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => CoffeePage.open(context, coffee),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    12,
                    _photoSize / 2 + 6,
                    4,
                    0,
                  ),
                  child: _details(),
                ),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: ClipOval(
            child: Image.asset(
              coffee.image,
              width: _photoSize,
              height: _photoSize,
              cacheHeight: 320,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          coffee.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Text(
          coffee.brand.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.gold),
        ),
        Expanded(
          child: Text(
            coffee.drink.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.muted.copyWith(fontSize: 13),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                formatPrice(coffee.price),
                maxLines: 1,
                style: AppText.title.copyWith(color: AppColors.goldLight),
              ),
            ),
            FavouriteButton(coffeeId: coffee.id),
          ],
        ),
      ],
    );
  }
}
