import 'package:flutter/foundation.dart';

import '../../../core/services/cheapshark_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/wishlist_item.dart';

/// Quản lý danh sách game theo dõi (Supabase) và đối chiếu giá trực tiếp theo lô (`GET /games?ids=...`).
class WishlistNotifier extends ChangeNotifier {
  WishlistNotifier({
    required this._supabaseService,
    required this._cheapSharkService,
  });

  final SupabaseService _supabaseService;
  final CheapSharkService _cheapSharkService;

  List<WishlistItem> _items = <WishlistItem>[];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  String? _priceSyncWarning;

  List<WishlistItem> get items => List<WishlistItem>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String? get priceSyncWarning => _priceSyncWarning;

  /// Tổng số game đã chạm hoặc thấp hơn mức giá mục tiêu.
  int get targetReachedCount =>
      _items.where((item) => item.isTargetReached).length;

  /// Tìm mục theo dõi hiện có theo `gameId`.
  WishlistItem? findByGameId(String gameId) {
    for (final item in _items) {
      if (item.gameId == gameId) return item;
    }
    return null;
  }

  bool containsGame(String gameId) => findByGameId(gameId) != null;

  /// Tải danh sách từ Supabase và ghép giá thấp nhất trực tiếp bằng 1 request CheapShark duy nhất.
  Future<void> loadWishlist() async {
    _isLoading = true;
    _error = null;
    _priceSyncWarning = null;
    notifyListeners();

    try {
      final savedItems = await _supabaseService.getWishlist();
      if (savedItems.isEmpty) {
        _items = <WishlistItem>[];
        return;
      }

      try {
        final gameIds = savedItems.map((e) => e.gameId).toList();
        final livePrices = await _cheapSharkService.getBatchPrices(gameIds);

        final merged = savedItems.map((item) {
          final live = livePrices[item.gameId];
          if (live == null) return item;
          return item.copyWith(
            currentPrice: live.cheapestPrice,
            cheapestDealId: live.cheapestDealId,
            cheapestStoreId: live.storeId,
          );
        }).toList();

        _items = WishlistItem.sortByTargetReached(merged);
      } catch (_) {
        // Vẫn hiển thị danh sách đã lưu trên Supabase kèm cảnh báo nhẹ nếu CheapShark tạm lỗi.
        _items = WishlistItem.sortByTargetReached(savedItems);
        _priceSyncWarning =
            'Tạm thời không cập nhật được giá mới nhất từ CheapShark. Đang hiển thị dữ liệu đã lưu.';
      }
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Thêm mới hoặc cập nhật một game vào danh sách theo dõi. Trả về `true` nếu thành công.
  Future<bool> saveWishlistItem({
    required String gameId,
    required String title,
    required String thumbUrl,
    required double savedPrice,
    required double targetPrice,
    String? note,
    String? currentDealId,
    String? currentStoreId,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final draft = WishlistItem(
        id: '',
        userId: '',
        gameId: gameId,
        title: title,
        thumbUrl: thumbUrl,
        savedPrice: savedPrice,
        targetPrice: targetPrice,
        note: note,
      );

      final saved = await _supabaseService.upsertWishlistItem(draft);
      final existing = findByGameId(gameId);
      final merged = saved.copyWith(
        currentPrice: existing?.currentPrice ?? savedPrice,
        cheapestDealId: existing?.cheapestDealId ?? currentDealId,
        cheapestStoreId: existing?.cheapestStoreId ?? currentStoreId,
      );

      final next = List<WishlistItem>.from(_items)
        ..removeWhere((item) => item.gameId == gameId || item.id == saved.id)
        ..add(merged);
      _items = WishlistItem.sortByTargetReached(next);
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Cập nhật mức giá mục tiêu và ghi chú cho một mục đã lưu.
  Future<bool> updateTargetPrice(
    String id, {
    required double targetPrice,
    String? note,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _supabaseService.updateWishlistItem(
        id,
        targetPrice: targetPrice,
        note: note,
      );

      final next = _items.map((item) {
        if (item.id != id) return item;
        return updated.copyWith(
          currentPrice: item.currentPrice,
          cheapestDealId: item.cheapestDealId,
          cheapestStoreId: item.cheapestStoreId,
        );
      }).toList();

      _items = WishlistItem.sortByTargetReached(next);
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Xóa một game khỏi danh sách theo dõi.
  Future<bool> deleteItem(String id) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.deleteWishlistItem(id);
      _items = _items.where((item) => item.id != id).toList();
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Xóa dữ liệu bộ nhớ tạm khi người dùng đăng xuất.
  void clear() {
    _items = <WishlistItem>[];
    _error = null;
    _priceSyncWarning = null;
    _isLoading = false;
    _isSaving = false;
    notifyListeners();
  }
}
