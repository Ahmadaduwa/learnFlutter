import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'services/data_service.dart';
import 'models/crypto_coin.dart';
import 'widgets/market_pie_chart.dart';
import 'widgets/change_bar_chart.dart';

void main() => runApp(const MaterialApp(home: CryptoDashboard()));

class CryptoDashboard extends StatefulWidget {
  const CryptoDashboard({super.key});

  @override
  State<CryptoDashboard> createState() => _CryptoDashboardState();
}

class _CryptoDashboardState extends State<CryptoDashboard> {
  final DataService _service = DataService();
  late Future<List<CryptoCoin>> _coinsFuture;
  late Future<List<double>> _historyFuture;

  // Challenge 3: State for selected coin
  String _selectedCoinId = 'bitcoin';
  final Map<String, String> _coinNames = {
    'bitcoin': 'Bitcoin',
    'ethereum': 'Ethereum',
    'dogecoin': 'Dogecoin',
  };

  @override
  void initState() {
    super.initState();
    _coinsFuture = _service.fetchTopCoins();
    _historyFuture = _service.fetchCoinHistory(_selectedCoinId);
  }

  void _onCoinChanged(String? newCoinId) {
    if (newCoinId != null) {
      setState(() {
        _selectedCoinId = newCoinId;
        _historyFuture = _service.fetchCoinHistory(_selectedCoinId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceFormatter = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Analytics'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Pie Chart Section
            const Text(
              "Market Cap Distribution (Top 5)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<CryptoCoin>>(
              future: _coinsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }
                return MarketPieChart(coins: snapshot.data!);
              },
            ),

            const SizedBox(height: 40),

            // 2. Bar Chart Section
            const Text(
              "24h Price Change (%)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<CryptoCoin>>(
              future: _coinsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return ChangeBarChart(coins: snapshot.data!);
                }
                return const SizedBox();
              },
            ),

            const SizedBox(height: 40),

            // Challenge 2: Price List View
            const Text(
              "Detailed Price List",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<CryptoCoin>>(
              future: _coinsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }

                final coins = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: coins.length,
                  itemBuilder: (context, index) {
                    final coin = coins[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(
                            coin.symbol[0],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          coin.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(priceFormatter.format(coin.priceUsd)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: coin.changePercent24Hr >= 0
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${coin.changePercent24Hr >= 0 ? '+' : ''}${coin.changePercent24Hr.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: coin.changePercent24Hr >= 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 40),

            // Challenge 3: Interactive History with Dropdown
            Row(
              children: [
                const Text(
                  "Price History (Last 7 Days)",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedCoinId,
                  items: _coinNames.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    );
                  }).toList(),
                  onChanged: _onCoinChanged,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<double>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (snapshot.hasData) {
                    return LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          show: true,
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 50,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                            ),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(color: Colors.grey),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: snapshot.data!.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value);
                            }).toList(),
                            isCurved: true,
                            color: _selectedCoinId == 'bitcoin'
                                ? Colors.orange
                                : _selectedCoinId == 'ethereum'
                                ? Colors.blue
                                : Colors.yellow,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color:
                                  (_selectedCoinId == 'bitcoin'
                                          ? Colors.orange
                                          : _selectedCoinId == 'ethereum'
                                          ? Colors.blue
                                          : Colors.yellow)
                                      .withOpacity(0.1),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const Center(child: Text('No data available'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
