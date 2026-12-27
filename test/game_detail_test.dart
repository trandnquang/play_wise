import 'package:flutter_test/flutter_test.dart';
import 'package:play_wise/features/deals/models/game_detail.dart';

void main() {
  group('GameDetail', () {
    test('fromJson parses cheapestPriceEver, Unix date, and sorts deals ascending', () {
      final detail = GameDetail.fromJson(
        <String, dynamic>{
          'info': <String, dynamic>{
            'title': 'Hades',
            'thumb': 'https://example.com/hades.jpg',
          },
          'cheapestPriceEver': <String, dynamic>{
            'price': '8.49',
            'date': 1700000000,
          },
          'deals': <Map<String, dynamic>>[
            <String, dynamic>{
              'storeID': '25',
              'dealID': 'epic-deal',
              'price': '12.49',
              'retailPrice': '24.99',
              'savings': '50.02',
            },
            <String, dynamic>{
              'storeID': '1',
              'dealID': 'steam-deal',
              'price': '8.49',
              'retailPrice': '24.99',
              'savings': '66.03',
            },
          ],
        },
        gameId: '200',
      );

      expect(detail.gameId, '200');
      expect(detail.title, 'Hades');
      expect(detail.cheapestPriceEver, 8.49);
      expect(detail.cheapestPriceDate, isNotNull);
      expect(detail.deals.length, 2);
      expect(detail.deals.first.storeId, '1');
      expect(detail.deals.first.price, 8.49);
      expect(detail.lowestCurrentPrice, 8.49);
      expect(detail.isAtHistoricalLow, isTrue);
    });

    test('fromJson handles empty payload cleanly', () {
      final detail = GameDetail.fromJson(<String, dynamic>{}, gameId: '404');

      expect(detail.gameId, '404');
      expect(detail.deals, isEmpty);
      expect(detail.lowestCurrentPrice, isNull);
      expect(detail.isAtHistoricalLow, isFalse);
      expect(detail.cheapestPriceDate, isNull);
    });
  });
}
