

//recordar abstract class para definir la interfaz del repositorio
import '../../domain/entities/price_record.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/receipt.dart';

abstract class ReceiptRepository {
  Future<void> saveReceipt(Receipt receipt, List<Product> products, List<PriceRecord> records);

  Future<double?> getLowestPriceForProduct(String productId);
  Future<double?> getHighestPriceForProduct(String productId);
  Future<List<PriceRecord>> getPriceHistoryForProduct(String productId);
}