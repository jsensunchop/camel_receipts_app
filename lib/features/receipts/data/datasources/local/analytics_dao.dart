import 'package:drift/drift.dart';
import 'app_database.dart';
import 'tables.dart';

part 'analytics_dao.g.dart';

// 1. El DTO para extraer el precio junto con la fecha del recibo
class PriceHistoryDto {
  final PriceRecord record; 
  final DateTime date;           

  PriceHistoryDto(this.record, this.date);
}

@DriftAccessor(tables: [Products, Receipts, PriceRecords])
class AnalyticsDao extends DatabaseAccessor<AppDatabase> with _$AnalyticsDaoMixin {
  AnalyticsDao(AppDatabase db) : super(db);

  // --- TRANSACCIONES DE ESCRITURA ---

  /// Guarda el recibo y todos sus precios de forma atómica
  Future<void> insertReceiptWithPrices(
    ReceiptsCompanion receipt, 
    List<ProductsCompanion> products,
    List<PriceRecordsCompanion> records,
  ) {
    return transaction(() async {
      await batch((batch) {
        // Insertamos los productos asegurándonos de ignorar si el ID ya existe
        batch.insertAll(this.products, products, mode: InsertMode.insertOrIgnore);
      });
      
      await into(receipts).insert(receipt);
      
      await batch((batch) {
        batch.insertAll(priceRecords, records);
      });
    });
  }


  // --- CONSULTAS ANALÍTICAS (LECTURA) ---

  /// Obtiene el historial combinando la tabla de precios y la de recibos (Join)
  Future<List<PriceHistoryDto>> getPriceHistory(String productId) async {
    final query = select(priceRecords).join([
      innerJoin(receipts, receipts.id.equalsExp(priceRecords.receiptId)),
    ])
      ..where(priceRecords.productId.equals(productId))
      // Ordenamos por la fecha del recibo de más reciente a más antiguo
      ..orderBy([OrderingTerm(expression: receipts.date, mode: OrderingMode.desc)]);
    
    final result = await query.get();
    
    return result.map((row) {
      return PriceHistoryDto(
        row.readTable(priceRecords),
        row.readTable(receipts).date,
      );
    }).toList();
  }

  /// Obtiene el precio histórico más bajo registrado
  Future<double?> getLowestPrice(String productId) async {
    final minPrice = priceRecords.price.min();
    final query = selectOnly(priceRecords)
      ..addColumns([minPrice])
      ..where(priceRecords.productId.equals(productId));

    final result = await query.getSingleOrNull();
    return result?.read(minPrice);
  }

  /// Obtiene el precio histórico más alto registrado
  Future<double?> getHighestPrice(String productId) async {
    final maxPrice = priceRecords.price.max();
    final query = selectOnly(priceRecords)
      ..addColumns([maxPrice])
      ..where(priceRecords.productId.equals(productId));

    final result = await query.getSingleOrNull();
    return result?.read(maxPrice);
  }
}