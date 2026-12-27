import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/bloc/data_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/open_link.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/data_view.dart';
import '../../menu/domain/brand.dart';
import '../domain/product.dart';
import 'products_bloc.dart';

/// Packaged coffees that shops sell, by brand.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (context) =>
            ProductsBloc(context.read<ProductsRepository>())
              ..add(const ProductsRequested(_firstBrand)),
        child: const ProductsPage(),
      ),
    ),
  );

  static const _firstBrand = Brand.peets;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  Brand _brand = ProductsPage._firstBrand;

  void _show(Brand brand) {
    setState(() => _brand = brand);
    context.read<ProductsBloc>().add(ProductsRequested(brand));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coffee in shops')),
      body: ContentWidth(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 8,
                children: [
                  for (final brand in Brand.values)
                    if (brand != Brand.house)
                      ChoiceChip(
                        label: Text(brand.label),
                        selected: brand == _brand,
                        onSelected: (_) => _show(brand),
                      ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ProductsBloc, DataState<List<Product>>>(
                builder: (_, state) => DataView(
                  state: state,
                  onRetry: () => _show(_brand),
                  emptyMessage: 'No packaged coffee found for ${_brand.label}.',
                  builder: (_, products) => _ProductList(products),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList(this.products);

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: products.length + 1,
      itemBuilder: (_, index) => index == products.length
          ? const _Credit()
          : Card(
              clipBehavior: Clip.antiAlias,
              child: _ProductTile(products[index]),
            ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final score = product.nutriScore;
    final facts = [
      ?product.quantity,
      if (score != null) 'Nutri-Score $score',
    ].join(' · ');
    return ExpansionTile(
      shape: const Border(),
      leading: SizedBox.square(dimension: 56, child: _picture()),
      title: Text(product.name),
      subtitle: facts.isEmpty ? null : Text(facts, style: AppText.muted),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.ingredients ?? 'The ingredients are not in the database yet.',
        ),
        TextButton.icon(
          onPressed: () => openLink(context, product.sourceUrl),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: const Text('See it on Open Food Facts'),
        ),
      ],
    );
  }

  Widget _picture() {
    const placeholder = Icon(Icons.coffee, color: AppColors.gold);
    final url = product.imageUrl;
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// The licence of the data and photos requires this.
class _Credit extends StatelessWidget {
  const _Credit();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          const Text(
            'Volunteers write this data, so it can be wrong. Check the package '
            'if you have an allergy.',
            textAlign: TextAlign.center,
            style: AppText.muted,
          ),
          TextButton(
            onPressed: () =>
                openLink(context, 'https://world.openfoodfacts.org'),
            child: const Text(
              'Data: Open Food Facts (ODbL). Photos: CC BY-SA.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
