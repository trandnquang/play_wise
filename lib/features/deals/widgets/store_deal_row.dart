import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/price_formatter.dart';
import '../models/game_detail.dart';

/// Một dòng trong bảng so sánh giá giữa các cửa hàng trên màn hình Chi tiết game.
class StoreDealRow extends StatelessWidget {
  const StoreDealRow({
    super.key,
    required this.option,
    required this.storeName,
    required this.currencyMode,
    required this.isBestPrice,
    required this.onOpenStore,
  });

  final StoreDealOption option;
  final String storeName;
  final String currencyMode;
  final bool isBestPrice;
  final VoidCallback onOpenStore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: isBestPrice
            ? (isDark
                  ? AppColors.success.withValues(alpha: 0.16)
                  : AppColors.successBackground)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: isBestPrice
              ? AppColors.success.withValues(alpha: 0.5)
              : colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _buildStoreInfo(context)),
          const SizedBox(width: AppSizes.paddingS),
          _buildPriceInfo(),
          const SizedBox(width: AppSizes.paddingM),
          FilledButton.icon(
            onPressed: onOpenStore,
            style: FilledButton.styleFrom(
              backgroundColor:
                  isBestPrice ? AppColors.success : AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text(AppStrings.goToStore),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              storeName,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (isBestPrice)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Giá tốt nhất',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        if (option.savingsPercent > 0) ...[
          const SizedBox(height: 4),
          Text(
            '${AppStrings.savings} ${option.savingsPercent}%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.saleAccent,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (option.isOnSale)
          Text(
            PriceFormatter.format(
              option.retailPrice,
              currencyMode: currencyMode,
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              decoration: TextDecoration.lineThrough,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        Text(
          PriceFormatter.format(option.price, currencyMode: currencyMode),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isBestPrice ? AppColors.success : AppColors.saleAccent,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
