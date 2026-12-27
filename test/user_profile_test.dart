import 'package:flutter_test/flutter_test.dart';
import 'package:play_wise/features/auth/models/user_profile.dart';

void main() {
  group('UserProfile', () {
    test('fromJson parses valid fields and normalizes currencyMode', () {
      final profile = UserProfile.fromJson(
        <String, dynamic>{
          'id': 'user-123',
          'display_name': 'Minh Khôi',
          'currency_mode': 'vnd',
        },
        email: 'khoi@example.com',
      );

      expect(profile.id, 'user-123');
      expect(profile.email, 'khoi@example.com');
      expect(profile.displayName, 'Minh Khôi');
      expect(profile.currencyMode, 'VND');
    });

    test('fromJson falls back cleanly on missing or invalid fields', () {
      final profile = UserProfile.fromJson(<String, dynamic>{
        'id': 'user-456',
        'display_name': '   ',
        'currency_mode': 'EUR',
      });

      expect(profile.displayName, 'Người chơi PlayWise');
      expect(profile.currencyMode, 'USD');
    });

    test('toJson returns Supabase profiles payload', () {
      const profile = UserProfile(
        id: 'user-789',
        email: 'player@example.com',
        displayName: 'Nam Anh',
        currencyMode: 'VND',
      );

      expect(profile.toJson(), <String, dynamic>{
        'id': 'user-789',
        'display_name': 'Nam Anh',
        'currency_mode': 'VND',
      });
    });
  });
}
