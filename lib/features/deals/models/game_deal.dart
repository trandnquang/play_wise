/// Thông tin một ưu đãi game PC trả về từ CheapShark (`GET /deals`).
class GameDeal {
  const GameDeal({
    required this.dealId,
    required this.gameId,
    required this.title,
    required this.storeId,
    required this.salePrice,
    required this.normalPrice,
    required this.savings,
    required this.metacriticScore,
    required this.steamRatingPercent,
    required this.dealRating,
    required this.thumb,
    this.steamAppId,
  });

  final String dealId;
  final String gameId;
  final String title;
  final String storeId;
  final double salePrice;
  final double normalPrice;
  final double savings;
  final int metacriticScore;
  final int steamRatingPercent;
  final double dealRating;
  final String thumb;
  final String? steamAppId;

  /// Phần trăm giảm giá đã làm tròn (ví dụ: `75`).
  int get savingsPercent => savings.round().clamp(0, 100);

  /// Kiểm tra game có đang giảm giá thực sự hay không.
  bool get isOnSale => savingsPercent > 0 && salePrice < normalPrice;

  /// Có điểm chuyên gia (Metacritic) hợp lệ để hiển thị hay không.
  bool get hasMetacritic => metacriticScore > 0;

  /// Có tỷ lệ đánh giá người mua (Steam) hợp lệ để hiển thị hay không.
  bool get hasSteamRating => steamRatingPercent > 0;

  factory GameDeal.fromJson(Map<String, dynamic> json) {
    final rawSteamId = '${json['steamAppID'] ?? ''}'.trim();
    return GameDeal(
      dealId: '${json['dealID'] ?? ''}'.trim(),
      gameId: '${json['gameID'] ?? ''}'.trim(),
      title: '${json['title'] ?? 'Chưa rõ tên game'}'.trim(),
      storeId: '${json['storeID'] ?? ''}'.trim(),
      salePrice: _parseDouble(json['salePrice']),
      normalPrice: _parseDouble(json['normalPrice']),
      savings: _parseDouble(json['savings']),
      metacriticScore: _parseInt(json['metacriticScore']),
      steamRatingPercent: _parseInt(json['steamRatingPercent']),
      dealRating: _parseDouble(json['dealRating']),
      thumb: '${json['thumb'] ?? ''}'.trim(),
      steamAppId:
          (rawSteamId.isNotEmpty && rawSteamId != 'null') ? rawSteamId : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'dealID': dealId,
      'gameID': gameId,
      'title': title,
      'storeID': storeId,
      'salePrice': salePrice.toStringAsFixed(2),
      'normalPrice': normalPrice.toStringAsFixed(2),
      'savings': savings.toStringAsFixed(2),
      'metacriticScore': '$metacriticScore',
      'steamRatingPercent': '$steamRatingPercent',
      'dealRating': dealRating.toStringAsFixed(1),
      'thumb': thumb,
      'steamAppID': steamAppId,
    };
  }

  static double _parseDouble(Object? value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse('$value'.trim()) ?? 0.0;
  }

  static int _parseInt(Object? value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse('$value'.trim()) ??
        (double.tryParse('$value'.trim())?.round() ?? 0);
  }
}
