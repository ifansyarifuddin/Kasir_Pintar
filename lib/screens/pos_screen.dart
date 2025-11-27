import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/app_text_styles.dart';
import '../utils/responsive.dart';
import '../widgets/search_bar.dart' as custom_search_bar;
import '../widgets/category_tabs.dart';
import '../widgets/product_grid.dart';
import '../widgets/ai_recommendations.dart';
import '../widgets/floating_cart_button.dart';
import '../widgets/cart_bottom_sheet.dart';
import 'base_screen.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedCategoryIndex = 0;

  // Sample data - in real app, this would come from providers/models
  final List<String> _categories = [
    'All',
    'Food & Beverages',
    'Snacks',
    'Household',
    'Personal Care',
    'Electronics',
  ];

  final List<Product> _allProducts = [
    Product(
      id: '1',
      name: 'Coca Cola',
      imageUrl: 'https://via.placeholder.com/150',
      price: 2.50,
      category: 'Food & Beverages',
      barcode: '123456789',
    ),
    Product(
      id: '2',
      name: 'Lays Potato Chips',
      imageUrl: 'https://via.placeholder.com/150',
      price: 1.75,
      category: 'Snacks',
      barcode: '987654321',
    ),
    Product(
      id: '3',
      name: 'Bread',
      imageUrl: 'https://via.placeholder.com/150',
      price: 3.00,
      category: 'Food & Beverages',
      barcode: '456789123',
    ),
    Product(
      id: '4',
      name: 'Milk',
      imageUrl: 'https://via.placeholder.com/150',
      price: 2.25,
      category: 'Food & Beverages',
      barcode: '789123456',
    ),
    Product(
      id: '5',
      name: 'Soap',
      imageUrl: 'https://via.placeholder.com/150',
      price: 1.50,
      category: 'Personal Care',
      barcode: '321654987',
    ),
    Product(
      id: '6',
      name: 'Toothpaste',
      imageUrl: 'https://via.placeholder.com/150',
      price: 2.00,
      category: 'Personal Care',
      barcode: '654987321',
    ),
  ];

  List<Product> get _filteredProducts {
    List<Product> products = _allProducts;

    // Filter by category
    if (_selectedCategoryIndex > 0) {
      final category = _categories[_selectedCategoryIndex];
      products = products.where((product) => product.category == category).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      products = products.where((product) =>
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.barcode.contains(_searchQuery)).toList();
    }

    return products;
  }

  List<Product> get _aiRecommendations {
    // Simple recommendation logic - products not in cart
    final cartProvider = context.read<CartProvider>();
    return _allProducts.where((product) => !cartProvider.isInCart(product)).take(5).toList();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _onCategorySelected(int index) {
    setState(() {
      _selectedCategoryIndex = index;
    });
  }

  void _onProductTap(Product product) {
    // In real app, show product details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tapped on ${product.name}')),
    );
  }

  void _onAddToCart(Product product) {
    final cartProvider = context.read<CartProvider>();
    cartProvider.addItem(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to cart')),
    );
  }

  void _onBarcodeScan() {
    // Simulated barcode scan
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Barcode scan feature (simulated)')),
    );
  }

  void _showCart() {
    final cartProvider = context.read<CartProvider>();
    if (cartProvider.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CartBottomSheet(
        cartProvider: cartProvider,
        onCheckout: () {
          // In real app, navigate to checkout
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Checkout initiated')),
          );
        },
      ),
    );
  }


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return BaseScreen(
      title: 'Point of Sale',
      floatingActionButton: FloatingCartButton(
        itemCount: cartProvider.totalQuantity,
        onPressed: _showCart,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: _onBarcodeScan,
          tooltip: 'Scan Barcode',
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async {
          // Simulate refresh
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: BaseScreenLayout(
            padding: Responsive.padding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                custom_search_bar.SearchBar(
                  hintText: 'Search products...',
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onSubmitted: _onSearchChanged,
                ),
                const SizedBox(height: 16),

                // Category Tabs
                CategoryTabs(
                  categories: _categories,
                  selectedIndex: _selectedCategoryIndex,
                  onTabSelected: _onCategorySelected,
                ),

                // AI Recommendations
                if (_aiRecommendations.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  AIRecommendations(
                    recommendations: _aiRecommendations,
                    onProductTap: _onProductTap,
                    onAddToCart: _onAddToCart,
                  ),
                ],

                // Products Header
                const SizedBox(height: 24),
                Text(
                  'Products',
                  style: AppTextStyles.heading4,
                ),
                const SizedBox(height: 16),

                // Product Grid
                if (_filteredProducts.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No products found',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ProductGrid(
                    products: _filteredProducts,
                    onProductTap: _onProductTap,
                    onAddToCart: _onAddToCart,
                  ),

                // Bottom padding for FAB
                const SizedBox(height: 39),
              ],
            ),
          ),
        ),
      ),
    );
  }
}