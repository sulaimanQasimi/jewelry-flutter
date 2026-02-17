import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/store_constants.dart';
import '../../providers/cart_provider.dart';

class StoreHomeOptions extends StatelessWidget {
  const StoreHomeOptions({
    super.key,
    this.onSearchTap,
    this.onFilterTap,
    this.onCartTap,
  });

  final VoidCallback? onSearchTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onCartTap;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Row(
      children: [
        InkWell(
          onTap: onSearchTap ?? () {},
          child: Container(
            width: 60.0,
            height: 60.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: const Color.fromRGBO(230, 230, 230, 1)),
            ),
            child: const Icon(Icons.search),
          ),
        ),
        const SizedBox(width: 15.0),
        InkWell(
          onTap: onFilterTap ?? () {},
          child: Container(
            width: 60.0,
            height: 60.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: const Color.fromRGBO(230, 230, 230, 1)),
            ),
            child: const Icon(Icons.tune),
          ),
        ),
        const SizedBox(width: 15.0),
        InkWell(
          onTap: onCartTap ?? () {},
          child: Container(
            width: 120.0,
            height: 60.0,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            decoration: BoxDecoration(
              color: StoreConstants.primaryColor,
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: const Color.fromRGBO(230, 230, 230, 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'سبد',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.0,
                  ),
                ),
                Container(
                  width: 30.0,
                  height: 30.0,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${cart.count}',
                      style: const TextStyle(
                        color: StoreConstants.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
