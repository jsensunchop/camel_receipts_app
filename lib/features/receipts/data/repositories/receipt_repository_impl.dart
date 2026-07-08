// lib/features/receipts/data/repositories/receipt_repository_impl.dart

import 'package:drift/drift.dart'; // Necesario para Value()

// 1. Importamos las entidades del dominio de forma normal (sin "as domain")
import '../../domain/entities/price_record.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/receipt.dart';

// 2. Importamos las clases de Drift
import '../datasources/local/analytics_dao.dart';
import '../datasources/local/app_database.dart' hide Receipt, PriceRecord, Product;
import 'receipt_repository.dart'; // Drift ahora nos expone ReceiptModelCompanion, etc.

class ReceiptRepositoryImpl implements ReceiptRepository {
  final AnalyticsDao _analyticsDao;

  ReceiptRepositoryImpl(this._analyticsDao);

  @override
  Future<void> saveReceipt(Receipt receipt, List<Product> products, List<PriceRecord> records) async {
    
    // 1. Mapeamos el Recibo asegurándonos de pasar cada valor
    final receiptCompanion = ReceiptsCompanion(
      id: Value(receipt.id),
      // Si storeName o imagePath vienen nulos de la entidad, enviamos un texto vacío para evitar que SQLite se queje
      storeName: Value(receipt.storeName ?? ''),
      date: Value(receipt.date),
      totalAmount: Value(receipt.totalAmount),
      imagePath: Value(receipt.imagePath ?? ''),
    );

    // 2. Mapeamos los Productos
    final productsCompanions = products.map((product) {
      return ProductsCompanion(
        id: Value(product.id),
        normalizedName: Value(product.normalizedName),
        category: Value(product.category ?? ''),
      );
    }).toList();

    // 3. Mapeamos los Precios
    final recordsCompanions = records.map((record) {
      return PriceRecordsCompanion(
        id: Value(record.id),
        productId: Value(record.productId),
        receiptId: Value(record.receiptId),
        price: Value(record.price),
      );
    }).toList();

    // 4. Ejecutamos la transacción
    await _analyticsDao.insertReceiptWithPrices(receiptCompanion, productsCompanions, recordsCompanions);
  }

  @override
  Future<double?> getLowestPriceForProduct(String productId) {
    return _analyticsDao.getLowestPrice(productId);
  }

  @override
  Future<double?> getHighestPriceForProduct(String productId) {
    return _analyticsDao.getHighestPrice(productId);
  }

  @override
  Future<List<PriceRecord>> getPriceHistoryForProduct(String productId) async {
    final driftRecords = await _analyticsDao.getPriceHistory(productId);
    
    // Mapeamos del Model de Drift a la Entidad Pura de Dart
    return driftRecords.map((record) => PriceRecord(
      id: record.record.id,
      productId: record.record.productId,
      receiptId: record.record.receiptId,
      price: record.record.price,
      date: record.date, // Asegúrate de que tu tabla priceRecords tenga un campo date o ajusta según corresponda
    )).toList();
  }
}