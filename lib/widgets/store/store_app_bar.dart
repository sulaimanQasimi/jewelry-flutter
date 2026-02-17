import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../constants/store_constants.dart';

class StoreAppBar extends StatelessWidget {
  const StoreAppBar({
    super.key,
    this.onMenuTap,
    this.onCartTap,
  });

  final VoidCallback? onMenuTap;
  final VoidCallback? onCartTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: SvgPicture.asset(
            'assets/svg/menu.svg',
            width: 12.0,
            height: 12.0,
          ),
          onPressed: onMenuTap ?? () => Scaffold.of(context).openDrawer(),
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined),
          onPressed: onCartTap,
        ),
      ],
    );
  }
}
