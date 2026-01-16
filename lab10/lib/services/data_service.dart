import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto_coin.dart';

class DataService {
  // 1. Fetch Top 5 Coins
  Future<List<CryptoCoin>> fetchTopCoins() async {
    final url = Uri.parse(
      'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=5&page=1&sparkline=false',
    );

    // Note: No headers used to avoid CORS/Firewall issues
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CryptoCoin.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load coins: ${response.statusCode}');
    }
  }

  // 2. Fetch Coin History (7 days) - Supports any coin
  Future<List<double>> fetchCoinHistory(String coinId) async {
    final url = Uri.parse(
      'https://api.coingecko.com/api/v3/coins/$coinId/market_chart?vs_currency=usd&days=7&interval=daily',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> prices = data['prices'];

      // API returns [[timestamp, price], ...]. We only need the price (index 1).
      return prices.map((item) => (item[1] as num).toDouble()).toList();
    } else {
      throw Exception('Failed to load history: ${response.statusCode}');
    }
  }
}
