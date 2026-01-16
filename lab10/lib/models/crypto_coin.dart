class CryptoCoin {
  final String id;
  final String symbol;
  final String name;
  final double priceUsd;
  final double marketCapUsd;
  final double changePercent24Hr;

  CryptoCoin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.priceUsd,
    required this.marketCapUsd,
    required this.changePercent24Hr,
  });

  factory CryptoCoin.fromJson(Map<String, dynamic> json) {
    return CryptoCoin(
      id: json['id'],
      symbol: (json['symbol'] as String).toUpperCase(),
      name: json['name'],
      // CoinGecko JSON keys: current_price, market_cap, price_change_percentage_24h
      priceUsd: (json['current_price'] ?? 0).toDouble(),
      marketCapUsd: (json['market_cap'] ?? 0).toDouble(),
      changePercent24Hr: (json['price_change_percentage_24h'] ?? 0).toDouble(),
    );
  }
}
