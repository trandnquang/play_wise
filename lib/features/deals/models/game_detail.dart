/// Một mức giá bán tại cửa hàng cụ thể trong chi tiết game (`GET /games?id=...`).
class StoreDealOption {
  const StoreDealOption({
    required this.dealId,
    required this.storeId,
    required this.price,
    required this.retailPrice,
    required this.savings,
  });

  final String dealId;
  final String storeId;
  final double price;
  final double retailPrice;
  final double savings;

  int get savingsPercent => savings.round().clamp(0, 100);
  bool get isOnSale => savingsPercent > 0 && price < retailPrice;

  factory StoreDealOption.fromJson(Map<String, dynamic> json) {
    return StoreDealOption(
      dealId: '${json['dealID'] ?? ''}'.trim(),
      storeId: '${json['storeID'] ?? ''}'.trim(),
      price: _parseDouble(json['price']),
      retailPrice: _parseDouble(json['retailPrice']),
      savings: _parseDouble(json['savings']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dealID': dealId,
      'storeID': storeId,
      'price': price.toStringAsFixed(2),
      'retailPrice': retailPrice.toStringAsFixed(2),
      'savings': savings.toStringAsFixed(2),
    };
  }

  static double _parseDouble(Object? value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse('$value'.trim()) ?? 0.0;
  }
}

/// Thông tin chi tiết một game PC trả về từ CheapShark (`GET /games?id={gameID}`).
class GameDetail {
  const GameDetail({
    required this.gameId,
    required this.title,
    required this.thumb,
    this.steamAppId,
    required this.cheapestPriceEver,
    required this.cheapestPriceDate,
    required this.deals,
  });

  final String gameId;
  final String title;
  final String thumb;
  final String? steamAppId;
  final double cheapestPriceEver;
  final DateTime? cheapestPriceDate;
  final List<StoreDealOption> deals;

  /// Giá hiện tại thấp nhất trong danh sách các cửa hàng.
  double? get lowestCurrentPrice => deals.isEmpty ? null : deals.first.price;

  /// Kiểm tra mức giá hiện tại có đang bằng hoặc thấp hơn giá thấp nhất lịch sử không.
  bool get isAtHistoricalLow {
    final current = lowestCurrentPrice;
    if (current == null || cheapestPriceEver <= 0) return false;
    return current <= cheapestPriceEver + 0.01;
  }

  factory GameDetail.fromJson(
    Map<String, dynamic> json, {
    required String gameId,
  }) {
    final info = json['info'] is Map<String, dynamic>
        ? json['info'] as Map<String, dynamic>
        : <String, dynamic>{};

    final cheapest = json['cheapestPriceEver'] is Map<String, dynamic>
        ? json['cheapestPriceEver'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawDeals = json['deals'] is List<dynamic>
        ? json['deals'] as List<dynamic>
        : <dynamic>[];

    final parsedDeals = rawDeals
        .whereType<Map<String, dynamic>>()
        .map(StoreDealOption.fromJson)
        .toList()
      ..sort((a, b) => a.price.compareTo(b.price));

    final timestampSeconds = _parseInt(cheapest['date']);
    final parsedDate = timestampSeconds > 0
        ? DateTime.fromMillisecondsSinceEpoch(
            timestampSeconds * 1000,
            isUtc: true,
          ).toLocal()
        : null;

    final rawSteamId = '${info['steamAppID'] ?? ''}'.trim();

    return GameDetail(
      gameId: gameId,
      title: '${info['title'] ?? 'Chi tiết game'}'.trim(),
      thumb: '${info['thumb'] ?? ''}'.trim(),
      steamAppId:
          (rawSteamId.isNotEmpty && rawSteamId != 'null') ? rawSteamId : null,
      cheapestPriceEver: StoreDealOption._parseDouble(cheapest['price']),
      cheapestPriceDate: parsedDate,
      deals: List<StoreDealOption>.unmodifiable(parsedDeals),
    );
  }

  Map<String, dynamic> toJson() {
    final date = cheapestPriceDate;
    final dateSeconds = date == null
        ? 0
        : date.toUtc().millisecondsSinceEpoch ~/ 1000;
    return <String, dynamic>{
      'info': <String, dynamic>{
        'title': title,
        'thumb': thumb,
        'steamAppID': steamAppId,
      },
      'cheapestPriceEver': <String, dynamic>{
        'price': cheapestPriceEver.toStringAsFixed(2),
        'date': dateSeconds,
      },
      'deals': deals.map((d) => d.toJson()).toList(),
    };
  }

  static int _parseInt(Object? value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse('$value'.trim()) ?? 0;
  }
}
