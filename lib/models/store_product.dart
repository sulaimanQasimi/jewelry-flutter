import 'product.dart';

/// Display model for the store UI, mapped from API [Product].
class StoreProduct {
  final int id;
  final String name;
  final String brand;
  final String image;
  final String description;
  final double price;
  final String category;
  final String model;

  StoreProduct({
    required this.id,
    required this.name,
    this.brand = '',
    this.image = '',
    this.description = '',
    required this.price,
    this.category = '',
    this.model = '',
  });

  factory StoreProduct.fromProduct(Product p) {
    return StoreProduct(
      id: p.id,
      name: p.productName ?? 'محصول',
      brand: p.type ?? '',
      image: p.image ?? '',
      description: 'گرم: ${p.gram ?? 0} | عیار: ${p.karat ?? 0}',
      price: (p.purchasePriceToAfn ?? 0).toDouble(),
      category: p.type ?? 'کالا',
      model: p.barcode ?? '',
    );
  }
}
