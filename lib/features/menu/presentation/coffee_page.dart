import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../diary/presentation/diary_bloc.dart';
import '../../favourites/presentation/favourite_button.dart';
import '../../ratings/presentation/star_rating.dart';
import '../domain/coffee.dart';
import '../domain/drink.dart';
import 'home_page.dart';

/// One coffee: what it is, how to order it and how to make it.
class CoffeePage extends StatelessWidget {
  const CoffeePage({required this.coffee, super.key});

  static Future<void> open(BuildContext context, Coffee coffee) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CoffeePage(coffee: coffee)));

  /// From this width, the photo stands next to the text.
  static const _wideWidth = 800;

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final photo = Image.asset(
      coffee.image,
      fit: BoxFit.cover,
      semanticLabel: '${coffee.name} from ${coffee.brand.label}',
    );
    if (size.width >= _wideWidth) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: const _BackButton(),
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: photo),
            Expanded(
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: _Details(coffee),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: size.height * 0.45,
            pinned: true,
            leading: const _BackButton(),
            flexibleSpace: FlexibleSpaceBar(background: photo),
          ),
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ContentWidth(child: _Details(coffee)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: BackButton(
        color: Colors.white,
        style: IconButton.styleFrom(backgroundColor: Colors.black54),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.coffee);

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final drink = coffee.drink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('From ${coffee.brand.label}', style: AppText.script),
        Row(
          children: [
            Expanded(child: Text(coffee.name, style: AppText.headline)),
            Text(
              formatPrice(coffee.price),
              style: AppText.headline.copyWith(color: AppColors.goldLight),
            ),
            FavouriteButton(coffeeId: coffee.id),
          ],
        ),
        const SizedBox(height: 8),
        Text(drink.description, style: AppText.muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final trait in drink.traits) _Tag(trait),
            _Tag('About ${drink.caffeineMg} mg caffeine'),
          ],
        ),
        const SizedBox(height: 8),
        StarRating(coffeeId: coffee.id),
        const SizedBox(height: 16),
        _OrderButtons(coffee),
        const Divider(height: 48),
        _Recipe(drink),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(text),
      ),
    );
  }
}

class _OrderButtons extends StatelessWidget {
  const _OrderButtons(this.coffee);

  final Coffee coffee;

  void _add(BuildContext context) {
    context.read<CartBloc>().add(CartItemAdded(coffee));
    _say(context, '${coffee.name} is in your cart.');
  }

  void _buy(BuildContext context) {
    context.read<CartBloc>().add(CoffeeBought(coffee));
    _say(context, 'Demo order saved. You did not pay anything.');
  }

  void _log(BuildContext context) {
    context.read<DiaryBloc>().add(DrinkLogged(coffee.drink));
    _say(context, '${coffee.drink.caffeineMg} mg added to your diary.');
  }

  void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final notice = coffee.brand.orderingNotice;
    final canOrder = notice == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: canOrder ? () => _add(context) : null,
              child: const Text('Add to cart'),
            ),
            FilledButton(
              onPressed: canOrder ? () => _buy(context) : null,
              child: const Text('Buy now'),
            ),
            OutlinedButton.icon(
              onPressed: () => _log(context),
              icon: const Icon(Icons.coffee),
              label: const Text('I drank this'),
            ),
          ],
        ),
        if (notice != null) OrderingNotice(notice),
      ],
    );
  }
}

class _Recipe extends StatelessWidget {
  const _Recipe(this.drink);

  final Drink drink;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Make it at home', style: AppText.title),
        const SizedBox(height: 12),
        for (final ingredient in drink.ingredients) _line('•', ingredient),
        const SizedBox(height: 12),
        for (final (index, step) in drink.steps.indexed)
          _line('${index + 1}.', step),
        const SizedBox(height: 12),
        const Text(
          'The caffeine is an estimate for this recipe. Cafés use other sizes.',
          style: AppText.muted,
        ),
      ],
    );
  }

  static Widget _line(String mark, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          child: Text(mark, style: const TextStyle(color: AppColors.gold)),
        ),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
