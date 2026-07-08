// lib/features/receipts/presentation/providers/product_analytics_provider.dart

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/price_record.dart';
import '../states/product_analytics_state.dart';
import 'di_providers.dart';

// 1. Añade "AutoDispose" antes de FamilyAsyncNotifier
class ProductAnalyticsNotifier extends AutoDisposeFamilyAsyncNotifier<ProductAnalyticsState, String> {
  
  @override
  FutureOr<ProductAnalyticsState> build(String arg) async {
    final repository = ref.watch(receiptRepositoryProvider);
    final productId = arg;

    final results = await Future.wait([
      repository.getPriceHistoryForProduct(productId),
      repository.getLowestPriceForProduct(productId),
      repository.getHighestPriceForProduct(productId),
    ]);

    return ProductAnalyticsState(
      priceHistory: results[0] as List<PriceRecord>,
      lowestPrice: results[1] as double?,
      highestPrice: results[2] as double?,
    );
  }
}

// 2. Añade ".autoDispose" en la declaración del provider
final productAnalyticsProvider = AsyncNotifierProvider.autoDispose.family<
    ProductAnalyticsNotifier, 
    ProductAnalyticsState, 
    String
>(ProductAnalyticsNotifier.new);