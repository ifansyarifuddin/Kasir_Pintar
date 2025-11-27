import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/responsive.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final Function(Product)? onProductTap;
  final Function(Product)? onAddToCart;

  const ProductGrid({
    super.key,
    required this.products,
    this.onProductTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.gridCrossAxisCount(context),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75, // Adjust for card proportions
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          name: product.name,
          imageUrl: product.imageUrl,
          price: product.price,
          category: product.category,
          isAvailable: product.isAvailable,
          onTap: () => onProductTap?.call(product),
          onAddToCart: product.isAvailable ? () => onAddToCart?.call(product) : null,
        );
      },
    );
  }
}