class Product {
  final String id;
  final String normalizedName;
  final String? category;

  const Product({
    required this.id,
    required this.normalizedName,
    this.category,
  });
}