import 'package:flutter/material.dart';
import '../../constants/store_constants.dart';

class StoreDetailFooter extends StatelessWidget {
  const StoreDetailFooter({
    super.key,
    this.onWishlistTap,
    required this.onAddToCart,
  });

  final VoidCallback? onWishlistTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onWishlistTap ?? () {},
          child: Container(
            margin: const EdgeInsets.only(right: 15.0),
            width: 60.0,
            height: 60.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: const Color.fromRGBO(230, 230, 230, 1)),
            ),
            child: const Icon(Icons.favorite_border),
          ),
        ),
        Expanded(
          child: InkWell(
            onTap: onAddToCart,
            child: Container(
              margin: const EdgeInsets.only(right: 15.0),
              height: 60.0,
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              decoration: BoxDecoration(
                color: StoreConstants.primaryColor,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: const Color.fromRGBO(230, 230, 230, 1)),
              ),
              child: const Center(
                child: Text(
                  'افزودن به سبد',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
