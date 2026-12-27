import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/data_view.dart';
import '../../matcher/presentation/matcher_page.dart';
import '../../products/presentation/products_page.dart';
import '../domain/brand.dart';
import 'coffee_grid.dart';
import 'menu_bloc.dart';

/// The menu: a photo with the search field, and a tab for each brand.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// Null is the tab with every brand.
  static const List<Brand?> _tabs = [null, ...Brand.values];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => MatcherPage.open(context),
          backgroundColor: AppColors.goldLight,
          foregroundColor: Colors.black,
          icon: const Icon(Icons.auto_awesome),
          label: Text(
            'Find my coffee',
            // Very large text would push the button off a small screen.
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
          ),
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: const _Header(tabs: _tabs),
            ),
          ],
          body: TabBarView(
            children: [for (final brand in _tabs) _BrandTab(brand)],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.tabs});

  final List<Brand?> tabs;

  @override
  Widget build(BuildContext context) {
    // Half the screen at most, so the first coffees are visible too.
    final smallest = 216 + MediaQuery.textScalerOf(context).scale(24);
    final height = MediaQuery.sizeOf(context).height / 2;
    return SliverAppBar(
      pinned: true,
      expandedHeight: height.clamp(smallest, smallest + 160),
      leading: IconButton(
        tooltip: 'Coffee in shops',
        onPressed: () => ProductsPage.open(context),
        style: IconButton.styleFrom(backgroundColor: AppColors.glass),
        icon: const Icon(Icons.grid_view_rounded, color: Colors.white),
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 22,
            backgroundImage: AssetImage('assets/images/avatar.jpg'),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/home_hero.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black26, Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 64, 16, 60),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              'Find The Best COFFEE\n'
                              'For You From\n'
                              'COFFEE HOUSE',
                              style: AppText.headline,
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        _SearchField(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottom: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        tabs: [for (final brand in tabs) Tab(text: brand?.label ?? 'All')],
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final _controller = TextEditingController(
    text: context.read<MenuBloc>().state.query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) =>
      context.read<MenuBloc>().add(MenuSearched(query));

  @override
  Widget build(BuildContext context) {
    final hasQuery = context.select<MenuBloc, bool>(
      (bloc) => bloc.state.query.isNotEmpty,
    );
    return TextField(
      controller: _controller,
      onChanged: _search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.glass,
        hintText: 'Find new tastes',
        hintStyle: const TextStyle(color: Colors.white),
        prefixIcon: const Icon(Icons.search, color: Colors.white),
        suffixIcon: hasQuery
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _controller.clear();
                  _search('');
                },
                icon: const Icon(Icons.close),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _BrandTab extends StatelessWidget {
  const _BrandTab(this.brand);

  final Brand? brand;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MenuBloc>().state;
    final coffees = state.from(brand);
    final notice = brand?.orderingNotice;
    return CustomScrollView(
      key: PageStorageKey(brand),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        if (notice != null) SliverToBoxAdapter(child: OrderingNotice(notice)),
        if (coffees.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: Icons.search_off,
              message:
                  'No coffee matches "${state.query}"'
                  '${brand == null ? '' : ' at ${brand!.label}'}.',
            ),
          )
        else
          CoffeeGrid(coffees: coffees),
      ],
    );
  }
}

/// Says why a brand cannot be ordered.
class OrderingNotice extends StatelessWidget {
  const OrderingNotice(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.gold),
          const SizedBox(width: 8),
          Flexible(child: Text(text, style: AppText.muted)),
        ],
      ),
    );
  }
}
