import 'package:dio/dio.dart';

import '../../features/deals/models/game_deal.dart';
import '../../features/deals/models/game_detail.dart';
import '../../features/deals/models/store_info.dart';
import '../../features/wishlist/models/wishlist_item.dart';

/// Dịch vụ gọi CheapShark Public API v1.0 qua 1 instance `Dio` dùng chung.
class CheapSharkService {
  CheapSharkService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
            ),
          );

  static const String baseUrl = 'https://www.cheapshark.com/api/1.0';
  final Dio _dio;

  /// Tạo đường dẫn chuyển hướng chính thức tới cửa hàng bán ưu đãi.
  static String redirectUrl(String dealId) =>
      'https://www.cheapshark.com/redirect?dealID=$dealId';

  /// Tải danh sách toàn bộ cửa hàng (`GET /stores`).
  Future<List<StoreInfo>> getStores() async {
    final response = await _dio.get<List<dynamic>>('/stores');
    final rawList = response.data ?? <dynamic>[];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(StoreInfo.fromJson)
        .toList();
  }

  /// Tải danh sách ưu đãi game đang giảm giá (`GET /deals`).
  Future<List<GameDeal>> getDeals({
    String? title,
    String? storeId,
    double? upperPrice,
    String sortBy = 'DealRating',
    int pageSize = 24,
  }) async {
    final queryParams = <String, dynamic>{
      'pageSize': pageSize,
      'onSale': 1,
      'sortBy': sortBy,
    };

    final cleanTitle = title?.trim();
    if (cleanTitle != null && cleanTitle.isNotEmpty) {
      queryParams['title'] = cleanTitle;
    }
    if (storeId != null && storeId.isNotEmpty) {
      queryParams['storeID'] = storeId;
    }
    if (upperPrice != null && upperPrice > 0) {
      queryParams['upperPrice'] = upperPrice.round();
    }

    final response = await _dio.get<List<dynamic>>(
      '/deals',
      queryParameters: queryParams,
    );
    final rawList = response.data ?? <dynamic>[];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(GameDeal.fromJson)
        .toList();
  }

  /// Tải thông tin chi tiết một game, giá thấp nhất lịch sử và bảng giá giữa các cửa hàng (`GET /games?id=...`).
  Future<GameDetail> getGameDetail(String gameId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/games',
      queryParameters: <String, dynamic>{'id': gameId},
    );
    final data = response.data ?? <String, dynamic>{};
    return GameDetail.fromJson(data, gameId: gameId);
  }

  /// Tải giá thấp nhất hiện tại cho nhiều game trong ĐÚNG 1 request (`GET /games?ids=...`) để chống lỗi HTTP 429.
  Future<Map<String, LiveGamePrice>> getBatchPrices(
    List<String> gameIds,
  ) async {
    final uniqueIds = gameIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (uniqueIds.isEmpty) return <String, LiveGamePrice>{};

    final response = await _dio.get<dynamic>(
      '/games',
      queryParameters: <String, dynamic>{'ids': uniqueIds.join(',')},
    );

    final raw = response.data;
    if (raw is! Map<String, dynamic>) return <String, LiveGamePrice>{};

    final result = <String, LiveGamePrice>{};
    for (final entry in raw.entries) {
      final gameId = entry.key;
      final value = entry.value;
      if (value is! Map<String, dynamic>) continue;

      final rawDeals = value['deals'];
      if (rawDeals is! List<dynamic> || rawDeals.isEmpty) continue;

      final parsedDeals = rawDeals
          .whereType<Map<String, dynamic>>()
          .map(StoreDealOption.fromJson)
          .toList()
        ..sort((a, b) => a.price.compareTo(b.price));

      if (parsedDeals.isEmpty) continue;
      final best = parsedDeals.first;
      result[gameId] = LiveGamePrice(
        gameId: gameId,
        cheapestPrice: best.price,
        cheapestDealId: best.dealId,
        storeId: best.storeId,
      );
    }

    return result;
  }

  /// Dịch lỗi mạng và mã trạng thái HTTP từ `DioException` sang tiếng Việt.
  String errorMessage(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode == null) {
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout) {
          return 'Kết nối đến máy chủ ưu đãi quá thời gian. Vui lòng thử lại.';
        }
        return 'Không thể kết nối mạng tới CheapShark. Vui lòng kiểm tra kết nối Internet.';
      }

      switch (statusCode) {
        case 400:
          return 'Tham số tìm kiếm không hợp lệ. Vui lòng kiểm tra lại bộ lọc.';
        case 401:
        case 403:
          return 'Yêu cầu bị từ chối bởi máy chủ ưu đãi.';
        case 404:
          return 'Không tìm thấy dữ liệu ưu đãi tương ứng.';
        case 429:
          return 'Hệ thống đang gửi quá nhiều yêu cầu. Vui lòng đợi vài giây rồi thử lại.';
        default:
          if (statusCode >= 500) {
            return 'Máy chủ CheapShark đang tạm thời gặp sự cố ($statusCode). Vui lòng thử lại sau.';
          }
          return 'Lỗi tải dữ liệu ưu đãi (mã $statusCode). Vui lòng thử lại.';
      }
    }

    return 'Đã xảy ra lỗi khi tải danh sách ưu đãi. Vui lòng thử lại.';
  }
}
