import 'package:flutter_test/flutter_test.dart';
import 'package:play_wise/features/wishlist/models/wishlist_item.dart';

void main() {
  group('WishlistItem', () {
    test('fromJson parses Supabase row and computes target-reached logic', () {
      final item = WishlistItem.fromJson(<String, dynamic>{
        'id': 'row-1',
        'user_id': 'user-1',
        'game_id': '612',
        'title': 'The Witcher 3',
        'thumb_url': 'https://example.com/w3.jpg',
        'saved_price': 14.99,
        'target_price': 10.0,
        'note': 'Chờ giảm thêm',
        'created_at': '2026-12-27T10:00:00Z',
      });

      expect(item.id, 'row-1');
      expect(item.gameId, '612');
      expect(item.savedPrice, 14.99);
      expect(item.targetPrice, 10.0);
      expect(item.isTargetReached, isFalse);
      expect(item.priceSavedSinceAdded, isNull);

      final matched = item.copyWith(currentPrice: 9.99);
      expect(matched.isTargetReached, isTrue);
      expect(matched.priceSavedSinceAdded, closeTo(5.0, 0.001));
    });

    test('sortByTargetReached puts reached items at the top', () {
      final notReached = WishlistItem(
        id: '1',
        userId: 'u',
        gameId: '10',
        title: 'Game A',
        thumbUrl: '',
        savedPrice: 20,
        targetPrice: 10,
        currentPrice: 15,
        createdAt: DateTime.utc(2026, 12, 27, 12),
      );
      final reached = WishlistItem(
        id: '2',
        userId: 'u',
        gameId: '20',
        title: 'Game B',
        thumbUrl: '',
        savedPrice: 30,
        targetPrice: 15,
        currentPrice: 12,
        createdAt: DateTime.utc(2026, 12, 27, 10),
      );

      final sorted = WishlistItem.sortByTargetReached(<WishlistItem>[
        notReached,
        reached,
      ]);

      expect(sorted.first.gameId, '20');
      expect(sorted.last.gameId, '10');
    });

    test('toUpsertJson omits blank notes cleanly', () {
      const item = WishlistItem(
        id: '',
        userId: 'u-1',
        gameId: '100',
        title: 'Hades',
        thumbUrl: 'https://example.com/hades.jpg',
        savedPrice: 12.49,
        targetPrice: 8.99,
        note: '   ',
      );

      final payload = item.toUpsertJson();
      expect(payload['user_id'], 'u-1');
      expect(payload['game_id'], '100');
      expect(payload['target_price'], 8.99);
      expect(payload['note'], isNull);
    });
  });
}
