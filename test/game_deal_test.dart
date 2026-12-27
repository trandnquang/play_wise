import 'package:flutter_test/flutter_test.dart';
import 'package:play_wise/core/utils/price_formatter.dart';
import 'package:play_wise/core/widgets/game_thumbnail.dart';
import 'package:play_wise/features/deals/models/game_deal.dart';
import 'package:play_wise/features/deals/models/store_info.dart';

void main() {
  group('StoreInfo', () {
    test('fromJson parses storeID, storeName and active flag', () {
      final steam = StoreInfo.fromJson(<String, dynamic>{
        'storeID': '1',
        'storeName': 'Steam',
        'isActive': 1,
      });

      expect(steam.storeId, '1');
      expect(steam.storeName, 'Steam');
      expect(steam.isActive, isTrue);
    });
  });

  group('GameDeal', () {
    test('fromJson parses CheapShark numeric strings safely', () {
      final deal = GameDeal.fromJson(<String, dynamic>{
        'dealID': 'abc123',
        'gameID': '612',
        'title': 'The Witcher 3: Wild Hunt',
        'storeID': '1',
        'salePrice': '9.99',
        'normalPrice': '39.99',
        'savings': '75.018755',
        'metacriticScore': '93',
        'steamRatingPercent': '96',
        'dealRating': '9.4',
        'thumb': 'https://example.com/witcher3.jpg',
      });

      expect(deal.dealId, 'abc123');
      expect(deal.gameId, '612');
      expect(deal.title, 'The Witcher 3: Wild Hunt');
      expect(deal.salePrice, 9.99);
      expect(deal.normalPrice, 39.99);
      expect(deal.savingsPercent, 75);
      expect(deal.isOnSale, isTrue);
      expect(deal.metacriticScore, 93);
      expect(deal.hasMetacritic, isTrue);
      expect(deal.steamRatingPercent, 96);
      expect(deal.dealRating, 9.4);
    });

    test('fromJson handles missing or invalid numeric strings without throwing', () {
      final deal = GameDeal.fromJson(<String, dynamic>{
        'dealID': 'bad-1',
        'gameID': '999',
        'title': 'Unknown Game',
        'storeID': '7',
        'salePrice': 'invalid',
        'normalPrice': null,
        'savings': '',
        'metacriticScore': '0',
      });

      expect(deal.salePrice, 0.0);
      expect(deal.normalPrice, 0.0);
      expect(deal.savingsPercent, 0);
      expect(deal.isOnSale, isFalse);
      expect(deal.hasMetacritic, isFalse);
    });
  });

  group('PriceFormatter', () {
    test('formats USD, VND estimate and discount percentage', () {
      expect(PriceFormatter.formatUsd(14.99), r'$14.99');
      expect(PriceFormatter.formatUsd(0), 'Miễn phí');
      expect(PriceFormatter.formatVnd(15.0), '~375.000 ₫');
      expect(PriceFormatter.format(10.0, currencyMode: 'VND'), '~250.000 ₫');
      expect(PriceFormatter.formatDiscount(74.8), '-75%');
    });
  });

  group('GameThumbnail HD fallback', () {
    test('prioritizes Steam capsule_616x353 -> header -> CheapShark thumb', () {
      final urls = GameThumbnail.resolveCandidates(
        imageUrl: 'https://cheapshark.example/thumb.jpg',
        steamAppId: '292030',
      );

      expect(urls.length, 3);
      expect(urls[0], contains('/292030/capsule_616x353.jpg'));
      expect(urls[1], contains('/292030/header.jpg'));
      expect(urls[2], 'https://cheapshark.example/thumb.jpg');
    });

    test('falls back directly to thumb when steamAppId is null', () {
      final urls = GameThumbnail.resolveCandidates(
        imageUrl: 'https://cheapshark.example/thumb.jpg',
      );

      expect(urls, <String>['https://cheapshark.example/thumb.jpg']);
    });
  });
}
