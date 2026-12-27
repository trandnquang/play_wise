/// Mô hình hồ sơ người dùng PlayWise (ánh xạ với bảng `profiles` trên Supabase).
class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    this.currencyMode = 'USD',
  });

  final String id;
  final String email;
  final String displayName;
  final String currencyMode;

  /// Khởi tạo từ bản ghi JSON trả về bởi bảng `profiles`.
  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    String email = '',
  }) {
    final rawCurrency = (json['currency_mode'] as String?)?.toUpperCase();
    final normalizedCurrency = rawCurrency == 'VND' ? 'VND' : 'USD';
    final rawName = (json['display_name'] as String?)?.trim() ?? '';

    return UserProfile(
      id: (json['id'] as String?) ?? '',
      email: (json['email'] as String?) ?? email,
      displayName: rawName.isNotEmpty ? rawName : 'Người chơi PlayWise',
      currencyMode: normalizedCurrency,
    );
  }

  /// Chuyển sang Map tương ứng với các cột lưu trong bảng `profiles`.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'display_name': displayName,
      'currency_mode': currencyMode,
    };
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    String? currencyMode,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      currencyMode: currencyMode ?? this.currencyMode,
    );
  }
}
