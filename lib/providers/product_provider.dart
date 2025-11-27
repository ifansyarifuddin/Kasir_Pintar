import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final List<Product> _products = [
    // Sample data for demonstration
    Product(
      id: '1',
      name: 'Coffee',
      imageUrl: 'https://via.placeholder.com/150',
      price: 3.50,
      category: 'Beverages',
      description: 'Fresh brewed coffee',
      stockQuantity: 50,
    ),
    Product(
      id: '2',
      name: 'Burger',
      imageUrl: 'https://via.placeholder.com/150',
      price: 8.99,
      category: 'Food',
      description: 'Delicious beef burger',
      stockQuantity: 25,
    ),
    Product(
      id: '3',
      name: 'Pizza',
      imageUrl: 'https://via.placeholder.com/150',
      price: 12.99,
      category: 'Food',
      description: 'Margherita pizza',
      stockQuantity: 15,
    ),
  ];

  List<Product> get products => List.unmodifiable(_products);

  List<String> get categories {
    final categorySet = _products.map((p) => p.category).toSet();
    return ['All', ...categorySet];
  }

  List<Product> getProductsByCategory(String category) {
    if (category == 'All') return _products;
    return _products.where((product) => product.category == category).toList();
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;
    return _products.where((product) =>
        product.name.toLowerCase().contains(query.toLowerCase()) ||
        product.category.toLowerCase().contains(query.toLowerCase()) ||
        product.barcode.contains(query)).toList();
  }

  Product? getProductById(String id) {
    return _products.firstWhere((product) => product.id == id);
  }

  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(Product updatedProduct) {
    final index = _products.indexWhere((product) => product.id == updatedProduct.id);
    if (index >= 0) {
      _products[index] = updatedProduct;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  String generateNewId() {
    final maxId = _products.isEmpty ? 0 : _products.map((p) => int.tryParse(p.id) ?? 0).reduce((a, b) => a > b ? a : b);
    return (maxId + 1).toString();
  }
}