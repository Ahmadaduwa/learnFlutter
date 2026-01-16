# Lab 10: Crypto Analytics Dashboard - Complete with All Challenges! 🚀

## 📊 Base Implementation
- ✅ **Pie Chart**: Market Cap Distribution (Top 5 cryptocurrencies)
- ✅ **Bar Chart**: 24h Price Change (%) with color coding
- ✅ **Line Chart**: Price History (Last 7 days)
- ✅ **Real-time Data**: Fetching from CoinGecko API

## 🏆 Challenge 1: Number Formatting ✅
**Status: COMPLETED**

### What was implemented:
- Added `intl` package for number formatting
- Pie chart now displays **compact currency format**
- Market cap values shown as `$1.2B`, `$45K`, etc.

### Technical Details:
```dart
final formatter = NumberFormat.compactCurrency(symbol: '\$');
title: '${coin.symbol}\n${formatter.format(coin.marketCapUsd)}'
```

### Location:
- File: `lib/widgets/market_pie_chart.dart`
- Lines: 3, 19, 32

---

## 🏆 Challenge 2: Price List View ✅
**Status: COMPLETED**

### What was implemented:
- **Detailed price list** below the charts
- Shows all 5 cryptocurrencies with:
  - Coin symbol in CircleAvatar
  - Coin name
  - Current price in USD (formatted with 2 decimal places)
  - 24h change percentage with color coding (green/red)
- Beautiful card-based design with elevation
- Proper handling of unbounded height using `shrinkWrap` and `NeverScrollableScrollPhysics`

### Technical Details:
```dart
ListView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: coins.length,
  itemBuilder: (context, index) {
    // Beautiful card UI with color-coded price changes
  }
)
```

### Location:
- File: `lib/main.dart`
- Lines: 105-178

---

## 🏆 Challenge 3: Interactive History (Hard) ✅
**Status: COMPLETED**

### What was implemented:
- **Dropdown selector** to choose between:
  - 🟠 Bitcoin (Orange line)
  - 🔵 Ethereum (Blue line)
  - 🟡 Dogecoin (Yellow line)
- Dynamic color coding for each cryptocurrency
- Gradient fill under the line chart
- Real-time chart updates when selection changes
- Improved grid and axis titles

### Technical Details:

**1. Service Layer** (`lib/services/data_service.dart`):
```dart
Future<List<double>> fetchCoinHistory(String coinId) async {
  // Supports any coin ID: bitcoin, ethereum, dogecoin, etc.
}
```

**2. State Management** (`lib/main.dart`):
```dart
String _selectedCoinId = 'bitcoin'; // Default selection

void _onCoinChanged(String? newCoinId) {
  setState(() {
    _selectedCoinId = newCoinId;
    _historyFuture = _service.fetchCoinHistory(_selectedCoinId);
  });
}
```

**3. UI Component**:
```dart
DropdownButton<String>(
  value: _selectedCoinId,
  items: _coinNames.entries.map((entry) {
    return DropdownMenuItem(value: entry.key, child: Text(entry.value));
  }).toList(),
  onChanged: _onCoinChanged,
)
```

### Location:
- Service: `lib/services/data_service.dart` (lines 23-40)
- UI: `lib/main.dart` (lines 25-29, 38-44, 180-269)

---

## 📁 Final Project Structure
```
lib/
├── models/
│   └── crypto_coin.dart              # Data model
├── services/
│   └── data_service.dart              # API service (Challenge 3)
├── widgets/
│   ├── market_pie_chart.dart          # Pie chart (Challenge 1)
│   └── change_bar_chart.dart          # Bar chart
└── main.dart                           # Main dashboard (Challenges 2 & 3)
```

## 🎨 Features Overview

### 1. Market Cap Pie Chart
- Shows top 5 cryptocurrencies
- **Compact currency format** (Challenge 1)
- Color-coded sections
- Includes symbol and market cap value

### 2. 24h Change Bar Chart
- Green bars for price increases
- Red bars for price decreases
- Percentage values on Y-axis
- Coin symbols on X-axis

### 3. Detailed Price List (Challenge 2)
- Card-based layout
- Circle avatar with first letter of symbol
- Coin name and current price
- Color-coded change percentage badges
- Integrated within ScrollView

### 4. Interactive Price History (Challenge 3)
- Dropdown menu for coin selection
- Color-coded lines per coin
- Gradient fill under curves
- Grid and axis labels
- Real-time data updates

## 🚀 How to Run
```bash
flutter pub get
flutter run -d chrome
```

## 📝 API Information
- **Provider**: CoinGecko
- **Free tier**: No API key required
- **Endpoints used**:
  - `/coins/markets` - Top 5 coins info
  - `/coins/{id}/market_chart` - Historical price data

## 🎓 Learning Outcomes
Students who complete this lab will understand:
1. ✅ How to fetch and parse JSON data from REST APIs
2. ✅ Using `FutureBuilder` for asynchronous data rendering
3. ✅ Creating advanced charts with `fl_chart`
4. ✅ Number formatting with `intl` package
5. ✅ State management with `setState`
6. ✅ Dropdown interactions and dynamic UI updates
7. ✅ Handling unbounded heights in scrollable views
8. ✅ Color-coded data visualization

## 🌟 Extra Features Added
- Beautiful card-based design
- Color-coded price changes
- Enhanced user interface
- Smooth chart interactions
- Professional currency formatting
- Gradient chart fills
- Responsive layout

---

**All 3 Challenges Completed! 🎉**
- ✅ Challenge 1: Number Formatting
- ✅ Challenge 2: Price List View
- ✅ Challenge 3: Interactive History

**Ready for submission! 🚀**
