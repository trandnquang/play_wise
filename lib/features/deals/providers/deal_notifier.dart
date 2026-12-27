import 'package:flutter/foundation.dart';

import '../../../core/services/cheapshark_service.dart';
import '../../../core/services/local_prefs_service.dart';
import '../models/game_deal.dart';
import '../models/store_info.dart';

/// Quản lý danh sách ưu đãi, bản đồ cửa hàng, bộ lọc và lịch sử tìm kiếm cho Tab Khám phá.
class DealNotifier extends ChangeNotifier {
  DealNotifier({
    required this._cheapSharkService,
    required this._localPrefsService,
  });

  final CheapSharkService _cheapSharkService;
  final LocalPrefsService _localPrefsService;

  static const List<String> _priorityStoreIds = <String>[
    '1', // Steam
    '25', // Epic Games Store
    '7', // GOG
    '11', // Humble Store
    '15', // Fanatical
  ];

  Map<String, StoreInfo> _storesById = <String, StoreInfo>{};
  List<StoreInfo> _activeStores = <StoreInfo>[];
  List<GameDeal> _deals = <GameDeal>[];
  List<String> _recentSearches = <String>[];

  String _searchQuery = '';
  String? _selectedStoreId;
  double? _upperPrice;
  String _sortBy = 'DealRating';

  bool _isLoading = false;
  bool _hasInitialized = false;
  String? _error;

  List<StoreInfo> get activeStores => List<StoreInfo>.unmodifiable(_activeStores);
  List<GameDeal> get deals => List<GameDeal>.unmodifiable(_deals);
  List<String> get recentSearches =>
      List<String>.unmodifiable(_recentSearches);

  String get searchQuery => _searchQuery;
  String? get selectedStoreId => _selectedStoreId;
  double? get upperPrice => _upperPrice;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedStoreId != null ||
      _upperPrice != null ||
      _sortBy != 'DealRating';

  /// Tra tên cửa hàng từ `storeID` đã cache trong bộ nhớ.
  String storeNameOf(String storeId) {
    return _storesById[storeId]?.storeName ?? 'Cửa hàng #$storeId';
  }

  /// Tải song song `/stores`, `/deals` và lịch sử tìm kiếm trong lần mở đầu tiên.
  Future<void> initialize({bool forceRefresh = false}) async {
    if (_hasInitialized && !forceRefresh && _deals.isNotEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _cheapSharkService.getStores(),
        _cheapSharkService.getDeals(
          title: _searchQuery,
          storeId: _selectedStoreId,
          upperPrice: _upperPrice,
          sortBy: _sortBy,
        ),
        _localPrefsService.getRecentSearches(),
      ]);

      final stores = results[0] as List<StoreInfo>;
      final fetchedDeals = results[1] as List<GameDeal>;
      final searches = results[2] as List<String>;

      _cacheStores(stores);
      _deals = fetchedDeals;
      _recentSearches = searches;
      _hasInitialized = true;
    } catch (e) {
      _error = _cheapSharkService.errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tải lại danh sách ưu đãi theo bộ lọc hiện tại (dùng cho kéo làm mới hoặc nút Thử lại).
  Future<void> refreshDeals() async {
    if (_storesById.isEmpty) {
      await initialize(forceRefresh: true);
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _deals = await _cheapSharkService.getDeals(
        title: _searchQuery,
        storeId: _selectedStoreId,
        upperPrice: _upperPrice,
        sortBy: _sortBy,
      );
    } catch (e) {
      _error = _cheapSharkService.errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tìm kiếm ưu đãi theo tên game và lưu vào lịch sử tìm kiếm gần đây.
  Future<void> search(String query) async {
    final trimmed = query.trim();
    _searchQuery = trimmed;

    if (trimmed.isNotEmpty) {
      _recentSearches = await _localPrefsService.addRecentSearch(trimmed);
    }

    await refreshDeals();
  }

  /// Xóa toàn bộ lịch sử tìm kiếm gần đây.
  Future<void> clearRecentSearches() async {
    await _localPrefsService.clearRecentSearches();
    _recentSearches = <String>[];
    notifyListeners();
  }

  /// Lọc theo cửa hàng (`null` nghĩa là tất cả cửa hàng).
  Future<void> setStoreFilter(String? storeId) async {
    if (_selectedStoreId == storeId) return;
    _selectedStoreId = storeId;
    await refreshDeals();
  }

  /// Lọc theo mức giá tối đa tính bằng USD (`null` nghĩa là không giới hạn).
  Future<void> setUpperPrice(double? price) async {
    if (_upperPrice == price) return;
    _upperPrice = price;
    await refreshDeals();
  }

  /// Đổi tiêu chí sắp xếp (`DealRating`, `Savings`, `Price`, `Metacritic`).
  Future<void> setSortBy(String sortBy) async {
    if (_sortBy == sortBy) return;
    _sortBy = sortBy;
    await refreshDeals();
  }

  /// Đặt lại toàn bộ từ khóa tìm kiếm và bộ lọc về mặc định.
  Future<void> resetFilters() async {
    _searchQuery = '';
    _selectedStoreId = null;
    _upperPrice = null;
    _sortBy = 'DealRating';
    await refreshDeals();
  }

  void _cacheStores(List<StoreInfo> stores) {
    _storesById = <String, StoreInfo>{
      for (final store in stores) store.storeId: store,
    };

    final active = stores.where((s) => s.isActive).toList();
    active.sort((a, b) {
      final indexA = _priorityStoreIds.indexOf(a.storeId);
      final indexB = _priorityStoreIds.indexOf(b.storeId);
      if (indexA != -1 && indexB != -1) return indexA.compareTo(indexB);
      if (indexA != -1) return -1;
      if (indexB != -1) return 1;
      return a.storeName.compareTo(b.storeName);
    });
    _activeStores = active;
  }
}
