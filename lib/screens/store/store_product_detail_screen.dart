import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/api_config.dart';
import '../../constants/store_constants.dart';
import '../../models/store_product.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/store/store_app_bar.dart';
import '../../widgets/store/store_detail_image.dart';
import '../../widgets/store/store_detail_footer.dart';
import 'store_cart_screen.dart';

class StoreProductDetailScreen extends StatefulWidget {
  const StoreProductDetailScreen({
    super.key,
    required this.product,
    required this.tag,
  });

  final StoreProduct product;
  final String tag;

  @override
  State<StoreProductDetailScreen> createState() => _StoreProductDetailScreenState();
}

class _StoreProductDetailScreenState extends State<StoreProductDetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final imageUrl = ApiConfig.imageUrl(product.image);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color.fromRGBO(245, 245, 245, 1),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.3,
                    child: Row(
                      children: [
                        const Expanded(child: SizedBox()),
                        Expanded(
                          child: Container(
                            color: StoreConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StoreAppBar(
                          onCartTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const StoreCartScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30.0),
                        StoreDetailImage(
                          imageUrl: imageUrl,
                          tag: widget.tag,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                textAlign: TextAlign.right,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: product.brand.isNotEmpty
                                          ? '${product.brand} '
                                          : '',
                                      style: const TextStyle(
                                        height: 2.5,
                                        fontSize: 28.0,
                                        fontWeight: FontWeight.w600,
                                        color: Color.fromRGBO(34, 34, 34, 1),
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${product.name}${product.model.isNotEmpty ? ' - ${product.model}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 28.0,
                                        color: Color.fromRGBO(34, 34, 34, 1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5.0),
                              Text(
                                product.category,
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(
                                height: 90.0,
                                child: Row(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(right: 15.0),
                                      height: 60.0,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(
                                          color: const Color.fromRGBO(
                                              230, 230, 230, 1),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              setState(() => quantity += 1);
                                            },
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: 90.0,
                                              padding: const EdgeInsets
                                                  .symmetric(horizontal: 16.0),
                                              child: const Text(
                                                '+',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 24.0,
                                                  color: Color.fromRGBO(
                                                      34, 34, 34, 1),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16.0),
                                            child: Text(
                                              '$quantity',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 24.0,
                                                color: Color.fromRGBO(
                                                    34, 34, 34, 1),
                                              ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                quantity =
                                                    quantity > 1 ? quantity - 1 : 1;
                                              });
                                            },
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: 90.0,
                                              padding: const EdgeInsets
                                                  .symmetric(horizontal: 16.0),
                                              child: const Text(
                                                '-',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 24.0,
                                                  color: Color.fromRGBO(
                                                      34, 34, 34, 1),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${(product.price * quantity).toStringAsFixed(0)} افغانی',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 24.0,
                                        color: Color.fromRGBO(34, 34, 34, 1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                product.description,
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.grey,
                                  height: 1.40,
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              StoreDetailFooter(
                                onAddToCart: () {
                                  context.read<CartProvider>().add(
                                        product,
                                        quantity,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('به سبد اضافه شد')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
