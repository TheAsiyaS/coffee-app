import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'ratings_bloc.dart';

/// Five stars that save the user's own rating of a coffee.
class StarRating extends StatelessWidget {
  const StarRating({required this.coffeeId, super.key});

  final String coffeeId;

  @override
  Widget build(BuildContext context) {
    final stars =
        context.select<RatingsBloc, int?>(
          (bloc) => bloc.state.data[coffeeId],
        ) ??
        0;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            tooltip: star == 1 ? 'Rate 1 star' : 'Rate $star stars',
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                context.read<RatingsBloc>().add(CoffeeRated(coffeeId, star)),
            icon: Icon(
              star <= stars ? Icons.star : Icons.star_border,
              color: AppColors.gold,
            ),
          ),
        const SizedBox(width: 8),
        Text(
          stars == 0 ? 'Not rated yet' : 'Your rating: $stars of 5',
          style: AppText.muted,
        ),
      ],
    );
  }
}
