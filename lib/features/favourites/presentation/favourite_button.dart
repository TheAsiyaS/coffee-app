import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import 'favourites_bloc.dart';

/// A heart that adds a coffee to the favourites, or takes it out.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({required this.coffeeId, super.key});

  final String coffeeId;

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.select<FavouritesBloc, bool>(
      (bloc) => bloc.state.data.contains(coffeeId),
    );
    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      onPressed: () =>
          context.read<FavouritesBloc>().add(FavouriteToggled(coffeeId)),
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: AppColors.gold,
      ),
    );
  }
}
