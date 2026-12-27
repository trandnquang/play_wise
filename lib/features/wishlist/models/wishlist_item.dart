/// Thông tin giá thấp nhất hiện tại của một game trả về từ batch `GET /games?ids=...`.
class LiveGamePrice {
  const LiveGamePrice({
    required this.gameId,
    required this.cheapestPrice,
    this.cheapestDealId,
    this.storeId,
  });

  final String gameId;
  final double cheapestPrice;
  final String? cheapestDealId;
  final String? storeId;
}

/// Một mục game trong danh sách theo dõi giá (`wishlist_items` trên Supabase).
class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.userId,
    required this.gameId,
    required this.title,
    required this.thumbUrl,
    required this.savedPrice,
    required this.targetPrice,
    this.note,
    this.createdAt,
    this.currentPrice,
    this.cheapestDealId,
    this.cheapestStoreId,
  });

  final String id;
  final String userId;
  final String gameId;
  final String title;
  final String thumbUrl;
  final double savedPrice;
  final double targetPrice;
  final String? note;
  final DateTime? createdAt;

  /// Giá thấp nhất hiện tại ghép từ CheapShark batch API (không lưu cố định trong DB).
  final double? currentPrice;
  final String? cheapestDealId;
  final String? cheapestStoreId;

  /// Đã chạm hoặc thấp hơn mức giá mục tiêu người dùng đặt ra.
  bool get isTargetReached {
    final live = currentPrice;
    return live != null && live <= targetPrice + 0.001;
  }

  /// Chênh lệch giá từ lúc lưu (`savedPrice - currentPrice`). Dương nghĩa là đã giảm thêm.
  double? get priceSavedSinceAdded {
    final live = currentPrice;
    if (live == null) return null;
    return savedPrice - live;
  }

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'];
    final parsedCreatedAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt)
        : null;

    return WishlistItem(
      id: '${json['id'] ?? ''}'.trim(),
      userId: '${json['user_id'] ?? ''}'.trim(),
      gameId: '${json['game_id'] ?? ''}'.trim(),
      title: '${json['title'] ?? 'Game chưa rõ tên'}'.trim(),
      thumbUrl: '${json['thumb_url'] ?? ''}'.trim(),
      savedPrice: _parseDouble(json['saved_price']),
      targetPrice: _parseDouble(json['target_price']),
      note: (json['note'] as String?)?.trim(),
      createdAt: parsedCreatedAt,
    );
  }

  /// Map gửi lên Supabase khi upsert vào bảng `wishlist_items`.
  Map<String, dynamic> toUpsertJson() {
    final cleanNote = note?.trim();
    return <String, dynamic>{
      'user_id': userId,
      'game_id': gameId,
      'title': title,
      'thumb_url': thumbUrl,
      'saved_price': savedPrice,
      'target_price': targetPrice,
      'note': (cleanNote != null && cleanNote.isNotEmpty) ? cleanNote : null,
    };
  }

  WishlistItem copyWith({
    String? id,
    String? userId,
    String? gameId,
    String? title,
    String? thumbUrl,
    double? savedPrice,
    double? targetPrice,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
    double? currentPrice,
    String? cheapestDealId,
    String? cheapestStoreId,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      gameId: gameId ?? this.gameId,
      title: title ?? this.title,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      savedPrice: savedPrice ?? this.savedPrice,
      targetPrice: targetPrice ?? this.targetPrice,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
      currentPrice: currentPrice ?? this.currentPrice,
      cheapestDealId: cheapestDealId ?? this.cheapestDealId,
      cheapestStoreId: cheapestStoreId ?? this.cheapestStoreId,
    );
  }

  /// Sắp xếp danh sách ưu tiên các game đã chạm giá mục tiêu lên đầu.
  static List<WishlistItem> sortByTargetReached(List<WishlistItem> items) {
    final sorted = List<WishlistItem>.from(items);
    sorted.sort((a, b) {
      if (a.isTargetReached != b.isTargetReached) {
        return a.isTargetReached ? -1 : 1;
      }
      final dateA = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA);
    });
    return sorted;
  }

  static double _parseDouble(Object? value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse('$value'.trim()) ?? 0.0;
  }
}
