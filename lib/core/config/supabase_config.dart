/// Cấu hình kết nối Supabase qua biến môi trường biên dịch (`--dart-define`).
///
/// Chạy ứng dụng trên Chrome kèm khóa Supabase:
/// ```bash
/// flutter run -d chrome \
///   --dart-define=SUPABASE_URL=https://your-project.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
/// ```
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _legacyAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Khóa công khai dùng cho `Supabase.initialize` (ưu tiên `SUPABASE_PUBLISHABLE_KEY`).
  static String get publishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _legacyAnonKey;

  /// Giữ tương thích ngược cho các vị trí gọi tên cũ.
  static String get anonKey => publishableKey;

  /// Kiểm tra xem cấu hình Supabase đã được truyền đầy đủ chưa.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
