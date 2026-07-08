class Receipt{
  final String id;
  final String storeName;
  final DateTime date;
  final double totalAmount;
  final String? imagePath;

  const Receipt({
    required this.id,
    required this.storeName,
    required this.date,
    required this.totalAmount,
    this.imagePath,
  });
}