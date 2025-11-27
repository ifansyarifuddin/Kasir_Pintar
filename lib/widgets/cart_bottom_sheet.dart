import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import 'cart_item.dart';

class CartBottomSheet extends StatelessWidget {
  final CartProvider cartProvider;
  final VoidCallback? onCheckout;

  const CartBottomSheet({
    super.key,
    required this.cartProvider,
    this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'Cart (${cartProvider.totalQuantity} items)',
                      style: AppTextStyles.heading4,
                    ),
                    const Spacer(),
                    if (cartProvider.items.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          cartProvider.clearCart();
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Clear All',
                          style: AppTextStyles.buttonMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Cart Items
              Expanded(
                child: cartProvider.items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 64,
                              color: AppColors.textSecondaryLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Your cart is empty',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: cartProvider.items.length,
                        itemBuilder: (context, index) {
                          final cartItem = cartProvider.items[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CartItem(
                              productName: cartItem.product.name,
                              productImage: cartItem.product.imageUrl,
                              price: cartItem.product.price,
                              quantity: cartItem.quantity,
                              onIncrement: () => cartProvider.incrementQuantity(cartItem.product),
                              onDecrement: () => cartProvider.decrementQuantity(cartItem.product),
                              onRemove: () => cartProvider.removeItem(cartItem.product),
                            ),
                          );
                        },
                      ),
              ),

              // Summary and Checkout
              if (cartProvider.items.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    border: Border(
                      top: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Calculations
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal', style: AppTextStyles.bodyMedium),
                          Text(
                            '\$${cartProvider.subtotal.toStringAsFixed(2)}',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tax (10%)', style: AppTextStyles.bodyMedium),
                          Text(
                            '\$${cartProvider.tax.toStringAsFixed(2)}',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: AppTextStyles.heading4.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${cartProvider.total.toStringAsFixed(2)}',
                            style: AppTextStyles.heading4.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onCheckout,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}