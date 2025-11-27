import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/search_bar.dart' as custom_search;
import '../widgets/category_tabs.dart';
import '../widgets/product_card.dart';
import '../screens/base_screen.dart';
import '../screens/add_edit_product_screen.dart';
import '../utils/responsive.dart';
import '../utils/app_text_styles.dart';
import '../utils/app_colors.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isGridView = true;
  String _selectedStockFilter = 'All'; // All, Low Stock, Out of Stock, In Stock

  List<Product> _getFilteredProducts(ProductProvider provider) {
    List<Product> products = provider.getProductsByCategory(_selectedCategory);
    if (_searchQuery.isNotEmpty) {
      products = products.where((product) =>
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.barcode.contains(_searchQuery)).toList();
    }

    // Apply stock filter
    switch (_selectedStockFilter) {
      case 'Low Stock':
        products = products.where((product) => product.stockQuantity > 0 && product.stockQuantity <= 10).toList();
        break;
      case 'Out of Stock':
        products = products.where((product) => product.stockQuantity == 0).toList();
        break;
      case 'In Stock':
        products = products.where((product) => product.stockQuantity > 10).toList();
        break;
    }

    return products;
  }

  Future<void> _refreshProducts() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  void _toggleView() {
    setState(() {
      _isGridView = !_isGridView;
    });
  }

  void _onProductTap(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(product: product),
      ),
    );
  }

  void _onAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditProductScreen(),
      ),
    );
  }

  void _onStockAdjustment(Product product) {
    showDialog(
      context: context,
      builder: (context) => StockAdjustmentDialog(product: product),
    );
  }

  Widget _buildStockFilterChips() {
    final filters = ['All', 'In Stock', 'Low Stock', 'Out of Stock'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: _selectedStockFilter == filter,
              onSelected: (selected) {
                setState(() {
                  _selectedStockFilter = filter;
                });
              },
              backgroundColor: Theme.of(context).chipTheme.backgroundColor,
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final filteredProducts = _getFilteredProducts(provider);

        return BaseScreen(
          title: 'Inventory Management',
          actions: [
            IconButton(
              icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
              onPressed: _toggleView,
            ),
          ],
          floatingActionButton: FloatingActionButton(
            onPressed: _onAddProduct,
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: custom_search.SearchBar(
                  hintText: 'Search inventory...',
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),

              // Stock Filter Chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock Status',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildStockFilterChips(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              CategoryTabs(
                categories: provider.categories,
                selectedIndex: provider.categories.indexOf(_selectedCategory),
                onTabSelected: (index) {
                  setState(() {
                    _selectedCategory = provider.categories[index];
                  });
                },
              ),

              // Summary Cards
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        'Total Items',
                        provider.products.length.toString(),
                        Icons.inventory,
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'Low Stock',
                        provider.products.where((p) => p.stockQuantity <= 10 && p.stockQuantity > 0).length.toString(),
                        Icons.warning,
                        AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        'Out of Stock',
                        provider.products.where((p) => p.stockQuantity == 0).length.toString(),
                        Icons.error,
                        AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshProducts,
                  child: filteredProducts.isEmpty
                      ? const Center(
                          child: Text('No products found'),
                        )
                      : _isGridView
                          ? GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: Responsive.gridCrossAxisCount(context),
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.8,
                              ),
                              itemCount: filteredProducts.length,
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                return InventoryProductCard(
                                  product: product,
                                  onTap: () => _onProductTap(product),
                                  onStockAdjust: () => _onStockAdjustment(product),
                                );
                              },
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredProducts.length,
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                return InventoryProductListItem(
                                  product: product,
                                  onTap: () => _onProductTap(product),
                                  onStockAdjust: () => _onStockAdjustment(product),
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.heading4.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class InventoryProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onStockAdjust;

  const InventoryProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onStockAdjust,
  });

  @override
  Widget build(BuildContext context) {
    final stockStatus = _getStockStatus(product.stockQuantity);

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(product.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Product Name
              Text(
                product.name,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Category
              Text(
                product.category,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                ),
              ),

              const SizedBox(height: 8),

              // Stock Info
              Row(
                children: [
                  Icon(
                    stockStatus.icon,
                    size: 16,
                    color: stockStatus.color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Stock: ${product.stockQuantity}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: stockStatus.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onStockAdjust,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Adjust'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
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

  _StockStatus _getStockStatus(int quantity) {
    if (quantity == 0) {
      return _StockStatus(Icons.error, AppColors.error);
    } else if (quantity <= 10) {
      return _StockStatus(Icons.warning, AppColors.warning);
    } else {
      return _StockStatus(Icons.check_circle, AppColors.success);
    }
  }
}

class InventoryProductListItem extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onStockAdjust;

  const InventoryProductListItem({
    super.key,
    required this.product,
    required this.onTap,
    required this.onStockAdjust,
  });

  @override
  Widget build(BuildContext context) {
    final stockStatus = _getStockStatus(product.stockQuantity);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: NetworkImage(product.imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${product.category} • \$${product.price.toStringAsFixed(2)}'),
            Row(
              children: [
                Icon(
                  stockStatus.icon,
                  size: 14,
                  color: stockStatus.color,
                ),
                const SizedBox(width: 4),
                Text(
                  'Stock: ${product.stockQuantity}',
                  style: TextStyle(
                    color: stockStatus.color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: onStockAdjust,
        ),
        onTap: onTap,
      ),
    );
  }

  _StockStatus _getStockStatus(int quantity) {
    if (quantity == 0) {
      return _StockStatus(Icons.error, AppColors.error);
    } else if (quantity <= 10) {
      return _StockStatus(Icons.warning, AppColors.warning);
    } else {
      return _StockStatus(Icons.check_circle, AppColors.success);
    }
  }
}

class _StockStatus {
  final IconData icon;
  final Color color;

  _StockStatus(this.icon, this.color);
}

class StockAdjustmentDialog extends StatefulWidget {
  final Product product;

  const StockAdjustmentDialog({super.key, required this.product});

  @override
  State<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<StockAdjustmentDialog> {
  late TextEditingController _quantityController;
  String _adjustmentType = 'set'; // set, add, subtract

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: widget.product.stockQuantity.toString());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _adjustStock() {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    int newQuantity;

    switch (_adjustmentType) {
      case 'add':
        newQuantity = widget.product.stockQuantity + quantity;
        break;
      case 'subtract':
        newQuantity = widget.product.stockQuantity - quantity;
        break;
      default:
        newQuantity = quantity;
    }

    if (newQuantity < 0) newQuantity = 0;

    // In real app, update via provider
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Stock updated to $newQuantity')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Adjust Stock - ${widget.product.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Current stock: ${widget.product.stockQuantity}'),
          const SizedBox(height: 16),

          // Adjustment Type
          DropdownButtonFormField<String>(
            value: _adjustmentType,
            decoration: const InputDecoration(
              labelText: 'Adjustment Type',
            ),
            items: const [
              DropdownMenuItem(value: 'set', child: Text('Set to')),
              DropdownMenuItem(value: 'add', child: Text('Add')),
              DropdownMenuItem(value: 'subtract', child: Text('Subtract')),
            ],
            onChanged: (value) {
              setState(() {
                _adjustmentType = value!;
              });
            },
          ),

          const SizedBox(height: 16),

          // Quantity Input
          TextFormField(
            controller: _quantityController,
            decoration: const InputDecoration(
              labelText: 'Quantity',
              hintText: 'Enter quantity',
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _adjustStock,
          child: const Text('Update'),
        ),
      ],
    );
  }
}