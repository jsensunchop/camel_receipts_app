import '../../domain/entities/price_record.dart';

class ProductAnalyticsState {
  final List<PriceRecord> priceHistory;
  final double? lowestPrice;
  final double? highestPrice;

  const ProductAnalyticsState({
    required this.priceHistory,
    this.lowestPrice,
    this.highestPrice,
  });
}