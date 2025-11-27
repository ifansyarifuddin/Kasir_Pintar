import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<CartItem> _items = [];
  final Map<String, Product> _productMap = {};

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.1; // 10% tax

  double get total => subtotal + tax;

  void setProducts(List<Product> products) {
    _productMap.clear();
    for (var product in products) {
      _productMap[product.id] = product;
    }
  }

  Future<void> loadCart() async {
    try {
      final doc = await _firestore.collection('carts').doc('current').get();
      if (doc.exists) {
        final data = doc.data()!;
        final itemsData = data['items'] as List<dynamic>? ?? [];
        _items.clear();
        for (var itemData in itemsData) {
          final productId = itemData['productId'] as String;
          final quantity = itemData['quantity'] as int;
          final product = _productMap[productId];
          if (product != null) {
            _items.add(CartItem(product: product, quantity: quantity));
          }
        }
      }
    } catch (e) {
      print('Error loading cart: $e');
    }
    notifyListeners();
  }

  Future<void> _saveCart() async {
    final itemsData = _items.map((item) => {
      'productId': item.product.id,
      'quantity': item.quantity,
    }).toList();
    await _firestore.collection('carts').doc('current').set({
      'items': itemsData,
    });
  }

  Future<void> addItem(Product product, {int quantity = 1}) async {
    final existingIndex = _items.indexWhere((item) => item.product == product);

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      _items[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    await _saveCart();
    notifyListeners();
  }

  Future<void> removeItem(Product product) async {
    _items.removeWhere((item) => item.product == product);
    await _saveCart();
    notifyListeners();
  }

  Future<void> updateQuantity(Product product, int quantity) async {
    if (quantity <= 0) {
      await removeItem(product);
      return;
    }

    final index = _items.indexWhere((item) => item.product == product);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      await _saveCart();
      notifyListeners();
    }
  }

  Future<void> incrementQuantity(Product product) async {
    final index = _items.indexWhere((item) => item.product == product);
    if (index >= 0) {
      final currentQuantity = _items[index].quantity;
      await updateQuantity(product, currentQuantity + 1);
    }
  }

  Future<void> decrementQuantity(Product product) async {
    final index = _items.indexWhere((item) => item.product == product);
    if (index >= 0) {
      final currentQuantity = _items[index].quantity;
      if (currentQuantity > 1) {
        await updateQuantity(product, currentQuantity - 1);
      } else {
        await removeItem(product);
      }
    }
  }

  Future<void> clearCart() async {
    _items.clear();
    await _saveCart();
    notifyListeners();
  }

  bool isInCart(Product product) {
    return _items.any((item) => item.product == product);
  }

  int getQuantity(Product product) {
    final item = _items.firstWhere(
      (item) => item.product == product,
      orElse: () => CartItem(product: product, quantity: 0),
    );
    return item.quantity;
  }
}