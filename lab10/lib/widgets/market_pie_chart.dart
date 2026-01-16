import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/crypto_coin.dart';

class MarketPieChart extends StatelessWidget {
  final List<CryptoCoin> coins;
  const MarketPieChart({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
    ];
    final formatter = NumberFormat.compactCurrency(symbol: '\$');

    return AspectRatio(
      aspectRatio: 1.3,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: List.generate(coins.length, (index) {
            final coin = coins[index];
            return PieChartSectionData(
              color: colors[index % colors.length],
              value: coin.marketCapUsd,
              title: '${coin.symbol}\n${formatter.format(coin.marketCapUsd)}',
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }),
        ),
      ),
    );
  }
}
