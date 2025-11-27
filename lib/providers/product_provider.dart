import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<Product> _products = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<Product> get products => List.unmodifiable(_products);

  List<String> get categories {
    final categorySet = _products.map((p) => p.category).toSet();
    return ['All', ...categorySet];
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore.collection('products').get();
      _products.clear();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        _products.add(Product(
          id: doc.id,
          name: data['name'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          price: (data['price'] ?? 0.0).toDouble(),
          category: data['category'] ?? '',
          isAvailable: data['isAvailable'] ?? true,
          barcode: data['barcode'] ?? '',
          description: data['description'] ?? '',
          stockQuantity: data['stockQuantity'] ?? 0,
        ));
      }
    } catch (e) {
      // Handle error, perhaps log or show message
      print('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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

  Future<void> addProduct(Product product) async {
    try {
      await _firestore.collection('products').doc(product.id).set({
        'name': product.name,
        'imageUrl': product.imageUrl,
        'price': product.price,
        'category': product.category,
        'isAvailable': product.isAvailable,
        'barcode': product.barcode,
        'description': product.description,
        'stockQuantity': product.stockQuantity,
      });
      _products.add(product);
      notifyListeners();
    } catch (e) {
      print('Error adding product: $e');
    }
  }

  Future<void> updateProduct(Product updatedProduct) async {
    try {
      await _firestore.collection('products').doc(updatedProduct.id).update({
        'name': updatedProduct.name,
        'imageUrl': updatedProduct.imageUrl,
        'price': updatedProduct.price,
        'category': updatedProduct.category,
        'isAvailable': updatedProduct.isAvailable,
        'barcode': updatedProduct.barcode,
        'description': updatedProduct.description,
        'stockQuantity': updatedProduct.stockQuantity,
      });
      final index = _products.indexWhere((product) => product.id == updatedProduct.id);
      if (index >= 0) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating product: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
      _products.removeWhere((product) => product.id == productId);
      notifyListeners();
    } catch (e) {
      print('Error deleting product: $e');
    }
  }

  String generateNewId() {
    final maxId = _products.isEmpty ? 0 : _products.map((p) => int.tryParse(p.id) ?? 0).reduce((a, b) => a > b ? a : b);
    return (maxId + 1).toString();
  }
}