import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../core/widgets/game_thumbnail.dart';
import '../models/game_deal.dart';

/// Thẻ hiển thị một ưu đãi game PC trên lưới Khám phá.
class DealCard extends StatelessWidget {
  const DealCard({
    super.key,
    required this.deal,
    required this.storeName,
    required this.currencyMode,
    this.onTap,
  });

  final GameDeal deal;
  final String storeName;
  final String currencyMode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildThumbnailWithBadge(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM - 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deal.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    _buildStoreAndRatings(),
                    const Spacer(),
                    _buildPriceFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailWithBadge() {
    return Stack(
      children: [
        Hero(
          tag: 'game-thumb-${deal.dealId}',
          child: GameThumbnail(
            imageUrl: deal.thumb,
            steamAppId: deal.steamAppId,
            borderRadius: 0,
          ),
        ),
        if (deal.savingsPercent > 0)
          Positioned(
            top: AppSizes.paddingS,
            right: AppSizes.paddingS,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.saleAccent,
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Text(
                PriceFormatter.formatDiscount(deal.savings),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStoreAndRatings() {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _MetaPill(
          icon: Icons.storefront_outlined,
          label: storeName,
          background: AppColors.surfaceVariant,
          foreground: AppColors.textSecondary,
        ),
        if (deal.hasMetacritic)
          _MetaPill(
            icon: Icons.star_outline_rounded,
            label: '${AppStrings.metacriticScore}: ${deal.metacriticScore}',
            background: AppColors.successBackground,
            foreground: AppColors.success,
          )
        else if (deal.hasSteamRating)
          _MetaPill(
            icon: Icons.thumb_up_alt_outlined,
            label: '${deal.steamRatingPercent}%',
            background: AppColors.surfaceVariant,
            foreground: AppColors.textSecondary,
          ),
      ],
    );
  }

  Widget _buildPriceFooter() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (deal.isOnSale)
                Text(
                  '${AppStrings.normalPrice}: '
                  '${PriceFormatter.format(deal.normalPrice, currencyMode: currencyMode)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              Text(
                PriceFormatter.format(
                  deal.salePrice,
                  currencyMode: currencyMode,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.saleAccent,
                  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: AppColors.textMuted,
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
