import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../models/product.dart';

class TransactionProvider with ChangeNotifier {
  final List<Transaction> _transactions = [
    // Sample data for demonstration
    Transaction(
      id: 'TXN001',
      customerName: 'John Doe',
      dateTime: DateTime.now().subtract(const Duration(hours: 2)),
      status: 'completed',
      paymentMethod: 'cash',
      cashierName: 'Alice Johnson',
      items: [
        TransactionItem(
          product: Product(
            id: '1',
            name: 'Coffee',
            imageUrl: 'https://via.placeholder.com/150',
            price: 3.50,
            category: 'Beverages',
            description: 'Fresh brewed coffee',
            stockQuantity: 50,
          ),
          quantity: 2,
          price: 3.50,
        ),
        TransactionItem(
          product: Product(
            id: '2',
            name: 'Burger',
            imageUrl: 'https://via.placeholder.com/150',
            price: 8.99,
            category: 'Food',
            description: 'Delicious beef burger',
            stockQuantity: 25,
          ),
          quantity: 1,
          price: 8.99,
        ),
      ],
      subtotal: 16.99,
      tax: 1.70,
      discount: 0.0,
      totalAmount: 18.69,
    ),
    Transaction(
      id: 'TXN002',
      customerName: 'Jane Smith',
      dateTime: DateTime.now().subtract(const Duration(days: 1)),
      status: 'completed',
      paymentMethod: 'qris',
      cashierName: 'Bob Wilson',
      items: [
        TransactionItem(
          product: Product(
            id: '3',
            name: 'Pizza',
            imageUrl: 'https://via.placeholder.com/150',
            price: 12.99,
            category: 'Food',
            description: 'Margherita pizza',
            stockQuantity: 15,
          ),
          quantity: 1,
          price: 12.99,
        ),
      ],
      subtotal: 12.99,
      tax: 1.30,
      discount: 0.0,
      totalAmount: 14.29,
    ),
    Transaction(
      id: 'TXN003',
      customerName: 'Mike Johnson',
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
      status: 'pending',
      paymentMethod: 'card',
      cashierName: 'Alice Johnson',
      items: [
        TransactionItem(
          product: Product(
            id: '1',
            name: 'Coffee',
            imageUrl: 'https://via.placeholder.com/150',
            price: 3.50,
            category: 'Beverages',
            description: 'Fresh brewed coffee',
            stockQuantity: 50,
          ),
          quantity: 3,
          price: 3.50,
        ),
      ],
      subtotal: 10.50,
      tax: 1.05,
      discount: 0.0,
      totalAmount: 11.55,
    ),
  ];

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  List<String> get paymentMethods {
    final methods = _transactions.map((t) => t.paymentMethod).toSet();
    return ['All', ...methods];
  }

  List<String> get statuses {
    final statusSet = _transactions.map((t) => t.status).toSet();
    return ['All', ...statusSet];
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

  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
    notifyListeners();
  }

  void updateTransaction(Transaction updatedTransaction) {
    final index = _transactions.indexWhere((transaction) => transaction.id == updatedTransaction.id);
    if (index >= 0) {
      _transactions[index] = updatedTransaction;
      notifyListeners();
    }
  }

  void deleteTransaction(String transactionId) {
    _transactions.removeWhere((transaction) => transaction.id == transactionId);
    notifyListeners();
  }

  // Simulated methods for transaction actions
  void printReceipt(String transactionId) {
    // In real app, this would connect to printer
    print('Printing receipt for transaction: $transactionId');
  }

  void refundTransaction(String transactionId) {
    final index = _transactions.indexWhere((transaction) => transaction.id == transactionId);
    if (index >= 0) {
      final transaction = _transactions[index];
      _transactions[index] = transaction.copyWith(status: 'refunded');
      notifyListeners();
    }
  }
}