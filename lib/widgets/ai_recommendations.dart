import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/app_text_styles.dart';
import 'product_card.dart';

class AIRecommendations extends StatelessWidget {
  final List<Product> recommendations;
  final Function(Product)? onProductTap;
  final Function(Product)? onAddToCart;

  const AIRecommendations({
    super.key,
    required this.recommendations,
    this.onProductTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.smart_toy,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'AI Recommendations',
                style: AppTextStyles.heading4,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              final product = recommendations[index];
              return Container(
                width: 160,
                margin: EdgeInsets.only(
                  right: index == recommendations.length - 1 ? 0 : 12,
                ),
                child: ProductCard(
                  name: product.name,
                  imageUrl: product.imageUrl,
                  price: product.price,
                  category: product.category,
                  isAvailable: product.isAvailable,
                  onTap: () => onProductTap?.call(product),
                  onAddToCart: product.isAvailable ? () => onAddToCart?.call(product) : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}