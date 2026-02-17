import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../config/api_config.dart';
import '../../constants/store_constants.dart';
import '../../models/store_product.dart';
import '../../providers/store_provider.dart';
import '../../widgets/store/store_app_bar.dart';
import '../../widgets/store/store_home_options.dart';
import 'store_product_detail_screen.dart';
import 'store_cart_screen.dart';

class StoreListScreen extends StatefulWidget {
  const StoreListScreen({super.key});

  @override
  State<StoreListScreen> createState() => _StoreListScreenState();
}

class _StoreListScreenState extends State<StoreListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color.fromRGBO(245, 245, 245, 1),
        body: SafeArea(
          child: Consumer<StoreProvider>(
            builder: (context, store, _) {
              if (store.loading && store.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              return SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StoreAppBar(
                        onCartTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const StoreCartScreen(inShell: false),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50.0),
                      RichText(
                        textAlign: TextAlign.right,
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'دنیای\n',
                              style: TextStyle(
                                height: 2.5,
                                fontSize: 28.0,
                                fontWeight: FontWeight.w600,
                                color: Color.fromRGBO(34, 34, 34, 1),
                              ),
                            ),
                            TextSpan(
                              text: 'لوکس',
                              style: TextStyle(
                                fontSize: 28.0,
                                color: Color.fromRGBO(34, 34, 34, 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50.0),
                      StoreHomeOptions(
                        onCartTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const StoreCartScreen(inShell: false),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30.0),
                      if (store.error != null)
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            store.error!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (store.products.isEmpty && !store.loading)
                        const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(
                            child: Text('محصولی یافت نشد'),
                          ),
                        )
                      else
                        StaggeredGridView.countBuilder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          crossAxisCount: 4,
                          itemCount: store.products.length,
                          itemBuilder: (context, index) {
                            final product = store.products[index];
                            return _ProductCard(
                              product: product,
                              tag: 'store-${product.id}',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => StoreProductDetailScreen(
                                    product: product,
                                    tag: 'store-${product.id}',
                                  ),
                                ),
                              ),
                            );
                          },
                          staggeredTileBuilder: (int index) =>
                              StaggeredTile.count(2, index.isEven ? 3 : 2),
                          mainAxisSpacing: 10.0,
                          crossAxisSpacing: 10.0,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.tag,
    required this.onTap,
  });

  final StoreProduct product;
  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = ApiConfig.imageUrl(product.image);
    return Hero(
      tag: tag,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Column(
            children: [
              Expanded(
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.diamond_outlined,
                          size: 48,
                          color: StoreConstants.primaryColor,
                        ),
                      )
                    : const Icon(
                        Icons.diamond_outlined,
                        size: 48,
                        color: StoreConstants.primaryColor,
                      ),
              ),
              Text(
                product.brand.isNotEmpty ? product.brand : product.category,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.0),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3.0),
              Text(
                product.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.0),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
