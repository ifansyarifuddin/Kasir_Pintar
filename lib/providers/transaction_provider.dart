import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import '../models/transaction.dart';
import '../models/product.dart';

class TransactionProvider with ChangeNotifier {
  final firestore.FirebaseFirestore _firestore = firestore.FirebaseFirestore.instance;
  final List<Transaction> _transactions = [];
  final Map<String, Product> _productMap = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  List<String> get paymentMethods {
    final methods = _transactions.map((t) => t.paymentMethod).toSet();
    return ['All', ...methods];
  }

  List<String> get statuses {
    final statusSet = _transactions.map((t) => t.status).toSet();
    return ['All', ...statusSet];
  }

  void setProducts(List<Product> products) {
    _productMap.clear();
    for (var product in products) {
      _productMap[product.id] = product;
    }
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore.collection('transactions').get();
      _transactions.clear();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final itemsData = data['items'] as List<dynamic>? ?? [];
        final items = <TransactionItem>[];
        for (var itemData in itemsData) {
          final productId = itemData['productId'] as String;
          final quantity = itemData['quantity'] as int;
          final price = (itemData['price'] ?? 0.0).toDouble();
          final product = _productMap[productId];
          if (product != null) {
            items.add(TransactionItem(
              product: product,
              quantity: quantity,
              price: price,
            ));
          }
        }
        _transactions.add(Transaction(
          id: doc.id,
          customerName: data['customerName'] ?? '',
          dateTime: (data['dateTime'] as firestore.Timestamp?)?.toDate() ?? DateTime.now(),
          status: data['status'] ?? '',
          paymentMethod: data['paymentMethod'] ?? '',
          cashierName: data['cashierName'] ?? '',
          items: items,
          subtotal: (data['subtotal'] ?? 0.0).toDouble(),
          tax: (data['tax'] ?? 0.0).toDouble(),
          discount: (data['discount'] ?? 0.0).toDouble(),
          totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
        ));
      }
    } catch (e) {
      print('Error loading transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((transaction) {
      return transaction.dateTime.isAfter(start.subtract(const Duration(days: 1))) &&
             transaction.dateTime.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  List<Transaction> getTodayTransactions() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return getTransactionsByDateRange(startOfDay, endOfDay);
  }

  List<Transaction> getThisWeekTransactions() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfWeekDate.add(const Duration(days: 7));
    return getTransactionsByDateRange(startOfWeekDate, endOfWeek);
  }

  List<Transaction> getThisMonthTransactions() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);
    return getTransactionsByDateRange(startOfMonth, endOfMonth);
  }

  List<Transaction> searchTransactions(String query) {
    if (query.isEmpty) return _transactions;
    return _transactions.where((transaction) =>
        transaction.id.toLowerCase().contains(query.toLowerCase()) ||
        transaction.customerName.toLowerCase().contains(query.toLowerCase()) ||
        transaction.cashierName.toLowerCase().contains(query.toLowerCase())).toList();
  }

  List<Transaction> filterByPaymentMethod(String paymentMethod) {
    if (paymentMethod == 'All') return _transactions;
    return _transactions.where((transaction) =>
        transaction.paymentMethod.toLowerCase() == paymentMethod.toLowerCase()).toList();
  }

  List<Transaction> filterByStatus(String status) {
    if (status == 'All') return _transactions;
    return _transactions.where((transaction) =>
        transaction.status.toLowerCase() == status.toLowerCase()).toList();
  }

  Transaction? getTransactionById(String id) {
    return _transactions.firstWhere((transaction) => transaction.id == id);
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      final itemsData = transaction.items.map((item) => {
        'productId': item.product.id,
        'quantity': item.quantity,
        'price': item.price,
      }).toList();
      await _firestore.collection('transactions').doc(transaction.id).set({
        'customerName': transaction.customerName,
        'dateTime': firestore.Timestamp.fromDate(transaction.dateTime),
        'status': transaction.status,
        'paymentMethod': transaction.paymentMethod,
        'cashierName': transaction.cashierName,
        'items': itemsData,
        'subtotal': transaction.subtotal,
        'tax': transaction.tax,
        'discount': transaction.discount,
        'totalAmount': transaction.totalAmount,
      });
      _transactions.add(transaction);
      notifyListeners();
    } catch (e) {
      print('Error adding transaction: $e');
    }
  }

  Future<void> updateTransaction(Transaction updatedTransaction) async {
    try {
      final itemsData = updatedTransaction.items.map((item) => {
        'productId': item.product.id,
        'quantity': item.quantity,
        'price': item.price,
      }).toList();
      await _firestore.collection('transactions').doc(updatedTransaction.id).update({
        'customerName': updatedTransaction.customerName,
        'dateTime': firestore.Timestamp.fromDate(updatedTransaction.dateTime),
        'status': updatedTransaction.status,
        'paymentMethod': updatedTransaction.paymentMethod,
        'cashierName': updatedTransaction.cashierName,
        'items': itemsData,
        'subtotal': updatedTransaction.subtotal,
        'tax': updatedTransaction.tax,
        'discount': updatedTransaction.discount,
        'totalAmount': updatedTransaction.totalAmount,
      });
      final index = _transactions.indexWhere((transaction) => transaction.id == updatedTransaction.id);
      if (index >= 0) {
        _transactions[index] = updatedTransaction;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating transaction: $e');
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _firestore.collection('transactions').doc(transactionId).delete();
      _transactions.removeWhere((transaction) => transaction.id == transactionId);
      notifyListeners();
    } catch (e) {
      print('Error deleting transaction: $e');
    }
  }

  // Simulated methods for transaction actions
  void printReceipt(String transactionId) {
    // In real app, this would connect to printer
    print('Printing receipt for transaction: $transactionId');
  }

  Future<void> refundTransaction(String transactionId) async {
    final index = _transactions.indexWhere((transaction) => transaction.id == transactionId);
    if (index >= 0) {
      final transaction = _transactions[index];
      final updated = transaction.copyWith(status: 'refunded');
      await updateTransaction(updated);
    }
  }
}