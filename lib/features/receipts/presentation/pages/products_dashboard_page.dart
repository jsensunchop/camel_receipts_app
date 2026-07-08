import 'package:camel_receipts_app/features/receipts/domain/entities/price_record.dart';
import 'package:camel_receipts_app/features/receipts/presentation/states/product_analytics_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/product_analysis_provider.dart';

class ProductsDashboardPage extends ConsumerWidget {
  final String productId;
  const ProductsDashboardPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(productAnalyticsProvider(productId));

    return Scaffold(
      body: analyticsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:(error, stack) {
          Center(
            child: Text('Error loading analytics: $error'),
          );
        },
        data: (state){
          if(state.priceHistory.isEmpty){
            return const Center(child: Text('No price history available for this product.'));
          }
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              _buildPriceSummary(state.lowestPrice, state.highestPrice),
              const SizedBox(height: 40),
              Expanded(child: _buildPriceChart(state.priceHistory),)
            ],),
          );
        }
      ),
    );
  }

  Widget _buildPriceSummary(double? lowest, double? highest) {
    final formatCurrency = NumberFormat.currency(symbol: '\$');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          children: [
            const Text('Mejor precio', style: TextStyle(color: Colors.green, fontSize: 16)),
            Text(lowest != null ? formatCurrency.format(lowest) : 'N/A',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Column(
          children: [
            const Text('Precio maximo', style: TextStyle(color: Colors.red, fontSize: 16)),
            Text(lowest != null ? formatCurrency.format(lowest) : 'N/A',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceChart(List<PriceRecord> priceHistory) {
    final chronologicalHistory = priceHistory.reversed.toList();

    final spots = chronologicalHistory.asMap().entries.map((entry) {
      final index = entry.key;
      final record = entry.value;
      return FlSpot(index.toDouble(), record.price);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 || index < chronologicalHistory.length){
                  final date = chronologicalHistory[index].date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(DateFormat('dd MMM').format(date), style: const TextStyle(fontSize: 10)),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: Colors.blueAccent,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blueAccent.withOpacity(0.2),
            )
          ),
        ],
      )
    );
  }
  

}

