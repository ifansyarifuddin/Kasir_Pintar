class Product {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final String category;
  final bool isAvailable;
  final String barcode;
  final String description;
  final int stockQuantity;

  const Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.category,
    this.isAvailable = true,
    this.barcode = '',
    this.description = '',
    this.stockQuantity = 0,
  });

  Product copyWith({
    String? id,
    String? name,
    String? imageUrl,
    double? price,
    String? category,
    bool? isAvailable,
    String? barcode,
    String? description,
    int? stockQuantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      category: category ?? this.category,
      isAvailable: isAvailable ?? this.isAvailable,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}