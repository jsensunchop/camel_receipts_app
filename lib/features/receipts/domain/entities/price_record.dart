class PriceRecord{
  final String id;
  final String productId;
  final String receiptId;
  final double price;
  final DateTime date;

  const PriceRecord({
    required this.id,
    required this.productId,
    required this.receiptId,
    required this.price,
    required this.date,
  });

}