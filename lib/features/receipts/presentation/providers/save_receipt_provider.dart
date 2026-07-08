import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/price_record.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/receipt.dart';
import 'di_providers.dart';

class SaveReceiptNotifier extends AutoDisposeAsyncNotifier<void>{
  @override
  FutureOr<void> build() {
  }
  Future<void> actionSaveReceipt(Receipt receipt, List<Product> products, List<PriceRecord> records) async {
    state = const AsyncValue.loading();
    
    try {
      final repository = ref.read(receiptRepositoryProvider);
      await repository.saveReceipt(receipt, products, records);
      
      state = const AsyncValue.data(null); // Éxito real
      print('✅ ÉXITO: Recibo guardado en SQLite');
      
    } catch (e, stackTrace) {
      // AQUÍ EXPOBEMOS AL CULPABLE
      print('🔥 ERROR FATAL DE DRIFT: $e');
      print('Traza: $stackTrace');
      
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final saveReceiptProvider = AutoDisposeAsyncNotifierProvider<SaveReceiptNotifier, void>(SaveReceiptNotifier.new);
