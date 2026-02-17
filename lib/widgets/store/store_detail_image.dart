import 'package:flutter/material.dart';

class StoreDetailImage extends StatelessWidget {
  const StoreDetailImage({
    super.key,
    required this.imageUrl,
    required this.tag,
    this.assetImage,
  });

  final String imageUrl;
  final String tag;
  final String? assetImage;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24.0),
          height: MediaQuery.of(context).size.height * 0.38,
          width: MediaQuery.of(context).size.width * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _placeholder(),
                )
              : (assetImage != null && assetImage!.isNotEmpty)
                  ? Image.asset(assetImage!, fit: BoxFit.contain)
                  : _placeholder(),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return const Icon(Icons.watch, size: 80, color: Colors.grey);
  }
}
