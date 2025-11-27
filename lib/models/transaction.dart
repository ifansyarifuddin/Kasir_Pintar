import 'product.dart';

class TransactionItem {
  final Product product;
  final int quantity;
  final double price; // Price at time of transaction

  const TransactionItem({
    required this.product,
    required this.quantity,
    required this.price,
  });

  double get totalPrice => price * quantity;

  TransactionItem copyWith({
    Product? product,
    int? quantity,
    double? price,
  }) {
    return TransactionItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionItem &&
          runtimeType == other.runtimeType &&
          product == other.product;

  @override
  int get hashCode => product.hashCode;
}

class Transaction {
  final String id;
  final String customerName;
  final DateTime dateTime;
  final String status; // 'completed', 'pending', 'cancelled', 'refunded'
  final String paymentMethod; // 'cash', 'qris', 'card', etc.
  final String cashierName;
  final List<TransactionItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double totalAmount;

  const Transaction({
    required this.id,
    required this.customerName,
    required this.dateTime,
    required this.status,
    required this.paymentMethod,
    required this.cashierName,
    required this.items,
    required this.subtotal,
    required this.tax,
    this.discount = 0.0,
    required this.totalAmount,
  });

  int get itemCount => items.length;

  Transaction copyWith({
    String? id,
    String? customerName,
    DateTime? dateTime,
    String? status,
    String? paymentMethod,
    String? cashierName,
    List<TransactionItem>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? totalAmount,
  }) {
    return Transaction(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cashierName: cashierName ?? this.cashierName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}