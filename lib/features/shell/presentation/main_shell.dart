import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/presentation/account_page.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../cart/presentation/cart_page.dart';
import '../../diary/presentation/diary_page.dart';
import '../../favourites/presentation/favourites_page.dart';
import '../../menu/presentation/home_page.dart';

enum _Section {
  home('Home', Icons.home),
  cart('Cart', Icons.shopping_cart),
  favourites('Favourites', Icons.favorite),
  diary('Diary', Icons.coffee),
  account('Account', Icons.person);

  const _Section(this.label, this.icon);

  final String label;
  final IconData icon;

  Widget get page => switch (this) {
    home => const HomePage(),
    cart => const CartPage(),
    favourites => const FavouritesPage(),
    diary => const DiaryPage(),
    account => const AccountPage(),
  };
}

/// The main sections. Phones switch between them with a bar at the bottom,
/// wider screens with a rail at the side.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _railWidth = 700;

  final _pageKey = GlobalKey();
  _Section _section = _Section.home;

  void _select(int index) => setState(() => _section = _Section.values[index]);

  @override
  Widget build(BuildContext context) {
    final useRail = MediaQuery.sizeOf(context).width >= _railWidth;
    // The key keeps the page's state when the window is resized.
    final page = KeyedSubtree(key: _pageKey, child: _section.page);
    if (!useRail) {
      return Scaffold(
        body: page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _section.index,
          onDestinationSelected: _select,
          destinations: [
            for (final section in _Section.values)
              NavigationDestination(
                icon: _SectionIcon(section),
                label: section.label,
              ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            child: NavigationRail(
              selectedIndex: _section.index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              scrollable: true,
              destinations: [
                for (final section in _Section.values)
                  NavigationRailDestination(
                    icon: _SectionIcon(section),
                    label: Text(section.label),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: page),
        ],
      ),
    );
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon(this.section);

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(section.icon);
    if (section != _Section.cart) return icon;
    final count = context.select<CartBloc, int>(
      (bloc) => bloc.state.data.count,
    );
    return Badge(isLabelVisible: count > 0, label: Text('$count'), child: icon);
  }
}
