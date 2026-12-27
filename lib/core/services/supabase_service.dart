import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/models/user_profile.dart';
import '../../features/wishlist/models/wishlist_item.dart';
import '../config/supabase_config.dart';

/// Dịch vụ tập trung mọi tương tác với Supabase Auth và cơ sở dữ liệu PostgreSQL.
class SupabaseService {
  static const String _profilesTable = 'profiles';
  static const String _wishlistTable = 'wishlist_items';

  SupabaseClient? get _client =>
      SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  /// Kiểm tra ứng dụng đã có cấu hình kết nối Supabase hay chưa.
  bool get isConfigured => SupabaseConfig.isConfigured;

  /// Lấy thông tin người dùng hiện tại nếu đã có phiên đăng nhập hợp lệ.
  Future<UserProfile?> getCurrentProfile() async {
    final client = _client;
    if (client == null) return null;

    final user = client.auth.currentUser;
    if (user == null) return null;

    return _fetchOrFallbackProfile(client, user);
  }

  /// Đăng nhập bằng email và mật khẩu.
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Không thể xác thực tài khoản lúc này.');
    }

    return _fetchOrFallbackProfile(client, user);
  }

  /// Đăng ký tài khoản mới và đồng bộ tên hiển thị vào bảng `profiles`.
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = _requireClient();
    final cleanEmail = email.trim();
    final cleanName = displayName.trim();

    final response = await client.auth.signUp(
      email: cleanEmail,
      password: password,
      data: <String, dynamic>{'display_name': cleanName},
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Không thể tạo tài khoản mới lúc này.');
    }

    final profile = UserProfile(
      id: user.id,
      email: user.email ?? cleanEmail,
      displayName: cleanName,
      currencyMode: 'USD',
    );

    // Chỉ upsert bảng profiles khi phiên đã kích hoạt (có session ngay sau đăng ký).
    if (response.session != null) {
      try {
        await client.from(_profilesTable).upsert(<String, dynamic>{
          ...profile.toJson(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      } on PostgrestException {
        // Bỏ qua nếu trigger phía database đã tạo sẵn hồ sơ hoặc RLS đang chờ xác nhận email.
      }
    }

    return profile;
  }

  /// Đăng xuất khỏi phiên hiện tại.
  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  /// Cập nhật tên hiển thị hoặc chế độ tiền tệ của người dùng trên Supabase.
  Future<UserProfile?> updateProfile({
    required String userId,
    required String email,
    String? displayName,
    String? currencyMode,
  }) async {
    final client = _client;
    if (client == null) return null;

    final updates = <String, dynamic>{
      'id': userId,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (displayName != null && displayName.trim().isNotEmpty) {
      updates['display_name'] = displayName.trim();
    }
    if (currencyMode != null) {
      updates['currency_mode'] =
          currencyMode.toUpperCase() == 'VND' ? 'VND' : 'USD';
    }

    final data = await client
        .from(_profilesTable)
        .upsert(updates)
        .select()
        .maybeSingle();

    if (data == null) return null;
    return UserProfile.fromJson(data, email: email);
  }

  /// Lấy toàn bộ danh sách game đang theo dõi của người dùng hiện tại.
  Future<List<WishlistItem>> getWishlist() async {
    final client = _requireClient();
    final user = client.auth.currentUser;
    if (user == null) return <WishlistItem>[];

    final rows = await client
        .from(_wishlistTable)
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return rows
        .whereType<Map<String, dynamic>>()
        .map(WishlistItem.fromJson)
        .toList();
  }

  /// Thêm mới hoặc cập nhật mục theo dõi (`onConflict: 'user_id,game_id'`).
  Future<WishlistItem> upsertWishlistItem(WishlistItem item) async {
    final client = _requireClient();
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Vui lòng đăng nhập để lưu vào danh sách theo dõi.');
    }

    final payload = item.copyWith(userId: user.id).toUpsertJson();
    final row = await client
        .from(_wishlistTable)
        .upsert(payload, onConflict: 'user_id,game_id')
        .select()
        .single();

    return WishlistItem.fromJson(row);
  }

  /// Cập nhật mức giá mục tiêu và ghi chú của một mục trong danh sách theo dõi.
  Future<WishlistItem> updateWishlistItem(
    String id, {
    required double targetPrice,
    String? note,
  }) async {
    final client = _requireClient();
    final cleanNote = note?.trim();

    final row = await client
        .from(_wishlistTable)
        .update(<String, dynamic>{
          'target_price': targetPrice,
          'note': (cleanNote != null && cleanNote.isNotEmpty) ? cleanNote : null,
        })
        .eq('id', id)
        .select()
        .single();

    return WishlistItem.fromJson(row);
  }

  /// Xóa một mục khỏi danh sách theo dõi.
  Future<void> deleteWishlistItem(String id) async {
    final client = _requireClient();
    await client.from(_wishlistTable).delete().eq('id', id);
  }

  /// Chuyển đổi ngoại lệ Supabase/Auth sang thông báo tiếng Việt dễ hiểu.
  String errorMessage(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'Email hoặc mật khẩu không đúng. Vui lòng kiểm tra lại.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Email chưa được xác nhận. Vui lòng kiểm tra hộp thư của bạn.';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already been registered')) {
        return 'Email này đã được đăng ký. Vui lòng đăng nhập hoặc dùng email khác.';
      }
      if (msg.contains('password should be at least')) {
        return 'Mật khẩu quá ngắn. Vui lòng nhập tối thiểu 6 ký tự.';
      }
      if (msg.contains('rate limit') || msg.contains('too many requests')) {
        return 'Bạn thao tác quá nhanh. Vui lòng đợi một lát rồi thử lại.';
      }
      if (msg.contains('network') || msg.contains('failed to fetch')) {
        return 'Không thể kết nối đến máy chủ xác thực. Vui lòng kiểm tra mạng.';
      }
      return error.message;
    }

    if (error is PostgrestException) {
      if (error.code == '23505') {
        return 'Dữ liệu này đã tồn tại trên hệ thống.';
      }
      if (error.code == '42501') {
        return 'Bạn không có quyền thực hiện thao tác này.';
      }
      return 'Lỗi đồng bộ dữ liệu máy chủ. Vui lòng thử lại sau.';
    }

    final text = error.toString().replaceFirst('Exception: ', '').trim();
    return text.isNotEmpty ? text : 'Đã xảy ra lỗi. Vui lòng thử lại sau.';
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw Exception(
        'Chưa cấu hình kết nối Supabase. Bạn có thể chọn "Tiếp tục với Chế độ Khách" để khám phá ưu đãi.',
      );
    }
    return client;
  }

  Future<UserProfile> _fetchOrFallbackProfile(
    SupabaseClient client,
    User user,
  ) async {
    final fallbackEmail = user.email ?? '';
    final metadataName = (user.userMetadata?['display_name'] as String?)?.trim();
    final defaultName = (metadataName != null && metadataName.isNotEmpty)
        ? metadataName
        : (fallbackEmail.contains('@')
              ? fallbackEmail.split('@').first
              : 'Người chơi PlayWise');

    try {
      final row = await client
          .from(_profilesTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (row != null) {
        return UserProfile.fromJson(row, email: fallbackEmail);
      }
    } on PostgrestException {
      // Trả về hồ sơ mặc định từ phiên Auth nếu bảng profiles chưa sẵn sàng.
    }

    return UserProfile(
      id: user.id,
      email: fallbackEmail,
      displayName: defaultName,
      currencyMode: 'USD',
    );
  }
}
