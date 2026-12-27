import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/brand.dart';
import '../domain/coffee.dart';
import '../domain/menu_repository.dart';

final class MenuSearched {
  const MenuSearched(this.query);

  final String query;
}

class MenuState extends Equatable {
  const MenuState(this.coffees, {this.query = ''});

  /// The coffees that match [query], from every brand.
  final List<Coffee> coffees;
  final String query;

  /// All brands when [brand] is null.
  List<Coffee> from(Brand? brand) => brand == null
      ? coffees
      : [
          for (final coffee in coffees)
            if (coffee.brand == brand) coffee,
        ];

  @override
  List<Object?> get props => [coffees, query];
}

class MenuBloc extends Bloc<MenuSearched, MenuState> {
  MenuBloc(this._menu) : super(MenuState(_menu.coffees)) {
    on<MenuSearched>((event, emit) {
      final query = event.query.trim();
      emit(MenuState(_search(query), query: query));
    });
  }

  final MenuRepository _menu;

  /// Every word must appear in the name, brand, description or traits.
  List<Coffee> _search(String query) {
    final words = _plain(query).split(RegExp(r'\s+'));
    return [
      for (final coffee in _menu.coffees)
        if (words.every(_plain(_searchText(coffee)).contains)) coffee,
    ];
  }

  static String _searchText(Coffee coffee) => [
    coffee.name,
    coffee.brand.label,
    coffee.drink.description,
    ...coffee.drink.traits,
  ].join(' ');

  /// So "cafe" finds "Café", and "peets" finds "Peet's".
  static String _plain(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[éè]'), 'e')
      .replaceAll(RegExp("['’]"), '');
}
