import 'package:shared_preferences/shared_preferences.dart';

/// Dịch vụ lưu trữ cục bộ nhẹ trên Chrome/Web bằng `shared_preferences`.
class LocalPrefsService {
  static const String _currencyModeKey = 'playwise_currency_mode';
  static const String _themeModeKey = 'playwise_theme_mode';
  static const String _recentSearchesKey = 'playwise_recent_searches';
  static const int _maxRecentSearches = 8;

  /// Đọc chế độ hiển thị tiền tệ đã lưu (`USD` hoặc `VND`).
  Future<String> getCurrencyMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_currencyModeKey)?.toUpperCase();
    return saved == 'VND' ? 'VND' : 'USD';
  }

  /// Lưu chế độ hiển thị tiền tệ (`USD` hoặc `VND`).
  Future<void> setCurrencyMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = mode.toUpperCase() == 'VND' ? 'VND' : 'USD';
    await prefs.setString(_currencyModeKey, normalized);
  }

  /// Đọc chế độ giao diện Sáng/Tối đã lưu (`true` = Tối, `false` = Sáng).
  Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeModeKey) ?? false;
  }

  /// Lưu chế độ giao diện Sáng/Tối.
  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeModeKey, isDark);
  }

  /// Đọc danh sách từ khóa tìm kiếm gần đây.
  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentSearchesKey) ?? <String>[];
  }

  /// Thêm một từ khóa mới lên đầu lịch sử tìm kiếm (không trùng lặp).
  Future<List<String>> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getRecentSearches();

    final prefs = await SharedPreferences.getInstance();
    final current = List<String>.from(
      prefs.getStringList(_recentSearchesKey) ?? <String>[],
    );

    current.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);
    if (current.length > _maxRecentSearches) {
      current.removeRange(_maxRecentSearches, current.length);
    }

    await prefs.setStringList(_recentSearchesKey, current);
    return current;
  }

  /// Xóa toàn bộ lịch sử tìm kiếm gần đây.
  Future<void> clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSearchesKey);
  }
}
