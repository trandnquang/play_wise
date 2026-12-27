import 'package:flutter/material.dart';

import '../../../core/services/local_prefs_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/user_profile.dart';

/// Quản lý trạng thái xác thực người dùng, Chế độ Khách, tiền tệ và giao diện Sáng/Tối.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier({
    required this._supabaseService,
    required this._localPrefsService,
  });

  final SupabaseService _supabaseService;
  final LocalPrefsService _localPrefsService;

  UserProfile? _profile;
  bool _isGuest = false;
  String _currencyMode = 'USD';
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoading = false;
  String? _error;

  UserProfile? get profile => _profile;
  bool get isAuthenticated => _profile != null;
  bool get isGuest => _isGuest;
  bool get isSupabaseConfigured => _supabaseService.isConfigured;
  String get currencyMode => _currencyMode;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Khởi tạo phiên đăng nhập và cài đặt cục bộ khi mở ứng dụng (Splash).
  /// Trả về `true` nếu người dùng đã có phiên đăng nhập hợp lệ.
  Future<bool> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currencyMode = await _localPrefsService.getCurrencyMode();
      final dark = await _localPrefsService.isDarkMode();
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;

      final currentProfile = await _supabaseService.getCurrentProfile();
      _profile = currentProfile;

      if (currentProfile != null) {
        _isGuest = false;
        _currencyMode = currentProfile.currencyMode;
        await _localPrefsService.setCurrencyMode(_currencyMode);
        return true;
      }
      return false;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Đăng nhập bằng email và mật khẩu. Trả về `true` khi thành công.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final signedInProfile = await _supabaseService.signIn(
        email: email,
        password: password,
      );
      _profile = signedInProfile;
      _isGuest = false;
      _currencyMode = signedInProfile.currencyMode;
      await _localPrefsService.setCurrencyMode(_currencyMode);
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Đăng ký tài khoản mới. Trả về `true` khi thành công.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final createdProfile = await _supabaseService.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      _profile = createdProfile;
      _isGuest = false;
      _currencyMode = createdProfile.currencyMode;
      await _localPrefsService.setCurrencyMode(_currencyMode);
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Bật Chế độ Khách để khám phá ưu đãi mà không cần đăng nhập.
  void enterGuestMode() {
    _profile = null;
    _isGuest = true;
    _error = null;
    notifyListeners();
  }

  /// Đăng xuất khỏi tài khoản hiện tại và quay về trạng thái chưa đăng nhập.
  Future<void> signOut() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.signOut();
      _profile = null;
      _isGuest = false;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Chuyển đổi chế độ hiển thị tiền tệ (`USD` hoặc `VND`) và lưu lại.
  Future<void> setCurrencyMode(String mode) async {
    final normalized = mode.toUpperCase() == 'VND' ? 'VND' : 'USD';
    _currencyMode = normalized;
    final current = _profile;
    if (current != null) {
      _profile = current.copyWith(currencyMode: normalized);
    }
    notifyListeners();

    await _localPrefsService.setCurrencyMode(normalized);
    if (current != null && _supabaseService.isConfigured) {
      try {
        await _supabaseService.updateProfile(
          userId: current.id,
          email: current.email,
          currencyMode: normalized,
        );
      } catch (_) {
        // Giữ nguyên lựa chọn cục bộ nếu đồng bộ lên Supabase tạm thời lỗi.
      }
    }
  }

  /// Đổi chế độ giao diện Sáng/Tối và lưu vào `shared_preferences`.
  Future<void> setDarkMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _localPrefsService.setDarkMode(isDark);
  }

  /// Cập nhật tên hiển thị của người dùng lên bảng `profiles` trên Supabase.
  Future<bool> updateDisplayName(String displayName) async {
    final current = _profile;
    final cleanName = displayName.trim();
    if (current == null || cleanName.isEmpty) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _supabaseService.updateProfile(
        userId: current.id,
        email: current.email,
        displayName: cleanName,
      );
      _profile = updated ?? current.copyWith(displayName: cleanName);
      return true;
    } catch (e) {
      _error = _supabaseService.errorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Xóa thông báo lỗi hiện tại khi người dùng bắt đầu nhập lại.
  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
