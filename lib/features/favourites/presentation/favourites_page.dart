import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/user_data_view.dart';
import '../../menu/domain/menu_repository.dart';
import '../../menu/presentation/coffee_grid.dart';
import 'favourites_bloc.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = context.read<MenuRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: UserDataView<FavouritesBloc, Set<String>>(
        isEmpty: (ids) => ids.isEmpty,
        emptyIcon: Icons.favorite_border,
        emptyMessage: 'Tap the heart on a coffee to keep it here.',
        builder: (_, ids) => CustomScrollView(
          slivers: [
            CoffeeGrid(coffees: [for (final id in ids) ?menu.find(id)]),
          ],
        ),
      ),
    );
  }
}
